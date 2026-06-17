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
public class EventSummaryDto {
    private int totalVendors;
    private int paidVendors;
    private int partialVendors;
    private int pendingVendors;
    
    private BigDecimal collectedAmount;
    private BigDecimal outstandingAmount;
    private int paymentsDueCount;
    
    private List<ActivityLogDto> recentActivity;
}
