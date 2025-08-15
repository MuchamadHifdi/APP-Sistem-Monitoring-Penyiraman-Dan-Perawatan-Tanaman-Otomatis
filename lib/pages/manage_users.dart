import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageUsersPage extends StatefulWidget {
  @override
  _ManageUsersPageState createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  List users = [];

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String selectedLevel = 'user';

  Future<void> fetchUsers() async {
    try {
      final res = await http.get(Uri.parse(
          'http://testcardeki.my.id/api_smart-orchid/get_user.php?ts=${DateTime.now().millisecondsSinceEpoch}'));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          users = data;
        });
        print("User list updated: $users");
      } else {
        print("Failed to fetch users: ${res.statusCode}");
      }
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  Future<void> addUser() async {
    try {
      final res = await http.post(
        Uri.parse('http://testcardeki.my.id/api_smart-orchid/add_user.php'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          'username': usernameController.text,
          'password': passwordController.text,
          'level_user': selectedLevel,
        },
      );

      print("Add user response: ${res.body}");

      usernameController.clear();
      passwordController.clear();
      await fetchUsers(); // penting!
    } catch (e) {
      print("Error adding user: $e");
    }
  }

  Future<void> deleteUser(String idUser) async {
    try {
      final res = await http.post(
        Uri.parse('http://testcardeki.my.id/api_smart-orchid/delete_user.php'),
        body: {'id_user': idUser},
      );
      print("Delete user response: ${res.body}");
      await fetchUsers(); // penting!
    } catch (e) {
      print("Error deleting user: $e");
    }
  }

  Future<void> updateUser(String idUser, String username, String password, String levelUser) async {
    try {
      final res = await http.post(
        Uri.parse('http://testcardeki.my.id/api_smart-orchid/update_user.php'),
        body: {
          'id_user': idUser,
          'username': username,
          'password': password,
          'level_user': levelUser,
        },
      );
      print("Update user response: ${res.body}");
      await fetchUsers(); // penting!
    } catch (e) {
      print("Error updating user: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  void showAddDialog() {
    usernameController.clear();
    passwordController.clear();
    selectedLevel = 'user';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah Pengguna'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: usernameController, decoration: InputDecoration(labelText: 'Username')),
            TextField(controller: passwordController, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            DropdownButton<String>(
              value: selectedLevel,
              items: ['admin', 'user'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => selectedLevel = val!),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await addUser();
              Navigator.pop(context);
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void showEditDialog(Map user) {
    final editUsername = TextEditingController(text: user['username']);
    final editPassword = TextEditingController();
    String editLevel = user['level_user'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Pengguna'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: editUsername, decoration: InputDecoration(labelText: 'Username')),
            TextField(
              controller: editPassword,
              decoration: InputDecoration(labelText: 'Password (biarkan kosong jika tidak diubah)'),
              obscureText: true,
            ),
            DropdownButton<String>(
              value: editLevel,
              items: ['admin', 'user'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => editLevel = val!),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await updateUser(
                user['id_user'],
                editUsername.text,
                editPassword.text,
                editLevel,
              );
              Navigator.pop(context);
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Kelola Pengguna',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: showAddDialog,
                child: Text('+ Tambah Pengguna'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: StadiumBorder(),
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: users.isEmpty
                    ? Center(child: Text("Tidak ada pengguna"))
                    : ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final u = users[index];
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.95,
                        margin: EdgeInsets.symmetric(vertical: 8),
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u['username'],
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Text(
                                        'Password: ********',
                                        style: TextStyle(color: Colors.blue),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Level: ${u['level_user']}',
                                        style: TextStyle(color: Colors.grey[700]),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: () => showEditDialog(u),
                                      child: Text('Edit'),
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.grey[200],
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () => deleteUser(u['id_user']),
                                      child: Text('Hapus'),
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.grey[200],
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
