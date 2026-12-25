part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsSales on _DashboardReportSectionsState {
  Widget _salesMtdPeriodTable(
    List<Map<String, dynamic>> rows, {
    required Key key,
  }) {
    final columns = rows.first.keys.toList();

    final summary = columns.map((column) {
      final normalized = column.toLowerCase().replaceAll('_', '');

      if (column == columns.first) return 'TOTAL';
      if (!normalized.contains('total')) return '';

      final total = rows.fold<double>(0.0, (sum, row) {
        final value = row[column]?.toString().replaceAll(',', '') ?? '';
        return sum + dashboardNumber(value);
      });

      return formatSalesNumber(total);
    }).toList();

    final data = rows.map((row) {
      return columns.map((column) {
        final value = row[column];

        if (value is num) {
          return formatSalesNumber(value);
        }

        if (value is String &&
            RegExp(r'^\d{4}-\d{1,2}(-\d{1,2})?$').hasMatch(value.trim())) {
          return formatSalesDate(value);
        }

        return value?.toString() ?? '-';
      }).toList();
    }).toList();

    return DashboardExpandablePeriodTable(
      key: key,
      columns: columns
          .map((column) => column.replaceAll('_', ' ').toUpperCase())
          .toList(),
      rows: data,
      summary: summary,
    );
  }

  Widget _salesOverview({required bool showDetails}) {
    final data = _reportDataFor(showDetails);

    final reportCards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --------------------------------------------------
        // SALES MTD OVERALL
        // --------------------------------------------------
        this._reportCard(
          title: 'MTD Overall',
          subtitle: 'Daily totals',
          noDataPeriod: this._mtdNoDataPeriod(
            data.salesMtdYear,
            data.salesMtdMonth,
          ),
          async: data.salesMtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onSalesMtdFilter,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) {
            final points = salesMtdPoints(r.rows, r.days);

            return DashboardReportCard(
              title: 'MTD Overall',
              subtitle: 'Daily totals',
              bottomMargin: bottomMargin,
              showDetails: showDetails,
              dateRange: this._mtdDateRange(
                dateFrom: r.dateFrom,
                dateTo: r.dateTo,
                year: data.salesMtdYear,
                month: data.salesMtdMonth,
                dataAsOf: r.dataAsOf,
              ),
              filter: filter,
              chart: DashboardAreaChart(
                values: points.map((point) => point.value).toList(),
                labels: points.map((point) => point.label).toList(),
                lineColor: const Color(0xFF008577),
                areaColor: const Color(0xFF008577),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
                totalLabel: 'Month Grand Total (PACKS)',
                pointWidth: 32,
                showColumns: true,
                tooltipLabelPrefix: _DashboardReportSectionsState
                    ._monthLabels[data.salesMtdMonth - 1],
              ),
              details: _salesMtdPeriodTable(
                r.rows,
                key: ValueKey(
                  'sales-mtd-${data.salesMtdYear}-${data.salesMtdMonth}',
                ),
              ),
            );
          },
        ),

        // --------------------------------------------------
        // SALES MTD BY SKU
        // --------------------------------------------------
        this._reportCard(
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total packs',
          noDataPeriod: this._mtdNoDataPeriod(
            data.salesMtdSkuYear,
            data.salesMtdSkuMonth,
          ),
          async: data.salesMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onSalesMtdSkuFilter,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total packs',
            bottomMargin: bottomMargin,
            showDetails: showDetails,
            dateRange: this._mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: data.salesMtdSkuYear,
              month: data.salesMtdSkuMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuDonutChart(points: salesSkuPoints(r.rows)),
            details: SalesSkuTable(rows: r.rows, averageLabel: 'Avg pcs/d'),
          ),
        ),

        // --------------------------------------------------
        // SALES YTD OVERALL
        // --------------------------------------------------
        this._reportCard(
          title: 'YTD Overall',
          subtitle: 'Monthly totals',
          noDataPeriod: this._ytdNoDataPeriod(
            data.salesYtdYear,
            data.salesYtdMonthFrom,
            data.salesYtdMonthTo,
          ),
          async: data.salesYtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onSalesYtdFilter,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) {
            final points = salesYtdPoints(r.rows);

            final totalPacks = r.rows.fold<double>(
              0.0,
              (double sum, dynamic row) =>
                  sum + dashboardNumber(row.totalPacks),
            );

            final totalPcs = r.rows.fold<double>(
              0.0,
              (double sum, dynamic row) => sum + dashboardNumber(row.totalPcs),
            );

            return DashboardReportCard(
              title: 'YTD Overall',
              subtitle: 'Monthly totals',
              bottomMargin: bottomMargin,
              showDetails: showDetails,
              dateRange: this._ytdDateRange(
                year: r.year,
                monthFrom: r.monthFrom,
                monthTo: r.monthTo,
                dataAsOf: r.dataAsOf,
              ),
              filter: filter,
              chart: DashboardAreaChart(
                values: points.map((e) => e.value).toList(),
                labels: points.map((e) => e.label).toList(),
                lineColor: const Color(0xFF008577),
                areaColor: const Color(0xFF008577),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
              ),
              details: DashboardExpandablePeriodTable(
                key: ValueKey(
                  'sales-ytd-${r.year}-${r.monthFrom}-${r.monthTo}',
                ),
                columns: const ['Month', 'Packs', 'Pieces'],
                rows: r.rows
                    .map<List<String>>(
                      (row) => <String>[
                        formatSalesDate(row.month),
                        formatSalesNumber(row.totalPacks),
                        formatSalesNumber(row.totalPcs),
                      ],
                    )
                    .toList(),
                summary: [
                  'TOTAL',
                  formatSalesNumber(totalPacks),
                  formatSalesNumber(totalPcs),
                ],
              ),
            );
          },
        ),

        // --------------------------------------------------
        // SALES YTD BY SKU
        // --------------------------------------------------
        this._reportCard(
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total packs',
          noDataPeriod: this._ytdNoDataPeriod(
            data.salesYtdSkuYear,
            data.salesYtdSkuMonthFrom,
            data.salesYtdSkuMonthTo,
          ),
          async: data.salesYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onSalesYtdSkuFilter,
          showDetails: showDetails,
          isLast: showDetails,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'YTD by SKU',
            subtitle: 'Products ranked by total packs',
            bottomMargin: bottomMargin,
            showDetails: showDetails,
            dateRange: this._ytdDateRange(
              year: r.year,
              monthFrom: r.monthFrom,
              monthTo: r.monthTo,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuDonutChart(points: salesSkuPoints(r.rows)),
            details: SalesSkuTable(rows: r.rows, averageLabel: 'Avg pcs/m'),
          ),
        ),
      ],
    ).children;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        reportCards[0],
        reportCards[1],
        reportCards[2],
        reportCards[3],
      ],
    );
  }
}
