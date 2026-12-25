part of 'dashboard_report_sections.dart';

extension _DashboardReportSectionsProduction on _DashboardReportSectionsState {
  Widget _productionOverview({required bool showDetails}) {
    final data = _reportDataFor(showDetails);

    final reportCards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --------------------------------------------------
        // PRODUCTION MTD OVERALL
        // --------------------------------------------------

        this._reportCard(
          title: 'MTD Overall',
          subtitle: 'Daily totals',
          noDataPeriod: _mtdNoDataPeriod(
            data.productionMtdYear,
            data.productionMtdMonth,
          ),
          async: data.productionMtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionMtdFilter,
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
                totalLabel: 'Month Grand Total (PACKS)',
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

        // --------------------------------------------------
        // PRODUCTION MTD BY SKU
        // --------------------------------------------------
        this._reportCard(
          title: 'MTD by SKU',
          subtitle: 'Products ranked by total packs',
          noDataPeriod: _mtdNoDataPeriod(
            data.productionMtdSkuYear,
            data.productionMtdSkuMonth,
          ),
          async: data.productionMtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionMtdSkuFilter,
          showDetails: showDetails,
          buildCard: (r, filter, bottomMargin) => DashboardReportCard(
            title: 'MTD by SKU',
            subtitle: 'Products ranked by total packs',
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

        // --------------------------------------------------
        // PRODUCTION YTD OVERALL
        // --------------------------------------------------
        this._reportCard(
          title: 'YTD Overall',
          subtitle: 'Monthly totals',
          noDataPeriod: _ytdNoDataPeriod(
            data.productionYtdYear,
            data.productionYtdMonthFrom,
            data.productionYtdMonthTo,
          ),
          async: data.productionYtdAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionYtdFilter,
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

        // --------------------------------------------------
        // PRODUCTION YTD BY SKU
        // --------------------------------------------------
        this._reportCard(
          title: 'YTD by SKU',
          subtitle: 'Products ranked by total packs',
          noDataPeriod: _ytdNoDataPeriod(
            data.productionYtdSkuYear,
            data.productionYtdSkuMonthFrom,
            data.productionYtdSkuMonthTo,
          ),
          async: data.productionYtdSkuAsync,
          getRows: (r) => r.rows,
          onFilter: data.onProductionYtdSkuFilter,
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
        reportCards[0],
        reportCards[1],
        reportCards[2],
        reportCards[3],
      ],
    );
  }
}
