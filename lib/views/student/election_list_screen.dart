import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';
import 'election_detail_screen.dart';

class ElectionListScreen extends StatefulWidget {
  const ElectionListScreen({super.key});

  @override
  State<ElectionListScreen> createState() => _ElectionListScreenState();
}

class _ElectionListScreenState extends State<ElectionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchElections();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Voting Pemilu'),
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.elections.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (provider.error != null && provider.elections.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.accent, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.fetchElections(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.elections.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.how_to_vote_outlined, size: 64, color: AppTheme.textMuted),
                  SizedBox(height: 16),
                  Text('Belum ada pemilu tersedia saat ini.', style: TextStyle(color: AppTheme.textMuted)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchElections(),
            color: AppTheme.primary,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.elections.length,
              itemBuilder: (context, index) {
                final election = provider.elections[index];
                final start = DateTime.parse(election['start_date']);
                final end = DateTime.parse(election['end_date']);
                final format = DateFormat('dd MMM yyyy, HH:mm');
                final hasVoted = election['has_voted'] == true;
                
                Color statusColor = AppTheme.textMuted;
                String statusText = 'Tidak Aktif';
                if (election['status'] == 'active') {
                  statusColor = Colors.green;
                  statusText = 'Aktif';
                } else if (election['status'] == 'completed') {
                  statusColor = AppTheme.primary;
                  statusText = 'Selesai';
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 1.5,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ElectionDetailScreen(electionId: election['id']),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppTheme.primaryLight,
                                backgroundImage: election['ormawa']['logo'] != null
                                    ? NetworkImage(election['ormawa']['logo'])
                                    : null,
                                child: election['ormawa']['logo'] == null
                                    ? Text(
                                        election['ormawa']['name'].substring(0, 1).toUpperCase(),
                                        style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      election['ormawa']['name'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      election['title'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: AppTheme.borderLight),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Mulai Pemilihan', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                  const SizedBox(height: 2),
                                  Text(format.format(start), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Batas Akhir', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                  const SizedBox(height: 2),
                                  Text(format.format(end), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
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
                              Row(
                                children: [
                                  Icon(
                                    hasVoted ? Icons.check_circle : Icons.radio_button_off,
                                    color: hasVoted ? Colors.green : AppTheme.textMuted,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    hasVoted ? 'Sudah Memilih' : 'Belum Memilih',
                                    style: TextStyle(
                                      color: hasVoted ? Colors.green : AppTheme.textMuted,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
