class DeliveryAddress {
  const DeliveryAddress({required this.text, this.latitude, this.longitude});

  final String text;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;
}
