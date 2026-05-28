import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../models/index.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/toast.dart';
import '../widgets/app_modal.dart';

class HelpDetailPage extends StatefulWidget {
  const HelpDetailPage({super.key});

  @override
  State<HelpDetailPage> createState() => _HelpDetailPageState();
}

class _HelpDetailPageState extends State<HelpDetailPage> {
  MutualHelp? _help;
  List<MutualHelpProof> _proofs = [];
  bool _loading = true;
  final _proofDescController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _proofImage;
  String? _proofImageUrl;
  bool _uploadingImage = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final helpId = ModalRoute.of(context)?.settings.arguments as int?;
    if (helpId != null) _fetchDetail(helpId);
  }

  @override
  void dispose() {
    _proofDescController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetail(int id) async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/mutual-helps/$id');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        setState(() {
          _help = MutualHelp.fromJson(data);
          _proofs = (data['proofs'] as List<dynamic>?)
                  ?.map((e) => MutualHelpProof.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _copyLink() async {
    if (_help == null) return;
    await Clipboard.setData(ClipboardData(text: _help!.linkUrl));
    if (mounted) Toast.success(context, '链接已复制');
  }

  Future<void> _pickProofImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked != null) {
      setState(() {
        _proofImage = File(picked.path);
        _proofImageUrl = null;
      });
    }
  }

  Future<void> _uploadProofImage() async {
    if (_proofImage == null) return;
    setState(() => _uploadingImage = true);
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/upload'),
      );
      if (ApiService.token != null) {
        request.headers['Authorization'] = 'Bearer ${ApiService.token}';
      }
      request.fields['type'] = 'proofimg';
      request.files.add(
        await http.MultipartFile.fromPath('file', _proofImage!.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (body['code'] == 0 && body['data'] != null) {
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          _proofImageUrl = data['url'] as String? ?? '';
        } else if (data is String) {
          _proofImageUrl = data;
        }
        if (mounted) Toast.success(context, '图片已上传');
      } else {
        if (mounted) Toast.show(context, body['message'] as String? ?? '上传失败');
      }
    } catch (_) {
      if (mounted) Toast.show(context, '上传失败');
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  Future<void> _submitProof() async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) {
      Navigator.pushNamed(context, '/login');
      return;
    }
    _proofDescController.clear();
    _proofImage = null;
    _proofImageUrl = null;

    AppModal.show(
      context: context,
      title: '提交完成证据',
      child: Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('请描述您已完成互助的情况', style: TextStyle(fontSize: 13, color: Color(0xFF666666))),
            const SizedBox(height: 12),
            TextField(
              controller: _proofDescController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: '例如：已完成助力，请查看...',
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickProofImage,
              child: Container(
                width: double.infinity,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: _proofImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(_proofImage!, fit: BoxFit.cover),
                            if (_proofImageUrl != null)
                              Positioned(
                                top: 4, right: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF55BB8A),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text('已上传', style: TextStyle(color: Colors.white, fontSize: 10)),
                                ),
                              ),
                          ],
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 32, color: Color(0xFF999999)),
                          SizedBox(height: 4),
                          Text('添加截图（选填）', style: TextStyle(fontSize: 12, color: Color(0xFF999999))),
                        ],
                      ),
              ),
            ),
            if (_proofImage != null && _proofImageUrl == null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _uploadingImage ? null : _uploadProofImage,
                  icon: _uploadingImage
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.cloud_upload_outlined, size: 16),
                  label: Text(_uploadingImage ? '上传中...' : '上传图片'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF55BB8A),
                    side: const BorderSide(color: Color(0xFF55BB8A)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      foregroundColor: const Color(0xFF64748B),
                    ),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final desc = _proofDescController.text.trim();
                      if (desc.isEmpty) {
                        Toast.show(context, '请填写说明');
                        return;
                      }
                      Navigator.of(context).pop();
                      await _doSubmitProof(desc);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF55BB8A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('提交'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doSubmitProof(String description) async {
    try {
      final body = <String, dynamic>{
        'description': description,
      };
      if (_proofImageUrl != null && _proofImageUrl!.isNotEmpty) {
        body['proof_image'] = _proofImageUrl;
      }
      final res = await ApiService.post('/mutual-helps/${_help!.id}/proofs', body: body);
      if (res['code'] == 0) {
        Toast.success(context, '证据已提交，等待审核');
        _fetchDetail(_help!.id);
      } else {
        Toast.show(context, res['message'] as String? ?? '提交失败');
      }
    } catch (_) {
      Toast.show(context, '提交失败');
    }
  }

  Future<void> _approveProof(MutualHelpProof proof) async {
    try {
      final res = await ApiService.put('/mutual-helps/${_help!.id}/proofs/${proof.id}/approve');
      if (res['code'] == 0) {
        Toast.success(context, '审核通过');
        _fetchDetail(_help!.id);
      } else {
        Toast.show(context, res['message'] as String? ?? '操作失败');
      }
    } catch (_) {
      Toast.show(context, '操作失败');
    }
  }

  Future<void> _rejectProof(MutualHelpProof proof) async {
    try {
      final res = await ApiService.put('/mutual-helps/${_help!.id}/proofs/${proof.id}/reject');
      if (res['code'] == 0) {
        Toast.success(context, '已拒绝');
        _fetchDetail(_help!.id);
      } else {
        Toast.show(context, res['message'] as String? ?? '操作失败');
      }
    } catch (_) {
      Toast.show(context, '操作失败');
    }
  }

  Future<void> _deleteHelp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后将返还悬赏积分'),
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
      final res = await ApiService.delete('/mutual-helps/${_help!.id}');
      if (res['code'] == 0) {
        Toast.success(context, '删除成功');
        if (mounted) Navigator.pop(context);
      }
    } catch (_) {
      Toast.show(context, '删除失败');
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
    final authService = context.watch<AuthService>();
    final currentUserId = authService.user?.id ?? 0;
    final isOwner = _help != null && _help!.userId == currentUserId;
    final isFree = _help?.rewardPoints == 0;
    final isOpen = _help?.status == 'open';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('互助详情'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _deleteHelp,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF55BB8A)))
          : _help == null
              ? const Center(child: Text('互助信息不存在'))
              : RefreshIndicator(
                  onRefresh: () => _fetchDetail(_help!.id),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildInfoCard(isFree, isOpen),
                      const SizedBox(height: 12),
                      _buildLinkCard(),
                      if (!isOwner && isOpen) ...[
                        const SizedBox(height: 12),
                        _buildSubmitButton(),
                      ],
                      const SizedBox(height: 16),
                      _buildProofsSection(isOwner),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard(bool isFree, bool isOpen) {
    final pColor = _platformColor(_help!.platform);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(_help!.platform,
                    style: TextStyle(fontSize: 12, color: pColor, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOpen
                      ? const Color(0xFF55BB8A).withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isOpen ? '进行中' : (_help!.status == 'completed' ? '已完成' : '已取消'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isOpen ? const Color(0xFF55BB8A) : Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_help!.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (_help!.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_help!.description,
                style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.monetization_on_outlined, size: 18,
                  color: isFree ? const Color(0xFF55BB8A) : const Color(0xFFFF9800)),
              const SizedBox(width: 6),
              Text(
                isFree ? '免费互助' : '悬赏 ${_help!.rewardPoints} 积分',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isFree ? const Color(0xFF55BB8A) : const Color(0xFFFF9800),
                ),
              ),
              const Spacer(),
              Icon(Icons.people_outline, size: 16, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text('${_help!.completedProofs}/${_help!.maxProofs}人已完成',
                  style: TextStyle(fontSize: 13, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLinkCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF55BB8A).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF55BB8A).withOpacity(0.15)),
      ),
      child: Row(
        children: [
          const Icon(Icons.link, size: 18, color: Color(0xFF55BB8A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _help!.linkUrl,
              style: const TextStyle(fontSize: 13, color: Color(0xFF55BB8A)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: _copyLink,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF55BB8A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text('复制', style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _submitProof,
        icon: const Icon(Icons.check_circle_outline, size: 18),
        label: const Text('我已完成，提交证据'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF55BB8A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildProofsSection(bool isOwner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('完成证据 (${_proofs.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        if (_proofs.isEmpty)
          Container(
            padding: const EdgeInsets.all(30),
            alignment: Alignment.center,
            child: Text('暂无证据提交', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          )
        else
          ..._proofs.map((proof) => _buildProofCard(proof, isOwner)),
      ],
    );
  }

  Widget _buildProofCard(MutualHelpProof proof, bool isOwner) {
    Color statusColor;
    String statusText;
    switch (proof.status) {
      case 'approved':
        statusColor = const Color(0xFF55BB8A);
        statusText = '已通过';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = '已拒绝';
        break;
      default:
        statusColor = const Color(0xFFFF9800);
        statusText = '待审核';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF55BB8A).withOpacity(0.1),
                child: Text(
                  (proof.username ?? '?')[0].toUpperCase(),
                  style: const TextStyle(color: Color(0xFF55BB8A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(proof.username ?? '匿名',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(statusText,
                    style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (proof.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(proof.description, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],
          if (proof.proofImage != null && proof.proofImage!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                proof.proofImage!,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 80,
                  color: Colors.grey[100],
                  child: Center(child: Text('图片加载失败', style: TextStyle(color: Colors.grey[400], fontSize: 12))),
                ),
              ),
            ),
          ],
          if (isOwner && proof.status == 'pending') ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => _rejectProof(proof),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    side: const BorderSide(color: Colors.red),
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text('拒绝', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => _approveProof(proof),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF55BB8A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                  child: const Text('通过', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
