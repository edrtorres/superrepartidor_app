import 'package:flutter_test/flutter_test.dart';
import 'package:superrepartidor_app/features/delivery/domain/entities/delivery_order.dart';

void main() {
  group('DeliveryOrder', () {
    test('allows marking the live assigned states as delivered', () {
      for (final status in [
        'pendiente',
        'preparando',
        'Preparando',
        'en camino',
      ]) {
        expect(
          DeliveryOrder(
            documentId: '123',
            status: status,
            hasAddress: true,
          ).canMarkDelivered,
          isTrue,
          reason: status,
        );
      }
    });

    test('does not allow delivered or cancelled orders to be updated', () {
      for (final status in ['entregado', 'cancelado']) {
        expect(
          DeliveryOrder(
            documentId: '123',
            status: status,
            hasAddress: true,
          ).canMarkDelivered,
          isFalse,
          reason: status,
        );
      }
    });

    test(
      'normalizes known statuses for display without changing stored value',
      () {
        const order = DeliveryOrder(
          documentId: '123',
          status: 'preparando',
          hasAddress: true,
        );

        expect(order.status, 'preparando');
        expect(order.statusLabel, 'Preparando');
      },
    );
  });
}
