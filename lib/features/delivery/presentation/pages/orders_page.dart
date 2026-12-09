import 'dart:async';

import 'package:flutter/material.dart';

import '../../../auth/domain/entities/auth_session.dart';
import '../../../auth/domain/use_cases/sign_out.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/use_cases/get_delivery_address.dart';
import '../../domain/use_cases/mark_order_delivered.dart';
import '../../domain/use_cases/watch_assigned_orders.dart';
import '../controllers/orders_controller.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({
    required this.session,
    required this.watchAssignedOrders,
    required this.getDeliveryAddress,
    required this.markOrderDelivered,
    required this.signOut,
    super.key,
  });

  final AuthSession session;
  final WatchAssignedOrders watchAssignedOrders;
  final GetDeliveryAddress getDeliveryAddress;
  final MarkOrderDelivered markOrderDelivered;
  final SignOut signOut;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final OrdersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OrdersController(widget.watchAssignedOrders);
    unawaited(_controller.startWatching());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openOrder(DeliveryOrder order) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OrderDetailPage(
          order: order,
          getDeliveryAddress: widget.getDeliveryAddress,
          markOrderDelivered: widget.markOrderDelivered,
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await widget.signOut();
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cerrar la sesión.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.session.email;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis pedidos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión${email == null ? '' : ' de $email'}',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isLoading && _controller.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_controller.errorMessage != null && _controller.orders.isEmpty) {
            return _ErrorState(
              message: _controller.errorMessage!,
              onRetry: _controller.startWatching,
            );
          }
          if (_controller.orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 52),
                  SizedBox(height: 12),
                  Text('No tienes pedidos asignados.'),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: _controller.orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = _controller.orders[index];
              return _OrderCard(order: order, onTap: () => _openOrder(order));
            },
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final DeliveryOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pedido #${order.number ?? order.documentId}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _StatusChip(status: order.statusLabel),
                ],
              ),
              if (order.createdAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  _formatDate(order.createdAt!),
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    order.hasAddress
                        ? Icons.location_on_outlined
                        : Icons.location_off_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.hasAddress
                          ? 'Ver dirección de entrega'
                          : 'Sin dirección de entrega',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  if (order.total != null)
                    Text(
                      'Lps. ${order.total}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDelivered = status == 'Entregado';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDelivered
            ? colorScheme.tertiaryContainer
            : colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Intentar de nuevo'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} · $hour:$minute';
}
