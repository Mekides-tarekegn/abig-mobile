part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsProduction on _DashboardReportSectionsState {
  Widget _productionOverview({required bool showDetails}) {
    final data = _reportDataFor(showDetails);
    final reportCards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PRODUCTION MTD OVERALL
        this._reportCard(
          key: showDetails ? 'productionMtd' : 'productionMtdChart',
          title: 'MTD Overall',
          subtitle: 'Daily totals',
          async: data.productionMtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionMtdFilter,
          onRetry: data.onRetryProductionMtd,
          onFallbackDate: data.onFallbackDate,
          year: data.productionMtdYear,
          month: data.productionMtdMonth,
          monthFrom: 1,
          isYtd: false,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) {
            final points = productionMtdPoints(r.rows, r.days);

            return DashboardReportCard(
              title: 'MTD Overall',
              subtitle: 'Daily totals',
              bottomMargin: bottomMargin,
              showDetails: showDetails,
              dateRange: this._mtdDateRange(
                dateFrom: r.dateFrom,
                dateTo: r.dateTo,
                year: data.productionMtdYear,
                month: data.productionMtdMonth,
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
                showColumns: true,
                tooltipLabelPrefix: _DashboardReportSectionsState
                    ._monthLabels[data.productionMtdMonth - 1],
              ),
              details: DashboardExpandablePeriodTable(
                key: ValueKey(
                  'production-mtd-${data.productionMtdYear}-${data.productionMtdMonth}',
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
          key: showDetails ? 'productionMtdSku' : 'productionMtdSkuChart',
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: data.productionMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionMtdSkuFilter,
          onRetry: data.onRetryProductionMtdSku,
          onFallbackDate: data.onFallbackDate,
          year: data.productionMtdSkuYear,
          month: data.productionMtdSkuMonth,
          monthFrom: 1,
          isYtd: false,
          showDetails: showDetails,
          isLast: showDetails,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            showDetails: showDetails,
            dateRange: this._mtdDateRange(
              dateFrom: r.dateFrom,
              dateTo: r.dateTo,
              year: data.productionMtdSkuYear,
              month: data.productionMtdSkuMonth,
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
          key: showDetails ? 'productionYtd' : 'productionYtdChart',
          title: 'YTD Overall',
          subtitle: 'Monthly totals',
          async: data.productionYtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionYtdFilter,
          onRetry: data.onRetryProductionYtd,
          onFallbackDate: data.onFallbackDate,
          year: data.productionYtdYear,
          month: data.productionYtdMonthTo,
          monthFrom: data.productionYtdMonthFrom,
          isYtd: true,
          showDetails: showDetails,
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
          key: showDetails ? 'productionYtdSku' : 'productionYtdSkuChart',
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total pieces',
          async: data.productionYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionYtdSkuFilter,
          onRetry: data.onRetryProductionYtdSku,
          onFallbackDate: data.onFallbackDate,
          year: data.productionYtdSkuYear,
          month: data.productionYtdSkuMonthTo,
          monthFrom: data.productionYtdSkuMonthFrom,
          isYtd: true,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'YTD by SKU',
            subtitle: 'Products ranked by total pieces',
            bottomMargin: bottomMargin,
            showDetails: showDetails,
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
