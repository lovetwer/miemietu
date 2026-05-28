import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/toast.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  List<MutualHelp> _helpList = [];
  bool _loading = false;
  String _currentPlatform = '';

  final List<String> _platforms = ['', '拼多多', '支付宝', '京东', '美团', '其他'];

  @override
  void initState() {
    super.initState();
    _fetchList();
  }

  Future<void> _fetchList() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/mutual-helps', params: {
        'status': 'open',
        if (_currentPlatform.isNotEmpty) 'platform': _currentPlatform,
      });
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => MutualHelp.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        setState(() => _helpList = list);
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onPlatformTap(String platform) {
    if (platform == _currentPlatform) return;
    setState(() => _currentPlatform = platform);
    _fetchList();
  }

  void _navigateToCreate() {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) {
      Navigator.pushNamed(context, '/login');
      return;
    }
    Navigator.pushNamed(context, '/help-create').then((_) => _fetchList());
  }

  void _navigateToDetail(MutualHelp help) {
    Navigator.pushNamed(context, '/help-detail', arguments: help.id).then((_) => _fetchList());
  }

  String _formatTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inMinutes < 1) return '刚刚';
      if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
      if (diff.inDays < 1) return '${diff.inHours}小时前';
      if (diff.inDays < 7) return '${diff.inDays}天前';
      return '${date.month}-${date.day}';
    } catch (_) {
      return dateStr;
    }
  }

  Color _platformColor(String platform) {
    switch (platform) {
      case '拼多多': return const Color(0xFFE74C3C);
      case '支付宝': return const Color(0xFF1677FF);
      case '京东': return const Color(0xFFE53935);
      case '美团': return const Color(0xFFFFCA28);
      default: return const Color(0xFF55BB8A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('平台互助'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          TextButton.icon(
            onPressed: _navigateToCreate,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('发布'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF55BB8A)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPlatformTabs(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF55BB8A)))
                : RefreshIndicator(
                    onRefresh: _fetchList,
                    color: const Color(0xFF55BB8A),
                    child: _helpList.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.4,
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.volunteer_activism_outlined,
                                          size: 56, color: Colors.grey[300]),
                                      const SizedBox(height: 12),
                                      Text('暂无互助信息，快来发布吧',
                                          style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: _helpList.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) => _buildCard(_helpList[index]),
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreate,
        backgroundColor: const Color(0xFF55BB8A),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPlatformTabs() {
    return Container(
      color: Colors.white,
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _platforms.length,
        itemBuilder: (context, index) {
          final p = _platforms[index];
          final label = p.isEmpty ? '全部' : p;
          final isSelected = p == _currentPlatform;
          return GestureDetector(
            onTap: () => _onPlatformTap(p),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? const Color(0xFF55BB8A) : const Color(0xFF666666),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(MutualHelp help) {
    final pColor = _platformColor(help.platform);
    final isFree = help.rewardPoints == 0;

    return GestureDetector(
      onTap: () => _navigateToDetail(help),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: pColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    help.platform,
                    style: TextStyle(fontSize: 11, color: pColor, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    help.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isFree
                        ? const Color(0xFF55BB8A).withOpacity(0.1)
                        : const Color(0xFFFF9800).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isFree ? '免费' : '${help.rewardPoints}积分',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isFree ? const Color(0xFF55BB8A) : const Color(0xFFFF9800),
                    ),
                  ),
                ),
              ],
            ),
            if (help.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                help.description,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: const Color(0xFF55BB8A).withOpacity(0.1),
                  child: Text(
                    (help.authorName ?? '?')[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF55BB8A),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  help.authorName ?? '匿名',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                const Spacer(),
                Icon(Icons.people_outline, size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  '${help.completedProofs}/${help.maxProofs}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  _formatTime(help.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
