import 'package:flutter/material.dart';
import '../widgets/simple_toast.dart';
import '../services/api_service.dart';
import '../widgets/custom_top_bar.dart';

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  List<Map<String, dynamic>> _guides = <Map<String, dynamic>>[];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchGuides();
  }

  Future<void> _fetchGuides() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/yangmao', params: {
        'page': '1',
        'size': '50',
        'category': '攻略',
      });
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'];
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => e as Map<String, dynamic>)
                .toList() ??
            [];
        setState(() => _guides = list);
      }
    } catch (e) {
      showToast('加载攻略失败');
    } finally {
      setState(() => _loading = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomTopBar(
        title: '薅毛攻略',
        backgroundColor: Color(0xFF55BB8A),
        textColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _guides.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.menu_book_outlined,
                          size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('暂无攻略内容',
                          style: TextStyle(
                              fontSize: 15, color: Colors.grey[400])),
                      const SizedBox(height: 4),
                      Text('快来发布第一条攻略吧~',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[300])),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchGuides,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _guides.length,
                    itemBuilder: (context, index) {
                      return _buildGuideCard(_guides[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildGuideCard(Map<String, dynamic> guide) {
    final title = guide['title'] as String? ?? '';
    final earnings = guide['earnings'] as String? ?? '';
    final coverImage = guide['cover_image'] as String? ?? '';
    final authorName = guide['author_name'] as String? ?? '匿名';
    final createdAt = guide['created_at'] as String? ?? '';
    final views = guide['views'] as int? ?? 0;
    final id = guide['id'];

    return GestureDetector(
      onTap: () {
        if (id != null) {
          Navigator.pushNamed(context, '/detail', arguments: id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            if (coverImage.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                child: SizedBox(
                  width: 120,
                  height: 90,
                  child: Image.network(
                    coverImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF333333),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (earnings.isNotEmpty)
                      Text(
                        earnings,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          authorName,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF999999)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF999999)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${views}浏览',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF999999)),
                        ),
                      ],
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
}
