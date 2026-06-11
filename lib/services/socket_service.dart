import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'api_service.dart';

/// Wraps the Socket.IO connection that the backend sets up in server.js.
///
/// Features handled here:
///   • Connect / disconnect
///   • Mark user online (userOnline event)
///   • Join / leave conversation rooms
///   • Typing indicators
///   • Receive real-time messages
///   • Receive online-users updates
///
/// Add this package to pubspec.yaml:
///   socket_io_client: ^2.0.3+1
class SocketService {
  static IO.Socket? _socket;

  /// Base URL of the server (no /api suffix — Socket.IO is on the root).
  static String get _serverUrl =>
      ApiService.baseUrl.replaceFirst('/api', '');

  // ── Connect ──────────────────────────────────────────────────────────────────
  /// Call after successful login.  [userId] is the MongoDB _id of the user.
  static Future<void> connect(String userId) async {
    final token = await ApiService.getToken();

    _socket = IO.io(
      _serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': token}) // optional: server can verify via handshake
          .build(),
    );

    _socket!.onConnect((_) {
      _socket!.emit('userOnline', userId);
    });

    _socket!.onDisconnect((_) {
      // Handle graceful disconnect if needed
    });
  }

  // ── Disconnect ───────────────────────────────────────────────────────────────
  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  // ── Conversation rooms ───────────────────────────────────────────────────────
  static void joinConversation(String conversationId) {
    _socket?.emit('joinConversation', conversationId);
  }

  static void leaveConversation(String conversationId) {
    _socket?.emit('leaveConversation', conversationId);
  }

  // ── Typing indicators ────────────────────────────────────────────────────────
  static void sendTyping(String conversationId, String userId) {
    _socket?.emit('typing', {'conversationId': conversationId, 'userId': userId});
  }

  static void sendStopTyping(String conversationId, String userId) {
    _socket?.emit('stopTyping', {
      'conversationId': conversationId,
      'userId': userId,
    });
  }

  // ── Listeners ────────────────────────────────────────────────────────────────

  /// Called whenever a new message arrives in any joined conversation.
  static void onNewMessage(Function(Map<String, dynamic>) handler) {
    _socket?.on('newMessage', (data) => handler(Map<String, dynamic>.from(data)));
  }

  /// Called whenever online-user list changes.
  static void onOnlineUsers(Function(List<String>) handler) {
    _socket?.on('onlineUsers', (data) {
      handler(List<String>.from(data));
    });
  }

  /// Called when the remote user starts typing.
  static void onUserTyping(Function(String conversationId, String userId) handler) {
    _socket?.on('userTyping', (data) {
      handler(data['conversationId'], data['userId']);
    });
  }

  /// Called when the remote user stops typing.
  static void onUserStopTyping(
      Function(String conversationId, String userId) handler) {
    _socket?.on('userStopTyping', (data) {
      handler(data['conversationId'], data['userId']);
    });
  }

  /// Remove a specific event listener.
  static void off(String event) {
    _socket?.off(event);
  }

  static bool get isConnected => _socket?.connected ?? false;
}