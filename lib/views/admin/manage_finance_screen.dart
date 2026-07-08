import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/ormawa_finance_provider.dart';

class ManageFinanceScreen extends StatefulWidget {
  const ManageFinanceScreen({super.key});

  @override
  State<ManageFinanceScreen> createState() => _ManageFinanceScreenState();
}

class _ManageFinanceScreenState extends State<ManageFinanceScreen> {
  final ImagePicker _picker = ImagePicker();
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrmawaFinanceProvider>(context, listen: false).fetchAdminTransactions();
    });
  }

  void _showTransactionDialog({dynamic transaction}) {
    final isEdit = transaction != null;
    final descController = TextEditingController(text: isEdit ? transaction['description'] : '');
    final amountController = TextEditingController(text: isEdit ? transaction['amount'].toString() : '');
    String type = isEdit ? transaction['type'] : 'debit';
    DateTime selectedDate = isEdit ? DateTime.parse(transaction['transaction_date']) : DateTime.now();
    File? selectedReceipt;

    showDialog(
      context: context,
      builder: (stateContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Ubah Transaksi Kas' : 'Catat Transaksi Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Selector (Debit vs Credit)
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Kas Masuk (Debit)')),
                        selected: type == 'debit',
                        selectedColor: Colors.green.shade100,
                        labelStyle: TextStyle(color: type == 'debit' ? Colors.green.shade900 : Colors.black),
                        onSelected: (val) {
                          if (val) setDialogState(() => type = 'debit');
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Kas Keluar (Kredit)')),
                        selected: type == 'credit',
                        selectedColor: Colors.red.shade100,
                        labelStyle: TextStyle(color: type == 'credit' ? Colors.red.shade900 : Colors.black),
                        onSelected: (val) {
                          if (val) setDialogState(() => type = 'credit');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan Transaksi',
                    prefixIcon: Icon(Icons.description_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Uang (Rp)',
                    prefixIcon: Icon(Icons.payments_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                // Date picker trigger
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Transaksi',
                      prefixIcon: Icon(Icons.calendar_month_rounded),
                    ),
                    child: Text(DateFormat('dd MMMM yyyy').format(selectedDate)),
                  ),
                ),
                const SizedBox(height: 20),
                // Receipt Upload Section
                const Text('Bukti Transaksi (Kuitansi / Nota):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() {
                        selectedReceipt = File(image.path);
                      });
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight, width: 1),
                    ),
                    child: selectedReceipt != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(selectedReceipt!, fit: BoxFit.cover),
                          )
                        : (isEdit && transaction['receipt_url'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(transaction['receipt_url'], fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded, color: AppTheme.primary, size: 28),
                                  SizedBox(height: 4),
                                  Text('Ketuk untuk unggah kuitansi', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                                ],
                              )),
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
                if (descController.text.trim().isEmpty || amountController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi.')),
                  );
                  return;
                }

                final amount = int.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jumlah uang tidak valid.')),
                  );
                  return;
                }

                Navigator.of(context).pop();
                final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
                bool success;
                if (isEdit) {
                  success = await Provider.of<OrmawaFinanceProvider>(context, listen: false).updateTransaction(
                    transaction['id'],
                    type,
                    amount,
                    descController.text.trim(),
                    dateStr,
                    receiptPath: selectedReceipt?.path,
                  );
                } else {
                  success = await Provider.of<OrmawaFinanceProvider>(context, listen: false).addTransaction(
                    type,
                    amount,
                    descController.text.trim(),
                    dateStr,
                    receiptPath: selectedReceipt?.path,
                  );
                }

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Transaksi berhasil diperbarui.' : 'Transaksi berhasil dicatat!')),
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

  Future<void> _confirmDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Kas'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan transaksi keuangan ini secara permanen?'),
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
      final success = await Provider.of<OrmawaFinanceProvider>(context, listen: false).deleteTransaction(id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil dihapus.')),
        );
      }
    }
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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrmawaFinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kas & Laporan Keuangan'),
      ),
      body: provider.isLoading && provider.transactions.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: () => provider.fetchAdminTransactions(type: _selectedFilter),
              child: Column(
                children: [
                  // Balance Sheet Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primary.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sisa Saldo Kas Aktif:',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          currencyFormat.format(provider.balance),
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 24, color: Colors.white24),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.arrow_downward_rounded, color: Colors.greenAccent, size: 16),
                                      SizedBox(width: 4),
                                      Text('Kas Masuk:', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currencyFormat.format(provider.totalDebit),
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 36, color: Colors.white24),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.arrow_upward_rounded, color: Colors.redAccent, size: 16),
                                      SizedBox(width: 4),
                                      Text('Kas Keluar:', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currencyFormat.format(provider.totalCredit),
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Filter Chips
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: _selectedFilter == 'all',
                          onSelected: (val) {
                            if (val) {
                              setState(() => _selectedFilter = 'all');
                              provider.fetchAdminTransactions(type: 'all');
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Kas Masuk'),
                          selected: _selectedFilter == 'debit',
                          onSelected: (val) {
                            if (val) {
                              setState(() => _selectedFilter = 'debit');
                              provider.fetchAdminTransactions(type: 'debit');
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Kas Keluar'),
                          selected: _selectedFilter == 'credit',
                          onSelected: (val) {
                            if (val) {
                              setState(() => _selectedFilter = 'credit');
                              provider.fetchAdminTransactions(type: 'credit');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Transactions List
                  Expanded(
                    child: provider.transactions.isEmpty
                        ? const Center(child: Text('Belum ada riwayat transaksi.'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: provider.transactions.length,
                            itemBuilder: (context, index) {
                              final t = provider.transactions[index];
                              final isDebit = t['type'] == 'debit';
                              final amount = t['amount'] ?? 0;
                              final date = DateFormat('dd MMM yyyy').format(DateTime.parse(t['transaction_date']));

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: isDebit ? Colors.green.shade50 : Colors.red.shade50,
                                    child: Icon(
                                      isDebit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                      color: isDebit ? Colors.green : Colors.red,
                                    ),
                                  ),
                                  title: Text(
                                    t['description'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                                      if (t['receipt_url'] != null) ...[
                                        const SizedBox(height: 6),
                                        GestureDetector(
                                          onTap: () => _showReceiptViewer(t['receipt_url']),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.receipt_long_rounded, size: 14, color: AppTheme.primary.withOpacity(0.8)),
                                              const SizedBox(width: 4),
                                              Text('Lihat kuitansi', style: TextStyle(fontSize: 11, color: AppTheme.primary.withOpacity(0.8), fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${isDebit ? "+" : "-"} ${currencyFormat.format(amount)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDebit ? Colors.green.shade700 : Colors.red.shade700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppTheme.textMuted),
                                        onSelected: (val) {
                                          if (val == 'edit') {
                                            _showTransactionDialog(transaction: t);
                                          } else if (val == 'delete') {
                                            _confirmDelete(t['id']);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                                          const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showTransactionDialog(),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
