package com.crm.backend.repository;

import com.crm.backend.model.Payment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.UUID;

@Repository
public interface PaymentRepository extends JpaRepository<Payment, UUID> {
    List<Payment> findAllByOrganizerIdOrderByPaymentDateDesc(UUID organizerId);
    
    List<Payment> findAllByVendorIdAndOrganizerIdOrderByPaymentDateDesc(UUID vendorId, UUID organizerId);
    
    @Query("SELECT p FROM Payment p WHERE p.vendor.event.id = :eventId AND p.organizer.id = :organizerId ORDER BY p.paymentDate DESC")
    List<Payment> findAllByEventIdAndOrganizerIdOrderByPaymentDateDesc(@Param("eventId") UUID eventId, @Param("organizerId") UUID organizerId);
    
    @Query("SELECT p FROM Payment p WHERE p.organizer.id = :organizerId ORDER BY p.createdAt DESC")
    List<Payment> findTop10RecentPayments(@Param("organizerId") UUID organizerId);
}
