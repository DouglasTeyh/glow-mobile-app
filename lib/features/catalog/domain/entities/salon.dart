class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.isOpen,
    this.distanceKm = 0,
    this.coverUrl,
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final bool isOpen;
  final double distanceKm;
  final String? coverUrl;
}
