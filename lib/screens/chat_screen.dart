import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Chat List Screen  —  shows all conversations for the logged-in user
// ─────────────────────────────────────────────────────────────────────────────
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<dynamic> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ChatService.getConversations();
      setState(() => _conversations = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load conversations.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                22, MediaQuery.of(context).padding.top + 16, 22, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff6c3df4), Color(0xff9b2ff3), Color(0xffc238e7)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Messages',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          // ── Conversation list ─────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _conversations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline,
                                size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 14),
                            const Text(
                              'No conversations yet',
                              style: TextStyle(
                                  color: Colors.black38,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Conversations open when a booking is approved',
                              style: TextStyle(color: Colors.black26),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _conversations.length,
                          itemBuilder: (context, i) {
                            final c = Map<String, dynamic>.from(
                                _conversations[i] as Map);
                            final booking =
                                c['bookingDetails'] as Map? ?? {};
                            final hostel =
                                booking['hostel'] as Map? ?? {};
                            final participants =
                                c['participants'] as List? ?? [];

                            // Find the other participant's name
                            final others = participants
                                .where((p) =>
                                    (p as Map)['_id'] !=
                                    c['_currentUserId'])
                                .toList();
                            final otherName = others.isNotEmpty
                                ? (others.first as Map)['name'] ?? 'User'
                                : 'User';

                            final hostelName =
                                hostel['name'] ?? 'Hostel Chat';
                            final lastMsg =
                                c['lastMessage'] ?? 'No messages yet';
                            final lastTime = c['lastMessageAt'] != null
                                ? (c['lastMessageAt'] as String)
                                    .substring(0, 10)
                                : '';

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 8),
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: const Color(0xff6c4df6)
                                    .withValues(alpha: 0.12),
                                child: Text(
                                  otherName[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xff6c4df6),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              title: Text(
                                hostelName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '$otherName · $lastMsg',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.black45, fontSize: 13),
                              ),
                              trailing: Text(
                                lastTime,
                                style: const TextStyle(
                                    color: Colors.black26, fontSize: 11),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      conversationId: c['_id'],
                                      title: hostelName,
                                      otherName: otherName,
                                    ),
                                  ),
                                ).then((_) => _load());
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chat Screen  —  messages inside one conversation
// ─────────────────────────────────────────────────────────────────────────────
class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String title;
  final String otherName;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.title,
    required this.otherName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<dynamic> _messages = [];
  bool _loading = true;
  bool _sending = false;
  bool _otherTyping = false;

  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _setupSocket();
  }

  @override
  void dispose() {
    SocketService.leaveConversation(widget.conversationId);
    SocketService.off('newMessage');
    SocketService.off('userTyping');
    SocketService.off('userStopTyping');
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _setupSocket() {
    SocketService.joinConversation(widget.conversationId);

    // New message arrives in real time
    SocketService.onNewMessage((msg) {
      if (!mounted) return;
      setState(() => _messages.add(msg));
      _scrollToBottom();
    });

    // Typing indicators
    SocketService.onUserTyping((convId, userId) {
      if (convId == widget.conversationId) {
        if (mounted) setState(() => _otherTyping = true);
      }
    });
    SocketService.onUserStopTyping((convId, userId) {
      if (convId == widget.conversationId) {
        if (mounted) setState(() => _otherTyping = false);
      }
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    try {
      final msgs = await ChatService.getMessages(widget.conversationId);
      setState(() => _messages = msgs);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    _msgCtrl.clear();
    setState(() => _sending = true);

    try {
      // POST /api/chat/conversations/:id/messages  (field name is "text")
      final msg = await ChatService.sendMessage(widget.conversationId, text);
      setState(() => _messages.add(msg));
      _scrollToBottom();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  bool _isMine(Map msg) {
    // The backend populates sender as an object.
    // We check by comparing the sender's role or name against
    // the otherName passed in — if sender.name == otherName it's theirs.
    final sender = msg['sender'] as Map? ?? {};
    return sender['name'] != widget.otherName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff6c3df4),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            Text(
              _otherTyping ? 'typing...' : widget.otherName,
              style: TextStyle(
                fontSize: 12,
                color: _otherTyping
                    ? Colors.greenAccent
                    : Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Message list ────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Text(
                          'No messages yet.\nSend the first one!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black38),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, i) {
                          final msg = Map<String, dynamic>.from(
                              _messages[i] as Map);
                          final mine = _isMine(msg);
                          final text = msg['text'] ?? '';
                          final time = (msg['createdAt'] ?? '')
                              .toString()
                              .length >= 16
                              ? (msg['createdAt'] as String)
                                  .substring(11, 16)
                              : '';

                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width *
                                        0.72,
                              ),
                              decoration: BoxDecoration(
                                color: mine
                                    ? const Color(0xff6c3df4)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.only(
                                  topLeft:
                                      const Radius.circular(18),
                                  topRight:
                                      const Radius.circular(18),
                                  bottomLeft: Radius.circular(
                                      mine ? 18 : 4),
                                  bottomRight: Radius.circular(
                                      mine ? 4 : 18),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    text,
                                    style: TextStyle(
                                      color: mine
                                          ? Colors.white
                                          : Colors.black87,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    time,
                                    style: TextStyle(
                                      color: mine
                                          ? Colors.white54
                                          : Colors.black26,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // ── Input bar ────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
                14, 10, 14, MediaQuery.of(context).padding.bottom + 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    onChanged: (_) {
                      // Typing indicator via socket
                      SocketService.sendTyping(
                          widget.conversationId, '');
                    },
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle:
                          const TextStyle(color: Colors.black38),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 10),
                _sending
                    ? const SizedBox(
                        width: 44,
                        height: 44,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : GestureDetector(
                        onTap: _send,
                        child: Container(
                          height: 44,
                          width: 44,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xff6c3df4),
                                Color(0xffb238e8)
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.send,
                              color: Colors.white, size: 20),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}