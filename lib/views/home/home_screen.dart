import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ormawa_provider.dart';
import '../../providers/event_provider.dart';
import '../../data/models/event_model.dart';
import '../../data/models/announcement_model.dart';
import '../ormawa/ormawa_detail_screen.dart';
import '../event/event_detail_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../admin/verify_members_screen.dart';
import '../admin/create_announcement_screen.dart';
import '../admin/presence_report_screen.dart';
import '../admin/audit_lpj_screen.dart';
import '../admin/audit_points_screen.dart';
import '../admin/audit_document_screen.dart';
import '../admin/broadcast_management_screen.dart';
import '../admin/manage_members_screen.dart';
import '../admin/recruitment_management_screen.dart';
import '../admin/manage_finance_screen.dart';
import '../admin/manage_events_screen.dart';
import '../admin/manage_ormawa_screen.dart';
import '../admin/manage_user_screen.dart';
import '../auth/login_screen.dart';
import '../student/election_list_screen.dart';
import '../student/document_list_screen.dart';
import '../student/points_claim_list_screen.dart';
import '../student/my_organizations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int? _adminOrmawaId;
  String _adminOrmawaName = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    final ormawaProv = Provider.of<OrmawaProvider>(context, listen: false);
    final eventProv = Provider.of<EventProvider>(context, listen: false);
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    
    await Future.wait([
      ormawaProv.fetchOrmawas(),
      eventProv.fetchEvents(),
      eventProv.fetchAnnouncements(),
    ]);

    final user = authProv.user;
    final ormawas = ormawaProv.ormawas;
    if (user != null && user.isPengurus) {
      if (user.ormawaId != null) {
        setState(() {
          _adminOrmawaId = user.ormawaId;
          final match = ormawas.firstWhere((o) => o.id == _adminOrmawaId, 
              orElse: () => ormawas.isNotEmpty ? ormawas.first : ormawas.first);
          _adminOrmawaName = match.name;
        });
      } else if (ormawas.isNotEmpty) {
        setState(() {
          _adminOrmawaId = ormawas.first.id;
          _adminOrmawaName = ormawas.first.name;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final isStudent = user != null && user.role == 'student';

    final List<Widget> pages = [];
    final List<BottomNavigationBarItem> navItems = [];

    // 1. Beranda Dashboard
    pages.add(_buildDashboardTab());
    navItems.add(const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard_outlined),
      activeIcon: Icon(Icons.dashboard_rounded),
      label: 'Beranda',
    ));

    // 2. Ormawa (Student Only)
    if (isStudent) {
      pages.add(_buildOrmawaTab());
      navItems.add(const BottomNavigationBarItem(
        icon: Icon(Icons.people_outline),
        activeIcon: Icon(Icons.people_rounded),
        label: 'Ormawa',
      ));
    }

    // 3. Profil
    pages.add(_buildProfileTab(context));
    navItems.add(const BottomNavigationBarItem(
      icon: Icon(Icons.person_outline),
      activeIcon: Icon(Icons.person_rounded),
      label: 'Profil',
    ));

    int safeIndex = _currentIndex;
    if (safeIndex >= pages.length) {
      safeIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.waves_rounded, color: AppTheme.primary, size: 28),
            const SizedBox(width: 8),
            Text(
              'ORMAWAVE',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppTheme.primary,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshData,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[safeIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: safeIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: AppTheme.textMuted,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            backgroundColor: Colors.white,
            elevation: 8,
            type: BottomNavigationBarType.fixed,
            items: navItems,
          ),
        ),
      ),
    );
  }

  // TAB 1: DASHBOARD
  Widget _buildDashboardTab() {
    final user = Provider.of<AuthProvider>(context).user;

    if (user?.isSuperAdmin == true) {
      return _buildSuperAdminDashboard();
    } else if (user?.isMpm == true) {
      return _buildMpmDashboard();
    } else if (user?.isPengurus == true) {
      return _buildOrmawaAdminDashboard();
    } else {
      return _buildStudentDashboard();
    }
  }

  Widget _buildStudentDashboard() {
    final eventProv = Provider.of<EventProvider>(context);
    final user = Provider.of<AuthProvider>(context).user;

    if (eventProv.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcoming card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${user?.name ?? 'Mahasiswa'}! 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user?.isPengurus == true 
                              ? 'Akses menu pengurus langsung di Beranda atau Profile.'
                              : 'Selamat datang di ORMAWAVE. Temukan kegiatan & organisasi menarik hari ini!',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildQuickMenu(context),
            const SizedBox(height: 28),

            // ANNOUNCEMENTS SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pengumuman Terbaru 📢',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            eventProv.announcements.isEmpty
                ? _buildEmptyState('Belum ada pengumuman terbaru')
                : SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: eventProv.announcements.length,
                      itemBuilder: (context, index) {
                        final announcement = eventProv.announcements[index];
                        return _buildAnnouncementCard(announcement);
                      },
                    ),
                  ),
            const SizedBox(height: 28),

            // EVENTS SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kegiatan Mendatang 📅',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            eventProv.events.isEmpty
                ? _buildEmptyState('Tidak ada kegiatan dalam waktu dekat')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: eventProv.events.length,
                    itemBuilder: (context, index) {
                      final event = eventProv.events[index];
                      return _buildEventCard(event);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrmawaAdminDashboard() {
    final user = Provider.of<AuthProvider>(context).user;
    final ormawas = Provider.of<OrmawaProvider>(context).ormawas;
    final eventProv = Provider.of<EventProvider>(context);

    // Filter events organized by this ormawa
    final myEvents = eventProv.events.where((e) => e.ormawaId == _adminOrmawaId).toList();

    if (eventProv.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mengelola Organisasi:',
                    style: TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _adminOrmawaName.isNotEmpty ? _adminOrmawaName : 'Pilih Organisasi',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Simulated Ormawa Switcher (for testing convenience, restricted to Super Admin)
                      if (user != null && user.isSuperAdmin && ormawas.length > 1)
                        PopupMenuButton<int>(
                          icon: const Icon(Icons.swap_horiz_rounded, color: AppTheme.primary),
                          tooltip: 'Ganti Ormawa Simulasi',
                          onSelected: (id) {
                            setState(() {
                              _adminOrmawaId = id;
                              _adminOrmawaName = ormawas.firstWhere((o) => o.id == id).name;
                            });
                          },
                          itemBuilder: (context) => ormawas
                              .map((o) => PopupMenuItem(
                                    value: o.id,
                                    child: Text(o.name),
                                  ))
                              .toList(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text(
              'Manajemen Organisasi 🛠️',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),

            // Menu Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.95,
              children: [
                _buildMenuCard(
                  context,
                  title: 'Kelola\nAnggota',
                  subtitle: 'Manajemen anggota',
                  icon: Icons.assignment_ind_outlined,
                  color: Colors.purple,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ManageMembersScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kelola\nRekrutmen',
                  subtitle: 'Buka pendaftaran & OR',
                  icon: Icons.assignment_outlined,
                  color: Colors.pink,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RecruitmentManagementScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Verifikasi\nAnggota',
                  subtitle: 'Pendaftar baru',
                  icon: Icons.people_outline_rounded,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VerifyMembersScreen(ormawaId: _adminOrmawaId!),
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kelola\nKegiatan',
                  subtitle: 'Kelola & unggah LPJ',
                  icon: Icons.event_available_outlined,
                  color: Colors.teal,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ManageEventsScreen(ormawaId: _adminOrmawaId!),
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Buat\nPengumuman',
                  subtitle: 'Publikasi info',
                  icon: Icons.announcement_outlined,
                  color: Colors.orange,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreateAnnouncementScreen(ormawaId: _adminOrmawaId!),
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Laporan\nKeuangan',
                  subtitle: 'Kelola kas organisasi',
                  icon: Icons.account_balance_wallet_outlined,
                  color: Colors.indigo,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ManageFinanceScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Event reports list
            Text(
              'Laporan Kehadiran Kegiatan 📊',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            myEvents.isEmpty
                ? _buildEmptyState('Belum ada kegiatan yang diselenggarakan')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myEvents.length,
                    itemBuilder: (context, index) {
                      final event = myEvents[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.insert_chart_outlined_rounded, color: AppTheme.primary),
                          title: Text(
                            event.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Kode Presensi: ${event.presenceCode ?? "-"}',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PresenceReportScreen(event: event),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMpmDashboard() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.waveGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, MPM Polbeng! 👋',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Gunakan menu di bawah ini untuk memantau, memeriksa, dan mengaudit kegiatan ormawa.',
                    style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text(
              'Layanan Audit MPM ⚖️',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),

            // Audit actions grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildMenuCard(
                  context,
                  title: 'Audit\nLPJ',
                  subtitle: 'Periksa laporan',
                  icon: Icons.assignment_turned_in_rounded,
                  color: Colors.teal,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuditLpjScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Audit\nPoin',
                  subtitle: 'Sertifikat mahasiswa',
                  icon: Icons.stars_rounded,
                  color: Colors.purple,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuditPointsScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Audit\nE-Surat',
                  subtitle: 'Surat keterangan',
                  icon: Icons.description_rounded,
                  color: Colors.amber.shade700,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuditDocumentScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kirim\nBroadcast',
                  subtitle: 'Pengumuman massal',
                  icon: Icons.campaign_rounded,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BroadcastManagementScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuperAdminDashboard() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade900,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Panel Super Admin 🛡️',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Akses kontrol penuh konfigurasi Ormawave Polbeng.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text(
              'Layanan Super Admin ⚙️',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),

            // Admin actions grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _buildMenuCard(
                  context,
                  title: 'Audit\nLPJ',
                  subtitle: 'Periksa laporan',
                  icon: Icons.assignment_turned_in_rounded,
                  color: Colors.purple,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuditLpjScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Audit\nPoin',
                  subtitle: 'Sertifikat mahasiswa',
                  icon: Icons.stars_rounded,
                  color: Colors.amber.shade800,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuditPointsScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kirim\nBroadcast',
                  subtitle: 'Pengumuman umum',
                  icon: Icons.campaign_rounded,
                  color: Colors.orange,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BroadcastManagementScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kelola\nOrmawa',
                  subtitle: 'Daftar organisasi',
                  icon: Icons.business_rounded,
                  color: Colors.teal,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ManageOrmawaScreen()),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  title: 'Kelola\nUser',
                  subtitle: 'Manajemen anggota',
                  icon: Icons.people_rounded,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ManageUserScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      height: 1.2,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Layanan Mahasiswa 🚀',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.85,
          children: [
            _buildQuickMenuItem(
              context,
              icon: Icons.how_to_vote_rounded,
              color: Colors.blue.shade600,
              label: 'E-Voting',
              screen: const ElectionListScreen(),
            ),
            _buildQuickMenuItem(
              context,
              icon: Icons.description_rounded,
              color: Colors.amber.shade700,
              label: 'E-Surat',
              screen: const DocumentListScreen(),
            ),
            _buildQuickMenuItem(
              context,
              icon: Icons.stars_rounded,
              color: Colors.purple.shade600,
              label: 'Poin',
              screen: const PointsClaimListScreen(),
            ),
            _buildQuickMenuItem(
              context,
              icon: Icons.business_center_rounded,
              color: Colors.teal.shade600,
              label: 'Organisasi',
              screen: const MyOrganizationsScreen(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickMenuItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required Widget screen,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(AnnouncementModel announcement) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16, bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  announcement.ormawaName.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                DateFormat('dd MMM').format(announcement.createdAt),
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            announcement.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              announcement.content,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster placeholder or image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 8,
                child: event.poster != null
                    ? Image.network(
                        event.poster!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildEventPosterPlaceholder(event),
                      )
                    : _buildEventPosterPlaceholder(event),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      event.ormawaName,
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(event.date),
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        event.location,
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventPosterPlaceholder(EventModel event) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.waveGradient,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_note_rounded, color: Colors.white, size: 48),
            const SizedBox(height: 8),
            Text(
              event.title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // TAB 2: ORMAWA LIST
  Widget _buildOrmawaTab() {
    final ormawaProv = Provider.of<OrmawaProvider>(context);

    if (ormawaProv.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    return RefreshIndicator(
      onRefresh: ormawaProv.fetchOrmawas,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: ormawaProv.ormawas.length,
        itemBuilder: (context, index) {
          final ormawa = ormawaProv.ormawas[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ormawa.logo != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          ormawa.logo!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.group_work_rounded, color: AppTheme.primary),
                        ),
                      )
                    : const Icon(Icons.group_work_rounded, color: AppTheme.primary, size: 28),
              ),
              title: Text(
                ormawa.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  ormawa.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => OrmawaDetailScreen(ormawaId: ormawa.id)),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // TAB 3: PROFILE
  Widget _buildProfileTab(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Profile Picture placeholder
          CircleAvatar(
            radius: 54,
            backgroundColor: AppTheme.primaryLight,
            child: Text(
              user?.name.substring(0, 1).toUpperCase() ?? 'U',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? 'Nama Pengguna',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? 'email@kampus.ac.id',
            style: const TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 24),

          // User Info Box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildProfileInfoRow(Icons.badge_outlined, 'NIM', user?.nim ?? '-'),
                  const Divider(color: AppTheme.borderLight, height: 24),
                  _buildProfileInfoRow(Icons.phone_outlined, 'No. Telepon', user?.phone ?? '-'),
                  const Divider(color: AppTheme.borderLight, height: 24),
                  _buildProfileInfoRow(
                    Icons.admin_panel_settings_outlined,
                    'Tipe Akun',
                    user?.isSuperAdmin == true
                        ? 'Super Admin'
                        : user?.isMpm == true
                            ? 'MPM Polbeng'
                            : user?.isPengurus == true
                                ? 'Pengurus Organisasi'
                                : 'Mahasiswa',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ADMIN/ORGANIZER PANEL SHORTCUT
          if (user?.isPengurus == true) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.waveGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Colors.white, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Panel Pengurus Ormawa',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kelola pendaftaran anggota, buat kegiatan baru, posting pengumuman, dan buat kode presensi digital.',
                    style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primary,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                    child: const Text('Buka Dashboard Pengurus'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Logout Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accent,
              side: const BorderSide(color: AppTheme.accent),
            ),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar Akun'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppTheme.textMuted, size: 36),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
