import 'package:flutter/material.dart';
import 'portal_layout.dart';
import 'package:provider/provider.dart';
import 'providers/career_provider.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showHistory = false;
  late AnimationController _historyAnimController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _historyAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _historyAnimController,
      curve: Curves.easeInOut,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CareerProvider>(context, listen: false).ensureWelcomeMessage();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _historyAnimController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleHistory() async {
    final careerProvider = Provider.of<CareerProvider>(context, listen: false);
    if (!_showHistory) {
      await careerProvider.getAllChatSessions();
      setState(() => _showHistory = true);
      _historyAnimController.forward();
    } else {
      await _historyAnimController.reverse();
      setState(() => _showHistory = false);
    }
  }

  String _formatTimestamp(String? ts) {
    if (ts == null) return '';
    try {
      final dt = DateTime.parse(ts).toLocal();
      final now = DateTime.now();
      if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
        return 'Today ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      }
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  int _countMessages(Map<String, dynamic> session) {
    final msgs = session['messages'];
    if (msgs is List) return msgs.length;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);
    final chatHeight = MediaQuery.of(context).size.height - 160;

    return PortalLayout(
      activeTab: 'AI Chat',
      scrollable: false,
      child: SizedBox(
        height: chatHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // History side panel
            if (_showHistory)
              SlideTransition(
                position: _slideAnimation,
                child: Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Panel header
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF0052CC), Color(0xFF8A3FFC)],
                          ),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.history, color: Colors.white, size: 20),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Chat History',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleHistory,
                              icon: const Icon(Icons.close, color: Colors.white, size: 20),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                      // Start new session button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await careerProvider.clearChat();
                            if (mounted) _toggleHistory();
                          },
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('New Chat Session'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 40),
                            foregroundColor: const Color(0xFF0052CC),
                            side: const BorderSide(color: Color(0xFF0052CC)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      // Session count
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Text(
                          '${careerProvider.chatSessions.length} session${careerProvider.chatSessions.length == 1 ? '' : 's'}',
                          style: const TextStyle(fontSize: 12, color: Colors.black45),
                        ),
                      ),
                      const Divider(height: 1),
                      // Session list
                      Expanded(
                        child: careerProvider.chatSessions.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.chat_bubble_outline, size: 40, color: Colors.black26),
                                    SizedBox(height: 12),
                                    Text(
                                      'No saved sessions yet.\nStart chatting to create one!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.black45, fontSize: 13),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                itemCount: careerProvider.chatSessions.length,
                                separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                                itemBuilder: (context, index) {
                                  final session = careerProvider.chatSessions[index];
                                  final isActive = session['id'] == careerProvider.currentSessionId;
                                  final ts = session['updatedAt'] as String?;
                                  final preview = session['preview'] as String? ?? 'Session ${index + 1}';
                                  final msgCount = _countMessages(session);

                                  return ListTile(
                                    selected: isActive,
                                    selectedTileColor: const Color(0xFFF0F4FF),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    leading: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: isActive
                                          ? const Color(0xFF0052CC)
                                          : const Color(0xFFEEF2FF),
                                      child: Icon(
                                        Icons.chat_bubble_outline,
                                        size: 14,
                                        color: isActive ? Colors.white : const Color(0xFF0052CC),
                                      ),
                                    ),
                                    title: Text(
                                      preview.isNotEmpty ? preview : 'Chat Session',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '$msgCount messages • ${_formatTimestamp(ts)}',
                                      style: const TextStyle(fontSize: 11, color: Colors.black45),
                                    ),
                                    onTap: () {
                                      careerProvider.loadChatSession(session);
                                      _toggleHistory();
                                      _scrollToBottom();
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),

            // Main chat area
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.auto_awesome, color: Color(0xFF8A3FFC), size: 24),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('NextPath AI Guide',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(height: 2),
                              Text('Ask me anything about your career!',
                                  style: TextStyle(color: Colors.black45, fontSize: 13)),
                            ],
                          ),
                        ),
                        // Show History button
                        OutlinedButton.icon(
                          onPressed: _toggleHistory,
                          icon: Icon(
                            _showHistory ? Icons.close : Icons.history,
                            size: 16,
                          ),
                          label: Text(_showHistory ? 'Close' : 'Show History'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0052CC),
                            side: const BorderSide(color: Color(0xFF0052CC)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => careerProvider.clearChat(),
                          icon: const Icon(Icons.add_comment_outlined, size: 16),
                          label: const Text('New Chat'),
                          style: TextButton.styleFrom(foregroundColor: Colors.black54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: careerProvider.chatMessages.length,
                        itemBuilder: (context, index) {
                          final message = careerProvider.chatMessages[index];
                          return ChatMessageBubble(
                            text: message['text'] as String,
                            isUser: message['isUser'] as bool,
                            timestamp: message['timestamp'] as String?,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: const InputDecoration(
                                hintText: 'Type your message...',
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              ),
                              maxLines: null,
                              onSubmitted: (_) => _sendMessage(careerProvider),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              onPressed: careerProvider.isLoadingChat
                                  ? null
                                  : () => _sendMessage(careerProvider),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0052CC),
                                padding: const EdgeInsets.all(14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                minimumSize: const Size(48, 48),
                              ),
                              child: careerProvider.isLoadingChat
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Icon(Icons.send, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage(CareerProvider careerProvider) async {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    await careerProvider.sendChatMessage(message);
    _scrollToBottom();
  }
}

class ChatMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final String? timestamp;

  const ChatMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.timestamp,
  });

  String _formatTime(String? ts) {
    if (ts == null) return '';
    try {
      final dt = DateTime.parse(ts).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF0052CC) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
            ),
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(
              text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
          if (timestamp != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
              child: Text(
                _formatTime(timestamp),
                style: const TextStyle(fontSize: 10, color: Colors.black38),
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }
}
