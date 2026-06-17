package com.crm.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VendorDto {
    private UUID id;
    private String name;
    private String businessName;
    private String phone;
    private String whatsapp;
    private String category;
    private String stallNumber;
    private BigDecimal totalAmount;
    private BigDecimal paidAmount;
    private UUID eventId;
    private String eventName;
    private String status;
    private String notes;
}
