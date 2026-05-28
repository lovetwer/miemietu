import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/toast.dart';

class HelpCreatePage extends StatefulWidget {
  const HelpCreatePage({super.key});

  @override
  State<HelpCreatePage> createState() => _HelpCreatePageState();
}

class _HelpCreatePageState extends State<HelpCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _linkController = TextEditingController();
  final _descController = TextEditingController();
  final _rewardController = TextEditingController(text: '0');
  final _maxProofsController = TextEditingController(text: '1');
  String _selectedPlatform = '拼多多';
  bool _submitting = false;

  final List<String> _platforms = ['拼多多', '支付宝', '京东', '美团', '其他'];

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    _descController.dispose();
    _rewardController.dispose();
    _maxProofsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) {
      Navigator.pushNamed(context, '/login');
      return;
    }

    setState(() => _submitting = true);
    try {
      final reward = int.tryParse(_rewardController.text.trim()) ?? 0;
      final maxProofs = int.tryParse(_maxProofsController.text.trim()) ?? 1;

      final res = await ApiService.post('/mutual-helps', body: {
        'platform': _selectedPlatform,
        'title': _titleController.text.trim(),
        'link_url': _linkController.text.trim(),
        'description': _descController.text.trim(),
        'reward_points': reward,
        'max_proofs': maxProofs,
      });

      if (res['code'] == 0) {
        Toast.success(context, res['message'] as String? ?? '发布成功');
        if (mounted) Navigator.pop(context);
      } else {
        Toast.show(context, res['message'] as String? ?? '发布失败');
      }
    } catch (_) {
      Toast.show(context, '网络错误');
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final currentPoints = authService.user?.points ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('发布互助'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection('平台', _buildPlatformSelector()),
            const SizedBox(height: 16),
            _buildSection('标题', _buildInput(
              controller: _titleController,
              hintText: '例如：拼多多助力一下',
              validator: (v) => (v == null || v.trim().isEmpty) ? '请输入标题' : null,
            )),
            const SizedBox(height: 16),
            _buildSection('互助链接', _buildInput(
              controller: _linkController,
              hintText: '粘贴互助链接',
              validator: (v) => (v == null || v.trim().isEmpty) ? '请输入链接' : null,
            )),
            const SizedBox(height: 16),
            _buildSection('描述（选填）', _buildInput(
              controller: _descController,
              hintText: '补充说明，如需要新用户等',
              maxLines: 3,
            )),
            const SizedBox(height: 16),
            _buildSection('悬赏积分', Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInput(
                  controller: _rewardController,
                  hintText: '0 表示免费',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 6),
                Text('当前积分: $currentPoints',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            )),
            const SizedBox(height: 16),
            _buildSection('需要人数', _buildInput(
              controller: _maxProofsController,
              hintText: '默认1人',
              keyboardType: TextInputType.number,
            )),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF55BB8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('发布', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF333333))),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hintText,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF55BB8A)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _buildPlatformSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _platforms.map((p) {
        final isSelected = p == _selectedPlatform;
        return GestureDetector(
          onTap: () => setState(() => _selectedPlatform = p),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF55BB8A) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? const Color(0xFF55BB8A) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              p,
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? Colors.white : const Color(0xFF333333),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
