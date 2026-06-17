import 'dart:convert';
import 'dart:html' as html; // Fully valid for Flutter Web target
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  // Base URL — update this after Railway gives you the deployed backend URL.
  // For local dev: 'http://localhost:8080'
  // For production: 'https://YOUR-APP.railway.app'
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  final Dio _dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  String? _token;

  ApiService._internal() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          // Token expired or invalid
          clearToken();
        }
        return handler.next(e);
      },
    ));
  }

  // Token Management using browser localStorage
  String? getToken() {
    if (_token != null) return _token;
    try {
      _token = html.window.localStorage['crm_jwt_token'];
    } catch (_) {}
    return _token;
  }

  void saveToken(String token) {
    _token = token;
    try {
      html.window.localStorage['crm_jwt_token'] = token;
    } catch (_) {}
  }

  void clearToken() {
    _token = null;
    try {
      html.window.localStorage.remove('crm_jwt_token');
    } catch (_) {}
  }

  bool isAuthenticated() {
    return getToken() != null;
  }

  // --- Authentication APIs ---
  
  Future<User> register(String username, String password, String email, String companyName) async {
    final response = await _dio.post('/api/auth/register', data: {
      'username': username,
      'password': password,
      'email': email,
      'companyName': companyName,
    });
    
    final token = response.data['token'];
    if (token != null) {
      saveToken(token);
    }
    return User.fromJson(response.data);
  }

  Future<User> login(String username, String password) async {
    final response = await _dio.post('/api/auth/login', data: {
      'username': username,
      'password': password,
    });
    
    final token = response.data['token'];
    if (token != null) {
      saveToken(token);
    }
    return User.fromJson(response.data);
  }

  Future<User> getCurrentUser() async {
    final response = await _dio.get('/api/auth/me');
    return User.fromJson(response.data);
  }

  // --- Event APIs ---
  
  Future<List<Event>> getAllEvents() async {
    final response = await _dio.get('/api/events');
    return (response.data as List).map((e) => Event.fromJson(e)).toList();
  }

  Future<Event> getEventById(String id) async {
    final response = await _dio.get('/api/events/$id');
    return Event.fromJson(response.data);
  }

  Future<Event> createEvent(String name, DateTime date, String location) async {
    final response = await _dio.post('/api/events', data: {
      'name': name,
      'date': date.toIso8601String().split('T')[0],
      'location': location,
    });
    return Event.fromJson(response.data);
  }

  Future<Event> updateEvent(String id, String name, DateTime date, String location) async {
    final response = await _dio.put('/api/events/$id', data: {
      'name': name,
      'date': date.toIso8601String().split('T')[0],
      'location': location,
    });
    return Event.fromJson(response.data);
  }

  Future<void> deleteEvent(String id) async {
    await _dio.delete('/api/events/$id');
  }

  // --- Vendor APIs ---
  
  Future<List<Vendor>> getVendorsByEvent(String eventId) async {
    final response = await _dio.get('/api/vendors/event/$eventId');
    return (response.data as List).map((v) => Vendor.fromJson(v)).toList();
  }

  Future<Vendor> getVendorById(String id) async {
    final response = await _dio.get('/api/vendors/$id');
    return Vendor.fromJson(response.data);
  }

  Future<Vendor> createVendor(Vendor vendor) async {
    final response = await _dio.post('/api/vendors', data: {
      'name': vendor.name,
      'businessName': vendor.businessName,
      'phone': vendor.phone,
      'whatsapp': vendor.whatsapp,
      'category': vendor.category,
      'stallNumber': vendor.stallNumber,
      'totalAmount': vendor.totalAmount,
      'paidAmount': vendor.paidAmount,
      'eventId': vendor.eventId,
      'notes': vendor.notes,
    });
    return Vendor.fromJson(response.data);
  }

  Future<Vendor> updateVendor(Vendor vendor) async {
    final response = await _dio.put('/api/vendors/${vendor.id}', data: {
      'name': vendor.name,
      'businessName': vendor.businessName,
      'phone': vendor.phone,
      'whatsapp': vendor.whatsapp,
      'category': vendor.category,
      'stallNumber': vendor.stallNumber,
      'totalAmount': vendor.totalAmount,
      'paidAmount': vendor.paidAmount,
      'eventId': vendor.eventId,
      'notes': vendor.notes,
    });
    return Vendor.fromJson(response.data);
  }

  Future<void> deleteVendor(String id) async {
    await _dio.delete('/api/vendors/$id');
  }

  Future<List<Vendor>> searchVendors(String query) async {
    final response = await _dio.get('/api/vendors/search', queryParameters: {'q': query});
    return (response.data as List).map((v) => Vendor.fromJson(v)).toList();
  }

  Future<VendorHistory> getVendorHistory(String vendorId) async {
    final response = await _dio.get('/api/vendors/$vendorId/history');
    return VendorHistory.fromJson(response.data);
  }

  // --- Payment APIs ---
  
  Future<Payment> recordPayment(String vendorId, double amount, DateTime paymentDate, String paymentMode, String notes) async {
    final response = await _dio.post('/api/payments', data: {
      'vendorId': vendorId,
      'amount': amount,
      'paymentDate': paymentDate.toIso8601String().split('T')[0],
      'paymentMode': paymentMode,
      'notes': notes,
    });
    return Payment.fromJson(response.data);
  }

  Future<List<Vendor>> getPaymentsDue() async {
    final response = await _dio.get('/api/payments/due');
    return (response.data as List).map((v) => Vendor.fromJson(v)).toList();
  }

  Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    final response = await _dio.get('/api/payments/vendor/$vendorId');
    return (response.data as List).map((p) => Payment.fromJson(p)).toList();
  }

  // --- Reports APIs ---
  
  Future<DashboardStats> getDashboardStats() async {
    final response = await _dio.get('/api/reports/dashboard');
    return DashboardStats.fromJson(response.data);
  }

  Future<EventSummary> getEventSummary(String eventId) async {
    final response = await _dio.get('/api/reports/event/$eventId');
    return EventSummary.fromJson(response.data);
  }

  Future<void> downloadExcelReport(String eventId, String eventName) async {
    final response = await _dio.get(
      '/api/reports/event/$eventId/export/excel',
      options: Options(responseType: ResponseType.bytes),
    );
    _triggerWebDownload(response.data, '${eventName.replaceAll(' ', '_')}_vendors_list.xlsx');
  }

  Future<void> downloadPdfReport(String eventId, String eventName) async {
    final response = await _dio.get(
      '/api/reports/event/$eventId/export/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
    _triggerWebDownload(response.data, '${eventName.replaceAll(' ', '_')}_report.pdf');
  }

  void _triggerWebDownload(List<int> bytes, String filename) {
    try {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      if (kDebugMode) {
        print("Web download failed: $e");
      }
    }
  }
}
