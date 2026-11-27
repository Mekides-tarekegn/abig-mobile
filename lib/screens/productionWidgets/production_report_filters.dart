import 'package:flutter/material.dart';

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
    final now = DateTime.now();
    return _year == now.year ? now.month : 12;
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
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(
                color: isOpen
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade400,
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
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade600,
                        ),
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
            constraints: const BoxConstraints(maxHeight: 130),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(5),
            ),
            child: ListView.builder(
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
                      horizontal: 7,
                      vertical: 5,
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
    final currentYear = DateTime.now().year;
    final years = List.generate(10, (index) => currentYear - index);

    final maxMonth = _maxMonth;

    final monthsList = List.generate(maxMonth, (index) => index + 1);
    final fromMonths = List.generate(maxMonth, (index) => index + 1);

    final toMonths = List.generate(
      maxMonth - _monthFrom + 1,
      (index) => _monthFrom + index,
    );

    return Padding(
      padding: const EdgeInsets.all(8),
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

          const SizedBox(height: 9),

          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              height: 28,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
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
