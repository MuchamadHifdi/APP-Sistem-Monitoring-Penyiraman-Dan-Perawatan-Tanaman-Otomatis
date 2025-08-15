import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<dynamic> historyData = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  String formatTanggal(String datetime) {
    try {
      DateTime parsedDate = DateTime.parse(datetime);
      return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(parsedDate);
    } catch (e) {
      return datetime;
    }
  }

  Future<void> fetchHistory() async {
    try {
      final response = await http.get(
        Uri.parse('http://testcardeki.my.id/api_smart-orchid/get_history.php'),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          if (mounted) {
            setState(() {
              historyData = jsonResponse['data'];
              isLoading = false;
              errorMessage = null;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              errorMessage = jsonResponse['message'] ?? 'Gagal mengambil data';
              isLoading = false;
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            errorMessage = 'Error server: ${response.statusCode}';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Terjadi kesalahan: $e';
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  void showSearchDialog() {
    String tempQuery = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cari Data'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Masukkan Tanggal/Datetime'),
          onChanged: (value) => tempQuery = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                searchQuery = tempQuery;
              });
              Navigator.of(context).pop();
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  void showDetailModal(BuildContext context, dynamic item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Detail Data",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(thickness: 1),
              const SizedBox(height: 10),

              detailTile(Icons.confirmation_number, "ID", item['id_data']),
              detailTile(Icons.calendar_today, "Tanggal", formatTanggal(item['datetime'] ?? '')),
              detailTile(Icons.thermostat, "Suhu", "${item['suhu']} °C"),
              detailTile(Icons.water_drop, "Kelembapan", "${item['kelembapan']} %"),
              detailTile(Icons.grain, "Hujan", item['hujan']),
              detailTile(Icons.opacity, "Pompa", item['pompa_status']),
              detailTile(Icons.ac_unit, "Kipas", item['kipas_status']),
              detailTile(Icons.notification_important, "Buzzer", item['buzzer_status']),
              detailTile(Icons.roofing, "Atap", item['servo_status']),
            ],
          ),
        ),
      ),
    );
  }

  Widget detailTile(IconData icon, String title, String? value) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(title),
      trailing: Text(value ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> filteredHistory = historyData.where((item) {
      final date = item['datetime']?.toLowerCase() ?? '';
      final query = searchQuery.toLowerCase();
      return date.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemantauan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: showSearchDialog,
            tooltip: 'Cari Data',
          ),
        ],
        backgroundColor: Colors.teal,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : filteredHistory.isEmpty
          ? const Center(child: Text('Data tidak ditemukan.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredHistory.length,
        itemBuilder: (context, index) {
          final item = filteredHistory[index];
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.event_note, color: Colors.teal, size: 32),
              title: Text(
                "ID Data: ${item['id_data']}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "Date Time: ${formatTanggal(item['datetime'] ?? '')}",
                style: const TextStyle(color: Colors.black54),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDetailModal(context, item),
            ),
          );
        },
      ),
    );
  }
}
