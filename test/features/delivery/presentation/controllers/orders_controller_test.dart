import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:superrepartidor_app/features/delivery/domain/entities/delivery_address.dart';
import 'package:superrepartidor_app/features/delivery/domain/entities/delivery_order.dart';
import 'package:superrepartidor_app/features/delivery/domain/repositories/delivery_repository.dart';
import 'package:superrepartidor_app/features/delivery/domain/use_cases/watch_assigned_orders.dart';
import 'package:superrepartidor_app/features/delivery/presentation/controllers/orders_controller.dart';

void main() {
  test(
    'updates assigned orders whenever the repository stream changes',
    () async {
      final repository = _FakeDeliveryRepository();
      final controller = OrdersController(WatchAssignedOrders(repository));
      await controller.startWatching();

      const firstOrder = DeliveryOrder(
        documentId: 'order-1',
        status: 'pendiente',
        hasAddress: true,
      );
      const newlyAssignedOrder = DeliveryOrder(
        documentId: 'order-2',
        status: 'preparando',
        hasAddress: true,
      );

      repository.emit([firstOrder]);
      expect(controller.orders, [firstOrder]);

      repository.emit([firstOrder, newlyAssignedOrder]);
      expect(controller.orders, [firstOrder, newlyAssignedOrder]);

      repository.emit([newlyAssignedOrder]);
      expect(controller.orders, [newlyAssignedOrder]);

      controller.dispose();
      await repository.close();
    },
  );
}

class _FakeDeliveryRepository implements DeliveryRepository {
  final StreamController<List<DeliveryOrder>> _orders =
      StreamController<List<DeliveryOrder>>.broadcast(sync: true);

  void emit(List<DeliveryOrder> orders) => _orders.add(orders);

  Future<void> close() => _orders.close();

  @override
  Stream<List<DeliveryOrder>> watchAssignedOrders() => _orders.stream;

  @override
  Future<DeliveryAddress?> getDeliveryAddress(String orderId) async => null;

  @override
  Future<void> markDelivered(String orderId) async {}
}
