package com.crm.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VendorHistoryDto {
    private String vendorName;
    private String businessName;
    private String phone;
    private String whatsapp;
    private String category;
    private boolean isReturningVendor;
    
    // Statistics
    private int eventsAttended;
    private BigDecimal totalRevenue; // Sum of paidAmount across events
    private int avgPaymentTimeDays; // Average days from vendor creation to full payment
    
    // History
    private List<VendorHistoryItemDto> historyItems;
}
