import '../entities/delivery_address.dart';
import '../repositories/delivery_repository.dart';

class GetDeliveryAddress {
  const GetDeliveryAddress(this._repository);

  final DeliveryRepository _repository;

  Future<DeliveryAddress?> call(String orderId) {
    return _repository.getDeliveryAddress(orderId);
  }
}
