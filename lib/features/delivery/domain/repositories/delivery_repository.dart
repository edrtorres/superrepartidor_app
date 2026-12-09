import '../entities/delivery_address.dart';
import '../entities/delivery_order.dart';

abstract interface class DeliveryRepository {
  Stream<List<DeliveryOrder>> watchAssignedOrders();

  Future<DeliveryAddress?> getDeliveryAddress(String orderId);

  Future<void> markDelivered(String orderId);
}
