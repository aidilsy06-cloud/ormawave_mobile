import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';

class CreateDocumentRequestScreen extends StatefulWidget {
  const CreateDocumentRequestScreen({super.key});

  @override
  State<CreateDocumentRequestScreen> createState() => _CreateDocumentRequestScreenState();
}

class _CreateDocumentRequestScreenState extends State<CreateDocumentRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedOrmawaId;
  final _purposeController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchDocuments();
    });
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOrmawaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Ormawa terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final provider = Provider.of<StudentProvider>(context, listen: false);
    final success = await provider.submitDocumentRequest(
      _selectedOrmawaId!,
      _purposeController.text.trim(),
      _contentController.text.trim(),
    );
    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permohonan surat berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal mengajukan permohonan.'),
          backgroundColor: AppTheme.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Pengajuan Surat'),
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.joinedOrmawas.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (provider.joinedOrmawas.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppTheme.accent, size: 64),
                    const SizedBox(height: 16),
                    const Text(
                      'Anda tidak terdaftar di organisasi manapun.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Anda hanya dapat mengajukan Surat Keterangan Aktif pada organisasi tempat Anda terdaftar sebagai pengurus atau anggota.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Formulir Pengajuan Surat Keterangan Aktif',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Lengkapi data di bawah ini untuk mengajukan surat keterangan aktif organisasi.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 24),

                  // Ormawa Dropdown
                  const Text('Pilih Organisasi (Ormawa) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      hintText: 'Pilih Ormawa',
                    ),
                    value: _selectedOrmawaId,
                    items: provider.joinedOrmawas.map<DropdownMenuItem<int>>((ormawa) {
                      return DropdownMenuItem<int>(
                        value: ormawa['id'],
                        child: Text(ormawa['name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedOrmawaId = value);
                    },
                    validator: (value) => value == null ? 'Ormawa wajib dipilih' : null,
                  ),
                  const SizedBox(height: 20),

                  // Purpose Textfield
                  const Text('Tujuan Pengajuan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _purposeController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Syarat Beasiswa, Administrasi Magang',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Tujuan pengajuan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Content Textfield
                  const Text('Keterangan Tambahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _contentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Tuliskan keterangan detail pengajuan Anda di sini (opsional)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Kirim Pengajuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
