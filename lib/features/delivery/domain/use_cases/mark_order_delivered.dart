import '../repositories/delivery_repository.dart';

class MarkOrderDelivered {
  const MarkOrderDelivered(this._repository);

  final DeliveryRepository _repository;

  Future<void> call(String orderId) => _repository.markDelivered(orderId);
}
