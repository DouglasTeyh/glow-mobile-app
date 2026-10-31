class DashboardSummary {
  const DashboardSummary({
    required this.todayBookings,
    required this.confirmedBookings,
    required this.completedBookings,
    required this.netRevenueCents,
    required this.occupancyRate,
    required this.pendingSyncItems,
  });

  final int todayBookings;
  final int confirmedBookings;
  final int completedBookings;
  final int netRevenueCents;
  final double occupancyRate;
  final int pendingSyncItems;
}
