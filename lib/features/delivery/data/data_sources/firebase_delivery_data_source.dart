import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/delivery_exception.dart';
import '../../domain/entities/delivery_order.dart';
import '../models/delivery_order_dto.dart';

class FirebaseDeliveryDataSource {
  FirebaseDeliveryDataSource(this._firestore, this._auth);

  static const _deliverableStatuses = {
    'pendiente',
    'preparando',
    'Preparando',
    'en camino',
  };

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<DeliveryOrder>> watchAssignedOrders() async* {
    final uid = _requireUid();
    try {
      final query = _firestore
          .collection('pedidos')
          .where('repartidor_id', isEqualTo: uid)
          .orderBy(FieldPath.documentId);

      await for (final snapshot in query.snapshots()) {
        yield snapshot.docs
            .map(
              (document) => DeliveryOrderDto.fromFirestore(
                document.id,
                document.data(),
              ).toEntity(),
            )
            .toList(growable: false);
      }
    } on FirebaseException catch (error) {
      throw DeliveryException(_messageFor(error));
    }
  }

  Future<DeliveryAddress?> getDeliveryAddress(String orderId) async {
    final uid = _requireUid();
    try {
      final snapshot = await _firestore
          .collection('pedidos')
          .doc(orderId)
          .get();
      final order = snapshot.data();
      if (!snapshot.exists || order?['repartidor_id'] != uid) {
        throw DeliveryException('No se encontró el pedido asignado.');
      }

      final address = order?['direccion_repartidor'];
      if (address == null) return null;
      if (address is! Map<String, dynamic>) {
        throw const FormatException('La dirección del pedido no es válida.');
      }
      final text = address['texto'];
      if (text is! String || text.trim().isEmpty) {
        throw const FormatException('La dirección del pedido no es válida.');
      }
      return DeliveryAddress(
        text: text,
        latitude: _number(address['latitud']),
        longitude: _number(address['longitud']),
      );
    } on FirebaseException catch (error) {
      throw DeliveryException(_messageFor(error));
    }
  }

  Future<void> markDelivered(String orderId) async {
    final uid = _requireUid();
    try {
      final orderRef = _firestore.collection('pedidos').doc(orderId);
      await _firestore.runTransaction<void>((transaction) async {
        final snapshot = await transaction.get(orderRef);
        final order = snapshot.data();
        if (!snapshot.exists || order?['repartidor_id'] != uid) {
          throw DeliveryException('No se encontró el pedido asignado.');
        }

        final status = order?['estado'];
        if (status == 'entregado') return;
        if (status is! String || !_deliverableStatuses.contains(status)) {
          throw DeliveryException(
            'El pedido no está en un estado que permita esta acción.',
          );
        }

        transaction.update(orderRef, {'estado': 'entregado'});
      });
    } on FirebaseException catch (error) {
      throw DeliveryException(_messageFor(error));
    }
  }

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw DeliveryException('Tu sesión expiró. Inicia sesión de nuevo.');
    }
    return uid;
  }

  double? _number(Object? value) {
    if (value is num) return value.toDouble();
    return null;
  }

  String _messageFor(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' => 'No tienes permiso para consultar este pedido. Verifica las reglas de Firestore.',
      'not-found' => 'No se encontró el pedido asignado.',
      'failed-precondition' => 'La consulta de pedidos requiere revisar la configuración de Firestore.',
      'unavailable' => 'El servicio no está disponible. Intenta de nuevo.',
      _ => error.message ?? 'Ocurrió un error al consultar el pedido.',
    };
  }
}
