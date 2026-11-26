import 'package:flutter/material.dart';

import 'sales_report_widgets.dart';

class SalesReportFilters extends StatelessWidget {
  final int selectedTab;
  final int selectedYear;
  final int selectedMonth;
  final int monthFrom;
  final int monthTo;
  final int maxMonth;

  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onMonthFromChanged;
  final ValueChanged<int> onMonthToChanged;

  const SalesReportFilters({
    super.key,
    required this.selectedTab,
    required this.selectedYear,
    required this.selectedMonth,
    required this.monthFrom,
    required this.monthTo,
    required this.maxMonth,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onMonthFromChanged,
    required this.onMonthToChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMtd = selectedTab < 2;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report filters',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _yearDropdown()),
              const SizedBox(width: 10),
              if (isMtd)
                Expanded(
                  child: _monthDropdown(
                    'Month',
                    selectedMonth,
                    1,
                    maxMonth,
                    onMonthChanged,
                  ),
                )
              else ...[
                Expanded(
                  child: _monthDropdown(
                    'From',
                    monthFrom,
                    1,
                    maxMonth,
                    onMonthFromChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _monthDropdown(
                    'To',
                    monthTo,
                    monthFrom,
                    maxMonth,
                    onMonthToChanged,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _yearDropdown() {
    final currentYear = DateTime.now().year;

    return DropdownButtonFormField<int>(
      initialValue: selectedYear,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Year',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      ),
      items: List.generate(10, (index) {
        final year = currentYear - index;

        return DropdownMenuItem(value: year, child: Text('$year'));
      }),
      onChanged: (value) {
        if (value != null) onYearChanged(value);
      },
    );
  }

  Widget _monthDropdown(
    String label,
    int value,
    int firstMonth,
    int lastMonth,
    ValueChanged<int> onChanged,
  ) {
    return DropdownButtonFormField<int>(
      initialValue: value.clamp(firstMonth, lastMonth),
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
      ),
      items: List.generate(lastMonth - firstMonth + 1, (index) {
        final month = firstMonth + index;

        return DropdownMenuItem(
          value: month,
          child: Text(salesMonthNames[month - 1]),
        );
      }),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
