import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';

class AuditLpjScreen extends StatefulWidget {
  const AuditLpjScreen({super.key});

  @override
  State<AuditLpjScreen> createState() => _AuditLpjScreenState();
}

class _AuditLpjScreenState extends State<AuditLpjScreen> {
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchLpjEvents();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openLpjFile(String? lpjPath) async {
    if (lpjPath == null || lpjPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File LPJ tidak tersedia.')),
      );
      return;
    }

    // Map local server storage path
    final urlString = 'http://10.0.2.2:8000/storage/$lpjPath';
    final url = Uri.parse(urlString);

    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Success
      } else {
        throw 'Tidak dapat membuka browser untuk URL ini.';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka file LPJ: $e')),
      );
    }
  }

  void _showRejectDialog(int eventId) {
    _noteController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak LPJ'),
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
                  .processLpj(eventId, 'rejected', note: _noteController.text.trim());
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('LPJ berhasil ditolak.')),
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
        title: const Text('Audit Laporan Pertanggungjawaban (LPJ)'),
      ),
      body: mpmProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: () => mpmProvider.fetchLpjEvents(),
              child: mpmProvider.lpjEvents.isEmpty
                  ? const Center(
                      child: Text('Tidak ada laporan LPJ yang perlu diaudit.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: mpmProvider.lpjEvents.length,
                      itemBuilder: (context, index) {
                        final event = mpmProvider.lpjEvents[index];
                        final lpjStatus = event['lpj_status'] ?? 'none';
                        final lpjNote = event['lpj_note'];
                        final ormawaName = event['ormawa']?['name'] ?? '-';

                        Color statusColor;
                        String statusText;
                        if (lpjStatus == 'approved') {
                          statusColor = Colors.green;
                          statusText = 'Disetujui';
                        } else if (lpjStatus == 'rejected') {
                          statusColor = Colors.red;
                          statusText = 'Ditolak (Revisi)';
                        } else if (lpjStatus == 'pending') {
                          statusColor = Colors.orange;
                          statusText = 'Menunggu Audit';
                        } else {
                          statusColor = Colors.grey;
                          statusText = 'Belum Mengunggah';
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
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        ormawaName,
                                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textMuted, fontSize: 13),
                                        textAlign: TextAlign.end,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  event['title'] ?? '',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.textDark),
                                ),
                                const SizedBox(height: 8),
                                if (lpjNote != null) ...[
                                  Text(
                                    'Catatan Revisi: "$lpjNote"',
                                    style: const TextStyle(color: Colors.red, fontSize: 13, fontStyle: FontStyle.italic),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                const Divider(),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(Icons.file_download_rounded, size: 18),
                                        label: const Text('Unduh LPJ (PDF)'),
                                        onPressed: () => _openLpjFile(event['lpj_path']),
                                      ),
                                    ),
                                  ],
                                ),
                                if (lpjStatus == 'pending') ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () async {
                                            final success = await mpmProvider.processLpj(event['id'], 'approved');
                                            if (success && mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('LPJ berhasil disetujui.')),
                                              );
                                            }
                                          },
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
                                          onPressed: () => _showRejectDialog(event['id']),
                                          child: const Text('Tolak (Revisi)'),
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
