import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/index.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_dialog.dart';
import '../widgets/app_modal.dart';
import '../widgets/toast.dart';

class PddTeamPage extends StatefulWidget {
  const PddTeamPage({super.key});

  @override
  State<PddTeamPage> createState() => _PddTeamPageState();
}

class _PddTeamPageState extends State<PddTeamPage> {
  List<PddInvite> _invites = <PddInvite>[];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchInvites();
  }

  Future<void> _fetchInvites() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/pdd-invites');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => PddInvite.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        setState(() {
          _invites = list;
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteInvite(PddInvite invite) async {
    final confirmed = await CustomDialog.show(
      context: context,
      title: '确认删除',
      message: '确定要删除这条邀请吗？',
      cancelText: '取消',
      confirmText: '删除',
      confirmColor: const Color(0xFFE74C3C),
    );
    if (!confirmed) return;

    try {
      final res = await ApiService.delete('/pdd-invites/${invite.id}');
      if (res['code'] == 0) {
        Toast.success(context, '删除成功');
        _fetchInvites();
      }
    } catch (_) {
      if (mounted) {
        Toast.show(context, '删除失败');
      }
    }
  }

  Future<void> _copyInvite(PddInvite invite) async {
    try {
      final res = await ApiService.post('/pdd-invites/${invite.id}/copy');
      if (res['code'] == 0) {
        await Clipboard.setData(ClipboardData(text: invite.inviteCode));
        if (mounted) {
          Toast.success(context, '已复制到剪贴板');
        }
        _fetchInvites();
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: invite.inviteCode));
      if (mounted) {
        Toast.success(context, '已复制到剪贴板');
      }
    }
  }

  void _showCreateDialog() {
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    AppModal.show(
      context: context,
      title: '发布邀请码',
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: codeController,
                decoration: InputDecoration(
                  hintText: '请输入邀请码',
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? '请输入邀请码' : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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
                        if (!formKey.currentState!.validate()) return;
                        final res = await ApiService.post('/pdd-invites', body: {
                          'invite_code': codeController.text.trim(),
                          'description': '',
                        });
                        if (res['code'] == 0) {
                          if (mounted) {
                            Navigator.of(context).pop();
                            _fetchInvites();
                            Toast.success(context, '发布成功');
                          }
                        } else {
                          if (mounted) {
                            Toast.show(context, res['message'] as String? ?? '发布失败');
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF55BB8A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('发布'),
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

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final currentUserId = authService.user?.id ?? 0;
    final isAdmin = authService.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('百亿补贴组队'),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: _showCreateDialog,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('发布'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchInvites,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _invites.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.group_outlined, size: 56, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text(
                                '暂无组队邀请，快来发布吧',
                                style: TextStyle(color: Colors.grey[400], fontSize: 14),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _showCreateDialog,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('发布邀请码'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _invites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final invite = _invites[index];
                      final canDelete = isAdmin || invite.userId == currentUserId;
                      return _buildInviteCard(invite, canDelete);
                    },
                  ),
      ),
    );
  }

  Widget _buildInviteCard(PddInvite invite, bool canDelete) {
    return Container(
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
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF10B981).withOpacity(0.1),
                child: Text(
                  (invite.username ?? '?')[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invite.username ?? '匿名用户',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      _formatTime(invite.createdAt),
                      style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
              if (canDelete)
                InkWell(
                  onTap: () => _deleteInvite(invite),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE74C3C)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '删除',
                      style: TextStyle(
                        color: Color(0xFFE74C3C),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    invite.inviteCode,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _copyInvite(invite),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          '复制',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (invite.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              invite.description,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.content_copy, size: 13, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text(
                '已复制 ${invite.copies} 次',
                style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
    );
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
}