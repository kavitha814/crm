package com.crm.backend.controller;

import com.crm.backend.dto.VendorDto;
import com.crm.backend.dto.VendorHistoryDto;
import com.crm.backend.service.VendorService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/vendors")
public class VendorController {

    private final VendorService vendorService;

    public VendorController(VendorService vendorService) {
        this.vendorService = vendorService;
    }

    @GetMapping("/event/{eventId}")
    public ResponseEntity<List<VendorDto>> getVendorsByEvent(@PathVariable UUID eventId) {
        return ResponseEntity.ok(vendorService.getVendorsByEvent(eventId));
    }

    @GetMapping("/{id}")
    public ResponseEntity<VendorDto> getVendorById(@PathVariable UUID id) {
        return ResponseEntity.ok(vendorService.getVendorById(id));
    }

    @PostMapping
    public ResponseEntity<VendorDto> createVendor(@RequestBody VendorDto dto) {
        return ResponseEntity.ok(vendorService.createVendor(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<VendorDto> updateVendor(@PathVariable UUID id, @RequestBody VendorDto dto) {
        return ResponseEntity.ok(vendorService.updateVendor(id, dto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteVendor(@PathVariable UUID id) {
        vendorService.deleteVendor(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/search")
    public ResponseEntity<List<VendorDto>> searchVendors(@RequestParam("q") String query) {
        return ResponseEntity.ok(vendorService.searchVendors(query));
    }

    @GetMapping("/{id}/history")
    public ResponseEntity<VendorHistoryDto> getVendorHistory(@PathVariable UUID id) {
        return ResponseEntity.ok(vendorService.getVendorHistory(id));
    }
}
