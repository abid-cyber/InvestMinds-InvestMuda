import 'package:flutter/material.dart';
import 'package:investmuda/core/api_service.dart';
import 'package:investmuda/core/app_theme.dart';
import 'package:investmuda/features/auth/login_screen.dart';
import 'package:investmuda/features/fintech/fintech_connection_screen.dart';
import 'package:investmuda/features/gamification/gamification_screen.dart';
import 'package:investmuda/features/investment/target_screen.dart';
import 'package:investmuda/features/risk_profile/risk_profiling_screen.dart';
import 'package:investmuda/features/roundup/roundup_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  String _name = '';
  String _email = '';
  String? _phoneNumber;
  String? _profilePhoto;
  String _riskCategory = 'Belum Ditentukan';
  int _roundupMultiple = 1000;
  bool _isRoundUpActive = true;
  int _connectedCount = 0;
  int _level = 1;
  int _xp = 0;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getProfile();
      final data = response['data'] as Map<String, dynamic>?;
      final user = data?['user'] as Map<String, dynamic>? ?? {};

      if (!mounted) return;

      final riskProfile = user['risk_profile'] as Map<String, dynamic>?;
      final connectedAccounts = (user['connected_accounts'] as List<dynamic>? ?? []);

      setState(() {
        _name = user['name']?.toString() ?? '';
        _email = user['email']?.toString() ?? '';
        _phoneNumber = user['phone_number']?.toString();
        _profilePhoto = user['profile_photo']?.toString();
        _riskCategory = riskProfile?['category']?.toString() ?? 'Belum Ditentukan';
        _roundupMultiple = int.tryParse(user['roundup_multiple']?.toString() ?? '') ?? 1000;
        _isRoundUpActive = user['is_roundup_active'] == true || user['is_roundup_active'] == 1 || user['is_roundup_active'] == null;
        _connectedCount = connectedAccounts.length;
        _level = (user['level'] as num?)?.toInt() ?? 1;
        _xp = (user['current_xp'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppTheme.borderRadiusLg),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primaryDark),
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari akun InvestMuda Anda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final nav = Navigator.of(context);
    try {
      await _apiService.logout();
    } catch (_) {}

    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: AppTheme.primaryDark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
            tooltip: 'Refresh',
            onPressed: _fetchProfile,
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoading()
          : _errorMessage != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppTheme.primary),
          const SizedBox(height: 16),
          Text(
            'Memuat profil pengguna...',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56, color: AppTheme.error),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Profil',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchProfile,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final formattedMultiple = 'Rp${_roundupMultiple.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

    return RefreshIndicator(
      onRefresh: _fetchProfile,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildUserAvatarHeader(),

            const SizedBox(height: 28),

            _buildMenuSection(
              title: 'Informasi & Pengaturan Akun',
              items: [
                _ProfileMenuItem(
                  icon: Icons.psychology_rounded,
                  title: 'Status Profil Risiko',
                  subtitle: _riskCategory,
                  color: const Color(0xFFFB8C00),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RiskProfilingScreen()),
                    );
                    _fetchProfile();
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.link_rounded,
                  title: 'Akun Fintech Terhubung',
                  subtitle: _connectedCount > 0
                      ? '$_connectedCount Akun Terhubung'
                      : 'GoPay, OVO, DANA, Livin\'',
                  color: const Color(0xFF00AED6),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FintechConnectionScreen()),
                    );
                    _fetchProfile();
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.savings_rounded,
                  title: 'Pengaturan Auto Round-Up',
                  subtitle: _isRoundUpActive
                      ? 'Aktif • Pembulatan $formattedMultiple'
                      : 'Non-Aktif • Mode Nabung Manual',
                  color: _isRoundUpActive ? AppTheme.primaryLight : Colors.orange.shade800,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RoundUpSettingsScreen(
                          currentMultiple: _roundupMultiple,
                          initialIsActive: _isRoundUpActive,
                        ),
                      ),
                    );
                    _fetchProfile();
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.flag_rounded,
                  title: 'Target Impian Investasi',
                  subtitle: 'Atur target finansial Anda',
                  color: AppTheme.primary,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TargetScreen()),
                    );
                    _fetchProfile();
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.emoji_events_rounded,
                  title: 'Level & Pencapaian',
                  subtitle: 'Level $_level • $_xp XP',
                  color: const Color(0xFFD4AF37),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GamificationScreen()),
                    );
                    _fetchProfile();
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: _handleLogout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error.withValues(alpha: 0.1),
                foregroundColor: AppTheme.error,
                elevation: 0,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: AppTheme.borderRadiusLg,
                  side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Keluar Akun (Logout)',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Mendukung Inklusi Keuangan Bank Indonesia (BI) • Mitra Investasi Terdaftar & Diawasi oleh OJK',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildUserAvatarHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.borderRadiusXl,
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Colors.white,
              backgroundImage: _profilePhoto != null && _profilePhoto!.isNotEmpty
                  ? NetworkImage(_profilePhoto!)
                  : null,
              child: _profilePhoto == null || _profilePhoto!.isEmpty
                  ? const Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: AppTheme.primary,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            _name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),

          Text(
            _email,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),

          if (_phoneNumber != null && _phoneNumber!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _phoneNumber!,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              borderRadius: AppTheme.borderRadiusSm,
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.shield_rounded, size: 14, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Profil Risiko: $_riskCategory',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection({
    required String title,
    required List<_ProfileMenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppTheme.borderRadiusLg,
            border: Border.all(color: const Color(0xFFF0F0F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;

              return Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.1),
                        borderRadius: AppTheme.borderRadiusSm,
                      ),
                      child: Icon(item.icon, color: item.color, size: 20),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    subtitle: Text(
                      item.subtitle,
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Color(0xFFBDBDBD),
                    ),
                    onTap: item.onTap,
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: 60,
                      color: Colors.grey.withValues(alpha: 0.12),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}