import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'services/api_service.dart';

// --- Auth State ---

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}
class AuthUnauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService = ApiService();

  AuthNotifier() : super(AuthInitial()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    if (_apiService.isAuthenticated()) {
      state = AuthLoading();
      try {
        final user = await _apiService.getCurrentUser();
        state = AuthAuthenticated(user);
      } catch (e) {
        _apiService.clearToken();
        state = AuthUnauthenticated();
      }
    } else {
      state = AuthUnauthenticated();
    }
  }

  Future<bool> login(String username, String password) async {
    state = AuthLoading();
    try {
      final user = await _apiService.login(username, password);
      state = AuthAuthenticated(user);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  Future<bool> register(String username, String password, String email, String companyName) async {
    state = AuthLoading();
    try {
      final user = await _apiService.register(username, password, email, companyName);
      state = AuthAuthenticated(user);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }

  void logout() {
    _apiService.clearToken();
    state = AuthUnauthenticated();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// --- Events List Provider ---

class EventsNotifier extends StateNotifier<AsyncValue<List<Event>>> {
  final ApiService _apiService = ApiService();

  EventsNotifier() : super(const AsyncValue.loading()) {
    loadEvents();
  }

  Future<void> loadEvents() async {
    state = const AsyncValue.loading();
    try {
      final list = await _apiService.getAllEvents();
      state = AsyncValue.data(list);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addEvent(String name, DateTime date, String location) async {
    try {
      await _apiService.createEvent(name, date, location);
      await loadEvents(); // reload list
    } catch (e) {
      rethrow;
    }
  }
}

final eventsProvider = StateNotifierProvider<EventsNotifier, AsyncValue<List<Event>>>((ref) {
  return EventsNotifier();
});

// --- Dashboard Stats Provider ---

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  // We want to force refresh when events are loaded/modified or auth state changes
  ref.watch(eventsProvider);
  return ApiService().getDashboardStats();
});

// --- Event Summary Provider (Specific Event Metrics) ---

final eventSummaryProvider = FutureProvider.family<EventSummary, String>((ref, eventId) async {
  return ApiService().getEventSummary(eventId);
});

// --- Vendors List Provider by Event ---

class VendorsNotifier extends StateNotifier<AsyncValue<List<Vendor>>> {
  final ApiService _apiService = ApiService();
  final String eventId;

  VendorsNotifier(this.eventId) : super(const AsyncValue.loading()) {
    loadVendors();
  }

  Future<void> loadVendors() async {
    state = const AsyncValue.loading();
    try {
      final list = await _apiService.getVendorsByEvent(eventId);
      state = AsyncValue.data(list);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addVendor(Vendor vendor) async {
    try {
      await _apiService.createVendor(vendor);
      await loadVendors();
    } catch (e) {
      rethrow;
    }
  }
}

final vendorsProvider = StateNotifierProvider.family<VendorsNotifier, AsyncValue<List<Vendor>>, String>((ref, eventId) {
  return VendorsNotifier(eventId);
});

// --- Single Vendor Provider ---

final vendorDetailsProvider = FutureProvider.family<Vendor, String>((ref, vendorId) async {
  return ApiService().getVendorById(vendorId);
});

// --- Vendor History Provider ---

final vendorHistoryProvider = FutureProvider.family<VendorHistory, String>((ref, vendorId) async {
  return ApiService().getVendorHistory(vendorId);
});

// --- Payments Due List Provider ---

class PaymentsDueNotifier extends StateNotifier<AsyncValue<List<Vendor>>> {
  final ApiService _apiService = ApiService();

  PaymentsDueNotifier() : super(const AsyncValue.loading()) {
    loadDuePayments();
  }

  Future<void> loadDuePayments() async {
    state = const AsyncValue.loading();
    try {
      final list = await _apiService.getPaymentsDue();
      state = AsyncValue.data(list);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final paymentsDueProvider = StateNotifierProvider<PaymentsDueNotifier, AsyncValue<List<Vendor>>>((ref) {
  return PaymentsDueNotifier();
});

// --- Record Payment Action Provider ---

final recordPaymentProvider = Provider((ref) {
  return (String vendorId, double amount, DateTime date, String mode, String notes) async {
    final api = ApiService();
    await api.recordPayment(vendorId, amount, date, mode, notes);
    
    // Refresh relevant states
    ref.invalidate(paymentsDueProvider);
    ref.invalidate(eventsProvider);
    ref.invalidate(vendorDetailsProvider(vendorId));
    ref.invalidate(vendorHistoryProvider(vendorId));
  };
});

// --- Vendor CRUD Provider ---
class VendorCrudNotifier extends StateNotifier<AsyncValue<void>> {
  VendorCrudNotifier(this._ref, this._apiService) : super(const AsyncValue.data(null));

  final Ref _ref;
  final ApiService _apiService;

  Future<void> addVendor({
    required String name,
    required String businessName,
    required String phone,
    required String whatsapp,
    required String category,
    required String stallNumber,
    required double totalAmount,
    required double paidAmount,
    required String eventId,
    required String notes,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _apiService.createVendor(Vendor(
        id: '',
        name: name,
        businessName: businessName,
        phone: phone,
        whatsapp: whatsapp,
        category: category,
        stallNumber: stallNumber,
        totalAmount: totalAmount,
        paidAmount: paidAmount,
        eventId: eventId,
        eventName: '',
        status: 'PENDING',
        notes: notes,
      ));
      
      _ref.invalidate(eventsProvider);
      if (eventId.isNotEmpty) {
        _ref.invalidate(vendorsProvider(eventId));
      }
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final vendorCrudProvider = StateNotifierProvider<VendorCrudNotifier, AsyncValue<void>>((ref) {
  return VendorCrudNotifier(ref, ApiService());
});

// --- Payment CRUD Provider ---
class PaymentCrudNotifier extends StateNotifier<AsyncValue<void>> {
  PaymentCrudNotifier(this._ref, this._apiService) : super(const AsyncValue.data(null));

  final Ref _ref;
  final ApiService _apiService;

  Future<void> recordPayment({
    required String vendorId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMode,
    required String reference,
    required String remarks,
  }) async {
    state = const AsyncValue.loading();
    try {
      final notes = [
        if (reference.isNotEmpty) 'Ref: $reference',
        if (remarks.isNotEmpty) 'Remarks: $remarks'
      ].join(' | ');

      await _apiService.recordPayment(vendorId, amount, paymentDate, paymentMode, notes);
      
      _ref.invalidate(paymentsDueProvider);
      _ref.invalidate(eventsProvider);
      _ref.invalidate(vendorDetailsProvider(vendorId));
      _ref.invalidate(vendorHistoryProvider(vendorId));

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final paymentCrudProvider = StateNotifierProvider<PaymentCrudNotifier, AsyncValue<void>>((ref) {
  return PaymentCrudNotifier(ref, ApiService());
});

