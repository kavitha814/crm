package com.crm.backend.service;

import com.crm.backend.dto.*;
import com.crm.backend.model.*;
import com.crm.backend.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
public class EventAndVendorServiceTests {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private EventRepository eventRepository;

    @Autowired
    private VendorRepository vendorRepository;

    @Autowired
    private EventService eventService;

    @Autowired
    private VendorService vendorService;

    @Autowired
    private ReportService reportService;

    private User testUser;
    private Event event1;
    private Event event2;

    @BeforeEach
    void setUp() {
        // Clear database tables
        vendorRepository.deleteAll();
        eventRepository.deleteAll();
        userRepository.deleteAll();

        // Setup test user
        testUser = User.builder()
                .username("tejatest")
                .email("teja@test.com")
                .password("encoded_pass")
                .companyName("Teja Events")
                .build();
        testUser = userRepository.save(testUser);

        // Setup security context
        UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                testUser.getUsername(), "encoded_pass", Collections.emptyList()
        );
        SecurityContextHolder.getContext().setAuthentication(auth);

        // Create events
        event1 = Event.builder()
                .name("Janapriya Community Expo")
                .date(LocalDate.of(2026, 6, 15))
                .location("Janapriya")
                .status("COMPLETED")
                .organizer(testUser)
                .build();
        event1 = eventRepository.save(event1);

        event2 = Event.builder()
                .name("My Home Magla Meet")
                .date(LocalDate.of(2026, 7, 20))
                .location("My Home")
                .status("ACTIVE")
                .organizer(testUser)
                .build();
        event2 = eventRepository.save(event2);
    }

    @Test
    void testEventFilteringAndSearch() {
        // Test flat-list search
        List<EventDto> searchResults = eventService.getEventsListWithFilters("Janapriya", null, null);
        assertEquals(1, searchResults.size());
        assertEquals("Janapriya Community Expo", searchResults.get(0).getName());

        // Test status filtering
        List<EventDto> activeEvents = eventService.getEventsListWithFilters(null, "ACTIVE", null);
        assertEquals(1, activeEvents.size());
        assertEquals("My Home Magla Meet", activeEvents.get(0).getName());

        // Test paginated list
        Page<EventDto> page = eventService.getEventsWithFilters(null, null, null, PageRequest.of(0, 5));
        assertEquals(2, page.getTotalElements());
    }

    @Test
    void testVendorCrossEventFilteringAndDashboardCounts() {
        // Create vendors for event1
        Vendor v1 = Vendor.builder()
                .name("Sai Food")
                .businessName("Sai Food Stall")
                .phone("9999999999")
                .category("Food")
                .stallNumber("A10")
                .totalAmount(new BigDecimal("10000"))
                .paidAmount(new BigDecimal("10000")) // PAID
                .event(event1)
                .organizer(testUser)
                .build();
        vendorRepository.save(v1);

        // Create vendors for event2
        Vendor v2 = Vendor.builder()
                .name("Raj Clothes")
                .businessName("Raj Garments")
                .phone("8888888888")
                .category("Clothes")
                .stallNumber("B20")
                .totalAmount(new BigDecimal("20000"))
                .paidAmount(new BigDecimal("5000")) // PARTIAL
                .event(event2)
                .organizer(testUser)
                .build();
        vendorRepository.save(v2);

        Vendor v3 = Vendor.builder()
                .name("Ravi Arts")
                .businessName("Ravi Paintings")
                .phone("7777777777")
                .category("Art")
                .stallNumber("C30")
                .totalAmount(new BigDecimal("5000"))
                .paidAmount(BigDecimal.ZERO) // PENDING
                .event(event2)
                .organizer(testUser)
                .build();
        vendorRepository.save(v3);

        // Test vendor filtering by status
        List<VendorDto> paidVendors = vendorService.getVendorsListWithFilters(null, null, "PAID");
        assertEquals(1, paidVendors.size());
        assertEquals("Sai Food", paidVendors.get(0).getName());

        List<VendorDto> partialVendors = vendorService.getVendorsListWithFilters(null, null, "PARTIAL");
        assertEquals(1, partialVendors.size());
        assertEquals("Raj Clothes", partialVendors.get(0).getName());

        List<VendorDto> pendingVendors = vendorService.getVendorsListWithFilters(null, null, "PENDING");
        assertEquals(1, pendingVendors.size());
        assertEquals("Ravi Arts", pendingVendors.get(0).getName());

        // Test vendor search
        List<VendorDto> searchResults = vendorService.getVendorsListWithFilters("Garments", null, null);
        assertEquals(1, searchResults.size());
        assertEquals("Raj Clothes", searchResults.get(0).getName());

        // Test dashboard stats counts calculation
        DashboardStatsDto stats = reportService.getDashboardStats();
        assertEquals(2, stats.getTotalEvents());
        assertEquals(3, stats.getTotalVendors());
        assertEquals(1, stats.getPaidVendors());
        assertEquals(1, stats.getPartialVendors());
        assertEquals(1, stats.getPendingVendors());
        assertEquals(new BigDecimal("15000"), stats.getTotalCollected()); // 10000 + 5000
    }
}
