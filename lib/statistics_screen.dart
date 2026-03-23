import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'main.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  Future<List<Cigar>> _loadCigars() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonList = prefs.getString('zigarren_liste');

    if (jsonList != null) {
      final List<dynamic> decoded = jsonDecode(jsonList);
      return decoded.map((item) => Cigar.fromJson(item)).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiken'),
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder<List<Cigar>>(
        future: _loadCigars(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Keine Daten verfügbar'),
            );
          }

          final cigars = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuickStats(cigars),
                const SizedBox(height: 24),
                _buildOriginChart(cigars),
                const SizedBox(height: 24),
                _buildBrandChart(cigars),
                const SizedBox(height: 24),
                _buildStrengthChart(cigars),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickStats(List<Cigar> cigars) {
    final totalStock = cigars.fold<int>(0, (sum, c) => sum + c.stock);
    final totalValue = cigars.fold<double>(0, (sum, c) => sum + (c.stock * c.price));
    final avgRating = cigars.where((c) => c.averageRating > 0).isEmpty
        ? 0.0
        : cigars.where((c) => c.averageRating > 0).fold<double>(0, (sum, c) => sum + c.averageRating) /
            cigars.where((c) => c.averageRating > 0).length;

    return Row(
      children: [
        Expanded(child: _buildStatCard('Bestand', totalStock.toString(), Icons.inventory)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Wert', '${totalValue.toStringAsFixed(2)} €', Icons.euro)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Ø Bewertung', avgRating.toStringAsFixed(1), Icons.star)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginChart(List<Cigar> cigars) {
    final originCounts = <String, int>{};
    for (var cigar in cigars) {
      if (cigar.origin.isNotEmpty) {
        originCounts[cigar.origin] = (originCounts[cigar.origin] ?? 0) + cigar.stock;
      }
    }

    if (originCounts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Herkunft',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: originCounts.entries.map((entry) {
                    final colors = [Colors.blue, Colors.orange, Colors.green, Colors.red, Colors.purple];
                    final index = originCounts.keys.toList().indexOf(entry.key);
                    return PieChartSectionData(
                      value: entry.value.toDouble(),
                      title: entry.key,
                      color: colors[index % colors.length],
                      radius: 80,
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandChart(List<Cigar> cigars) {
    final brandCounts = <String, int>{};
    for (var cigar in cigars) {
      if (cigar.brand.isNotEmpty) {
        brandCounts[cigar.brand] = (brandCounts[cigar.brand] ?? 0) + cigar.stock;
      }
    }

    if (brandCounts.isEmpty) {
      return const SizedBox.shrink();
    }

    final topBrands = brandCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final displayBrands = topBrands.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top 5 Marken',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: displayBrands.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.value.toDouble(),
                          color: Colors.blue,
                          width: 20,
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= displayBrands.length) {
                            return const Text('');
                          }
                          return Text(
                            displayBrands[value.toInt()].key,
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthChart(List<Cigar> cigars) {
    final strengthCounts = <String, int>{
      'Mild': 0,
      'Mittel': 0,
      'Stark': 0,
    };

    for (var cigar in cigars) {
      if (strengthCounts.containsKey(cigar.strength)) {
        strengthCounts[cigar.strength] = strengthCounts[cigar.strength]! + cigar.stock;
      }
    }

    if (strengthCounts.values.every((count) => count == 0)) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stärke',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...strengthCounts.entries.map((entry) {
              final total = strengthCounts.values.fold(0, (sum, val) => sum + val);
              final percentage = total > 0 ? (entry.value / total * 100) : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(entry.key),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey[300],
                        color: Colors.blue,
                        minHeight: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 60,
                      child: Text('${percentage.toStringAsFixed(0)}%'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
