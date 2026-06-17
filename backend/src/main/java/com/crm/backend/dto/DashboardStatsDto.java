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
public class DashboardStatsDto {
    private long totalEvents;
    private long totalVendors;
    private BigDecimal totalCollected;
    private BigDecimal totalOutstanding;
    
    private List<EventDto> activeEvents;
    private List<ActivityLogDto> recentActivity;
}
