class ServiceExecution {
  const ServiceExecution({
    required this.bookingId,
    required this.notes,
    required this.signaturePath,
    this.photoPaths = const <String>[],
  });

  final String bookingId;
  final String notes;
  final String signaturePath;
  final List<String> photoPaths;
}
