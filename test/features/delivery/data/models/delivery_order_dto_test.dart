import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:superrepartidor_app/features/delivery/data/models/delivery_order_dto.dart';

void main() {
  test('maps a Firestore order into a delivery order', () {
    final order = DeliveryOrderDto.fromFirestore('123', {
      'id': 123,
      'estado': 'preparando',
      'direccion_repartidor': {'texto': 'Calle 1'},
      'total': '125.50',
      'creado_at': Timestamp.fromDate(DateTime.utc(2026, 12, 8, 10)),
    }).toEntity();

    expect(order.documentId, '123');
    expect(order.number, 123);
    expect(order.status, 'preparando');
    expect(order.total, '125.50');
    expect(order.createdAt, DateTime.utc(2026, 12, 8, 10));
  });

  test('rejects Firestore orders with invalid status or address types', () {
    expect(
      () => DeliveryOrderDto.fromFirestore('123', {'estado': 12}),
      throwsFormatException,
    );
    expect(
      () => DeliveryOrderDto.fromFirestore('123', {
        'estado': 'pendiente',
        'direccion_repartidor': 'Calle 1',
      }),
      throwsFormatException,
    );
  });
}
