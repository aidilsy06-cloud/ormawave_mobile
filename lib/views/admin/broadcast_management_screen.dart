import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';

class BroadcastManagementScreen extends StatefulWidget {
  const BroadcastManagementScreen({super.key});

  @override
  State<BroadcastManagementScreen> createState() => _BroadcastManagementScreenState();
}

class _BroadcastManagementScreenState extends State<BroadcastManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCategory = 'organisasi';

  final List<String> _categories = ['akademik', 'organisasi', 'beasiswa', 'perlombaan', 'lainnya'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchBroadcasts();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitBroadcast() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await Provider.of<MpmProvider>(context, listen: false).sendBroadcast(
      _titleController.text.trim(),
      _messageController.text.trim(),
      _selectedCategory,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Broadcast berhasil dikirim ke seluruh mahasiswa!')),
      );
      _titleController.clear();
      _messageController.clear();
      setState(() {
        _selectedCategory = 'organisasi';
      });
    }
  }

  Future<void> _deleteBroadcast(String title, String message) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tarik Broadcast'),
        content: const Text('Apakah Anda yakin ingin menarik/menghapus broadcast ini dari seluruh mahasiswa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Tarik', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await Provider.of<MpmProvider>(context, listen: false).deleteBroadcast(title, message);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Broadcast berhasil ditarik.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mpmProvider = Provider.of<MpmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kirim Pengumuman Broadcast'),
      ),
      body: mpmProvider.isLoading && mpmProvider.broadcasts.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kirim Broadcast Baru 📣',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Judul Pengumuman',
                            prefixIcon: Icon(Icons.title_rounded),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Judul wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _messageController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Isi Pengumuman',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 50.0),
                              child: Icon(Icons.message_rounded),
                            ),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Isi pengumuman wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            prefixIcon: Icon(Icons.category_rounded),
                          ),
                          items: _categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedCategory = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.send_rounded, color: Colors.white),
                            label: const Text('Kirim Broadcast', style: TextStyle(color: Colors.white)),
                            onPressed: mpmProvider.isLoading ? null : _submitBroadcast,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Riwayat Broadcast Terkirim 📜',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  mpmProvider.broadcasts.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: const Center(
                            child: Text(
                              'Belum ada riwayat broadcast.',
                              style: TextStyle(color: AppTheme.textMuted),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: mpmProvider.broadcasts.length,
                          itemBuilder: (context, index) {
                            final bc = mpmProvider.broadcasts[index];
                            final title = bc['title'] ?? '';
                            final message = bc['message'] ?? '';
                            final category = bc['category'] ?? 'organisasi';
                            final date = bc['created_at'] != null
                                ? DateTime.parse(bc['created_at']).toLocal().toString().substring(0, 16)
                                : '-';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 16.0),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16.0),
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        category.toString().toUpperCase(),
                                        style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Text(
                                      date,
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    Text(
                                      title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      message,
                                      style: const TextStyle(color: AppTheme.textDark, fontSize: 13),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
                                  onPressed: () => _deleteBroadcast(title, message),
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}
