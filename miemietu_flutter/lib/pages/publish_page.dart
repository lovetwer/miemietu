import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../widgets/simple_toast.dart';
import '../services/api_service.dart';
import '../main.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

const Color _primaryColor = Color(0xFF55BB8A);
const Color _bgColor = Color(0xFFF5F5F5);

class PublishPage extends StatefulWidget {
  const PublishPage({super.key});

  @override
  State<PublishPage> createState() => _PublishPageState();
}

class _PublishPageState extends State<PublishPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _earningsController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _sourceUrlController = TextEditingController();
  final FocusNode _contentFocusNode = FocusNode();

  final List<String> _categories = ['金融薅毛', '电商优惠', '话费流量', '会员权益', '其他'];
  final List<Map<String, String>> _difficulties = [
    {'value': 'easy', 'label': '简单'},
    {'value': 'medium', 'label': '中等'},
    {'value': 'hard', 'label': '困难'},
  ];

  String _selectedCategory = '';
  String _selectedDifficulty = 'easy';

  File? _selectedImage;
  String? _uploadedImageUrl;
  bool _isUploadingCover = false;
  bool _isUploadingContent = false;
  bool _isSubmitting = false;
  bool _success = false;
  String? _errorMsg;
  String _contentStatus = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _contentController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _earningsController.dispose();
    _contentController.dispose();
    _sourceUrlController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked == null) return;

    final file = File(picked.path);
    final size = await file.length();
    if (size > 2 * 1024 * 1024) {
      _showError('图片大小不能超过 2MB');
      return;
    }

    setState(() {
      _selectedImage = file;
      _uploadedImageUrl = null;
      _errorMsg = null;
    });

    await _uploadCoverImage();
  }

  Future<void> _uploadCoverImage() async {
    if (_selectedImage == null) return;

    setState(() => _isUploadingCover = true);
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/upload'),
      );
      if (ApiService.token != null) {
        request.headers['Authorization'] = 'Bearer ${ApiService.token}';
      }
      request.fields['type'] = 'titleimg';
      request.files.add(
        await http.MultipartFile.fromPath('file', _selectedImage!.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (body['code'] == 0 && body['data'] != null) {
        final data = body['data'];
        if (data is String) {
          _uploadedImageUrl = data;
        } else if (data is Map<String, dynamic>) {
          _uploadedImageUrl = data['url'] as String? ?? data['path'] as String? ?? '';
        }
        setState(() {});
      } else {
        _showError(body['message'] as String? ?? '上传失败');
        setState(() {
          _selectedImage = null;
        });
      }
    } catch (e) {
      _showError('图片上传失败，请稍后重试');
      setState(() {
        _selectedImage = null;
      });
    }
    if (mounted) setState(() => _isUploadingCover = false);
  }

  Future<void> _pickContentImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked == null) return;

    final file = File(picked.path);
    final size = await file.length();
    if (size > 2 * 1024 * 1024) {
      _showError('图片大小不能超过 2MB');
      return;
    }

    setState(() {
      _isUploadingContent = true;
      _contentStatus = '上传中...';
      _errorMsg = null;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/upload'),
      );
      if (ApiService.token != null) {
        request.headers['Authorization'] = 'Bearer ${ApiService.token}';
      }
      request.fields['type'] = 'contentimg';
      request.files.add(
        await http.MultipartFile.fromPath('file', file.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (body['code'] == 0 && body['data'] != null) {
        final data = body['data'];
        String? url;
        if (data is String) {
          url = data;
        } else if (data is Map<String, dynamic>) {
          url = data['url'] as String? ?? data['path'] as String? ?? '';
        }
        if (url != null && url.isNotEmpty) {
          _insertTextAtCursor('![图片]($url)\n');
          setState(() {
            _contentStatus = '图片已插入';
          });
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) setState(() => _contentStatus = '');
          });
        }
      } else {
        _showError(body['message'] as String? ?? '上传失败');
        setState(() => _contentStatus = '');
      }
    } catch (e) {
      _showError('图片上传失败，请稍后重试');
      setState(() => _contentStatus = '');
    }
    if (mounted) setState(() => _isUploadingContent = false);
  }

  void _insertTextAtCursor(String text) {
    final controller = _contentController;
    final selection = controller.selection;
    final currentText = controller.text;

    final newText = currentText.replaceRange(
      selection.start >= 0 ? selection.start : currentText.length,
      selection.end >= 0 ? selection.end : currentText.length,
      text,
    );

    controller.text = newText;
    final newCursorPos = (selection.start >= 0 ? selection.start : currentText.length) + text.length;
    controller.selection = TextSelection.collapsed(offset: newCursorPos);

    _contentFocusNode.requestFocus();
  }

  void _showError(String msg) {
    setState(() => _errorMsg = msg);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _errorMsg = null);
    });
  }

  Future<void> _submit() async {
    setState(() => _errorMsg = null);

    if (_titleController.text.trim().isEmpty) {
      _showError('请输入标题');
      return;
    }
    if (_earningsController.text.trim().isEmpty) {
      _showError('请输入预期收益');
      return;
    }
    if (_selectedCategory.isEmpty) {
      _showError('请选择分类');
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      _showError('请输入详细内容');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final res = await ApiService.post('/yangmao', body: {
        'title': _titleController.text.trim(),
        'earnings': _earningsController.text.trim(),
        'category': _selectedCategory,
        'difficulty': _selectedDifficulty,
        'content': _contentController.text.trim(),
        'cover_image': _uploadedImageUrl ?? '',
        'source_url': _sourceUrlController.text.trim(),
      });

      if (res['code'] == 0) {
        setState(() => _success = true);
      } else {
        _showError(res['message'] as String? ?? '发布失败');
      }
    } catch (e) {
      _showError('发布失败，请稍后重试');
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  void _reset() {
    setState(() {
      _success = false;
      _titleController.clear();
      _earningsController.clear();
      _contentController.clear();
      _sourceUrlController.clear();
      _selectedCategory = '';
      _selectedDifficulty = 'easy';
      _selectedImage = null;
      _uploadedImageUrl = null;
      _errorMsg = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_success) {
      return _buildSuccessView();
    }

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          '发布攻略',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          '发布攻略',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 0.5,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 48, color: const Color(0xFF22C55E)),
              const SizedBox(height: 16),
              const Text(
                '提交成功',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF22C55E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '你的羊毛信息已提交，等待管理员审核',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _reset,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      child: const Text('继续发布', style: TextStyle(fontSize: 15)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const MainShell()),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF333333),
                        side: const BorderSide(color: Color(0xFFE0E0E0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('返回首页', style: TextStyle(fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_errorMsg != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                border: Border.all(color: const Color(0xFFFECACA)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _errorMsg!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          _buildTextField(
            controller: _titleController,
            label: '标题',
            hint: '简洁描述这个羊毛信息',
            required: true,
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _earningsController,
                  label: '预期收益',
                  hint: '如：5~20元',
                  required: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownField(
                  label: '分类',
                  required: true,
                  value: _selectedCategory.isEmpty ? null : _selectedCategory,
                  hint: '请选择分类',
                  items: _categories,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: '难度',
                  value: _selectedDifficulty,
                  items: _difficulties.map((d) => d['value']!).toList(),
                  itemLabels: {for (var d in _difficulties) d['value']!: d['label']!},
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedDifficulty = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCoverUploadField(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _sourceUrlController,
            label: '来源链接',
            hint: 'https://...',
          ),
          const SizedBox(height: 16),

          _buildContentField(),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      '提交审核',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1A1A1A)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    String? value,
    String? hint,
    required List<String> items,
    Map<String, String>? itemLabels,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF999999)),
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              hint: hint != null
                  ? Text(hint, style: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 14))
                  : null,
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(itemLabels?[item] ?? item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoverUploadField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '封面图',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _isUploadingCover ? null : _pickCoverImage,
          child: Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFE0E0E0),
                style: BorderStyle.solid,
              ),
            ),
            child: _selectedImage != null || (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty)
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                _uploadedImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildCoverPlaceholder(),
                              ),
                      ),
                      if (_isUploadingCover)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  '上传中...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (!_isUploadingCover)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImage = null;
                                _uploadedImageUrl = null;
                              });
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : _buildCoverPlaceholder(),
          ),
        ),
      ],
    );
  }

  Widget _buildCoverPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 24, color: Colors.grey[400]),
        const SizedBox(height: 4),
        Text(
          '点击上传',
          style: TextStyle(fontSize: 11, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildContentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              '详细内容',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const Text(
              ' *',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEF4444),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  children: [
                    _buildToolbarButton(
                      icon: Icons.image,
                      label: _isUploadingContent ? '上传中...' : '插入图片',
                      onTap: _isUploadingContent ? null : _pickContentImage,
                    ),
                    _buildToolbarButton(
                      icon: Icons.format_bold,
                      label: 'B',
                      isText: true,
                      onTap: () => _insertTextAtCursor('**粗体文字**'),
                    ),
                    _buildToolbarButton(
                      icon: Icons.link,
                      label: '',
                      onTap: () => _insertTextAtCursor('[链接文字](https://)'),
                    ),
                    if (_contentStatus.isNotEmpty) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _contentStatus,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              TextFormField(
                controller: _contentController,
                focusNode: _contentFocusNode,
                maxLines: 8,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF333333),
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  hintText: '详细描述操作步骤、注意事项等...\n\n支持 Markdown 语法，可直接粘贴图片链接',
                  hintStyle: const TextStyle(
                    color: Color(0xFFBBBBBB),
                    fontSize: 14,
                    height: 1.6,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              if (_contentController.text.isNotEmpty) ...[
                Container(
                  height: 1,
                  color: const Color(0xFFF0F0F0),
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 80, maxHeight: 200),
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: MarkdownBody(
                      data: _contentController.text,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                          height: 1.6,
                        ),
                        img: const TextStyle(),
                      ),
                      imageBuilder: (uri, title, alt) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              uri.toString(),
                              fit: BoxFit.cover,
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
                                        '图片加载失败: ${uri.toString()}',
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
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required String label,
    bool isText = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
        ),
        child: isText
            ? Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: onTap != null ? const Color(0xFF555555) : const Color(0xFF999999),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: onTap != null ? const Color(0xFF555555) : const Color(0xFF999999),
                  ),
                  if (label.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: onTap != null ? const Color(0xFF555555) : const Color(0xFF999999),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
