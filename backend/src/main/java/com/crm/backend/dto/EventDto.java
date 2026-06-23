package com.crm.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EventDto {
    private UUID id;
    private String name;
    private LocalDate date;
    private String location;
    private String status;
    
    // Aggregated statistics for layout cards
    private int totalVendors;
    private BigDecimal totalCollected;
    private BigDecimal totalOutstanding;
}
