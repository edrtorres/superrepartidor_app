import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/delivery_address.dart';

class DeliveryMap extends StatelessWidget {
  const DeliveryMap({required this.address, super.key});

  final DeliveryAddress address;

  @override
  Widget build(BuildContext context) {
    final latitude = address.latitude!;
    final longitude = address.longitude!;
    final point = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: FlutterMap(
          options: MapOptions(initialCenter: point, initialZoom: 16),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.superrepartidor_app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.location_pin,
                    color: Theme.of(context).colorScheme.error,
                    size: 44,
                  ),
                ),
              ],
            ),
            ExpandableAttributionLayer(
              expandedBuilder: (_) => const Padding(
                padding: EdgeInsets.all(8),
                child: Text('© OpenStreetMap contributors'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
