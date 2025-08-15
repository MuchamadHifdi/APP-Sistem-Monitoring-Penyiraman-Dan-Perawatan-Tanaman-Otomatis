import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'chart_page.dart';
import 'history.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardContent(),
    const HistoryPage(),
    ChartPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Grafik',
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  final databaseRef = FirebaseDatabase.instance.ref('smart_orchid');

  double suhu = 0;
  double kelembabanTanah = 0;
  String statusHujan = 'Tidak Hujan';

  bool pompaAktif = false;
  bool kipasAktif = false;
  bool buzzerAktif = false;
  bool atapTertutup = false;
  bool manualEnabled = false;

  String wifiSSID = '';
  String wifiStatus = '';

  @override
  void initState() {
    super.initState();

    databaseRef.child('data/temperature').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => suhu = double.tryParse(data.toString()) ?? 0);
    });

    databaseRef.child('data/soil_moisture').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => kelembabanTanah = double.tryParse(data.toString()) ?? 0);
    });

    databaseRef.child('data/rain_status').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => statusHujan = data.toString());
    });

    databaseRef.child('data/pump_status').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => pompaAktif = data == 'ON');
    });

    databaseRef.child('data/status_kipas').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => kipasAktif = data == 'ON');
    });

    databaseRef.child('data/status_buzzer').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => buzzerAktif = data == 'ON');
    });

    databaseRef.child('data/status_servo').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => atapTertutup = data != 'Terbuka');
    });

    databaseRef.child('mode').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => manualEnabled = data.toString() == 'manual');
    });

    databaseRef.child('data/wifi_ssid').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => wifiSSID = data.toString());
    });

    databaseRef.child('data/wifi_status').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() => wifiStatus = data.toString());
    });
  }

  Future<void> setManualControl(String actuator, bool state) async {
    await databaseRef.child('manual_control/$actuator').set(state);
  }

  Widget buildActuatorCard({
    required String title,
    required bool isActive,
    required IconData icon,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 48, color: isActive ? activeColor : inactiveColor),
            const SizedBox(height: 8),
            Text(isActive ? 'Aktif' : 'Nonaktif',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isActive ? activeColor : inactiveColor)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: manualEnabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? Colors.red : Colors.green,
              ),
              child: Text(isActive ? 'Matikan' : 'Nyalakan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildServoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(Icons.roofing, size: 48, color: atapTertutup ? Colors.orange : Colors.grey),
            const SizedBox(height: 8),
            Text(
              atapTertutup ? 'Tertutup' : 'Terbuka',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: atapTertutup ? Colors.orange : Colors.grey),
            ),
            const Text('Atap', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: manualEnabled
                  ? () => setManualControl('servo', !atapTertutup)
                  : null,
              style: ElevatedButton.styleFrom(backgroundColor: atapTertutup ? Colors.red : Colors.green),
              child: Text(atapTertutup ? 'Buka Atap' : 'Tutup Atap'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSensorCard(String title, double value, String unit, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text('$value $unit', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget buildRainStatusCard() {
    final isHujan = statusHujan.toLowerCase() == 'hujan';
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(isHujan ? Icons.cloud : Icons.wb_sunny, size: 48, color: isHujan ? Colors.blue : Colors.orange),
            const SizedBox(height: 8),
            Text(
              statusHujan,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isHujan ? Colors.blue : Colors.orange),
            ),
            const SizedBox(height: 4),
            const Text('Sensor Hujan', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  String getCurrentDateTime() {
    final now = DateTime.now();
    return '${DateFormat('dd MMMM yyyy').format(now)}\n${DateFormat('HH:mm').format(now)}';
  }

  @override
  Widget build(BuildContext context) {
    final wifiConnected = wifiStatus.toLowerCase() == 'koneksi oke' && wifiSSID.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Top Row: Manual switch + WiFi + Logout
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text("Manual", style: TextStyle(fontSize: 16)),
                    Switch(
                      value: manualEnabled,
                      onChanged: (val) {
                        databaseRef.child('mode').set(val ? 'manual' : 'auto');
                      },
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.red),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.wifi, color: wifiConnected ? Colors.green : Colors.grey),
                    const SizedBox(width: 4),
                    Text(wifiSSID, style: const TextStyle(color: Colors.green, fontSize: 16)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Welcome
            const Text("Selamat Datang", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Icon(Icons.local_florist, size: 80, color: Colors.green),
            const SizedBox(height: 10),
            Text(getCurrentDateTime(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            // Sensor Cards
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(width: 200, child: buildSensorCard('Suhu', suhu, '°C', Icons.thermostat, Colors.redAccent)),
                  const SizedBox(width: 8),
                  SizedBox(width: 200, child: buildSensorCard('Kelembaban Tanah', kelembabanTanah, '%', Icons.grass, Colors.brown)),
                  const SizedBox(width: 8),
                  SizedBox(width: 200, child: buildRainStatusCard()),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: buildActuatorCard(
                    title: 'Pompa',
                    isActive: pompaAktif,
                    icon: Icons.local_drink,
                    activeColor: Colors.blue,
                    inactiveColor: Colors.grey,
                    onPressed: () => setManualControl('pump', !pompaAktif),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: buildActuatorCard(
                    title: 'Kipas',
                    isActive: kipasAktif,
                    icon: Icons.air,
                    activeColor: Colors.green,
                    inactiveColor: Colors.grey,
                    onPressed: () => setManualControl('fan', !kipasAktif),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: buildServoCard()),
                const SizedBox(width: 16),
                Expanded(
                  child: buildActuatorCard(
                    title: 'Buzzer',
                    isActive: buzzerAktif,
                    icon: Icons.notifications,
                    activeColor: Colors.red,
                    inactiveColor: Colors.grey,
                    onPressed: () => setManualControl('buzzer', !buzzerAktif),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xF5F0F6FF), // ungu sangat muda
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'AMBANG BATAS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('KELEMBAPAN TANAH', style: TextStyle(fontSize: 16)),
                      Text('60-80%', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('SUHU', style: TextStyle(fontSize: 16)),
                      Text('14-30°C', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}