import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/delivery_order.dart';
import '../../domain/use_cases/watch_assigned_orders.dart';

class OrdersController extends ChangeNotifier {
  OrdersController(this._watchAssignedOrders);

  final WatchAssignedOrders _watchAssignedOrders;

  List<DeliveryOrder> _orders = const [];
  String? _errorMessage;
  bool _isLoading = false;
  bool _isDisposed = false;
  StreamSubscription<List<DeliveryOrder>>? _subscription;

  List<DeliveryOrder> get orders => _orders;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<void> startWatching() async {
    final previousSubscription = _subscription;
    _subscription = null;
    await previousSubscription?.cancel();
    if (_isDisposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _watchAssignedOrders().listen(
      _handleOrders,
      onError: _handleError,
    );
  }

  void _handleOrders(List<DeliveryOrder> orders) {
    if (_isDisposed) return;
    _orders = orders;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _handleError(Object error) {
    if (_isDisposed) return;
    _isLoading = false;
    _errorMessage = error.toString();
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
    super.dispose();
  }
}
