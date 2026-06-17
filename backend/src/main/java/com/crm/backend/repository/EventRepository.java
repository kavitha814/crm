package com.crm.backend.repository;

import com.crm.backend.model.Event;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface EventRepository extends JpaRepository<Event, UUID> {
    List<Event> findAllByOrganizerIdOrderByDateDesc(UUID organizerId);
    Optional<Event> findByIdAndOrganizerId(UUID id, UUID organizerId);
}
