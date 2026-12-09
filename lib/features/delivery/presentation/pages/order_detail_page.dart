import 'package:flutter/material.dart';

import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/use_cases/get_delivery_address.dart';
import '../../domain/use_cases/mark_order_delivered.dart';
import '../widgets/delivery_map.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({
    required this.order,
    required this.getDeliveryAddress,
    required this.markOrderDelivered,
    super.key,
  });

  final DeliveryOrder order;
  final GetDeliveryAddress getDeliveryAddress;
  final MarkOrderDelivered markOrderDelivered;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late Future<DeliveryAddress?> _addressFuture;
  bool _isDelivering = false;

  @override
  void initState() {
    super.initState();
    _addressFuture = _loadAddress();
  }

  Future<DeliveryAddress?> _loadAddress() {
    if (!widget.order.hasAddress) return Future.value(null);
    return widget.getDeliveryAddress(widget.order.documentId);
  }

  Future<void> _retryAddress() async {
    setState(() => _addressFuture = _loadAddress());
  }

  Future<void> _markDelivered() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content: const Text('¿Confirmas que este pedido ya fue entregado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, entregar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDelivering = true);
    try {
      await widget.markOrderDelivered(widget.order.documentId);
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _isDelivering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido #${order.number ?? order.documentId}'),
      ),
      body: FutureBuilder<DeliveryAddress?>(
        future: _addressFuture,
        builder: (context, snapshot) {
          if (!order.hasAddress) {
            return _AddressUnavailable(
              message: 'Este pedido no tiene una dirección asociada.',
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _AddressUnavailable(
              message: snapshot.error.toString(),
              onRetry: _retryAddress,
            );
          }
          final address = snapshot.data;
          if (address == null) {
            return const _AddressUnavailable(
              message: 'No se encontró la dirección de entrega.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _OrderSummary(order: order),
              const SizedBox(height: 18),
              Text(
                'Dirección de entrega',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          address.text.trim().isEmpty
                              ? 'No hay texto de dirección disponible.'
                              : address.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (address.hasCoordinates)
                DeliveryMap(address: address)
              else
                const _AddressUnavailable(
                  message: 'La dirección no tiene coordenadas para el mapa.',
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: widget.order.canMarkDelivered
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FutureBuilder<DeliveryAddress?>(
                future: _addressFuture,
                builder: (context, snapshot) {
                  final addressLoaded =
                      snapshot.connectionState == ConnectionState.done &&
                      snapshot.data != null;
                  return FilledButton.icon(
                    onPressed: addressLoaded && !_isDelivering
                        ? _markDelivered
                        : null,
                    icon: _isDelivering
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text('Marcar como entregado'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  );
                },
              ),
            )
          : null,
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.receipt_long_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.statusLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (order.createdAt != null)
                    Text(_formatDate(order.createdAt!)),
                ],
              ),
            ),
            if (order.total != null)
              Text(
                'Lps. ${order.total}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} · $hour:$minute';
  }
}

class _AddressUnavailable extends StatelessWidget {
  const _AddressUnavailable({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
