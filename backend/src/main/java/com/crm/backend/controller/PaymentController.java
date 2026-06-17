package com.crm.backend.controller;

import com.crm.backend.dto.ActivityLogDto;
import com.crm.backend.dto.PaymentDto;
import com.crm.backend.dto.PaymentRequest;
import com.crm.backend.dto.VendorDto;
import com.crm.backend.service.PaymentService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {

    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @PostMapping
    public ResponseEntity<PaymentDto> recordPayment(@RequestBody PaymentRequest request) {
        return ResponseEntity.ok(paymentService.recordPayment(request));
    }

    @GetMapping("/due")
    public ResponseEntity<List<VendorDto>> getPaymentsDue() {
        return ResponseEntity.ok(paymentService.getPaymentsDue());
    }

    @GetMapping("/vendor/{vendorId}")
    public ResponseEntity<List<PaymentDto>> getPaymentsByVendor(@PathVariable UUID vendorId) {
        return ResponseEntity.ok(paymentService.getPaymentsByVendor(vendorId));
    }

    @GetMapping("/activities")
    public ResponseEntity<List<ActivityLogDto>> getRecentActivities() {
        return ResponseEntity.ok(paymentService.getRecentActivities());
    }
}
