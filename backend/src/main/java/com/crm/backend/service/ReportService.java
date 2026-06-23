package com.crm.backend.service;

import com.crm.backend.dto.*;
import com.crm.backend.exception.ResourceNotFoundException;
import com.crm.backend.model.Event;
import com.crm.backend.model.Payment;
import com.crm.backend.model.User;
import com.crm.backend.model.Vendor;
import com.crm.backend.repository.EventRepository;
import com.crm.backend.repository.PaymentRepository;
import com.crm.backend.repository.VendorRepository;
import com.lowagie.text.*;
import com.lowagie.text.Font;
import com.lowagie.text.alignment.HorizontalAlignment;
import com.lowagie.text.pdf.*;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class ReportService {

    private final EventRepository eventRepository;
    private final VendorRepository vendorRepository;
    private final PaymentRepository paymentRepository;
    private final AuthService authService;
    private final EventService eventService;

    public ReportService(EventRepository eventRepository, VendorRepository vendorRepository,
                         PaymentRepository paymentRepository, AuthService authService, EventService eventService) {
        this.eventRepository = eventRepository;
        this.vendorRepository = vendorRepository;
        this.paymentRepository = paymentRepository;
        this.authService = authService;
        this.eventService = eventService;
    }

    @Transactional(readOnly = true)
    public DashboardStatsDto getDashboardStats() {
        User currentUser = authService.getCurrentUser();
        UUID orgId = currentUser.getId();

        List<EventDto> events = eventService.getAllEvents();
        List<Vendor> vendors = vendorRepository.findAllByOrganizerId(orgId);

        long totalEvents = events.size();
        long totalVendors = vendors.size();

        BigDecimal totalCollected = BigDecimal.ZERO;
        BigDecimal totalOutstanding = BigDecimal.ZERO;
        long paidVendors = 0;
        long partialVendors = 0;
        long pendingVendors = 0;

        for (Vendor vendor : vendors) {
            totalCollected = totalCollected.add(vendor.getPaidAmount());
            BigDecimal due = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
            if (due.compareTo(BigDecimal.ZERO) > 0) {
                totalOutstanding = totalOutstanding.add(due);
            }
            
            String status = vendor.getStatus();
            if ("PAID".equals(status)) {
                paidVendors++;
            } else if ("PARTIAL".equals(status)) {
                partialVendors++;
            } else {
                pendingVendors++;
            }
        }

        // Fetch recent activities from recent payments
        List<Payment> recentPayments = paymentRepository.findTop10RecentPayments(orgId);
        List<ActivityLogDto> recentActivity = recentPayments.stream()
                .map(p -> ActivityLogDto.builder()
                        .message(p.getVendor().getName() + " paid " + "₹" + p.getAmount() + " for " + p.getVendor().getEvent().getName())
                        .timestamp(p.getCreatedAt())
                        .build())
                .collect(Collectors.toList());

        return DashboardStatsDto.builder()
                .totalEvents(totalEvents)
                .totalVendors(totalVendors)
                .totalCollected(totalCollected)
                .totalOutstanding(totalOutstanding)
                .paidVendors(paidVendors)
                .partialVendors(partialVendors)
                .pendingVendors(pendingVendors)
                .activeEvents(events)
                .recentActivity(recentActivity)
                .build();
    }

    @Transactional(readOnly = true)
    public EventSummaryDto getEventSummary(UUID eventId) {
        User currentUser = authService.getCurrentUser();
        UUID orgId = currentUser.getId();

        Event event = eventRepository.findByIdAndOrganizerId(eventId, orgId)
                .orElseThrow(() -> new ResourceNotFoundException("Event not found"));

        List<Vendor> vendors = vendorRepository.findAllByEventIdAndOrganizerId(eventId, orgId);

        int totalVendors = vendors.size();
        int paidVendors = 0;
        int partialVendors = 0;
        int pendingVendors = 0;

        BigDecimal collectedAmount = BigDecimal.ZERO;
        BigDecimal outstandingAmount = BigDecimal.ZERO;

        for (Vendor vendor : vendors) {
            collectedAmount = collectedAmount.add(vendor.getPaidAmount());
            BigDecimal due = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
            if (due.compareTo(BigDecimal.ZERO) > 0) {
                outstandingAmount = outstandingAmount.add(due);
            }

            String status = vendor.getStatus();
            if ("PAID".equals(status)) {
                paidVendors++;
            } else if ("PARTIAL".equals(status)) {
                partialVendors++;
            } else {
                pendingVendors++;
            }
        }

        int paymentsDueCount = partialVendors + pendingVendors;

        // Event-specific activities
        List<Payment> eventPayments = paymentRepository.findAllByEventIdAndOrganizerIdOrderByPaymentDateDesc(eventId, orgId);
        List<ActivityLogDto> recentActivity = eventPayments.stream()
                .limit(10)
                .map(p -> ActivityLogDto.builder()
                        .message(p.getVendor().getName() + " paid " + "₹" + p.getAmount() + " (Stall " + p.getVendor().getStallNumber() + ")")
                        .timestamp(p.getCreatedAt())
                        .build())
                .collect(Collectors.toList());

        return EventSummaryDto.builder()
                .totalVendors(totalVendors)
                .paidVendors(paidVendors)
                .partialVendors(partialVendors)
                .pendingVendors(pendingVendors)
                .collectedAmount(collectedAmount)
                .outstandingAmount(outstandingAmount)
                .paymentsDueCount(paymentsDueCount)
                .recentActivity(recentActivity)
                .build();
    }

    @Transactional(readOnly = true)
    public byte[] generateExcelReport(UUID eventId) throws IOException {
        User currentUser = authService.getCurrentUser();
        UUID orgId = currentUser.getId();

        Event event = eventRepository.findByIdAndOrganizerId(eventId, orgId)
                .orElseThrow(() -> new ResourceNotFoundException("Event not found"));

        List<Vendor> vendors = vendorRepository.findAllByEventIdAndOrganizerId(eventId, orgId);

        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Vendors List");

            // Header Font
            org.apache.poi.ss.usermodel.Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setColor(IndexedColors.WHITE.getIndex());
            headerFont.setFontHeightInPoints((short) 12);

            // Header Style
            CellStyle headerCellStyle = workbook.createCellStyle();
            headerCellStyle.setFont(headerFont);
            headerCellStyle.setFillForegroundColor(IndexedColors.BLUE.getIndex());
            headerCellStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerCellStyle.setAlignment(org.apache.poi.ss.usermodel.HorizontalAlignment.CENTER);

            // Columns
            String[] columns = {"S.No", "Vendor Name", "Business Name", "Phone", "Category", "Stall No", "Total Amount", "Paid Amount", "Outstanding", "Status"};

            // Create Header Row
            org.apache.poi.ss.usermodel.Row headerRow = sheet.createRow(0);
            for (int col = 0; col < columns.length; col++) {
                org.apache.poi.ss.usermodel.Cell cell = headerRow.createCell(col);
                cell.setCellValue(columns[col]);
                cell.setCellStyle(headerCellStyle);
            }

            // Write Data
            int rowIdx = 1;
            BigDecimal totalBilled = BigDecimal.ZERO;
            BigDecimal totalPaid = BigDecimal.ZERO;
            BigDecimal totalOutstanding = BigDecimal.ZERO;

            for (Vendor vendor : vendors) {
                org.apache.poi.ss.usermodel.Row row = sheet.createRow(rowIdx++);

                BigDecimal due = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
                totalBilled = totalBilled.add(vendor.getTotalAmount());
                totalPaid = totalPaid.add(vendor.getPaidAmount());
                totalOutstanding = totalOutstanding.add(due);

                row.createCell(0).setCellValue(rowIdx - 1);
                row.createCell(1).setCellValue(vendor.getName());
                row.createCell(2).setCellValue(vendor.getBusinessName() != null ? vendor.getBusinessName() : "");
                row.createCell(3).setCellValue(vendor.getPhone());
                row.createCell(4).setCellValue(vendor.getCategory() != null ? vendor.getCategory() : "");
                row.createCell(5).setCellValue(vendor.getStallNumber() != null ? vendor.getStallNumber() : "");
                row.createCell(6).setCellValue(vendor.getTotalAmount().doubleValue());
                row.createCell(7).setCellValue(vendor.getPaidAmount().doubleValue());
                row.createCell(8).setCellValue(due.doubleValue());
                row.createCell(9).setCellValue(vendor.getStatus());
            }

            // Summary Row
            org.apache.poi.ss.usermodel.Row summaryRow = sheet.createRow(rowIdx);
            summaryRow.createCell(0).setCellValue("Total");
            summaryRow.createCell(6).setCellValue(totalBilled.doubleValue());
            summaryRow.createCell(7).setCellValue(totalPaid.doubleValue());
            summaryRow.createCell(8).setCellValue(totalOutstanding.doubleValue());

            // Auto-size columns
            for (int i = 0; i < columns.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return out.toByteArray();
        }
    }

    @Transactional(readOnly = true)
    public byte[] generatePdfReport(UUID eventId) {
        User currentUser = authService.getCurrentUser();
        UUID orgId = currentUser.getId();

        Event event = eventRepository.findByIdAndOrganizerId(eventId, orgId)
                .orElseThrow(() -> new ResourceNotFoundException("Event not found"));

        List<Vendor> vendors = vendorRepository.findAllByEventIdAndOrganizerId(eventId, orgId);

        BigDecimal totalBilled = BigDecimal.ZERO;
        BigDecimal totalPaid = BigDecimal.ZERO;
        BigDecimal totalOutstanding = BigDecimal.ZERO;

        for (Vendor vendor : vendors) {
            totalBilled = totalBilled.add(vendor.getTotalAmount());
            totalPaid = totalPaid.add(vendor.getPaidAmount());
            totalOutstanding = totalOutstanding.add(vendor.getTotalAmount().subtract(vendor.getPaidAmount()));
        }

        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Document document = new Document(PageSize.A4, 36, 36, 54, 36);
            PdfWriter.getInstance(document, out);
            document.open();

            // Document Header Styles
            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 20);
            Font subtitleFont = FontFactory.getFont(FontFactory.HELVETICA, 12);
            Font sectionFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14);
            Font tableHeaderFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10);
            Font tableBodyFont = FontFactory.getFont(FontFactory.HELVETICA, 9);
            Font boldBodyFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9);

            // Document Title
            Paragraph title = new Paragraph("Event Vendor & Payment Report", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(5);
            document.add(title);

            Paragraph subtitle = new Paragraph("Event: " + event.getName() + " | Date: " + event.getDate().toString() + "\nGenerated by: " + currentUser.getCompanyName(), subtitleFont);
            subtitle.setAlignment(Element.ALIGN_CENTER);
            subtitle.setSpacingAfter(20);
            document.add(subtitle);

            // Summary Table
            Paragraph sectionTitle = new Paragraph("Summary Statistics", sectionFont);
            sectionTitle.setSpacingAfter(10);
            document.add(sectionTitle);

            PdfPTable summaryTable = new PdfPTable(4);
            summaryTable.setWidthPercentage(100);
            summaryTable.setSpacingAfter(20);

            // Summary Headers
            summaryTable.addCell(new PdfPCell(new Phrase("Total Vendors", tableHeaderFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("Total Billed", tableHeaderFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("Total Collected", tableHeaderFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("Total Outstanding", tableHeaderFont)));

            // Summary Values
            summaryTable.addCell(new PdfPCell(new Phrase(String.valueOf(vendors.size()), tableBodyFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("INR " + totalBilled.toString(), tableBodyFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("INR " + totalPaid.toString(), tableBodyFont)));
            summaryTable.addCell(new PdfPCell(new Phrase("INR " + totalOutstanding.toString(), tableBodyFont)));

            document.add(summaryTable);

            // Vendors list table
            Paragraph vendorSectionTitle = new Paragraph("Vendor Registration Directory", sectionFont);
            vendorSectionTitle.setSpacingAfter(10);
            document.add(vendorSectionTitle);

            PdfPTable vendorTable = new PdfPTable(7);
            vendorTable.setWidthPercentage(100);
            vendorTable.setWidths(new float[]{1.5f, 2.5f, 1.2f, 1.8f, 1.8f, 1.8f, 1.5f});

            // Headers
            vendorTable.addCell(new PdfPCell(new Phrase("Stall", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Vendor", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Category", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Billed (INR)", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Paid (INR)", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Outstanding (INR)", tableHeaderFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("Status", tableHeaderFont)));

            for (Vendor vendor : vendors) {
                BigDecimal due = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
                
                vendorTable.addCell(new PdfPCell(new Phrase(vendor.getStallNumber() != null ? vendor.getStallNumber() : "-", tableBodyFont)));
                vendorTable.addCell(new PdfPCell(new Phrase(vendor.getName(), tableBodyFont)));
                vendorTable.addCell(new PdfPCell(new Phrase(vendor.getCategory() != null ? vendor.getCategory() : "-", tableBodyFont)));
                vendorTable.addCell(new PdfPCell(new Phrase(vendor.getTotalAmount().toString(), tableBodyFont)));
                vendorTable.addCell(new PdfPCell(new Phrase(vendor.getPaidAmount().toString(), tableBodyFont)));
                vendorTable.addCell(new PdfPCell(new Phrase(due.toString(), tableBodyFont)));
                
                // Color code status if possible
                PdfPCell statusCell = new PdfPCell(new Phrase(vendor.getStatus(), tableBodyFont));
                vendorTable.addCell(statusCell);
            }

            // Totals Row
            vendorTable.addCell(new PdfPCell(new Phrase("Total", boldBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("", tableBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("", tableBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase(totalBilled.toString(), boldBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase(totalPaid.toString(), boldBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase(totalOutstanding.toString(), boldBodyFont)));
            vendorTable.addCell(new PdfPCell(new Phrase("", tableBodyFont)));

            document.add(vendorTable);

            document.close();
            return out.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException("Error occurred during PDF generation", e);
        }
    }
}
