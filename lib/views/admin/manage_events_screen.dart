import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event_model.dart';
import '../../providers/event_provider.dart';
import 'presence_report_screen.dart';
import 'create_event_screen.dart';

class ManageEventsScreen extends StatefulWidget {
  final int ormawaId;

  const ManageEventsScreen({super.key, required this.ormawaId});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).fetchEvents();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Provider.of<EventProvider>(context, listen: false).fetchEvents();
  }

  Future<void> _pickAndUploadLpj(int eventId) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final success = await Provider.of<EventProvider>(context, listen: false)
            .uploadLpj(eventId, path);

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('LPJ berhasil diunggah & diajukan ke MPM! 📄'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (mounted) {
          final error = Provider.of<EventProvider>(context, listen: false).error;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error ?? 'Gagal mengunggah LPJ.'),
              backgroundColor: AppTheme.accent,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.accent,
        ),
      );
    }
  }

  void _showEditPresenceCodeDialog(EventModel event) {
    final codeController = TextEditingController(text: event.presenceCode ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Kode Presensi'),
        content: TextField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Kode Presensi Baru',
            hintText: 'Contoh: PRES-KESENIAN-XYZ',
            prefixIcon: Icon(Icons.pin_rounded),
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
              final newCode = codeController.text.trim();
              if (newCode.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kode presensi tidak boleh kosong.')),
                );
                return;
              }

              Navigator.of(context).pop();
              final success = await Provider.of<EventProvider>(context, listen: false)
                  .updatePresenceCode(event.id, newCode);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kode presensi berhasil diperbarui!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildLpjBadge(String status, {String? note}) {
    Color bg;
    Color text;
    String label;
    IconData icon;

    switch (status) {
      case 'pending':
        bg = Colors.amber.shade50;
        text = Colors.amber.shade900;
        label = 'Menunggu Verifikasi MPM';
        icon = Icons.hourglass_empty_rounded;
        break;
      case 'approved':
        bg = Colors.green.shade50;
        text = Colors.green.shade900;
        label = 'LPJ Disetujui';
        icon = Icons.check_circle_outline_rounded;
        break;
      case 'rejected':
        bg = Colors.red.shade50;
        text = Colors.red.shade900;
        label = 'LPJ Ditolak';
        icon = Icons.error_outline_rounded;
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade700;
        label = 'Belum Mengajukan LPJ';
        icon = Icons.description_outlined;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: text.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: text, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          if (status == 'rejected' && note != null && note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Alasan Ditolak: $note',
              style: TextStyle(color: text, fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventProv = Provider.of<EventProvider>(context);
    final myEvents = eventProv.events.where((e) {
      final matchesOrmawa = e.ormawaId == widget.ormawaId;
      final matchesSearch = e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesOrmawa && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kegiatan & LPJ'),
      ),
      body: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari kegiatan...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val);
              },
            ),
          ),

          // Events List
          Expanded(
            child: eventProv.isLoading && eventProv.events.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppTheme.primary,
                    child: myEvents.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 64.0),
                                child: Center(child: Text('Belum ada kegiatan.')),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: myEvents.length,
                            itemBuilder: (context, index) {
                              final event = myEvents[index];
                              final dateStr = DateFormat('dd MMMM yyyy').format(event.date);

                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header Info
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 50,
                                            width: 50,
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryLight,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Icon(Icons.event_available_outlined, color: AppTheme.primary),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  event.title,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '$dateStr • ${event.location}',
                                                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 24),

                                      // Presence Code Section
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.pin_rounded, color: AppTheme.primary, size: 16),
                                              const SizedBox(width: 4),
                                              const Text('Kode Presensi: ', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                                              Text(
                                                event.presenceCode ?? '-',
                                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 13),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.primary),
                                                onPressed: () => _showEditPresenceCodeDialog(event),
                                                tooltip: 'Ubah Kode Presensi',
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.analytics_outlined, size: 18, color: AppTheme.primary),
                                                onPressed: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) => PresenceReportScreen(event: event),
                                                    ),
                                                  );
                                                },
                                                tooltip: 'Laporan Kehadiran',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // LPJ Status Badge
                                      _buildLpjBadge(event.lpjStatus, note: event.lpjNote),
                                      const SizedBox(height: 16),

                                      // Action Buttons
                                      Row(
                                        children: [
                                          if (event.lpjStatus == 'none' || event.lpjStatus == 'rejected')
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppTheme.primary,
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                ),
                                                onPressed: () => _pickAndUploadLpj(event.id),
                                                icon: const Icon(Icons.upload_file_rounded, color: Colors.white, size: 18),
                                                label: const Text('Unggah Dokumen LPJ (PDF)', style: TextStyle(color: Colors.white, fontSize: 12)),
                                              ),
                                            ),
                                          if (event.lpjStatus == 'pending' || event.lpjStatus == 'approved') ...[
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                                  side: const BorderSide(color: AppTheme.primary),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                ),
                                                onPressed: () async {
                                                  if (event.lpjFile != null) {
                                                    final url = Uri.parse(event.lpjFile!);
                                                    if (await canLaunchUrl(url)) {
                                                      await launchUrl(url, mode: LaunchMode.externalApplication);
                                                    }
                                                  }
                                                },
                                                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                                                label: const Text('Lihat LPJ Terunggah', style: TextStyle(fontSize: 12)),
                                              ),
                                            ),
                                            if (event.lpjStatus == 'pending') ...[
                                              const SizedBox(width: 12),
                                              IconButton(
                                                icon: const Icon(Icons.upload_file_rounded, color: AppTheme.primary),
                                                onPressed: () => _pickAndUploadLpj(event.id),
                                                tooltip: 'Unggah Ulang LPJ',
                                              ),
                                            ],
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreateEventScreen(ormawaId: widget.ormawaId),
            ),
          );
        },
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
