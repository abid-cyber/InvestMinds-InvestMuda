import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:investmuda/core/api_service.dart';
import 'package:investmuda/core/app_theme.dart';

class ProductsScreen extends StatefulWidget {
  final double walletBalance;

  const ProductsScreen({
    super.key,
    this.walletBalance = 0.0,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _products = [];
  late double _currentWalletBalance;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _currentWalletBalance = widget.walletBalance;
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 4));
    _fetchProductsAndWallet();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _fetchProductsAndWallet() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final productsRes = await _apiService.getInvestmentProducts();
      final dashboardRes = await _apiService.getDashboard();

      final prodData = productsRes['data'] as Map<String, dynamic>?;
      final prods = prodData?['products'] as List<dynamic>? ?? [];

      final dashData = dashboardRes['data'] as Map<String, dynamic>?;
      final wallet = dashData?['wallet'] as Map<String, dynamic>? ?? {};
      final balanceStr = wallet['balance']?.toString() ?? '0.00';

      if (!mounted) return;

      setState(() {
        _products = prods.cast<Map<String, dynamic>>();
        _currentWalletBalance = double.tryParse(balanceStr) ?? 0.0;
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

  void _showBuyBottomSheet(Map<String, dynamic> product) {
    final productId = product['id'] as int;
    final productName = product['product_name'] as String;
    final minInvestment = (product['minimum_investment'] as num).toDouble();
    final riskLevel = product['risk_level'] as String;

    final amountController =
        TextEditingController(text: minInvestment.toInt().toString());
    bool isBuying = false;
    String? localError;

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
            final rawInput = amountController.text.replaceAll('.', '').trim();
            final inputAmount = double.tryParse(rawInput) ?? 0.0;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 20,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getRiskColor(riskLevel).withValues(alpha: 0.12),
                          borderRadius: AppTheme.borderRadiusSm,
                        ),
                        child: Icon(
                          _getRiskIcon(riskLevel),
                          color: _getRiskColor(riskLevel),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              productName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            Text(
                              'Min. Pembelian Rp${_formatNumber(minInvestment.toInt())}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: AppTheme.borderRadiusMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.account_balance_wallet_rounded,
                                color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Saldo Virtual Wallet',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Rp${_formatNumber(_currentWalletBalance.toInt())}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Nominal Pembelian (Rp)',
                      prefixText: 'Rp ',
                      prefixStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                    onChanged: (val) {
                      setBottomSheetState(() {
                        localError = null;
                      });
                    },
                  ),

                  if (localError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      localError!,
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildQuickChip(
                          'Min (Rp${_formatNumber(minInvestment.toInt())})',
                          minInvestment.toInt(),
                          amountController,
                          setBottomSheetState,
                        ),
                        const SizedBox(width: 8),
                        _buildQuickChip(
                          'Rp25.000',
                          25000,
                          amountController,
                          setBottomSheetState,
                        ),
                        const SizedBox(width: 8),
                        _buildQuickChip(
                          'Rp50.000',
                          50000,
                          amountController,
                          setBottomSheetState,
                        ),
                        const SizedBox(width: 8),
                        _buildQuickChip(
                          'Rp100.000',
                          100000,
                          amountController,
                          setBottomSheetState,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isBuying
                          ? null
                          : () async {
                              if (inputAmount < minInvestment) {
                                setBottomSheetState(() {
                                  localError =
                                      'Nominal kurang dari minimal pembelian (Rp${_formatNumber(minInvestment.toInt())})';
                                });
                                return;
                              }

                              if (inputAmount > _currentWalletBalance) {
                                setBottomSheetState(() {
                                  localError =
                                      'Saldo Virtual Wallet tidak mencukupi (Tersedia Rp${_formatNumber(_currentWalletBalance.toInt())})';
                                });
                                return;
                              }

                              setBottomSheetState(() {
                                isBuying = true;
                                localError = null;
                              });

                              final navigator = Navigator.of(ctx);

                              try {
                                final res = await _apiService.buyInvestmentProduct(
                                  productId: productId,
                                  amount: inputAmount,
                                );

                                if (!mounted) return;

                                navigator.pop();

                                final data = res['data'] as Map<String, dynamic>?;
                                final walletData =
                                    data?['virtual_wallet'] as Map<String, dynamic>?;
                                final remBal = walletData?['remaining_balance']?.toString() ?? '0.00';

                                setState(() {
                                  _currentWalletBalance = double.tryParse(remBal) ?? 0.0;
                                });

                                _confettiController.play();
                                _showCelebrationDialog(
                                  productName: productName,
                                  amountBought: inputAmount,
                                  remainingBalance: _currentWalletBalance,
                                );
                              } catch (e) {
                                if (!mounted) return;
                                setBottomSheetState(() {
                                  isBuying = false;
                                  localError = e.toString();
                                });
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppTheme.borderRadiusMd,
                        ),
                      ),
                      child: isBuying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Beli Sekarang',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildQuickChip(
    String label,
    int amount,
    TextEditingController controller,
    StateSetter setBottomSheetState,
  ) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.primary,
        ),
      ),
      backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
      side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.2)),
      onPressed: () {
        setBottomSheetState(() {
          controller.text = amount.toString();
        });
      },
    );
  }

  void _showCelebrationDialog({
    required String productName,
    required double amountBought,
    required double remainingBalance,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: AppTheme.borderRadiusXl,
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 52,
                        color: AppTheme.success,
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Selamat!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Anda resmi menjadi investor muda!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: AppTheme.borderRadiusMd,
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow('Produk', productName),
                          const Divider(height: 16),
                          _buildSummaryRow(
                            'Nominal',
                            'Rp${_formatNumber(amountBought.toInt())}',
                          ),
                          const Divider(height: 16),
                          _buildSummaryRow(
                            'Sisa Saldo Wallet',
                            'Rp${_formatNumber(remainingBalance.toInt())}',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.pop(context, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppTheme.borderRadiusMd,
                          ),
                        ),
                        child: const Text('Kembali ke Dashboard'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.amber,
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryDark,
            ),
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'Conservative':
        return const Color(0xFF43A047);
      case 'Moderate':
        return const Color(0xFFFB8C00);
      case 'Aggressive':
        return const Color(0xFFE53935);
      default:
        return AppTheme.primary;
    }
  }

  IconData _getRiskIcon(String level) {
    switch (level) {
      case 'Conservative':
        return Icons.shield_rounded;
      case 'Moderate':
        return Icons.balance_rounded;
      case 'Aggressive':
        return Icons.rocket_launch_rounded;
      default:
        return Icons.bar_chart_rounded;
    }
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
            'Memuat produk investasi...',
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
              'Gagal Memuat Produk',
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
              onPressed: _fetchProductsAndWallet,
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
            onRefresh: _fetchProductsAndWallet,
            color: AppTheme.primary,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                return _buildProductCard(_products[index]);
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
                      child: const Icon(Icons.show_chart_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Katalog Reksa Dana',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Saldo Wallet: Rp${_formatNumber(_currentWalletBalance.toInt())}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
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

  Widget _buildProductCard(Map<String, dynamic> product) {
    final productName = product['product_name'] as String? ?? '';
    final productType = product['product_type'] as String? ?? '';
    final riskLevel = product['risk_level'] as String? ?? 'Moderate';
    final minInvestment = (product['minimum_investment'] as num).toDouble();
    final riskColor = _getRiskColor(riskLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.borderRadiusLg,
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.borderRadiusLg,
        child: InkWell(
          onTap: () => _showBuyBottomSheet(product),
          borderRadius: AppTheme.borderRadiusLg,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: riskColor.withValues(alpha: 0.1),
                        borderRadius: AppTheme.borderRadiusMd,
                      ),
                      child: Icon(
                        _getRiskIcon(riskLevel),
                        color: riskColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            productName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            productType,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Container(
                  height: 1,
                  color: const Color(0xFFF0F0F0),
                ),
                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: riskColor.withValues(alpha: 0.1),
                        borderRadius: AppTheme.borderRadiusSm,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shield_outlined,
                              size: 13, color: riskColor),
                          const SizedBox(width: 4),
                          Text(
                            riskLevel,
                            style: TextStyle(
                              color: riskColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      'Min. Rp${_formatNumber(minInvestment.toInt())}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}