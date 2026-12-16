part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsProduction on _DashboardReportSectionsState {
  Widget _productionOverview() {
    final reportCards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PRODUCTION MTD OVERALL
        this._reportCard(
          key: 'productionMtd',
          title: 'MTD Overall',
          subtitle: 'Daily totals',
          async: widget.productionMtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionMtdFilter,
          onRetry: widget.onRetryProductionMtd,
          year: widget.productionMtdYear,
          month: widget.productionMtdMonth,
          monthFrom: 1,
          isYtd: false,
          buildCard: (r, filter, bottomMargin) {
            final points = productionMtdPoints(r.rows, r.days);

            return DashboardReportCard(
              title: 'MTD Overall',
              subtitle: 'Daily totals',
              bottomMargin: bottomMargin,
              dateRange: this._mtdDateRange(
                dateFrom: r.dateFrom,
                dateTo: r.dateTo,
                year: widget.productionMtdYear,
                month: widget.productionMtdMonth,
                dataAsOf: r.dataAsOf,
              ),
              filter: filter,
              chart: DashboardAreaChart(
                values: points.map((point) => point.value).toList(),
                labels: points.map((point) => point.label).toList(),
                lineColor: const Color(0xFF2878C7),
                areaColor: const Color(0xFF2878C7),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
                totalLabel: 'Month Grand Total (PCS)',
                pointWidth: 32,
              ),
              details: DashboardExpandablePeriodTable(
                key: ValueKey(
                  'production-mtd-${widget.productionMtdYear}-${widget.productionMtdMonth}',
                ),
                columns: const ['Date', 'Total Packs', 'Total Pieces'],
                rows: r.rows
                    .map<List<String>>(
                      (row) => <String>[
                        ProductionReportTable.formatProductionDate(row.date),
                        row.totalPacks.toString(),
                        row.totalPcs.toString(),
                      ],
                    )
                    .toList(),
                summary: [
                  'TOTAL',
                  r.rows
                      .fold<int>(
                        0,
                        (int sum, dynamic row) => sum + (row.totalPacks as int),
                      )
                      .toString(),
                  r.rows
                      .fold<int>(
                        0,
                        (int sum, dynamic row) => sum + (row.totalPcs as int),
                      )
                      .toString(),
                ],
              ),
            );
          },
        ),

        // PRODUCTION MTD BY SKU
        this._reportCard(
          key: 'productionMtdSku',
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.productionMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionMtdSkuFilter,
          onRetry: widget.onRetryProductionMtdSku,
          year: widget.productionMtdSkuYear,
          month: widget.productionMtdSkuMonth,
          monthFrom: 1,
          isYtd: false,
          isLast: true,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: this._mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: widget.productionMtdSkuYear,
              month: widget.productionMtdSkuMonth,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuDonutChart(points: productionSkuPoints(r.rows)),
            details: ProductionReportTable(
              columns: const [
                'SKU',
                'Item Name',
                'Avg. Pcs/Day',
                'Total Pcs',
                'Total Packs',
              ],
              rows: r.rows
                  .map<List<String>>(
                    (row) => <String>[
                      row.sku.toString(),
                      row.itemName.toString(),
                      row.avgPcs.toString(),
                      row.totalPcs.toString(),
                      formatDashboardPacks(row.itemName, row.totalPcs),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),

        // PRODUCTION YTD OVERALL
        this._reportCard(
          key: 'productionYtd',
          title: 'YTD Overall',
          subtitle: 'Monthly totals',
          async: widget.productionYtdAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionYtdFilter,
          onRetry: widget.onRetryProductionYtd,
          year: widget.productionYtdYear,
          month: widget.productionYtdMonthTo,
          monthFrom: widget.productionYtdMonthFrom,
          isYtd: true,
          buildCard: (r, filter, bottomMargin) {
            final points = productionYtdPoints(r.rows);
            final totalPacks = r.rows.fold<int>(
              0,
              (int sum, dynamic row) => sum + (row.totalPacks as int),
            );
            final totalPcs = r.rows.fold<int>(
              0,
              (int sum, dynamic row) => sum + (row.totalPcs as int),
            );

            return DashboardReportCard(
              title: 'YTD Overall',
              subtitle: 'Monthly totals',
              bottomMargin: bottomMargin,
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
                lineColor: const Color(0xFF2878C7),
                areaColor: const Color(0xFF2878C7),
                dataAsOf: r.dataAsOf,
                height: widget.chartHeight,
              ),
              details: DashboardExpandablePeriodTable(
                key: ValueKey(
                  'production-ytd-${r.year}-${r.monthFrom}-${r.monthTo}',
                ),
                columns: const ['Month', 'Total Packs', 'Total Pieces'],
                rows: r.rows
                    .map<List<String>>(
                      (row) => <String>[
                        ProductionReportTable.formatProductionDate(row.month),
                        row.totalPacks.toString(),
                        row.totalPcs.toString(),
                      ],
                    )
                    .toList(),
                summary: ['TOTAL', totalPacks.toString(), totalPcs.toString()],
              ),
            );
          },
        ),

        // PRODUCTION YTD BY SKU
        this._reportCard(
          key: 'productionYtdSku',
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: widget.productionYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: widget.onProductionYtdSkuFilter,
          onRetry: widget.onRetryProductionYtdSku,
          year: widget.productionYtdSkuYear,
          month: widget.productionYtdSkuMonthTo,
          monthFrom: widget.productionYtdSkuMonthFrom,
          isYtd: true,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'YTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            dateRange: this._ytdDateRange(
              year: r.year,
              monthFrom: r.monthFrom,
              monthTo: r.monthTo,
              dataAsOf: r.dataAsOf,
            ),
            filter: filter,
            chart: DashboardSkuDonutChart(points: productionSkuPoints(r.rows)),
            details: ProductionReportTable(
              columns: const [
                'SKU',
                'Item Name',
                'Avg. Pcs/Month',
                'Total Pcs',
                'Total Packs',
              ],
              rows: r.rows
                  .map<List<String>>(
                    (row) => <String>[
                      row.sku.toString(),
                      row.itemName.toString(),
                      row.avgPcs.toString(),
                      row.totalPcs.toString(),
                      formatDashboardPacks(row.itemName, row.totalPcs),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    ).children;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        reportCards[2],
        reportCards[3],
        reportCards[0],
        reportCards[1],
      ],
    );
  }
}
