import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/ormawa_provider.dart';
import '../../providers/ormawa_finance_provider.dart';

class OrmawaDetailScreen extends StatefulWidget {
  final int ormawaId;

  const OrmawaDetailScreen({super.key, required this.ormawaId});

  @override
  State<OrmawaDetailScreen> createState() => _OrmawaDetailScreenState();
}

class _OrmawaDetailScreenState extends State<OrmawaDetailScreen> {
  String _activeTab = 'about';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrmawaProvider>(context, listen: false).fetchOrmawaDetails(widget.ormawaId);
    });
  }

  void _registerAsMember() async {
    final provider = Provider.of<OrmawaProvider>(context, listen: false);
    final success = await provider.registerAsMember(widget.ormawaId);
    if (!mounted) return;
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran berhasil diajukan! Menunggu verifikasi pengurus.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal mendaftarkan keanggotaan.'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrmawaProvider>(context);
    final ormawa = provider.selectedOrmawa;

    return Scaffold(
      appBar: AppBar(
        title: Text(ormawa?.name ?? 'Detail Organisasi'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : ormawa == null
              ? const Center(child: Text('Organisasi tidak ditemukan'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo & Name card
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryLight,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 15,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ormawa.logo != null
                                  ? ClipOval(
                                      child: Image.network(
                                        ormawa.logo!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.group_work_rounded, color: AppTheme.primary, size: 50),
                                      ),
                                    )
                                  : const Icon(Icons.group_work_rounded, color: AppTheme.primary, size: 50),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              ormawa.name,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Segmented / Tab Choice Chips
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Profil Organisasi'),
                              selected: _activeTab == 'about',
                              onSelected: (val) {
                                if (val) setState(() => _activeTab = 'about');
                              },
                            ),
                            ChoiceChip(
                              label: const Text('Transparansi Keuangan'),
                              selected: _activeTab == 'finance',
                              onSelected: (val) {
                                if (val) {
                                  setState(() => _activeTab = 'finance');
                                  Provider.of<OrmawaFinanceProvider>(context, listen: false)
                                      .fetchStudentTransactions(widget.ormawaId);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (_activeTab == 'about') ...[
                        // Deskripsi
                        _buildSectionTitle('Tentang Organisasi'),
                        Text(
                          ormawa.description,
                          style: const TextStyle(fontSize: 15, height: 1.6, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 24),

                        // Visi & Misi
                        _buildSectionTitle('Visi'),
                        Text(
                          ormawa.vision,
                          style: const TextStyle(fontSize: 15, height: 1.6, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionTitle('Misi'),
                        Text(
                          ormawa.mission,
                          style: const TextStyle(fontSize: 15, height: 1.6, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 24),

                        // Struktur Organisasi
                        if (ormawa.structure != null && ormawa.structure!.isNotEmpty) ...[
                          _buildSectionTitle('Struktur Kepengurusan'),
                          Text(
                            ormawa.structure!,
                            style: const TextStyle(fontSize: 15, height: 1.6, color: AppTheme.textDark),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Kontak
                        _buildSectionTitle('Kontak Hubung'),
                        Row(
                          children: [
                            const Icon(Icons.contact_mail_outlined, color: AppTheme.textMuted, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              ormawa.contact,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),

                        // Registration action status
                        _buildRegistrationWidget(ormawa.memberStatus),
                      ] else ...[
                        _buildFinanceContent(ormawa.id),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildFinanceContent(int ormawaId) {
    final provider = Provider.of<OrmawaFinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    if (provider.isLoading && provider.transactions.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(32.0),
        child: CircularProgressIndicator(color: AppTheme.primary),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Balance card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Saldo Kas Organisasi:', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                currencyFormat.format(provider.balance),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary),
              ),
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Pemasukan:', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(
                          currencyFormat.format(provider.totalDebit),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Pengeluaran:', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(
                          currencyFormat.format(provider.totalCredit),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Riwayat Arus Kas 📊',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary),
        ),
        const SizedBox(height: 12),
        provider.transactions.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Text('Belum ada riwayat transaksi kas.'),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.transactions.length,
                itemBuilder: (context, index) {
                  final t = provider.transactions[index];
                  final isDebit = t['type'] == 'debit';
                  final amount = t['amount'] ?? 0;
                  final date = DateFormat('dd MMM yyyy').format(DateTime.parse(t['transaction_date']));

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        isDebit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                        color: isDebit ? Colors.green : Colors.red,
                        size: 20,
                      ),
                      title: Text(t['description'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(date, style: const TextStyle(fontSize: 11)),
                          if (t['receipt_url'] != null) ...[
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () => _showReceiptViewer(t['receipt_url']),
                              child: const Text(
                                'Lihat kuitansi 📄',
                                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: Text(
                        '${isDebit ? "+" : "-"} ${currencyFormat.format(amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDebit ? Colors.green.shade700 : Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  void _showReceiptViewer(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Bukti Kuitansi / Nota', style: TextStyle(fontSize: 16)),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Container(
              constraints: const BoxConstraints(maxHeight: 400),
              padding: const EdgeInsets.all(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Text('Gagal memuat bukti kuitansi.'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildRegistrationWidget(String? status) {
    if (status == 'approved') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text(
              'Anda adalah Anggota Resmi Organisasi ini',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (status == 'pending') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text(
              'Pendaftaran Anda Sedang Diverifikasi',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      );
    }

    // Default: not registered or rejected
    final provider = Provider.of<OrmawaProvider>(context, listen: false);
    final ormawa = provider.selectedOrmawa;
    final recruitmentOpen = ormawa?.recruitmentOpen ?? false;
    final recruitmentDesc = ormawa?.recruitmentDescription ?? 'Kami sedang membuka pendaftaran untuk anggota baru!';

    if (!recruitmentOpen) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'Pendaftaran Ditutup 🔒',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Saat ini pendaftaran anggota baru sedang ditutup.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status == 'rejected') ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accent),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline_rounded, color: AppTheme.accent),
                SizedBox(width: 8),
                Text(
                  'Pendaftaran Sebelumnya Ditolak. Anda dapat mendaftar lagi.',
                  style: TextStyle(color: AppTheme.accent, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade300, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.campaign_rounded, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Informasi Pendaftaran 📢',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                recruitmentDesc,
                style: TextStyle(color: Colors.amber.shade900, fontSize: 13, height: 1.5),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: _registerAsMember,
          icon: const Icon(Icons.app_registration_rounded),
          label: const Text('Daftar Sebagai Anggota'),
        ),
      ],
    );
  }
}
