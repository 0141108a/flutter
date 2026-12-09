enum TripStatus {
  planned('Planned'),
  ongoing('Ongoing'),
  past('Past');

  const TripStatus(this.label);

  final String label;
}
