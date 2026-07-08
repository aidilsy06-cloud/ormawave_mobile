import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';

class AuditDocumentScreen extends StatefulWidget {
  const AuditDocumentScreen({super.key});

  @override
  State<AuditDocumentScreen> createState() => _AuditDocumentScreenState();
}

class _AuditDocumentScreenState extends State<AuditDocumentScreen> {
  final _noteController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchDocumentRequests();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _processApproval(int requestId) async {
    // Show a dialog asking the user to pick their signature image
    File? selectedSignature;

    showDialog(
      context: context,
      builder: (stateContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Setujui Pengajuan Surat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Untuk menyetujui, Anda wajib melampirkan tanda tangan digital berupa file gambar (PNG/JPG).'),
              const SizedBox(height: 16),
              if (selectedSignature != null) ...[
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.borderLight),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.file(selectedSignature!, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setDialogState(() {
                          selectedSignature = File(image.path);
                        });
                      }
                    },
                    icon: const Icon(Icons.image, size: 18),
                    label: const Text('Galeri'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                      if (image != null) {
                        setDialogState(() {
                          selectedSignature = File(image.path);
                        });
                      }
                    },
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Kamera'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: selectedSignature == null
                  ? null
                  : () async {
                      Navigator.of(context).pop();
                      final success = await Provider.of<MpmProvider>(context, listen: false)
                          .processDocumentRequest(
                        requestId,
                        'approved',
                        signaturePath: selectedSignature!.path,
                      );

                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pengajuan surat berhasil disetujui.')),
                        );
                      }
                    },
              child: const Text('Proses Setuju', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(int requestId) {
    _noteController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Pengajuan Surat'),
        content: TextField(
          controller: _noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Masukkan alasan penolakan...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (_noteController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alasan penolakan harus diisi.')),
                );
                return;
              }
              Navigator.of(context).pop();
              final success = await Provider.of<MpmProvider>(context, listen: false)
                  .processDocumentRequest(requestId, 'rejected', note: _noteController.text.trim());

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengajuan surat berhasil ditolak.')),
                );
              }
            },
            child: const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mpmProvider = Provider.of<MpmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit E-Surat (Izin Kegiatan)'),
      ),
      body: mpmProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: () => mpmProvider.fetchDocumentRequests(),
              child: mpmProvider.documentRequests.isEmpty
                  ? const Center(child: Text('Tidak ada permohonan surat izin kegiatan.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: mpmProvider.documentRequests.length,
                      itemBuilder: (context, index) {
                        final req = mpmProvider.documentRequests[index];
                        final user = req['user'] ?? {};
                        final userName = user['name'] ?? '-';
                        final ormawa = req['ormawa'] ?? {};
                        final ormawaName = ormawa['name'] ?? '-';
                        final purpose = req['purpose'] ?? '';
                        final content = req['content'] ?? '';
                        final status = req['status'] ?? 'pending';
                        final statusNote = req['status_note'];
                        final date = req['created_at'] != null
                            ? DateTime.parse(req['created_at']).toLocal().toString().substring(0, 16)
                            : '-';

                        Color statusColor = Colors.orange;
                        String statusText = 'Pending';
                        if (status == 'approved') {
                          statusColor = Colors.green;
                          statusText = 'Disetujui';
                        } else if (status == 'rejected') {
                          statusColor = Colors.red;
                          statusText = 'Ditolak';
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                    Text(
                                      date,
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  purpose,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.textDark),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.business_rounded, size: 16, color: AppTheme.textMuted),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Organisasi: $ormawaName',
                                        style: const TextStyle(color: AppTheme.textDark, fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 16, color: AppTheme.textMuted),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Diajukan oleh: $userName',
                                        style: const TextStyle(color: AppTheme.textDark, fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                const Text(
                                  'Detail Permohonan Surat:',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMuted),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  content,
                                  style: const TextStyle(color: AppTheme.textDark, fontSize: 14),
                                ),
                                if (statusNote != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Alasan Penolakan: "$statusNote"',
                                    style: const TextStyle(color: Colors.red, fontSize: 13, fontStyle: FontStyle.italic),
                                  ),
                                ],
                                if (status == 'pending') ...[
                                  const Divider(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _processApproval(req['id']),
                                          child: const Text('Setujui'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _showRejectDialog(req['id']),
                                          child: const Text('Tolak'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
