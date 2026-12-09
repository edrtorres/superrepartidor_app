import '../entities/delivery_order.dart';
import '../repositories/delivery_repository.dart';

class WatchAssignedOrders {
  const WatchAssignedOrders(this._repository);

  final DeliveryRepository _repository;

  Stream<List<DeliveryOrder>> call() {
    return _repository.watchAssignedOrders();
  }
}
