package com.crm.backend.repository;

import com.crm.backend.model.Vendor;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface VendorRepository extends JpaRepository<Vendor, UUID> {
    List<Vendor> findAllByOrganizerId(UUID organizerId);
    
    Optional<Vendor> findByIdAndOrganizerId(UUID id, UUID organizerId);
    
    List<Vendor> findAllByEventIdAndOrganizerId(UUID eventId, UUID organizerId);
    
    @Query("SELECT v FROM Vendor v WHERE v.organizer.id = :organizerId AND v.paidAmount < v.totalAmount ORDER BY (v.totalAmount - v.paidAmount) DESC")
    List<Vendor> findVendorsWithDuesOrderByDueDesc(@Param("organizerId") UUID organizerId);
    
    @Query("SELECT v FROM Vendor v WHERE v.organizer.id = :organizerId AND v.event.id = :eventId AND v.paidAmount < v.totalAmount ORDER BY (v.totalAmount - v.paidAmount) DESC")
    List<Vendor> findVendorsWithDuesByEvent(@Param("eventId") UUID eventId, @Param("organizerId") UUID organizerId);

    @Query("SELECT v FROM Vendor v WHERE v.organizer.id = :organizerId AND (LOWER(v.name) LIKE LOWER(CONCAT('%', :query, '%')) OR LOWER(v.businessName) LIKE LOWER(CONCAT('%', :query, '%')))")
    List<Vendor> searchVendors(@Param("query") String query, @Param("organizerId") UUID organizerId);
}
