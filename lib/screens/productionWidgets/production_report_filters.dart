import 'package:flutter/material.dart';

import '../dashboardWidgets/dashboard_fallback.dart';

class ProductionReportFilters extends StatefulWidget {
  final int year;
  final int month;
  final int monthFrom;
  final int monthTo;
  final bool isYtd;

  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onMonthFromChanged;
  final ValueChanged<int> onMonthToChanged;
  final VoidCallback? onApply;
  const ProductionReportFilters({
    super.key,
    required this.year,
    required this.month,
    required this.monthFrom,
    required this.monthTo,
    required this.isYtd,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onMonthFromChanged,
    required this.onMonthToChanged,
    this.onApply,
  });

  @override
  State<ProductionReportFilters> createState() =>
      _ProductionReportFiltersState();
}

class _ProductionReportFiltersState extends State<ProductionReportFilters> {
  String? _openField;

  late int _year;
  late int _month;
  late int _monthFrom;
  late int _monthTo;

  static const List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  int get _maxMonth {
    return 12;
  }

  bool get _isAfterDemoData {
    final selectedMonth = widget.isYtd ? _monthTo : _month;
    final selected = DateTime(_year, selectedMonth);
    return selected.isAfter(
      DateTime(dashboardLastDataDate.year, dashboardLastDataDate.month),
    );
  }

  @override
  void initState() {
    super.initState();

    _year = widget.year;
    _month = widget.month;
    _monthFrom = widget.monthFrom;
    _monthTo = widget.monthTo;
  }

  void _changeYear(int value) {
    setState(() {
      _year = value;

      final maxMonth = _maxMonth;

      _month = _month.clamp(1, maxMonth);
      _monthFrom = 1;
      _monthTo = maxMonth;
      _openField = null;
    });
  }

  void _applyFilters() {
    if (_isAfterDemoData) {
      widget.onYearChanged(dashboardLastDataDate.year);
      if (widget.isYtd) {
        widget.onMonthFromChanged(1);
        widget.onMonthToChanged(dashboardLastDataDate.month);
      } else {
        widget.onMonthChanged(dashboardLastDataDate.month);
      }
      widget.onApply?.call();
      return;
    }

    widget.onYearChanged(_year);

    if (widget.isYtd) {
      widget.onMonthFromChanged(_monthFrom);
      widget.onMonthToChanged(_monthTo);
    } else {
      widget.onMonthChanged(_month);
    }

    widget.onApply?.call();
  }

  void _toggleField(String field) {
    setState(() {
      _openField = _openField == field ? null : field;
    });
  }

  Widget _buildDropdown({
    required String field,
    required String label,
    required int value,
    required List<int> options,
    required String Function(int) itemLabel,
    required ValueChanged<int> onChanged,
  }) {
    final isOpen = _openField == field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => _toggleField(field),
          borderRadius: BorderRadius.circular(5),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: isOpen
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(fontSize: 9, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        itemLabel(value),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        if (isOpen) ...[
          const SizedBox(height: 3),
          Container(
            constraints: const BoxConstraints(maxHeight: 100),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(5),
            ),
            child: ListView.builder(
              primary: false,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option == value;

                return InkWell(
                  onTap: () {
                    onChanged(option);
                    setState(() => _openField = null);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            itemLabel(option),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check,
                            size: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final nowYear = DateTime.now().year;
    final currentYear = nowYear < dashboardLastDataDate.year
        ? dashboardLastDataDate.year
        : nowYear;
    final earliestYear = dashboardLastDataDate.year - 9;
    final years = List.generate(
      currentYear - earliestYear + 1,
      (index) => currentYear - index,
    );

    final maxMonth = _maxMonth;

    final monthsList = List.generate(maxMonth, (index) => index + 1);
    final fromMonths = List.generate(maxMonth, (index) => index + 1);

    final toMonths = List.generate(
      maxMonth - _monthFrom + 1,
      (index) => _monthFrom + index,
    );

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Report filters',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 7),

          _buildDropdown(
            field: 'year',
            label: 'Year',
            value: _year,
            options: years,
            itemLabel: (value) => '$value',
            onChanged: _changeYear,
          ),

          const SizedBox(height: 7),

          if (!widget.isYtd) ...[
            _buildDropdown(
              field: 'month',
              label: 'Month',
              value: _month,
              options: monthsList,
              itemLabel: (value) => months[value - 1],
              onChanged: (value) {
                setState(() => _month = value);
              },
            ),
          ] else ...[
            _buildDropdown(
              field: 'from',
              label: 'From month',
              value: _monthFrom,
              options: fromMonths,
              itemLabel: (value) => months[value - 1],
              onChanged: (value) {
                setState(() {
                  _monthFrom = value;
                  if (_monthTo < value) {
                    _monthTo = value;
                  }
                });
              },
            ),
            const SizedBox(height: 7),
            _buildDropdown(
              field: 'to',
              label: 'To month',
              value: _monthTo,
              options: toMonths,
              itemLabel: (value) => months[value - 1],
              onChanged: (value) {
                setState(() => _monthTo = value);
              },
            ),
          ],

          if (_isAfterDemoData) ...[
            const SizedBox(height: 7),
            const Text(
              'No data exists after Nov 4, 2026.\nThe latest available data will be shown.',
              style: TextStyle(
                fontSize: 10,
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 4),

          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              height: 15,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: const Text(
                  'Apply',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
