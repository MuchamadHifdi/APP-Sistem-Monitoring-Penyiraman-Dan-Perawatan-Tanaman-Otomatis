import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChartPage extends StatefulWidget {
  @override
  _ChartPageState createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  List<double> suhuList = [];
  List<double> kelembapanList = [];
  List<String> datetimeList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchChartData();
  }

  Future<void> fetchChartData() async {
    final url = Uri.parse('http://testcardeki.my.id/api_smart-orchid/get_chart_data.php');

    try {
      final response = await http.get(url);
      final jsonData = json.decode(response.body);

      if (jsonData['success']) {
        List<dynamic> data = jsonData['data'];
        setState(() {
          suhuList = data.map((item) => double.parse(item['suhu'].toString())).toList();
          kelembapanList = data.map((item) => double.parse(item['kelembapan'].toString())).toList();
          datetimeList = data.map((item) => item['datetime'].toString().substring(11, 16)).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  LineChartData buildChartData(List<double> values, Color color) {
    return LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              int index = value.toInt();
              return index >= 0 && index < datetimeList.length
                  ? Text(datetimeList[index], style: TextStyle(fontSize: 10))
                  : Text('');
            },
            interval: 1,
            reservedSize: 30,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 40),
        ),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: List.generate(values.length, (index) => FlSpot(index.toDouble(), values[index])),
          isCurved: true,
          color: color,
          dotData: FlDotData(show: false),
          barWidth: 3,
          belowBarData: BarAreaData(
            show: true,
            color: color.withOpacity(0.2),
          ),
        )
      ],
    );
  }

  Widget buildChartCard(String title, IconData icon, List<double> values, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                SizedBox(width: 8),
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: values.isNotEmpty
                  ? LineChart(buildChartData(values, color))
                  : Center(child: Text("Data tidak tersedia")),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Statistik Smart Orchid")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            buildChartCard("Grafik Suhu (°C)", Icons.thermostat, suhuList, Colors.red),
            buildChartCard("Grafik Kelembapan (%)", Icons.water_drop, kelembapanList, Colors.blue),
          ],
        ),
      ),
    );
  }
}
