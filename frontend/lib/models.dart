import 'dart:convert';

class User {
  final String id;
  final String username;
  final String email;
  final String companyName;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.companyName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      companyName: json['companyName'] ?? '',
    );
  }
}

class Event {
  final String id;
  final String name;
  final DateTime date;
  final String location;
  final int totalVendors;
  final double totalCollected;
  final double totalOutstanding;

  Event({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.totalVendors,
    required this.totalCollected,
    required this.totalOutstanding,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      location: json['location'] ?? '',
      totalVendors: json['totalVendors'] ?? 0,
      totalCollected: (json['totalCollected'] as num?)?.toDouble() ?? 0.0,
      totalOutstanding: (json['totalOutstanding'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Vendor {
  final String id;
  final String name;
  final String businessName;
  final String phone;
  final String whatsapp;
  final String category;
  final String stallNumber;
  final double totalAmount;
  final double paidAmount;
  final String eventId;
  final String eventName;
  final String status;
  final String notes;

  Vendor({
    required this.id,
    required this.name,
    required this.businessName,
    required this.phone,
    required this.whatsapp,
    required this.category,
    required this.stallNumber,
    required this.totalAmount,
    required this.paidAmount,
    required this.eventId,
    required this.eventName,
    required this.status,
    required this.notes,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      businessName: json['businessName'] ?? '',
      phone: json['phone'] ?? '',
      whatsapp: json['whatsapp'] ?? '',
      category: json['category'] ?? '',
      stallNumber: json['stallNumber'] ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      eventId: json['eventId'] ?? '',
      eventName: json['eventName'] ?? '',
      status: json['status'] ?? 'PENDING',
      notes: json['notes'] ?? '',
    );
  }
}

class Payment {
  final String id;
  final String vendorId;
  final String vendorName;
  final String businessName;
  final String stallNumber;
  final String eventId;
  final String eventName;
  final double amount;
  final DateTime paymentDate;
  final String paymentMode;
  final String notes;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.businessName,
    required this.stallNumber,
    required this.eventId,
    required this.eventName,
    required this.amount,
    required this.paymentDate,
    required this.paymentMode,
    required this.notes,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? '',
      vendorId: json['vendorId'] ?? '',
      vendorName: json['vendorName'] ?? '',
      businessName: json['businessName'] ?? '',
      stallNumber: json['stallNumber'] ?? '',
      eventId: json['eventId'] ?? '',
      eventName: json['eventName'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentDate: json['paymentDate'] != null ? DateTime.parse(json['paymentDate']) : DateTime.now(),
      paymentMode: json['paymentMode'] ?? 'CASH',
      notes: json['notes'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}

class ActivityLog {
  final String message;
  final DateTime timestamp;

  ActivityLog({
    required this.message,
    required this.timestamp,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      message: json['message'] ?? '',
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : DateTime.now(),
    );
  }
}

class DashboardStats {
  final int totalEvents;
  final int totalVendors;
  final double totalCollected;
  final double totalOutstanding;
  final List<Event> activeEvents;
  final List<ActivityLog> recentActivity;

  DashboardStats({
    required this.totalEvents,
    required this.totalVendors,
    required this.totalCollected,
    required this.totalOutstanding,
    required this.activeEvents,
    required this.recentActivity,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    var eventsList = json['activeEvents'] as List? ?? [];
    var activityList = json['recentActivity'] as List? ?? [];
    
    return DashboardStats(
      totalEvents: json['totalEvents'] ?? 0,
      totalVendors: json['totalVendors'] ?? 0,
      totalCollected: (json['totalCollected'] as num?)?.toDouble() ?? 0.0,
      totalOutstanding: (json['totalOutstanding'] as num?)?.toDouble() ?? 0.0,
      activeEvents: eventsList.map((e) => Event.fromJson(e)).toList(),
      recentActivity: activityList.map((a) => ActivityLog.fromJson(a)).toList(),
    );
  }
}

class EventSummary {
  final int totalVendors;
  final int paidVendors;
  final int partialVendors;
  final int pendingVendors;
  final double collectedAmount;
  final double outstandingAmount;
  final int paymentsDueCount;
  final List<ActivityLog> recentActivity;

  EventSummary({
    required this.totalVendors,
    required this.paidVendors,
    required this.partialVendors,
    required this.pendingVendors,
    required this.collectedAmount,
    required this.outstandingAmount,
    required this.paymentsDueCount,
    required this.recentActivity,
  });

  factory EventSummary.fromJson(Map<String, dynamic> json) {
    var activityList = json['recentActivity'] as List? ?? [];
    
    return EventSummary(
      totalVendors: json['totalVendors'] ?? 0,
      paidVendors: json['paidVendors'] ?? 0,
      partialVendors: json['partialVendors'] ?? 0,
      pendingVendors: json['pendingVendors'] ?? 0,
      collectedAmount: (json['collectedAmount'] as num?)?.toDouble() ?? 0.0,
      outstandingAmount: (json['outstandingAmount'] as num?)?.toDouble() ?? 0.0,
      paymentsDueCount: json['paymentsDueCount'] ?? 0,
      recentActivity: activityList.map((a) => ActivityLog.fromJson(a)).toList(),
    );
  }
}

class VendorHistoryItem {
  final String vendorId;
  final String eventName;
  final int year;
  final String stallNumber;
  final double totalAmount;
  final double paidAmount;
  final String status;

  VendorHistoryItem({
    required this.vendorId,
    required this.eventName,
    required this.year,
    required this.stallNumber,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
  });

  factory VendorHistoryItem.fromJson(Map<String, dynamic> json) {
    return VendorHistoryItem(
      vendorId: json['vendorId'] ?? '',
      eventName: json['eventName'] ?? '',
      year: json['year'] ?? DateTime.now().year,
      stallNumber: json['stallNumber'] ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'PENDING',
    );
  }
}

class VendorHistory {
  final String vendorName;
  final String businessName;
  final String phone;
  final String whatsapp;
  final String category;
  final bool isReturningVendor;
  final int eventsAttended;
  final double totalRevenue;
  final int avgPaymentTimeDays;
  final List<VendorHistoryItem> historyItems;

  VendorHistory({
    required this.vendorName,
    required this.businessName,
    required this.phone,
    required this.whatsapp,
    required this.category,
    required this.isReturningVendor,
    required this.eventsAttended,
    required this.totalRevenue,
    required this.avgPaymentTimeDays,
    required this.historyItems,
  });

  factory VendorHistory.fromJson(Map<String, dynamic> json) {
    var itemsList = json['historyItems'] as List? ?? [];
    
    return VendorHistory(
      vendorName: json['vendorName'] ?? '',
      businessName: json['businessName'] ?? '',
      phone: json['phone'] ?? '',
      whatsapp: json['whatsapp'] ?? '',
      category: json['category'] ?? '',
      isReturningVendor: json['isReturningVendor'] ?? false,
      eventsAttended: json['eventsAttended'] ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      avgPaymentTimeDays: json['avgPaymentTimeDays'] ?? 0,
      historyItems: itemsList.map((i) => VendorHistoryItem.fromJson(i)).toList(),
    );
  }
}
