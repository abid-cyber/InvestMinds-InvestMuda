import 'package:flutter/material.dart';
import 'package:investmuda/core/api_service.dart';
import 'package:investmuda/core/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _apiService = ApiService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [];
  bool _isLoadingHistory = true;
  bool _isAiThinking = false;
  String _riskCategory = '';

  final List<String> _quickPrompts = [
    'Saran reksa dana sesuai profil risiko saya?',
    'Bagaimana cara kerja Auto Round-Up?',
    'Tips investasi mikro untuk pemula?',
    'Apa keunggulan reksa dana pasar uang?',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoadingHistory = true);

    try {
      final historyRes = await _apiService.getAiChatHistory();
      Map<String, dynamic>? userRiskProfile;

      try {
        final profileRes = await _apiService.getProfile();
        final profData = profileRes['data'] as Map<String, dynamic>?;
        userRiskProfile = profData?['risk_profile'] as Map<String, dynamic>?;
      } catch (_) {
        final dashRes = await _apiService.getDashboard();
        final dashData = dashRes['data'] as Map<String, dynamic>?;
        final user = dashData?['user'] as Map<String, dynamic>? ?? {};
        userRiskProfile = user['risk_profile'] as Map<String, dynamic>?;
      }

      final data = historyRes['data'] as Map<String, dynamic>?;
      final history = data?['history'] as List<dynamic>? ?? [];

      if (!mounted) return;

      final loadedMessages = <Map<String, String>>[];
      for (final item in history) {
        final role = item['role']?.toString() ?? 'User';
        final msg = item['message']?.toString() ?? '';
        loadedMessages.add({'role': role, 'message': msg});
      }

      setState(() {
        _messages.clear();
        _messages.addAll(loadedMessages);

        if (_messages.isEmpty) {
          _messages.add({
            'role': 'Assistant',
            'message':
                'Halo! 👋 Saya adalah AI Financial Advisor dari InvestMuda. Ada yang bisa saya bantu terkait strategi investasi dan fitur Auto Round-Up Anda?',
          });
        }

        _riskCategory = userRiskProfile?['category']?.toString() ?? 'Moderate';
        _isLoadingHistory = false;
      });

      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (_messages.isEmpty) {
          _messages.add({
            'role': 'Assistant',
            'message':
                'Halo! 👋 Saya adalah AI Financial Advisor dari InvestMuda. Ada yang ingin Anda tanyakan tentang investasi?',
          });
        }
        _isLoadingHistory = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSendMessage([String? customText]) async {
    final text = (customText ?? _messageController.text).trim();
    if (text.isEmpty || _isAiThinking) return;

    _messageController.clear();

    setState(() {
      _messages.add({
        'role': 'User',
        'message': text,
      });
      _isAiThinking = true;
    });

    _scrollToBottom();

    final messenger = ScaffoldMessenger.of(context);

    try {
      final response = await _apiService.sendAiChatMessage(message: text);
      final data = response['data'] as Map<String, dynamic>?;
      final reply = data?['reply']?.toString() ??
          'Maaf, saya tidak dapat memproses permintaan Anda.';
      final serverRiskCat = data?['risk_category']?.toString();

      if (!mounted) return;

      setState(() {
        if (serverRiskCat != null && serverRiskCat.isNotEmpty) {
          _riskCategory = serverRiskCat;
        }
        _messages.add({
          'role': 'Assistant',
          'message': reply,
        });
        _isAiThinking = false;
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAiThinking = false;
      });

      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppTheme.primaryDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: AppTheme.borderRadiusSm,
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Financial Advisor',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Profil: ${_riskCategory.isNotEmpty ? _riskCategory : "Moderate"}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: _isLoadingHistory
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : Column(
              children: [
                _buildQuickPrompts(),

                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: _messages.length + (_isAiThinking ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isAiThinking) {
                        return _buildAiThinkingBubble();
                      }
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'User';
                      return _buildChatBubble(
                        message: msg['message'] ?? '',
                        isUser: isUser,
                      );
                    },
                  ),
                ),

                _buildInputBar(),
              ],
            ),
    );
  }

  Widget _buildQuickPrompts() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _quickPrompts.map((prompt) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
                backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
                side: BorderSide(
                    color: AppTheme.primary.withValues(alpha: 0.2)),
                onPressed: () => _handleSendMessage(prompt),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildChatBubble({
    required String message,
    required bool isUser,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isUser ? AppTheme.cardGradient : null,
                color: isUser ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser
                    ? null
                    : Border.all(color: const Color(0xFFEFEFEF)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: isUser ? Colors.white : AppTheme.primaryDark,
                  fontWeight: isUser ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildAiThinkingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: const Color(0xFFEFEFEF)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'AI sedang memikirkan jawaban...',
                  style: TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'Tanyakan sesuatu ke AI Advisor...',
                hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onSubmitted: (_) => _handleSendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppTheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _isAiThinking ? null : () => _handleSendMessage(),
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.send_rounded,
                  color: Colors.white.withValues(alpha: _isAiThinking ? 0.5 : 1.0),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}