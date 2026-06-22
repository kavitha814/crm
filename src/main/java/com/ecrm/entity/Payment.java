package com.ecrm.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "payments")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private BigDecimal amountPaid;

    private LocalDate paymentDate;

    private String paymentMode;

    private String referenceNumber;

    @ManyToOne
    @JoinColumn(name = "vendor_id")
    private Vendor vendor;
}