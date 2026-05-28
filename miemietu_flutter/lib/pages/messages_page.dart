import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/api_service.dart';
import '../widgets/custom_top_bar.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<Message> _messages = [];
  int _unreadCount = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/messages');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => Message.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        final unread = data['unread'] as int? ?? 0;
        setState(() {
          _messages = list;
          _unreadCount = unread;
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _readMessage(Message message) async {
    if (message.isRead == 1) return;
    try {
      final res = await ApiService.put('/messages/${message.id}/read');
      if (res['code'] == 0) {
        _fetchMessages();
      }
    } catch (_) {}
  }

  Future<void> _readAllMessages() async {
    if (_unreadCount == 0) return;
    try {
      final res = await ApiService.put('/messages/read-all');
      if (res['code'] == 0) {
        _fetchMessages();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('全部已读')),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _deleteMessage(Message message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条消息吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final res = await ApiService.delete('/messages/${message.id}');
      if (res['code'] == 0) {
        _fetchMessages();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已删除')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除失败')),
        );
      }
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      final days = diff.inDays;
      if (days == 0) return '今天';
      if (days == 1) return '昨天';
      if (days < 7) return '${days}天前';
      return '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: CustomTopBar(
        title: '消息',
        backgroundColor: Colors.white,
        textColor: const Color(0xFF1A1A1A),
        showBack: false,
        action: _unreadCount > 0
            ? GestureDetector(
                onTap: _readAllMessages,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.done_all,
                        size: 13,
                        color: Color(0xFF666666),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '全部已读',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
      body: _loading
          ? const Center(
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(Color(0xFF55BB8A)),
                ),
              ),
            )
          : _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '暂无消息',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '新的通知将会在这里显示',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchMessages,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _buildMessageItem(_messages[index]),
                  ),
                ),
    );
  }

  Widget _buildMessageItem(Message message) {
    final isUnread = message.isRead == 0;

    return GestureDetector(
      onTap: () => _readMessage(message),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnread ? const Color(0xFFFAFAFA) : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _typeTag(message.type),
                Text(
                  _formatDate(message.createdAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.content,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isUnread)
                  GestureDetector(
                    onTap: () => _readMessage(message),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF1A1A1A)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '标记已读',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                if (isUnread) const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _deleteMessage(message),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Color(0xFFD1D5DB),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeTag(String type) {
    Color bg;
    Color fg;
    String label;

    switch (type) {
      case 'activity':
        bg = const Color(0xFFD1FAE5);
        fg = const Color(0xFF059669);
        label = '活动通知';
        break;
      case 'warning':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = '警告';
        break;
      default:
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF2563EB);
        label = '系统通知';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: fg,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
