import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';
import '../../providers/auth_provider.dart';

class ManageUserScreen extends StatefulWidget {
  const ManageUserScreen({super.key});

  @override
  State<ManageUserScreen> createState() => _ManageUserScreenState();
}

class _ManageUserScreenState extends State<ManageUserScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchUsers();
    });
  }

  void _showUserDialog({dynamic user}) {
    final isEdit = user != null;
    final nameController = TextEditingController(text: (isEdit ? user['name'] : '') ?? '');
    final nimController = TextEditingController(text: (isEdit ? user['nim'] : '') ?? '');
    final emailController = TextEditingController(text: (isEdit ? user['email'] : '') ?? '');
    final passwordController = TextEditingController();
    String selectedRole = isEdit ? (user['role'] ?? 'student') : 'student';

    showDialog(
      context: context,
      builder: (stateContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Ubah Pengguna' : 'Tambah Pengguna Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nimController,
                  decoration: const InputDecoration(
                    labelText: 'NIM / NIP',
                    prefixIcon: Icon(Icons.badge_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Kampus',
                    prefixIcon: Icon(Icons.email_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: isEdit ? 'Password Baru (Kosongkan jika tetap)' : 'Password',
                    prefixIcon: const Icon(Icons.lock_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Role / Peran',
                    prefixIcon: Icon(Icons.shield_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'student', child: Text('Mahasiswa (Student)')),
                    DropdownMenuItem(value: 'ormawa_admin', child: Text('Pengurus Ormawa')),
                    DropdownMenuItem(value: 'mpm', child: Text('MPM')),
                    DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedRole = val;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: () async {
                if (nameController.text.trim().isEmpty ||
                    nimController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty ||
                    (!isEdit && passwordController.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama, NIM, Email, dan Password wajib diisi.')),
                  );
                  return;
                }

                Navigator.of(context).pop();
                bool success;
                if (isEdit) {
                  success = await Provider.of<MpmProvider>(context, listen: false).updateUser(
                    user['id'],
                    name: nameController.text.trim(),
                    nim: nimController.text.trim(),
                    email: emailController.text.trim(),
                    password: passwordController.text.isNotEmpty ? passwordController.text : null,
                    role: selectedRole,
                  );
                } else {
                  success = await Provider.of<MpmProvider>(context, listen: false).storeUser(
                    name: nameController.text.trim(),
                    nim: nimController.text.trim(),
                    email: emailController.text.trim(),
                    password: passwordController.text,
                    role: selectedRole,
                  );
                }

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Data pengguna berhasil diperbarui.' : 'Pengguna baru berhasil ditambahkan!')),
                  );
                }
              },
              child: Text(isEdit ? 'Simpan' : 'Tambah', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(int userId, String name) async {
    final currentUserId = Provider.of<AuthProvider>(context, listen: false).user?.id;
    if (currentUserId == userId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda tidak dapat menghapus akun Anda sendiri yang sedang aktif.')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengguna'),
        content: Text('Apakah Anda yakin ingin menghapus "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await Provider.of<MpmProvider>(context, listen: false).deleteUser(userId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengguna berhasil dihapus.')),
        );
      }
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'super_admin':
        return Colors.red;
      case 'mpm':
        return Colors.purple;
      case 'ormawa_admin':
        return Colors.blue;
      default:
        return Colors.grey.shade600;
    }
  }

  String _getRoleText(String role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'mpm':
        return 'MPM';
      case 'ormawa_admin':
        return 'Pengurus';
      default:
        return 'Mahasiswa';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MpmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pengguna (User)'),
      ),
      body: provider.isLoading && provider.users.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: provider.fetchUsers,
              color: AppTheme.primary,
              child: provider.users.isEmpty
                  ? const Center(child: Text('Belum ada pengguna terdaftar.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.users.length,
                      itemBuilder: (context, index) {
                        final u = provider.users[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: _getRoleColor(u['role'] ?? '').withOpacity(0.1),
                              child: Icon(
                                u['role'] == 'student' ? Icons.person_outline_rounded : Icons.shield_outlined,
                                color: _getRoleColor(u['role'] ?? ''),
                              ),
                            ),
                            title: Text(
                              u['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('NIM: ${u['nim'] ?? "-"} | Email: ${u['email'] ?? "-"}', style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(u['role'] ?? '').withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    _getRoleText(u['role'] ?? '').toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _getRoleColor(u['role'] ?? ''),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_rounded, color: Colors.blue),
                                  onPressed: () => _showUserDialog(user: u),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_rounded, color: Colors.red),
                                  onPressed: () => _confirmDelete(u['id'], u['name']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showUserDialog(),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
