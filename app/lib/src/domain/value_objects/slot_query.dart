class SlotQuery {
  const SlotQuery({required this.venueId, required this.date});

  final int venueId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotQuery &&
          runtimeType == other.runtimeType &&
          venueId == other.venueId &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day;

  @override
  int get hashCode => Object.hash(venueId, date.year, date.month, date.day);
}
