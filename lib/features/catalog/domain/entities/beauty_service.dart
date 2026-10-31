class BeautyService {
  const BeautyService({
    required this.id,
    required this.salonId,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.priceCents,
    required this.isActive,
  });

  final String id;
  final String salonId;
  final String name;
  final String description;
  final int durationMinutes;
  final int priceCents;
  final bool isActive;
}
