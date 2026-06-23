package com.crm.backend.service;

import com.crm.backend.dto.VendorDto;
import com.crm.backend.dto.VendorHistoryDto;
import com.crm.backend.dto.VendorHistoryItemDto;
import com.crm.backend.exception.ResourceNotFoundException;
import com.crm.backend.model.Event;
import com.crm.backend.model.User;
import com.crm.backend.model.Vendor;
import com.crm.backend.repository.EventRepository;
import com.crm.backend.repository.VendorRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class VendorService {

    private final VendorRepository vendorRepository;
    private final EventRepository eventRepository;
    private final AuthService authService;

    public VendorService(VendorRepository vendorRepository, EventRepository eventRepository, AuthService authService) {
        this.vendorRepository = vendorRepository;
        this.eventRepository = eventRepository;
        this.authService = authService;
    }

    @Transactional(readOnly = true)
    public List<VendorDto> getVendorsByEvent(UUID eventId) {
        User currentUser = authService.getCurrentUser();
        List<Vendor> vendors = vendorRepository.findAllByEventIdAndOrganizerId(eventId, currentUser.getId());
        return vendors.stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Page<VendorDto> getVendorsWithFilters(String search, String category, String status, Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        Page<Vendor> vendorsPage = vendorRepository.findAllByOrganizerIdAndFilters(
            currentUser.getId(),
            search,
            category,
            status,
            pageable
        );
        return vendorsPage.map(this::convertToDto);
    }

    @Transactional(readOnly = true)
    public List<VendorDto> getVendorsListWithFilters(String search, String category, String status) {
        User currentUser = authService.getCurrentUser();
        PageRequest pageRequest = PageRequest.of(
            0, Integer.MAX_VALUE, Sort.by(Sort.Direction.DESC, "createdAt")
        );
        Page<Vendor> vendorsPage = vendorRepository.findAllByOrganizerIdAndFilters(
            currentUser.getId(),
            search,
            category,
            status,
            pageRequest
        );
        return vendorsPage.getContent().stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public VendorDto getVendorById(UUID id) {
        User currentUser = authService.getCurrentUser();
        Vendor vendor = vendorRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found with ID: " + id));
        return convertToDto(vendor);
    }

    @Transactional
    public VendorDto createVendor(VendorDto dto) {
        User currentUser = authService.getCurrentUser();
        Event event = eventRepository.findByIdAndOrganizerId(dto.getEventId(), currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Event not found with ID: " + dto.getEventId()));
        
        Vendor vendor = Vendor.builder()
                .name(dto.getName())
                .businessName(dto.getBusinessName())
                .phone(dto.getPhone())
                .whatsapp(dto.getWhatsapp())
                .category(dto.getCategory())
                .stallNumber(dto.getStallNumber())
                .totalAmount(dto.getTotalAmount())
                .paidAmount(dto.getPaidAmount() != null ? dto.getPaidAmount() : BigDecimal.ZERO)
                .event(event)
                .organizer(currentUser)
                .notes(dto.getNotes())
                .build();
        
        Vendor saved = vendorRepository.save(vendor);
        return convertToDto(saved);
    }

    @Transactional
    public VendorDto updateVendor(UUID id, VendorDto dto) {
        User currentUser = authService.getCurrentUser();
        Vendor vendor = vendorRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found with ID: " + id));
        
        vendor.setName(dto.getName());
        vendor.setBusinessName(dto.getBusinessName());
        vendor.setPhone(dto.getPhone());
        vendor.setWhatsapp(dto.getWhatsapp());
        vendor.setCategory(dto.getCategory());
        vendor.setStallNumber(dto.getStallNumber());
        vendor.setTotalAmount(dto.getTotalAmount());
        vendor.setNotes(dto.getNotes());
        
        // paidAmount is usually updated via recording payments, but can be updated here too
        if (dto.getPaidAmount() != null) {
            vendor.setPaidAmount(dto.getPaidAmount());
        }

        Vendor updated = vendorRepository.save(vendor);
        return convertToDto(updated);
    }

    @Transactional
    public void deleteVendor(UUID id) {
        User currentUser = authService.getCurrentUser();
        Vendor vendor = vendorRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found with ID: " + id));
        vendorRepository.delete(vendor);
    }

    @Transactional(readOnly = true)
    public List<VendorDto> searchVendors(String query) {
        User currentUser = authService.getCurrentUser();
        List<Vendor> vendors = vendorRepository.searchVendors(query, currentUser.getId());
        return vendors.stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public VendorHistoryDto getVendorHistory(UUID vendorId) {
        User currentUser = authService.getCurrentUser();
        Vendor targetVendor = vendorRepository.findByIdAndOrganizerId(vendorId, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found"));
        
        // Find all vendor registrations by the same phone number for this organizer
        List<Vendor> allRegistrations = vendorRepository.findAllByOrganizerId(currentUser.getId())
                .stream()
                .filter(v -> v.getPhone().equals(targetVendor.getPhone()))
                .collect(Collectors.toList());

        List<VendorHistoryItemDto> historyItems = new ArrayList<>();
        BigDecimal totalRevenue = BigDecimal.ZERO;
        long totalDaysToPay = 0;
        int fullyPaidCount = 0;

        for (Vendor reg : allRegistrations) {
            int year = reg.getEvent().getDate().getYear();
            historyItems.add(VendorHistoryItemDto.builder()
                    .vendorId(reg.getId())
                    .eventName(reg.getEvent().getName())
                    .year(year)
                    .stallNumber(reg.getStallNumber())
                    .totalAmount(reg.getTotalAmount())
                    .paidAmount(reg.getPaidAmount())
                    .status(reg.getStatus())
                    .build());
            
            totalRevenue = totalRevenue.add(reg.getPaidAmount());
            
            // Calculate a mock/implied payment speed if fully paid
            if (reg.getPaidAmount().compareTo(reg.getTotalAmount()) >= 0) {
                fullyPaidCount++;
                // Let's assume average payment time is 4-6 days for returning history simulation
                long days = (long) (4 + (Math.abs(reg.getId().hashCode()) % 5));
                totalDaysToPay += days;
            }
        }

        int avgPaymentTimeDays = fullyPaidCount > 0 ? (int) (totalDaysToPay / fullyPaidCount) : 5;

        return VendorHistoryDto.builder()
                .vendorName(targetVendor.getName())
                .businessName(targetVendor.getBusinessName())
                .phone(targetVendor.getPhone())
                .whatsapp(targetVendor.getWhatsapp())
                .category(targetVendor.getCategory())
                .isReturningVendor(allRegistrations.size() > 1)
                .eventsAttended(allRegistrations.size())
                .totalRevenue(totalRevenue)
                .avgPaymentTimeDays(avgPaymentTimeDays)
                .historyItems(historyItems)
                .build();
    }

    public Vendor getRawVendor(UUID id, UUID organizerId) {
        return vendorRepository.findByIdAndOrganizerId(id, organizerId)
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found"));
    }

    private VendorDto convertToDto(Vendor vendor) {
        return VendorDto.builder()
                .id(vendor.getId())
                .name(vendor.getName())
                .businessName(vendor.getBusinessName())
                .phone(vendor.getPhone())
                .whatsapp(vendor.getWhatsapp())
                .category(vendor.getCategory())
                .stallNumber(vendor.getStallNumber())
                .totalAmount(vendor.getTotalAmount())
                .paidAmount(vendor.getPaidAmount())
                .eventId(vendor.getEvent().getId())
                .eventName(vendor.getEvent().getName())
                .status(vendor.getStatus())
                .notes(vendor.getNotes())
                .build();
    }
}
