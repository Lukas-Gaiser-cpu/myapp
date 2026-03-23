import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StatisticsScreen extends StatefulWidget {
  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Zigarren-Statistiken')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Herkunft deiner Zigarren', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            
            // Tortendiagramm (PieChart)
            Container(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(value: 40, color: Colors.brown, title: 'Nicaragua', radius: 50, titleStyle: TextStyle(color: Colors.white)),
                    PieChartSectionData(value: 30, color: Colors.orange, title: 'Kuba', radius: 50, titleStyle: TextStyle(color: Colors.white)),
                    PieChartSectionData(value: 20, color: Colors.blueGrey, title: 'Dom. Rep.', radius: 50, titleStyle: TextStyle(color: Colors.white)),
                    PieChartSectionData(value: 10, color: Colors.grey, title: 'Andere', radius: 50, titleStyle: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 30),
            Text('Genuss-Daten', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            
            // Info-Karten für schnelle Stats
            Row(
              children: [
                _buildStatCard('Ø Dauer', '68 min', Icons.timer),
                _buildStatCard('Ø Preis', '12,40 €', Icons.euro),
              ],
            ),
            Row(
              children: [
                _buildStatCard('Top Marke', 'Davidoff', Icons.star),
                _buildStatCard('Gesamt', '124 Stk', Icons.inventory),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Kleines Hilfs-Widget für die Karten
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 4,
        margin: EdgeInsets.all(8),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: Colors.brown),
              SizedBox(height: 10),
              Text(title, style: TextStyle(color: Colors.grey)),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}