package com.crm.backend.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "vendors")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Vendor {
    
    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    private UUID id;
    
    @Column(nullable = false)
    private String name;
    
    @Column(name = "business_name")
    private String businessName;
    
    @Column(nullable = false)
    private String phone;
    
    @Column(name = "whatsapp")
    private String whatsapp;
    
    private String category;
    
    @Column(name = "stall_number")
    private String stallNumber;
    
    @Column(name = "total_amount", nullable = false)
    private BigDecimal totalAmount;
    
    @Column(name = "paid_amount", nullable = false)
    private BigDecimal paidAmount;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "event_id", nullable = false)
    private Event event;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "organizer_id", nullable = false)
    private User organizer;
    
    @Column(columnDefinition = "TEXT")
    private String notes;
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        if (totalAmount == null) totalAmount = BigDecimal.ZERO;
        if (paidAmount == null) paidAmount = BigDecimal.ZERO;
    }
    
    public String getStatus() {
        if (paidAmount.compareTo(BigDecimal.ZERO) == 0) {
            return "PENDING";
        } else if (paidAmount.compareTo(totalAmount) >= 0) {
            return "PAID";
        } else {
            return "PARTIAL";
        }
    }
}
