import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/ormawa_admin_provider.dart';

class ManageMembersScreen extends StatefulWidget {
  const ManageMembersScreen({super.key});

  @override
  State<ManageMembersScreen> createState() => _ManageMembersScreenState();
}

class _ManageMembersScreenState extends State<ManageMembersScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrmawaAdminProvider>(context, listen: false).fetchMembers();
    });
  }

  void _showMemberDialog({dynamic member}) {
    final isEdit = member != null;
    final nameController = TextEditingController(text: isEdit ? member['name'] : '');
    final positionController = TextEditingController(text: isEdit ? member['position'] : '');
    bool isBph = isEdit ? (member['is_bph'] == true || member['is_bph'] == 1) : false;
    File? selectedAvatar;

    showDialog(
      context: context,
      builder: (stateContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Ubah Detail Anggota' : 'Tambah Anggota Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar Picker Section
                GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() {
                        selectedAvatar = File(image.path);
                      });
                    }
                  },
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryLight,
                    backgroundImage: selectedAvatar != null
                        ? FileImage(selectedAvatar!) as ImageProvider
                        : (isEdit && member['avatar'] != null
                            ? NetworkImage('http://10.0.2.2:8000/storage/${member['avatar']}')
                            : null),
                    child: (selectedAvatar == null && (!isEdit || member['avatar'] == null))
                        ? const Icon(Icons.add_a_photo_rounded, size: 28, color: AppTheme.primary)
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Ketuk foto untuk mengunggah', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: positionController,
                  decoration: const InputDecoration(
                    labelText: 'Jabatan / Posisi',
                    prefixIcon: Icon(Icons.work_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Anggota BPH'),
                  subtitle: const Text('Badan Pengurus Harian'),
                  value: isBph,
                  onChanged: (val) {
                    setDialogState(() {
                      isBph = val;
                    });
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
                if (nameController.text.trim().isEmpty || positionController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama dan Jabatan wajib diisi.')),
                  );
                  return;
                }

                Navigator.of(context).pop();
                bool success;
                if (isEdit) {
                  success = await Provider.of<OrmawaAdminProvider>(context, listen: false).updateMember(
                    member['id'],
                    nameController.text.trim(),
                    positionController.text.trim(),
                    isBph,
                    avatarPath: selectedAvatar?.path,
                  );
                } else {
                  success = await Provider.of<OrmawaAdminProvider>(context, listen: false).addMember(
                    nameController.text.trim(),
                    positionController.text.trim(),
                    isBph,
                    avatarPath: selectedAvatar?.path,
                  );
                }

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Detail anggota berhasil diperbarui.' : 'Anggota berhasil ditambahkan!')),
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

  Future<void> _confirmDelete(int memberId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: Text('Apakah Anda yakin ingin menghapus "$name" dari daftar anggota organisasi?'),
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
      final success = await Provider.of<OrmawaAdminProvider>(context, listen: false).deleteMember(memberId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anggota berhasil dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrmawaAdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Anggota Ormawa'),
      ),
      body: provider.isLoading && provider.members.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: () => provider.fetchMembers(),
              child: provider.members.isEmpty
                  ? const Center(
                      child: Text('Belum ada anggota. Tambahkan anggota baru dengan tombol di bawah.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: provider.members.length,
                      itemBuilder: (context, index) {
                        final member = provider.members[index];
                        final name = member['name'] ?? '';
                        final position = member['position'] ?? '';
                        final isBph = member['is_bph'] == true || member['is_bph'] == 1;
                        final avatar = member['avatar'];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 24,
                              backgroundColor: AppTheme.primaryLight,
                              backgroundImage: avatar != null
                                  ? NetworkImage('http://10.0.2.2:8000/storage/$avatar')
                                  : null,
                              child: avatar == null
                                  ? const Icon(Icons.person_rounded, color: AppTheme.primary)
                                  : null,
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                if (isBph) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.purple.shade200, width: 0.5),
                                    ),
                                    child: Text(
                                      'BPH',
                                      style: TextStyle(color: Colors.purple.shade700, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              position,
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                  onPressed: () => _showMemberDialog(member: member),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                                  onPressed: () => _confirmDelete(member['id'], name),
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
        onPressed: () => _showMemberDialog(),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
