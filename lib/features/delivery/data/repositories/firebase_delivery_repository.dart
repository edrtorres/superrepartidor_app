import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/repositories/delivery_repository.dart';
import '../data_sources/firebase_delivery_data_source.dart';

class FirebaseDeliveryRepository implements DeliveryRepository {
  FirebaseDeliveryRepository(this._dataSource);

  final FirebaseDeliveryDataSource _dataSource;

  @override
  Stream<List<DeliveryOrder>> watchAssignedOrders() {
    return _dataSource.watchAssignedOrders();
  }

  @override
  Future<DeliveryAddress?> getDeliveryAddress(String orderId) {
    return _dataSource.getDeliveryAddress(orderId);
  }

  @override
  Future<void> markDelivered(String orderId) {
    return _dataSource.markDelivered(orderId);
  }
}
