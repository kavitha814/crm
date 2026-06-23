package com.crm.backend.service;

import com.crm.backend.dto.EventDto;
import com.crm.backend.exception.ResourceNotFoundException;
import com.crm.backend.model.Event;
import com.crm.backend.model.User;
import com.crm.backend.model.Vendor;
import com.crm.backend.repository.EventRepository;
import com.crm.backend.repository.VendorRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class EventService {

    private final EventRepository eventRepository;
    private final VendorRepository vendorRepository;
    private final AuthService authService;

    public EventService(EventRepository eventRepository, VendorRepository vendorRepository, AuthService authService) {
        this.eventRepository = eventRepository;
        this.vendorRepository = vendorRepository;
        this.authService = authService;
    }

    @Transactional(readOnly = true)
    public List<EventDto> getAllEvents() {
        User currentUser = authService.getCurrentUser();
        List<Event> events = eventRepository.findAllByOrganizerIdOrderByDateDesc(currentUser.getId());
        return events.stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Page<EventDto> getEventsWithFilters(String search, String status, LocalDate date, Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        Page<Event> eventsPage = eventRepository.findAllByOrganizerIdAndFilters(
            currentUser.getId(),
            search,
            status,
            date,
            pageable
        );
        return eventsPage.map(this::convertToDto);
    }

    @Transactional(readOnly = true)
    public List<EventDto> getEventsListWithFilters(String search, String status, LocalDate date) {
        User currentUser = authService.getCurrentUser();
        org.springframework.data.domain.PageRequest pageRequest = org.springframework.data.domain.PageRequest.of(
            0, Integer.MAX_VALUE, org.springframework.data.domain.Sort.by(org.springframework.data.domain.Sort.Direction.DESC, "date")
        );
        Page<Event> eventsPage = eventRepository.findAllByOrganizerIdAndFilters(
            currentUser.getId(),
            search,
            status,
            date,
            pageRequest
        );
        return eventsPage.getContent().stream().map(this::convertToDto).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public EventDto getEventById(UUID id) {
        User currentUser = authService.getCurrentUser();
        Event event = eventRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Event not found with ID: " + id));
        return convertToDto(event);
    }

    @Transactional
    public EventDto createEvent(EventDto dto) {
        User currentUser = authService.getCurrentUser();
        Event event = Event.builder()
                .name(dto.getName())
                .date(dto.getDate())
                .location(dto.getLocation())
                .status(dto.getStatus() != null ? dto.getStatus() : "UPCOMING")
                .organizer(currentUser)
                .build();
        
        Event saved = eventRepository.save(event);
        return convertToDto(saved);
    }

    @Transactional
    public EventDto updateEvent(UUID id, EventDto dto) {
        User currentUser = authService.getCurrentUser();
        Event event = eventRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Event not found with ID: " + id));
        
        event.setName(dto.getName());
        event.setDate(dto.getDate());
        event.setLocation(dto.getLocation());
        if (dto.getStatus() != null) {
            event.setStatus(dto.getStatus());
        }
        
        Event updated = eventRepository.save(event);
        return convertToDto(updated);
    }

    @Transactional
    public void deleteEvent(UUID id) {
        User currentUser = authService.getCurrentUser();
        Event event = eventRepository.findByIdAndOrganizerId(id, currentUser.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Event not found with ID: " + id));
        eventRepository.delete(event);
    }

    public Event getRawEvent(UUID id, UUID organizerId) {
        return eventRepository.findByIdAndOrganizerId(id, organizerId)
                .orElseThrow(() -> new ResourceNotFoundException("Event not found"));
    }

    private EventDto convertToDto(Event event) {
        List<Vendor> vendors = vendorRepository.findAllByEventIdAndOrganizerId(event.getId(), event.getOrganizer().getId());
        
        int totalVendors = vendors.size();
        BigDecimal totalCollected = BigDecimal.ZERO;
        BigDecimal totalOutstanding = BigDecimal.ZERO;
        
        for (Vendor vendor : vendors) {
            totalCollected = totalCollected.add(vendor.getPaidAmount());
            BigDecimal due = vendor.getTotalAmount().subtract(vendor.getPaidAmount());
            if (due.compareTo(BigDecimal.ZERO) > 0) {
                totalOutstanding = totalOutstanding.add(due);
            }
        }
        
        return EventDto.builder()
                .id(event.getId())
                .name(event.getName())
                .date(event.getDate())
                .location(event.getLocation())
                .status(event.getStatus())
                .totalVendors(totalVendors)
                .totalCollected(totalCollected)
                .totalOutstanding(totalOutstanding)
                .build();
    }
}
