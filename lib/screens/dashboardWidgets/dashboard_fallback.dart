final dashboardLastDataDate = DateTime(2026, 11, 4);

class DashboardFallbackTracker {
  static const int maxAttempts = 2;

  final Map<String, int> _attempts = {};
  final Set<String> _pending = {};

  int attempts(String key) => _attempts[key] ?? 0;

  bool get canFallback => true;

  bool begin(String key) {
    if (_pending.contains(key) || attempts(key) >= maxAttempts) {
      return false;
    }

    _pending.add(key);
    return true;
  }

  void finish(String key) {
    _pending.remove(key);
  }

  void reset(String key) {
    _attempts.remove(key);
    _pending.remove(key);
  }

  void resetAll() {
    _attempts.clear();
    _pending.clear();
  }

  DateTime? previousDate({
    required String key,
    required int year,
    required int month,
    required bool isYtd,
    int monthFrom = 1,
  }) {
    if (attempts(key) >= maxAttempts) return null;

    _attempts[key] = attempts(key) + 1;

    if (!isYtd) {
      return DateTime(year, month - 1);
    }

    final previousMonth = month - 1;

    if (previousMonth >= monthFrom) {
      return DateTime(year, previousMonth);
    }

    return DateTime(year - 1, 12);
  }
}
