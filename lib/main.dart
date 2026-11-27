import 'package:flutter/material.dart';

import 'models/user_model.dart';
import 'models/admin.dart';
import 'services/api_service.dart';
import 'services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Praktikum 8 - User & Admin CRUD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  final AdminService _adminService = AdminService();

  // Konstanta ID berdasarkan NIM 20240801044 (N = 044 -> 44)
  static const int nimUserId = 1543; // 1499 + 44
  static const int nimAdminId = 836; // 792 + 44

  List<User> _users = [];
  List<Admin> _admins = [];
  bool _isLoadingUsers = true;
  bool _isLoadingAdmins = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadAdmins();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==================== OPERASI USER ====================

  Future<void> _loadUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final data = await _apiService.getUsers();
      setState(() {
        _users = data;
        _isLoadingUsers = false;
      });
    } catch (e) {
      setState(() => _isLoadingUsers = false);
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _handlePostUser() async {
    try {
      final newUser = User(
        id: nimUserId,
        name: 'Rafi Adriyan Ramadhan',
        email: 'rafi.user1543@esaunggul.ac.id',
        city: 'Bekasi',
      );
      final created = await _apiService.createUser(newUser);
      setState(() {
        _users.removeWhere((u) => u.id == nimUserId);
        _users.insert(0, created);
      });
      _showMessage('POST Berhasil: User ID ${created.id} ditambahkan');
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _handlePutUser() async {
    final index = _users.indexWhere((u) => u.id == nimUserId);
    if (index == -1) {
      _showMessage(
        'Tambahkan User ID $nimUserId dulu lewat tombol POST',
        isError: true,
      );
      return;
    }

    try {
      final current = _users[index];
      final updated = await _apiService.updateUserPut(
        nimUserId,
        'Rafi Adriyan (Updated PUT)',
        'rafi.updated1543@esaunggul.ac.id',
        current.city,
      );
      setState(() => _users[index] = updated);
      _showMessage('PUT Berhasil: Nama & Email User ID $nimUserId diperbarui');
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _handlePatchUser() async {
    final index = _users.indexWhere((u) => u.id == nimUserId);
    if (index == -1) {
      _showMessage(
        'Tambahkan User ID $nimUserId dulu lewat tombol POST',
        isError: true,
      );
      return;
    }

    try {
      final updated = await _apiService.updateUserPatch(_users[index]);
      setState(() => _users[index] = updated);
      _showMessage('PATCH Berhasil: "${updated.name}"');
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _handleDeleteUser(int id) async {
    try {
      final success = await _apiService.deleteUser(id);
      if (success) {
        setState(() => _users.removeWhere((u) => u.id == id));
        _showMessage('DELETE Berhasil: User ID $id dihapus');
      }
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _showUserDetail(User user) async {
    User detailUser = user;
    if (user.id != nimUserId) {
      try {
        detailUser = await _apiService.getUserById(user.id);
      } catch (_) {}
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detail User (ID: ${detailUser.id})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('ID', '${detailUser.id}'),
            _detailRow('Nama', detailUser.name),
            _detailRow('Email', detailUser.email),
            _detailRow('Kota', detailUser.city),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // ==================== OPERASI ADMIN ====================

  Future<void> _loadAdmins() async {
    setState(() => _isLoadingAdmins = true);
    try {
      final data = await _adminService.getAdmins();
      setState(() {
        _admins = data;
        _isLoadingAdmins = false;
      });
    } catch (e) {
      setState(() => _isLoadingAdmins = false);
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _showAdminDetail(int id) async {
    try {
      final admin = await _adminService.getAdmin(id);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Detail Admin (ID: ${admin.id})'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('ID', '${admin.id}'),
              _detailRow('Nama', admin.name),
              _detailRow('Email', admin.email),
              _detailRow('Department', admin.department),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Future<void> _handleDeleteAdmin(int id) async {
    try {
      final deleted = await _adminService.deleteAdmin(id);
      if (deleted) {
        setState(() => _admins.removeWhere((a) => a.id == id));
        _showMessage('DELETE Berhasil: Admin ID $id telah dihapus');
      }
    } catch (e) {
      _showMessage(e.toString(), isError: true);
    }
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  // ==================== BUILD UI ====================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Praktikum 8 - User & Admin'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Daftar User'),
              Tab(icon: Icon(Icons.admin_panel_settings), text: 'Daftar Admin'),
            ],
          ),
        ),
        body: TabBarView(children: [_buildUserTab(), _buildAdminTab()]),
      ),
    );
  }

  Widget _buildUserTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _handlePostUser,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('POST ($nimUserId)'),
              ),
              OutlinedButton.icon(
                onPressed: _handlePutUser,
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('PUT'),
              ),
              OutlinedButton.icon(
                onPressed: _handlePatchUser,
                icon: const Icon(Icons.auto_fix_high, size: 18),
                label: const Text('PATCH'),
              ),
              OutlinedButton.icon(
                onPressed: () => _handleDeleteUser(nimUserId),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('DELETE ($nimUserId)'),
              ),
              IconButton(
                onPressed: _loadUsers,
                tooltip: 'Refresh GET Users',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _isLoadingUsers
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    final isNimUser = user.id == nimUserId;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: isNimUser ? Colors.indigo.shade50 : null,
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${user.id}')),
                        title: Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${user.email}\nKota: ${user.city}'),
                        isThreeLine: true,
                        onTap: () => _showUserDetail(user),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Hapus User',
                          onPressed: () => _handleDeleteUser(user.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAdminTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _showAdminDetail(nimAdminId),
                icon: const Icon(Icons.info_outline, size: 18),
                label: const Text('Detail Admin ($nimAdminId)'),
              ),
              OutlinedButton.icon(
                onPressed: () => _handleDeleteAdmin(nimAdminId),
                icon: const Icon(
                  Icons.delete_forever,
                  size: 18,
                  color: Colors.red,
                ),
                label: const Text('Hapus Admin ($nimAdminId)'),
              ),
              IconButton(
                onPressed: _loadAdmins,
                tooltip: 'Refresh GET Admins',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _isLoadingAdmins
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _admins.length,
                  itemBuilder: (context, index) {
                    final admin = _admins[index];
                    final isNimAdmin = admin.id == nimAdminId;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: isNimAdmin ? Colors.amber.shade50 : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepOrange.shade100,
                          child: Text('${admin.id}'),
                        ),
                        title: Text(
                          admin.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${admin.email}\nDept: ${admin.department}',
                        ),
                        isThreeLine: true,
                        onTap: () => _showAdminDetail(admin.id),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Hapus Admin',
                          onPressed: () => _handleDeleteAdmin(admin.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
