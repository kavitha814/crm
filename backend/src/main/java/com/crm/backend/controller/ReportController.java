package com.crm.backend.controller;

import com.crm.backend.dto.DashboardStatsDto;
import com.crm.backend.dto.EventSummaryDto;
import com.crm.backend.service.ReportService;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.UUID;

@RestController
@RequestMapping("/api/reports")
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    @GetMapping("/dashboard")
    public ResponseEntity<DashboardStatsDto> getDashboardStats() {
        return ResponseEntity.ok(reportService.getDashboardStats());
    }

    @GetMapping("/event/{eventId}")
    public ResponseEntity<EventSummaryDto> getEventSummary(@PathVariable UUID eventId) {
        return ResponseEntity.ok(reportService.getEventSummary(eventId));
    }

    @GetMapping("/event/{eventId}/export/excel")
    public ResponseEntity<byte[]> exportExcel(@PathVariable UUID eventId) {
        try {
            byte[] data = reportService.generateExcelReport(eventId);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"));
            headers.setContentDispositionFormData("attachment", "vendors_report_" + eventId + ".xlsx");
            headers.setCacheControl("must-revalidate, post-check=0, pre-check=0");
            
            return new ResponseEntity<>(data, headers, HttpStatus.OK);
        } catch (IOException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    @GetMapping("/event/{eventId}/export/pdf")
    public ResponseEntity<byte[]> exportPdf(@PathVariable UUID eventId) {
        byte[] data = reportService.generatePdfReport(eventId);
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_PDF);
        headers.setContentDispositionFormData("attachment", "vendors_report_" + eventId + ".pdf");
        headers.setCacheControl("must-revalidate, post-check=0, pre-check=0");
        
        return new ResponseEntity<>(data, headers, HttpStatus.OK);
    }
}
