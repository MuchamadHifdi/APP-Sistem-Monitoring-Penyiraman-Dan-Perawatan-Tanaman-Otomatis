import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'manage_users.dart';

class AmbangBatasPage extends StatefulWidget {
  const AmbangBatasPage({Key? key}) : super(key: key);

  @override
  State<AmbangBatasPage> createState() => _AmbangBatasPageState();
}

class _AmbangBatasPageState extends State<AmbangBatasPage> {
  final _formKey = GlobalKey<FormState>();

  final DatabaseReference dbRef =
  FirebaseDatabase.instance.ref("smart_orchid/threshold");

  late TextEditingController _rainController;

  double _soilValue = 50;
  double _tempValue = 30;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _rainController = TextEditingController();
    _loadThresholds();
  }

  Future<void> _loadThresholds() async {
    try {
      final snapshot = await dbRef.get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          _soilValue = double.tryParse(data['soil_moisture'].toString()) ?? 50;
          _tempValue = double.tryParse(data['temperature'].toString()) ?? 30;
          _rainController.text = data['rain_value']?.toString() ?? '';
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading thresholds: $e");
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat ambang batas')),
      );
    }
  }

  Future<void> _saveThresholds() async {
    if (_formKey.currentState!.validate()) {
      try {
        await dbRef.update({
          'soil_moisture': _soilValue.toInt(),
          'temperature': _tempValue.toInt(),
          'rain_value': int.parse(_rainController.text),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ambang batas berhasil diperbarui')),
        );
      } catch (e) {
        print("Error saving thresholds: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan ambang batas')),
        );
      }
    }
  }

  @override
  void dispose() {
    _rainController.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Harap isi nilai';
    }
    final n = int.tryParse(value);
    if (n == null) {
      return 'Harus berupa angka valid';
    }
    if (n < 0) {
      return 'Nilai harus positif';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Ambang Batas',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.manage_accounts, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageUsersPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Konfirmasi'),
                  content: const Text('Apakah Anda yakin ingin logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tidak'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Tutup dialog
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: const Text('Ya'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 24.0, vertical: 16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Center(
                  child: Column(
                    children: const [
                      SizedBox(height: 16),
                      Text(
                        'Atur Batas',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Normal Sensor',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Kelembapan Tanah
                const Text("Kelembapan (%)",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: _soilValue,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: _soilValue.round().toString(),
                  onChanged: (value) {
                    setState(() => _soilValue = value);
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text("0"),
                    Text("100"),
                  ],
                ),
                const SizedBox(height: 24),

                // Suhu
                const Text("Suhu (°C)",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: _tempValue,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: _tempValue.round().toString(),
                  onChanged: (value) {
                    setState(() => _tempValue = value);
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text("0"),
                    Text("100"),
                  ],
                ),
                const SizedBox(height: 24),

                // Sensor Hujan
                const Text("Level Hujan",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _rainController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0-3600',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                  validator: _validateNumber,
                ),
                const SizedBox(height: 30),

                // Tombol Simpan
                ElevatedButton(
                  onPressed: _saveThresholds,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Simpan Pengaturan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
