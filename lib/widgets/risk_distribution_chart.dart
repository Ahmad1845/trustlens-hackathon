import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../app_theme.dart';

class RiskDistributionChart extends StatelessWidget {
  final Map<String, int> distribution;

  const RiskDistributionChart({Key? key, required this.distribution}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int total = distribution.values.fold(0, (a, b) => a + b);

    if (total == 0) {
      return const Center(child: Text("No applications yet"));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            color: AppTheme.riskLow,
            value: distribution['Low']?.toDouble() ?? 0,
            title: '${distribution['Low']}',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          PieChartSectionData(
            color: AppTheme.riskMedium,
            value: distribution['Medium']?.toDouble() ?? 0,
            title: '${distribution['Medium']}',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          PieChartSectionData(
            color: AppTheme.riskHigh,
            value: distribution['High']?.toDouble() ?? 0,
            title: '${distribution['High']}',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
