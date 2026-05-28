import 'package:flutter/material.dart';
import '../widgets/simple_toast.dart';
import '../services/api_service.dart';
import '../widgets/custom_top_bar.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  String _feedbackType = 'suggestion';
  final _contentController = TextEditingController();
  final _contactController = TextEditingController();
  bool _submitting = false;

  final List<Map<String, String>> _types = [
    {'value': 'suggestion', 'label': '功能建议'},
    {'value': 'bug', 'label': '问题反馈'},
    {'value': 'content', 'label': '内容举报'},
    {'value': 'other', 'label': '其他'},
  ];

  @override
  void dispose() {
    _contentController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      showToast('请输入反馈内容');
      return;
    }
    if (content.length < 10) {
      showToast('反馈内容至少10个字');
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await ApiService.post('/feedback', body: {
        'type': _feedbackType,
        'content': content,
        'contact': _contactController.text.trim(),
      });
      if (res['code'] == 0) {
        showToast('感谢您的反馈');
        if (mounted) {
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.of(context).pop();
          });
        }
      } else {
        showToast(res['message'] as String? ?? '提交失败');
      }
    } catch (e) {
      showToast('提交失败，请重试');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomTopBar(
        title: '意见反馈',
        backgroundColor: Colors.white,
        textColor: Color(0xFF1A1A1A),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(
                '反馈类型',
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _types.map((type) {
                    final isActive = _feedbackType == type['value'];
                    return GestureDetector(
                      onTap: () => setState(() => _feedbackType = type['value']!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF1A1A1A) : Colors.white,
                          border: Border.all(
                            color: isActive ? const Color(0xFF1A1A1A) : const Color(0xFFE8E8E8),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          type['label']!,
                          style: TextStyle(
                            fontSize: 14,
                            color: isActive ? Colors.white : const Color(0xFF666666),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              _buildSection(
                '反馈内容',
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _contentController,
                    maxLines: 6,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: '请详细描述您的问题或建议（至少10个字）',
                      hintStyle: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                      border: InputBorder.none,
                      counterStyle: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
                      children: [
                        TextSpan(text: '联系方式'),
                        TextSpan(
                          text: ' (选填)',
                          style: TextStyle(fontSize: 12, color: Color(0xFF999999), fontWeight: FontWeight.normal),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _contactController,
                      decoration: const InputDecoration(
                        hintText: '手机号或邮箱，方便我们联系您',
                        hintStyle: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                        border: InputBorder.none,
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _submitting ? '提交中...' : '提交反馈',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
