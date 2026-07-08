import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/event_provider.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  final int ormawaId;

  const CreateAnnouncementScreen({super.key, required this.ormawaId});

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final eventProv = Provider.of<EventProvider>(context, listen: false);
    final success = await eventProv.createAnnouncement(
      ormawaId: widget.ormawaId,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengumuman baru berhasil diterbitkan!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(eventProv.error ?? 'Gagal membuat pengumuman baru.'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventProv = Provider.of<EventProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Pengumuman Baru'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.campaign_outlined,
                  color: AppTheme.primary,
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Terbitkan informasi penting organisasi Anda kepada seluruh civitas akademika kampus.',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                Text(
                  'Judul Pengumuman',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Perubahan Jadwal Rapat Anggota',
                    prefixIcon: Icon(Icons.title_rounded, color: AppTheme.textMuted),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul pengumuman tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                Text(
                  'Isi Informasi / Konten',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _contentController,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Tuliskan informasi lengkap di sini...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 120.0),
                      child: Icon(Icons.feed_outlined, color: AppTheme.textMuted),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Isi pengumuman tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 36),

                eventProv.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                    : ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Terbitkan Pengumuman'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
