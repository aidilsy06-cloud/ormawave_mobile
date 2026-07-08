import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';

class CreatePointsClaimScreen extends StatefulWidget {
  const CreatePointsClaimScreen({super.key});

  @override
  State<CreatePointsClaimScreen> createState() => _CreatePointsClaimScreenState();
}

class _CreatePointsClaimScreenState extends State<CreatePointsClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String _selectedCategory = 'seminar';
  File? _selectedImage;
  bool _isSubmitting = false;

  final Map<String, int> _pointsMatrix = {
    'pengurus': 20,
    'kepanitiaan': 15,
    'seminar': 5,
    'pelatihan': 10,
    'prestasi': 25,
  };

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil gambar: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unggah bukti (gambar/foto sertifikat) terlebih dahulu.'),
          backgroundColor: AppTheme.accent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final provider = Provider.of<StudentProvider>(context, listen: false);
    final success = await provider.submitPointClaim(
      _titleController.text.trim(),
      _selectedCategory,
      _selectedImage!.path,
    );
    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Klaim poin keaktifan berhasil diajukan!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal mengajukan klaim.'),
          backgroundColor: AppTheme.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final expectedPoints = _pointsMatrix[_selectedCategory] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajukan Klaim Poin'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Formulir Klaim Poin Keaktifan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textDark),
              ),
              const SizedBox(height: 6),
              const Text(
                'Unggah bukti keikutsertaan kegiatan atau jabatan organisasi Anda untuk mendapatkan poin keaktifan.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Title Textfield
              const Text('Nama Kegiatan / Jabatan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Sertifikat Panitia PKKMB 2026, Ketua Himpunan',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama kegiatan/jabatan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Category Dropdown
              const Text('Kategori Kegiatan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                value: _selectedCategory,
                items: const [
                  DropdownMenuItem(value: 'seminar', child: Text('Seminar / Web (5 Poin)')),
                  DropdownMenuItem(value: 'pelatihan', child: Text('Pelatihan / Workshop (10 Poin)')),
                  DropdownMenuItem(value: 'kepanitiaan', child: Text('Panitia Kegiatan (15 Poin)')),
                  DropdownMenuItem(value: 'pengurus', child: Text('Pengurus Organisasi (20 Poin)')),
                  DropdownMenuItem(value: 'prestasi', child: Text('Prestasi / Lomba (25 Poin)')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 20),

              // Expected Points Preview Info Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.primaryLight),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Poin yang akan diajukan: ',
                      style: TextStyle(color: AppTheme.primary.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      '+$expectedPoints Poin',
                      style: const TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Proof Image picker
              const Text('Unggah Bukti (Gambar Sertifikat/SK) *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                  ),
                  child: _selectedImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_selectedImage!, fit: BoxFit.cover),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.black.withOpacity(0.6),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                                  onPressed: _pickImage,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_rounded, size: 48, color: AppTheme.textMuted),
                            SizedBox(height: 8),
                            Text('Klik untuk memilih foto/gambar', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                            SizedBox(height: 2),
                            Text('Format: JPG, JPEG, PNG (Maks. 2MB)', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                          ],
                        ),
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
                    : const Text('Kirim Pengajuan Klaim', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
