import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';

class ManageOrmawaScreen extends StatefulWidget {
  const ManageOrmawaScreen({super.key});

  @override
  State<ManageOrmawaScreen> createState() => _ManageOrmawaScreenState();
}

class _ManageOrmawaScreenState extends State<ManageOrmawaScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchOrmawas();
    });
  }

  void _showOrmawaDialog({dynamic ormawa}) {
    final isEdit = ormawa != null;
    final nameController = TextEditingController(text: (isEdit ? ormawa['name'] : '') ?? '');
    final codeController = TextEditingController(text: (isEdit ? ormawa['code'] : '') ?? '');
    String selectedType = isEdit ? (ormawa['type'] ?? 'himpunan') : 'himpunan';
    final descController = TextEditingController(text: (isEdit ? ormawa['description'] : '') ?? '');
    final visionController = TextEditingController(text: (isEdit ? ormawa['vision'] : '') ?? '');
    final missionController = TextEditingController(text: (isEdit ? ormawa['mission'] : '') ?? '');
    final contactController = TextEditingController(text: (isEdit ? ormawa['contact'] : '') ?? '');
    File? selectedLogo;

    showDialog(
      context: context,
      builder: (stateContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Ubah Organisasi' : 'Tambah Organisasi Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo Picker Section
                GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() {
                        selectedLogo = File(image.path);
                      });
                    }
                  },
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryLight,
                    backgroundImage: selectedLogo != null
                        ? FileImage(selectedLogo!) as ImageProvider
                        : (isEdit && ormawa['logo'] != null
                            ? NetworkImage('http://10.0.2.2:8000/${ormawa['logo']}')
                            : null),
                    child: (selectedLogo == null && (!isEdit || ormawa['logo'] == null))
                        ? const Icon(Icons.add_a_photo_rounded, size: 28, color: AppTheme.primary)
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Ketuk untuk unggah logo', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Organisasi',
                    prefixIcon: Icon(Icons.business_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Singkatan (ex: HIMATI)',
                    prefixIcon: Icon(Icons.code_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipe Organisasi',
                    prefixIcon: Icon(Icons.category_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'bem', child: Text('BEM')),
                    DropdownMenuItem(value: 'mpm', child: Text('MPM')),
                    DropdownMenuItem(value: 'ukm', child: Text('UKM')),
                    DropdownMenuItem(value: 'himpunan', child: Text('Himpunan')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedType = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: visionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Visi',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.visibility_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: missionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Misi',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.playlist_add_check_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contactController,
                  decoration: const InputDecoration(
                    labelText: 'Kontak Hubung (Email/WA)',
                    prefixIcon: Icon(Icons.contact_phone_rounded),
                  ),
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
                    codeController.text.trim().isEmpty ||
                    descController.text.trim().isEmpty ||
                    visionController.text.trim().isEmpty ||
                    missionController.text.trim().isEmpty ||
                    contactController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi.')),
                  );
                  return;
                }

                Navigator.of(context).pop();
                bool success;
                if (isEdit) {
                  success = await Provider.of<MpmProvider>(context, listen: false).updateOrmawa(
                    ormawa['id'],
                    name: nameController.text.trim(),
                    code: codeController.text.trim().toUpperCase(),
                    type: selectedType,
                    description: descController.text.trim(),
                    vision: visionController.text.trim(),
                    mission: missionController.text.trim(),
                    contact: contactController.text.trim(),
                    logoPath: selectedLogo?.path,
                  );
                } else {
                  success = await Provider.of<MpmProvider>(context, listen: false).storeOrmawa(
                    name: nameController.text.trim(),
                    code: codeController.text.trim().toUpperCase(),
                    type: selectedType,
                    description: descController.text.trim(),
                    vision: visionController.text.trim(),
                    mission: missionController.text.trim(),
                    contact: contactController.text.trim(),
                    logoPath: selectedLogo?.path,
                  );
                }

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Organisasi berhasil diperbarui.' : 'Organisasi baru berhasil ditambahkan!')),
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

  Future<void> _confirmDelete(int ormawaId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Organisasi'),
        content: Text('Apakah Anda yakin ingin menghapus "$name"? Seluruh data terkait organisasi ini akan ikut terhapus.'),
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
      final success = await Provider.of<MpmProvider>(context, listen: false).deleteOrmawa(ormawaId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Organisasi berhasil dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MpmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Organisasi (Ormawa)'),
      ),
      body: provider.isLoading && provider.ormawas.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: provider.fetchOrmawas,
              color: AppTheme.primary,
              child: provider.ormawas.isEmpty
                  ? const Center(child: Text('Belum ada organisasi terdaftar.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.ormawas.length,
                      itemBuilder: (context, index) {
                        final o = provider.ormawas[index];
                        final logoUrl = o['logo'] != null ? 'http://10.0.2.2:8000/${o['logo']}' : null;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primaryLight,
                              backgroundImage: logoUrl != null ? NetworkImage(logoUrl) : null,
                              child: logoUrl == null
                                  ? Text(
                                      o['code'] ?? 'O',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                                    )
                                  : null,
                            ),
                            title: Text(
                              o['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    (o['type'] ?? 'Himpunan').toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primary,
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
                                  onPressed: () => _showOrmawaDialog(ormawa: o),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_rounded, color: Colors.red),
                                  onPressed: () => _confirmDelete(o['id'], o['name']),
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
        onPressed: () => _showOrmawaDialog(),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
