import 'package:flutter/material.dart';
import 'package:investmuda/core/api_service.dart';
import 'package:investmuda/core/app_theme.dart';

class FintechConnectionScreen extends StatefulWidget {
  const FintechConnectionScreen({super.key});

  @override
  State<FintechConnectionScreen> createState() =>
      _FintechConnectionScreenState();
}

class _FintechConnectionScreenState extends State<FintechConnectionScreen> {
  final _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _partners = [];

  @override
  void initState() {
    super.initState();
    _fetchPartners();
  }

  Future<void> _fetchPartners() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getFintechPartners();
      final data = response['data'] as Map<String, dynamic>?;
      final partners = data?['fintech_partners'] as List<dynamic>? ?? [];

      if (!mounted) return;

      setState(() {
        _partners = partners.cast<Map<String, dynamic>>();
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

  void _showConnectBottomSheet(Map<String, dynamic> partner) {
    final partnerId = partner['id'] as int;
    final partnerName = partner['fintech_name'] as String;
    final accountNameController =
        TextEditingController(text: 'Akun $partnerName Utama');
    bool isConnecting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getFintechIcon(partnerName),
                      size: 40,
                      color: _getFintechColor(partnerName),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Hubungkan $partnerName',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: AppTheme.borderRadiusMd,
                      border: Border.all(color: const Color(0xFFE3F2FD)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppTheme.primary,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Apakah Anda mengizinkan InvestMuda mengakses transaksi Anda?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryDark,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Dengan menyetujui, InvestMuda akan menghubungkan akun $partnerName Anda untuk mempermudah investasi mikro otomatis.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: accountNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Akun / ID Fintech',
                      hintText: 'Contoh: 08123456789',
                      prefixIcon: Icon(Icons.account_box_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            onPressed: isConnecting
                                ? null
                                : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCFD8DC)),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppTheme.borderRadiusMd,
                              ),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isConnecting
                                ? null
                                : () async {
                                    final accName =
                                        accountNameController.text.trim();
                                    if (accName.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                              'Nama akun tidak boleh kosong'),
                                          backgroundColor: AppTheme.error,
                                        ),
                                      );
                                      return;
                                    }

                                    setBottomSheetState(() {
                                      isConnecting = true;
                                    });

                                    final navigator = Navigator.of(ctx);
                                    final messenger =
                                        ScaffoldMessenger.of(context);

                                    try {
                                      await _apiService.connectFintechAccount(
                                        fintechPartnerId: partnerId,
                                        accountName: accName,
                                      );

                                      if (!mounted) return;

                                      navigator.pop();

                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                              'Akun Berhasil Terhubung'),
                                          backgroundColor: AppTheme.success,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                AppTheme.borderRadiusMd,
                                          ),
                                        ),
                                      );

                                      _fetchPartners();
                                    } catch (e) {
                                      if (!mounted) return;
                                      setBottomSheetState(() {
                                        isConnecting = false;
                                      });
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(e.toString()),
                                          backgroundColor: AppTheme.error,
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppTheme.borderRadiusMd,
                              ),
                            ),
                            child: isConnecting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Setuju'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  IconData _getFintechIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('gopay')) return Icons.account_balance_wallet_rounded;
    if (lower.contains('ovo')) return Icons.account_balance_wallet_outlined;
    if (lower.contains('dana')) return Icons.account_balance_rounded;
    if (lower.contains('livin') || lower.contains('mandiri')) {
      return Icons.food_bank_rounded;
    }
    return Icons.payments_rounded;
  }

  Color _getFintechColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('gopay')) return const Color(0xFF00AED6);
    if (lower.contains('ovo')) return const Color(0xFF4C2A86);
    if (lower.contains('dana')) return const Color(0xFF118EEA);
    if (lower.contains('livin') || lower.contains('mandiri')) {
      return const Color(0xFF003D79);
    }
    return AppTheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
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
          CircularProgressIndicator(color: AppTheme.primary),
          const SizedBox(height: 16),
          Text(
            'Memuat fintech partner...',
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
            Icon(Icons.wifi_off_rounded, size: 56, color: AppTheme.error),
            const SizedBox(height: 16),
            Text(
              'Gagal Memuat Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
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
              onPressed: _fetchPartners,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        _buildHeader(),

        Expanded(
          child: RefreshIndicator(
            onRefresh: _fetchPartners,
            color: AppTheme.primary,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: _partners.length,
              itemBuilder: (context, index) {
                return _buildPartnerCard(_partners[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: AppTheme.borderRadiusSm,
                      ),
                      child: const Icon(Icons.link_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Integrasi Fintech',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Hubungkan E-Wallet & Bank untuk kemudahan transaksi',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerCard(Map<String, dynamic> partner) {
    final isConnected = partner['is_connected'] == true;
    final partnerName = partner['fintech_name'] as String? ?? '';
    final connectedAccount =
        partner['connected_account'] as Map<String, dynamic>?;
    final accountName = connectedAccount?['account_name'] as String?;
    final brandColor = _getFintechColor(partnerName);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.borderRadiusLg,
        border: Border.all(
          color: isConnected
              ? AppTheme.success.withValues(alpha: 0.4)
              : const Color(0xFFF0F0F0),
          width: isConnected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: brandColor.withValues(alpha: 0.1),
            borderRadius: AppTheme.borderRadiusMd,
          ),
          child: Icon(
            _getFintechIcon(partnerName),
            color: brandColor,
            size: 26,
          ),
        ),
        title: Text(
          partnerName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryDark,
          ),
        ),
        subtitle: isConnected
            ? Text(
                accountName != null ? 'Akun: $accountName' : 'Terhubung',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.success,
                  fontWeight: FontWeight.w500,
                ),
              )
            : Text(
                'Belum Terhubung',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
        trailing: isConnected
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  borderRadius: AppTheme.borderRadiusSm,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.success,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Terhubung',
                      style: TextStyle(
                        color: AppTheme.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            : ElevatedButton(
                onPressed: () => _showConnectBottomSheet(partner),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTheme.borderRadiusSm,
                  ),
                ),
                child: const Text(
                  'Hubungkan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
      ),
    );
  }
}