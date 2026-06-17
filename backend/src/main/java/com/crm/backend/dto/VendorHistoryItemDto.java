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
public class VendorHistoryItemDto {
    private UUID vendorId;
    private String eventName;
    private int year;
    private String stallNumber;
    private BigDecimal totalAmount;
    private BigDecimal paidAmount;
    private String status;
}
