class DeliveryOrder {
  const DeliveryOrder({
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

  bool get canMarkDelivered => const {
    'pendiente',
    'preparando',
    'Preparando',
    'en camino',
  }.contains(status);

  String get statusLabel => switch (status) {
    'pendiente' => 'Pendiente',
    'preparando' || 'Preparando' => 'Preparando',
    'en camino' => 'En camino',
    'entregado' => 'Entregado',
    'cancelado' => 'Cancelado',
    _ => status,
  };
}
