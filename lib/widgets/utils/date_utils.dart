int? calculateDuration(String dateRange) {
  if (dateRange.trim().isEmpty) return null;
  try {
    final parts = dateRange.split("—");
    if (parts.length != 2) return null;

    final start = DateTime.parse(parts[0].trim());
    final end = DateTime.parse(parts[1].trim());

    return end.difference(start).inDays + 1;
  } catch (e) {
    return null;
  }
}
