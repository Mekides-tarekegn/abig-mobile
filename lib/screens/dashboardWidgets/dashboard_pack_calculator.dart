double? calculateDashboardPacks(String itemName, num totalPieces) {
  final match = RegExp(
    r'(\d+(?:\.\d+)?)\s*-[A-Za-z0-9]*$',
  ).firstMatch(itemName.trim());

  if (match == null) return null;

  final packSize = double.tryParse(match.group(1)!);
  if (packSize == null || packSize <= 0) return null;

  return totalPieces / packSize;
}

String formatDashboardPackValue(num packs) {
  final formatted = packs == packs.roundToDouble()
      ? packs.toStringAsFixed(0)
      : packs.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

  return formatted.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

String formatDashboardPacks(String itemName, num totalPieces) {
  final packs = calculateDashboardPacks(itemName, totalPieces);
  return packs == null ? '-' : formatDashboardPackValue(packs);
}
