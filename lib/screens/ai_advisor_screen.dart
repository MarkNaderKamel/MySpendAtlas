import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/gemini_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';

class AiAdvisorScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? contextData;

  const AiAdvisorScreen({super.key, this.initialQuery, this.contextData});

  @override
  ConsumerState<AiAdvisorScreen> createState() => _AiAdvisorScreenState();
}

class _AiAdvisorScreenState extends ConsumerState<AiAdvisorScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _controller.text = widget.initialQuery!;
      _sendMessage(contextData: widget.contextData);
    }
  }

  Future<void> _sendMessage({String? contextData}) async {
    final text = _controller.text.trim();
    if (text.isEmpty && contextData == null) return;

    setState(() {
      if (text.isNotEmpty) _messages.add({'role': 'user', 'content': text});
      _isLoading = true;
      _controller.clear();
    });
    
    _scrollToBottom();

    final service = ref.read(geminiServiceProvider);
    final response = await service.getFinancialAdvice(
      contextData ?? 'User has not provided specific context yet.', 
      text.isEmpty ? 'Please analyze my situation.' : text
    );

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'content': response});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }
  
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: AppTheme.normalDuration,
          curve: AppTheme.defaultCurve,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.accentPurple.withOpacity(isDark ? 0.2 : 0.1),
              colorScheme.surface,
            ],
          ),
        ),
        child: Column(
          children: [
            // Premium App Bar
            SafeArea(
              bottom: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: AppTheme.purpleGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
                      ),
                      child: const Icon(Icons.psychology, color: Colors.white, size: 24),
                    ).animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.translate('ai_advisor') ?? 'AI Advisor',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                boxShadow: AppTheme.glowShadow(Colors.green),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online',
                              style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
            
            // Chat Area
            Expanded(
              child: _messages.isEmpty 
                ? _buildEmptyState(l10n, isDark)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      return _buildMessageBubble(msg, isUser, isDark);
                    },
                  ),
            ),
            
            // Typing Indicator
            if (_isLoading) _buildTypingIndicator(),
            
            // Input Area
            _buildInputArea(l10n, isDark),
          ],
        ),
      ),
    );
  }
  
  Widget _buildEmptyState(AppLocalizations? l10n, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, size: 48, color: AppTheme.accentPurple),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(duration: 2.seconds)
              .shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 24),
            Text(
              l10n?.translate('ai_welcome') ?? 'Ask me anything about your finances!',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildSuggestionChip('How can I save more?'),
                _buildSuggestionChip('Analyze my spending'),
                _buildSuggestionChip('Investment tips'),
              ],
            ).animate().fadeIn(delay: 300.ms),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMessageBubble(Map<String, String> msg, bool isUser, bool isDark) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          gradient: isUser ? AppTheme.primaryGradient : null,
          color: isUser ? null : (isDark ? Colors.grey[800] : Colors.white),
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight: isUser ? const Radius.circular(4) : null,
            bottomLeft: !isUser ? const Radius.circular(4) : null,
          ),
          boxShadow: [
            BoxShadow(
              color: isUser 
                ? AppTheme.primaryColor.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isUser 
          ? Text(msg['content']!, style: const TextStyle(color: Colors.white))
          : MarkdownBody(
              data: msg['content']!,
              styleSheet: MarkdownStyleSheet(
                p: TextStyle(color: isDark ? Colors.white : Colors.black87),
              ),
            ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }
  
  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppTheme.accentPurple.withOpacity(0.1),
      side: BorderSide(color: AppTheme.accentPurple.withOpacity(0.3)),
      onPressed: () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }
  
  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.psychology, color: AppTheme.accentPurple, size: 20),
          ),
          const SizedBox(width: 12),
          Row(
            children: List.generate(3, (i) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple,
                    shape: BoxShape.circle,
                  ),
                ).animate(delay: (i * 200).ms, onPlay: (c) => c.repeat(reverse: true))
                  .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 400.ms),
              );
            }),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInputArea(AppLocalizations? l10n, bool isDark) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 16,
        top: 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900]?.withOpacity(0.9) : Colors.white.withOpacity(0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: l10n?.translate('ask_ai_hint') ?? 'Type your question...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.purpleGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: _isLoading ? null : AppTheme.glowShadow(AppTheme.accentPurple),
            ),
            child: IconButton(
              onPressed: _isLoading ? null : _sendMessage,
              icon: Icon(Icons.send, color: _isLoading ? Colors.white54 : Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
