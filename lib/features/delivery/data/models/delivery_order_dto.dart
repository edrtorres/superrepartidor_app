import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/delivery_order.dart';

class DeliveryOrderDto {
  const DeliveryOrderDto({
    required this.documentId,
    required this.status,
    required this.hasAddress,
    this.number,
    this.total,
    this.createdAt,
  });

  final String documentId;
  final String status;
  final bool hasAddress;
  final int? number;
  final String? total;
  final DateTime? createdAt;

  factory DeliveryOrderDto.fromFirestore(
    String documentId,
    Map<String, dynamic> data,
  ) {
    final status = data['estado'];
    final number = data['id'];
    final rawTotal = data['total'];
    final rawCreatedAt = data['creado_at'];
    final rawAddress = data['direccion_repartidor'];

    if (status is! String) {
      throw const FormatException('Los datos del pedido no son válidos.');
    }
    if (number != null && number is! num) {
      throw const FormatException('El número de pedido no es válido.');
    }
    if (rawTotal != null && rawTotal is! String && rawTotal is! num) {
      throw const FormatException('El total del pedido no es válido.');
    }
    if (rawAddress != null && rawAddress is! Map<String, dynamic>) {
      throw const FormatException('La dirección del pedido no es válida.');
    }

    final createdAt = switch (rawCreatedAt) {
      Timestamp value => value.toDate().toUtc(),
      DateTime value => value.toUtc(),
      String value => DateTime.tryParse(value)?.toUtc(),
      null => null,
      _ => throw const FormatException('La fecha del pedido no es válida.'),
    };
    if (rawCreatedAt is String && createdAt == null) {
      throw const FormatException('La fecha del pedido no es válida.');
    }
    final address = rawAddress as Map<String, dynamic>?;
    final addressText = address?['texto'];
    final hasAddress = addressText is String && addressText.trim().isNotEmpty;

    return DeliveryOrderDto(
      documentId: documentId,
      status: status,
      hasAddress: hasAddress,
      number: number is num ? number.toInt() : null,
      total: rawTotal is num ? rawTotal.toString() : rawTotal as String?,
      createdAt: createdAt,
    );
  }

  DeliveryOrder toEntity() {
    return DeliveryOrder(
      documentId: documentId,
      status: status,
      hasAddress: hasAddress,
      number: number,
      total: total,
      createdAt: createdAt,
    );
  }
}
