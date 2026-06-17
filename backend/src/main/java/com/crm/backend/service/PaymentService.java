package com.crm.backend.service;

import com.crm.backend.dto.ActivityLogDto;
import com.crm.backend.dto.PaymentDto;
import com.crm.backend.dto.PaymentRequest;
import com.crm.backend.dto.VendorDto;
import com.crm.backend.exception.BadRequestException;
import com.crm.backend.exception.ResourceNotFoundException;
import com.crm.backend.model.Payment;
import com.crm.backend.model.User;
import com.crm.backend.model.Vendor;
import com.crm.backend.repository.PaymentRepository;
import com.crm.backend.repository.VendorRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final VendorRepository vendorRepository;
    private final AuthService authService;

    public PaymentService(PaymentRepository paymentRepository, VendorRepository vendorRepository, AuthService authService) {
        this.paymentRepository = paymentRepository;
        this.vendorRepository = vendorRepository;
        this.authService = authService;
    }

    @Transactional
    public PaymentDto recordPayment(PaymentRequest request) {
        User currentUser = authService.getCurrentUser();
        Vendor vendor = vendorRepository.findByIdAndOrganizerId(request.getVendorId(), currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Vendor not found with ID: " + request.getVendorId()));

        BigDecimal remainingBalance = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
        if (request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("Payment amount must be greater than zero");
        }
        
        // Update vendor's paid amount
        BigDecimal newPaidAmount = vendor.getPaidAmount().add(request.getAmount());
        vendor.setPaidAmount(newPaidAmount);
        vendorRepository.save(vendor);

        // Save payment record
        Payment payment = Payment.builder()
                .vendor(vendor)
                .amount(request.getAmount())
                .paymentDate(request.getPaymentDate())
                .paymentMode(request.getPaymentMode())
                .notes(request.getNotes())
                .organizer(currentUser)
                .build();
        
        Payment saved = paymentRepository.save(payment);
        return convertToDto(saved);
    }

    @Transactional(readOnly = true)
    public List<VendorDto> getPaymentsDue() {
        User currentUser = authService.getCurrentUser();
        List<Vendor> vendors = vendorRepository.findVendorsWithDuesOrderByDueDesc(currentUser.getId());
        return vendors.stream().map(this::convertToVendorDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<PaymentDto> getPaymentsByVendor(UUID vendorId) {
        User currentUser = authService.getCurrentUser();
        List<Payment> payments = paymentRepository.findAllByVendorIdAndOrganizerIdOrderByPaymentDateDesc(vendorId, currentUser.getId());
        return payments.stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<ActivityLogDto> getRecentActivities() {
        User currentUser = authService.getCurrentUser();
        List<Payment> recentPayments = paymentRepository.findTop10RecentPayments(currentUser.getId());
        
        List<ActivityLogDto> activities = new ArrayList<>();
        for (Payment p : recentPayments) {
            activities.add(ActivityLogDto.builder()
                    .message(p.getVendor().getName() + " paid " + "₹" + p.getAmount() + " (Stall " + p.getVendor().getStallNumber() + ")")
                    .timestamp(p.getCreatedAt())
                    .build());
        }
        
        return activities;
    }

    private PaymentDto convertToDto(Payment payment) {
        return PaymentDto.builder()
                .id(payment.getId())
                .vendorId(payment.getVendor().getId())
                .vendorName(payment.getVendor().getName())
                .businessName(payment.getVendor().getBusinessName())
                .stallNumber(payment.getVendor().getStallNumber())
                .eventId(payment.getVendor().getEvent().getId())
                .eventName(payment.getVendor().getEvent().getName())
                .amount(payment.getAmount())
                .paymentDate(payment.getPaymentDate())
                .paymentMode(payment.getPaymentMode())
                .notes(payment.getNotes())
                .createdAt(payment.getCreatedAt())
                .build();
    }

    private VendorDto convertToVendorDto(Vendor vendor) {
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
