import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../../core/constants/firebase_constants.dart';
import '../../../../../main.dart' show kDemoMode;

/// Manages Razorpay UI instantiation, Cloud Function invocation, and verifies signatures securely
class PaymentProvider extends ChangeNotifier {
  FirebaseFunctions get _functions => FirebaseFunctions.instance;
  late Razorpay _razorpay;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Function(String)? onPaymentSuccessCallback;
  Function(String)? onPaymentErrorCallback;
  
  // Temporary storage to map the UI verification payload
  String? _currentBookingId;

  PaymentProvider() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> initiatePayment({
    required String bookingId,
    required double amount, // In INR standard whole numbers
    required String userContact,
    required String userEmail,
  }) async {
    _setLoading(true);
    _clearError();
    _currentBookingId = bookingId;

    if (kDemoMode) {
      // In demo mode without Firebase, we skip server-side Order creation
      // and launch the Razorpay UI directly in sandbox mode!
      var options = {
        'key': 'rzp_test_SgY9jsWjQW3S7V', 
        'amount': amount * 100,
        'name': 'ParkEase (Test Mode)',
        'description': 'Booking $bookingId',
        'prefill': {'contact': userContact, 'email': userEmail},
      };
      
      _razorpay.open(options);
      return;
    }

    try {
      // 1. Call Cloud Function to create Razorpay Order
      final HttpsCallable callable = _functions.httpsCallable(FirebaseConstants.createRazorpayOrderFn);
      final response = await callable.call({
        'amount': amount,
        'receiptId': bookingId,
      });

      final String orderId = response.data['orderId'];

      // 2. Open Razorpay Checkout Window
      var options = {
        'key': 'rzp_test_SgY9jsWjQW3S7V', // Configured Test Key
        'amount': amount * 100, // paise converter
        'name': 'ParkEase',
        'description': 'Booking $bookingId',
        'retry': {'enabled': true, 'max_count': 1},
        'send_sms_hash': true,
        'prefill': {'contact': userContact, 'email': userEmail},
        'external': {
          'wallets': ['paytm']
        },
        'order_id': orderId,
        'notes': {
          'bookingId': bookingId,
        }
      };

      _razorpay.open(options);
      // Loading state stops when the overlay appears. 
      // Handling delegates UI load states.
    } catch (e) {
      _setError('Failed to initiate payment.');
      log('Payment init error: $e', name: 'PaymentProvider');
      _setLoading(false);
      onPaymentErrorCallback?.call(e.toString());
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      if (_currentBookingId == null) throw Exception('Booking context lost');

      if (kDemoMode) {
        // Skip backend signature validation in demo mode since we bypassed order creation
        _setLoading(false);
        onPaymentSuccessCallback?.call(response.paymentId ?? 'demo_payment_123');
        return;
      }

      // 3. Inform server to verify and finalize matching constraints
      final HttpsCallable callable = _functions.httpsCallable(FirebaseConstants.verifyPaymentFn);
      
      final res = await callable.call({
         'razorpay_order_id': response.orderId,
         'razorpay_payment_id': response.paymentId,
         'razorpay_signature': response.signature,
         'bookingId': _currentBookingId
      });

      if (res.data['status'] == 'success') {
         onPaymentSuccessCallback?.call(response.paymentId ?? '');
      } else {
         _setError('Payment signature mismatch!');
         onPaymentErrorCallback?.call('Validation Failed');
      }
    } catch(e) {
       log('Verification failed: $e', name: 'PaymentProvider');
       _setError('Verification Failed');
       onPaymentErrorCallback?.call(e.toString());
    } finally {
       _setLoading(false);
       _currentBookingId = null;
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _setError('Payment failed: ${response.message}');
    log('Payment failed: ${response.code} | ${response.message}', name: 'PaymentProvider');
    _setLoading(false);
    onPaymentErrorCallback?.call(response.message ?? 'Unknown Error');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
