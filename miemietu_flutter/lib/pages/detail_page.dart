import 'package:flutter/material.dart' hide Feedback;
import 'package:share_plus/share_plus.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/simple_toast.dart';
import '../models/index.dart';
import '../services/api_service.dart';
import '../widgets/custom_top_bar.dart';

const Color _primaryColor = Color(0xFF55BB8A);
const Color _bgColor = Color(0xFFF5F5F5);

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Yangmao? _yangmao;
  List<Feedback> _feedbackList = <Feedback>[];
  bool _isLoading = true;
  bool _isSubmitting = false;

  final TextEditingController _feedbackController = TextEditingController();
  int _feedbackRating = 5;

  int get _yangmaoId {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) return args;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/yangmao/$_yangmaoId');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _yangmao = Yangmao.fromJson(data);
            if (data['feedbacks'] != null) {
              _feedbackList = (data['feedbacks'] as List<dynamic>)
                  .map<Feedback>((e) => Feedback.fromJson(e as Map<String, dynamic>))
                  .toList();
            }
          });
        }
      } else {
        _showToast(res['message'] as String? ?? '加载失败');
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      _showToast('加载失败，请稍后重试');
      if (mounted) Navigator.pop(context);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _submitFeedback() async {
    final content = _feedbackController.text.trim();
    if (content.isEmpty) {
      _showToast('请输入反馈内容');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final res = await ApiService.post('/yangmao/$_yangmaoId/feedback', body: {
        'content': content,
        'rating': _feedbackRating,
      });
      if (res['code'] == 0) {
        _feedbackController.clear();
        _showToast('反馈发表成功');
        await _loadDetail();
      } else {
        _showToast(res['message'] as String? ?? '发表失败');
      }
    } catch (e) {
      _showToast('发表失败，请稍后重试');
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  void _showToast(String msg) {
    showToast(msg);
  }

  void _handleShare() {
    if (_yangmao == null) return;
    final y = _yangmao!;
    final detailUrl = 'https://miemietu.800820882.xyz/detail/${y.id}';
    final shareText = '${y.title}\n\n${y.earnings} · ${y.category} · 难度${y.difficulty == 'easy' ? '简单' : y.difficulty == 'medium' ? '中等' : '困难'}\n\n${y.content.length > 100 ? '${y.content.substring(0, 100)}...' : y.content}\n\n查看详情：$detailUrl\n\n来自咩咩兔 - miemietu.800820882.xyz';
    Share.share(shareText, subject: y.title);
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showToast('无法打开链接');
    }
  }

  String _getDifficultyLabel(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return '简单';
      case 'medium':
        return '中等';
      case 'hard':
        return '困难';
      default:
        return '简单';
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return const Color(0xFF16A34A);
      case 'medium':
        return const Color(0xFFCA8A04);
      case 'hard':
        return const Color(0xFFDC2626);
      default:
        return _primaryColor;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case '金融薅毛':
        return const Color(0xFFE74C3C);
      case '电商优惠':
        return const Color(0xFF3498DB);
      case '话费流量':
        return const Color(0xFF9B59B6);
      case '会员权益':
        return const Color(0xFFF39C12);
      default:
        return _primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: CustomTopBar(
        title: _yangmao?.title ?? '攻略详情',
        backgroundColor: Colors.white,
        textColor: const Color(0xFF333333),
        action: _yangmao != null
            ? GestureDetector(
                onTap: _handleShare,
                behavior: HitTestBehavior.opaque,
                child: const Icon(
                  Icons.share_outlined,
                  size: 22,
                  color: Color(0xFF333333),
                ),
              )
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryColor))
          : _yangmao == null
              ? const Center(child: Text('数据加载失败'))
              : SingleChildScrollView(child: _buildContent()),
    );
  }

  Widget _buildContent() {
    final y = _yangmao!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCoverImage(y),
        _buildInfoSection(y),
        _buildContentSection(y),
        _buildFeedbackSection(),
      ],
    );
  }

  Widget _buildCoverImage(Yangmao y) {
    return y.coverImage.isNotEmpty
        ? Image.network(
            y.coverImage,
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 220,
                color: Colors.grey[200],
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _primaryColor,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (_, __, ___) => Container(
              height: 220,
              color: Colors.grey[200],
              child: Icon(Icons.image, color: Colors.grey[400], size: 60),
            ),
          )
        : Container(
            height: 220,
            color: Colors.grey[200],
            child: Icon(Icons.image, color: Colors.grey[400], size: 60),
          );
  }

  Widget _buildInfoSection(Yangmao y) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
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
          Text(
            y.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTag(
                Icons.monetization_on,
                y.earnings,
                const Color(0xFF16A34A),
              ),
              _buildTag(
                Icons.category,
                y.category,
                _getCategoryColor(y.category),
              ),
              _buildTag(
                Icons.signal_cellular_alt,
                _getDifficultyLabel(y.difficulty),
                _getDifficultyColor(y.difficulty),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildMetaRow(y),
        ],
      ),
    );
  }

  Widget _buildTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMetaRow(Yangmao y) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          _buildMetaItem(Icons.person_outlined, y.authorName ?? '匿名'),
          const SizedBox(width: 20),
          _buildMetaItem(Icons.calendar_today_outlined, _formatTime(y.createdAt)),
          const SizedBox(width: 20),
          _buildMetaItem(Icons.visibility_outlined, '${y.views} 浏览'),
        ],
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF999999)),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  String _formatTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}年${date.month}月${date.day}日';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildContentSection(Yangmao y) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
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
          const Row(
            children: [
              Icon(Icons.article, color: _primaryColor, size: 18),
              SizedBox(width: 6),
              Text(
                '攻略详情',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MarkdownBody(
            data: y.content,
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: const TextStyle(
                fontSize: 15,
                color: Color(0xFF444444),
                height: 1.8,
              ),
              img: const TextStyle(),
            ),
            imageBuilder: (uri, title, alt) {
              final imageUrl = uri.toString();
              debugPrint('Markdown图片加载: $imageUrl');
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 120,
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _primaryColor,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.broken_image, size: 20, color: Color(0xFF999999)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '图片加载失败: $imageUrl',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (y.sourceUrl.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _openUrl(y.sourceUrl),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.link, size: 14, color: Color(0xFF1A1A1A)),
                    SizedBox(width: 6),
                    Text(
                      '查看原始链接',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedbackSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 16, 12, 0),
          child: Row(
            children: [
              const Icon(Icons.feedback, color: _primaryColor, size: 18),
              const SizedBox(width: 6),
              const Text(
                '反馈评论',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '（共${_feedbackList.length}条）',
                style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
              ),
            ],
          ),
        ),
        _buildFeedbackForm(),
        ..._buildFeedbackList(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildFeedbackForm() {
    return Container(
      margin: const EdgeInsets.all(12),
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
              const Text(
                '可信度评分：',
                style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
              ),
              ...List.generate(5, (index) {
                return GestureDetector(
                  onTap: () => setState(() => _feedbackRating = index + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      '★',
                      style: TextStyle(
                        fontSize: 18,
                        color: index < _feedbackRating ? const Color(0xFFF59E0B) : const Color(0xFFDDDDDD),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _feedbackController,
            maxLines: 3,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: '分享你的体验...',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF1A1A1A)),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A1A),
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      '提交反馈',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFeedbackList() {
    if (_feedbackList.isEmpty) {
      return [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: 40, color: Colors.grey[300]),
                const SizedBox(height: 8),
                Text(
                  '暂无反馈，快来发表第一条吧',
                  style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return _feedbackList.map((fb) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFF1A1A1A),
                  child: Text(
                    (fb.username ?? '?')[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            fb.username ?? '匿名用户',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            children: List.generate(5, (index) {
                              return Text(
                                '★',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: index < fb.rating ? const Color(0xFFF59E0B) : const Color(0xFFDDDDDD),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTime(fb.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (fb.content.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 42),
                child: Text(
                  fb.content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF555555),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }).toList();
  }
}