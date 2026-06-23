package com.crm.backend.repository;

import com.crm.backend.model.Event;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface EventRepository extends JpaRepository<Event, UUID> {
    List<Event> findAllByOrganizerIdOrderByDateDesc(UUID organizerId);
    Optional<Event> findByIdAndOrganizerId(UUID id, UUID organizerId);

    @Query("SELECT e FROM Event e WHERE e.organizer.id = :organizerId AND " +
           "(:search IS NULL OR LOWER(e.name) LIKE LOWER(CONCAT('%', :search, '%')) OR LOWER(e.location) LIKE LOWER(CONCAT('%', :search, '%'))) AND " +
           "(:status IS NULL OR LOWER(e.status) = LOWER(:status)) AND " +
           "(:date IS NULL OR e.date = :date)")
    Page<Event> findAllByOrganizerIdAndFilters(
        @Param("organizerId") UUID organizerId,
        @Param("search") String search,
        @Param("status") String status,
        @Param("date") LocalDate date,
        Pageable pageable
    );
}
