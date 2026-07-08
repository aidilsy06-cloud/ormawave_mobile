import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';

class ElectionDetailScreen extends StatefulWidget {
  final int electionId;

  const ElectionDetailScreen({super.key, required this.electionId});

  @override
  State<ElectionDetailScreen> createState() => _ElectionDetailScreenState();
}

class _ElectionDetailScreenState extends State<ElectionDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchElectionDetails(widget.electionId);
    });
  }

  void _confirmVote(int candidateId, String candidateName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pilihan'),
        content: Text('Apakah Anda yakin ingin memberikan suara Anda kepada $candidateName? Pilihan ini tidak dapat diubah setelah dikirim.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () async {
              Navigator.pop(context);
              _submitVote(candidateId);
            },
            child: const Text('Ya, Pilih'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitVote(int candidateId) async {
    final provider = Provider.of<StudentProvider>(context, listen: false);
    final success = await provider.castVote(widget.electionId, candidateId);
    
    if (!mounted) return;
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Suara Anda berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal mengirim suara.'),
          backgroundColor: AppTheme.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemilu'),
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          final election = provider.selectedElection;

          if (provider.isLoading && election == null) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (election == null) {
            return const Center(child: Text('Data pemilu tidak ditemukan.'));
          }

          final candidates = election['candidates'] as List<dynamic>;
          final hasVoted = election['has_voted'] == true;
          final isCompleted = election['is_completed'] == true;
          final isActive = election['status'] == 'active' && !isCompleted;
          final totalVotes = election['total_votes'] as int? ?? 0;

          return RefreshIndicator(
            onRefresh: () => provider.fetchElectionDetails(widget.electionId),
            color: AppTheme.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Info
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          election['ormawa']['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          election['title'],
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          election['description'] ?? 'Tidak ada deskripsi.',
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 14, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Info message for user
                  if (hasVoted)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 24),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Anda telah menyalurkan hak suara Anda pada pemilihan ini.',
                              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Candidate list header
                  Text(
                    isCompleted ? 'Hasil Pemilihan Suara 📊' : 'Kandidat Calon Ketua 👤',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),

                  // Candidate listings
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: candidates.length,
                    itemBuilder: (context, index) {
                      final candidate = candidates[index];
                      final votesCount = candidate['votes_count'] as int? ?? 0;
                      final double percent = totalVotes > 0 ? (votesCount / totalVotes) : 0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 20),
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Candidate Number Circle
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      candidate['number'].toString(),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          candidate['name'],
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textDark),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              // Vision & Mission
                              const Text('Visi:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text(candidate['vision'] ?? '-', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                              const SizedBox(height: 12),
                              const Text('Misi:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text(candidate['mission'] ?? '-', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.3)),
                              const SizedBox(height: 16),

                              // If completed, show progress bar results
                              if (isCompleted) ...[
                                const Divider(color: AppTheme.borderLight),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$votesCount Suara',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primary),
                                    ),
                                    Text(
                                      '${(percent * 100).toStringAsFixed(1)}%',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: percent,
                                    minHeight: 12,
                                    backgroundColor: AppTheme.borderLight,
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                                  ),
                                ),
                              ],

                              // If active and user hasn't voted yet, show Vote button
                              if (isActive && !hasVoted) ...[
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    minimumSize: const Size.fromHeight(44),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () => _confirmVote(candidate['id'], candidate['name']),
                                  child: const Text('Pilih Kandidat Ini', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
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
