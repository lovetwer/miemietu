import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/index.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Yangmao> _allPosts = <Yangmao>[];
  List<Yangmao> _filteredPosts = <Yangmao>[];
  bool _loadingPosts = false;
  String _activeTab = 'all';

  CheckinStatus? _checkinStatus;
  bool _loadingCheckin = false;
  bool _checkingIn = false;

  int _totalPublished = 0;
  int _totalApproved = 0;
  int _totalViews = 0;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final tabs = ['all', 'pending', 'approved', 'rejected'];
      setState(() {
        _activeTab = tabs[_tabController.index];
      });
      _filterPosts();
    }
  }

  Future<void> _loadData() async {
    await Future.wait([
      _fetchPosts(),
      _fetchCheckinStatus(),
    ]);
  }

  Future<void> _fetchPosts() async {
    final authService = context.read<AuthService>();
    final user = authService.user;
    if (user == null) return;

    setState(() => _loadingPosts = true);

    try {
      final res = await ApiService.get('/yangmao', params: {'author_id': user.id.toString()});
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => Yangmao.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        setState(() {
          _allPosts = list;
          _totalPublished = list.length;
          _totalApproved = list.where((p) => p.status == 'approved').length;
          _totalViews = list.fold(0, (sum, p) => sum + p.views);
          _filterPosts();
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loadingPosts = false);
    }
  }

  Future<void> _fetchCheckinStatus() async {
    setState(() => _loadingCheckin = true);
    try {
      final res = await ApiService.get('/checkin/status');
      if (res['code'] == 0) {
        setState(() {
          _checkinStatus = CheckinStatus.fromJson(res['data'] as Map<String, dynamic>);
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loadingCheckin = false);
    }
  }

  void _filterPosts() {
    final status = _activeTab;
    setState(() {
      _filteredPosts = status == 'all'
          ? _allPosts
          : _allPosts.where((p) => p.status == status).toList();
    });
  }

  Future<void> _doCheckin() async {
    if (_checkinStatus?.checkedIn == true) return;
    setState(() => _checkingIn = true);
    try {
      final res = await ApiService.post('/checkin');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final authService = context.read<AuthService>();
        setState(() {
          _checkinStatus = CheckinStatus(
            checkedIn: true,
            streak: data['streak'] as int? ?? 0,
            pointsEarned: data['points_earned'] as int?,
            totalPoints: data['total_points'] as int?,
          );
        });
        final totalPoints = data['total_points'] as int?;
        if (totalPoints != null) {
          authService.updatePoints(totalPoints);
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('签到失败，请重试')),
        );
      }
    } finally {
      setState(() => _checkingIn = false);
    }
  }

  Future<void> _deletePost(Yangmao post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条发布吗？此操作不可撤销。'),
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
      final res = await ApiService.delete('/yangmao/${post.id}');
      if (res['code'] == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除成功')),
        );
        _fetchPosts();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除失败')),
        );
      }
    }
  }

  Future<void> _pickAvatar() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery, maxWidth: 512);
    if (picked == null) return;

    try {
      final uri = Uri.parse('${ApiService.baseUrl}/upload');
      final request = http.MultipartRequest('POST', uri);
      final token = ApiService.token;
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(await http.MultipartFile.fromPath('file', picked.path));
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['code'] == 0 && data['data'] != null) {
        final avatarUrl = data['data']['url'] as String? ?? '';
        await ApiService.put('/auth/profile', body: {'avatar': avatarUrl});
        context.read<AuthService>().updateAvatar(avatarUrl);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('头像更新成功')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('头像上传失败')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.user;

    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            padding: EdgeInsets.only(left: 12, right: 12, top: 12 + statusBarHeight, bottom: 12),
            color: const Color(0xFFF5F5F5),
            child: Column(
              children: [
                if (user != null) _buildProfileCard(user),
                _buildCheckinCard(),
                _buildPostsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(User user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // User info section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: const Color(0xFFF0F0F0),
                        ),
                        child: user.avatar.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.network(
                                  user.avatar,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _defaultAvatar(),
                                ),
                              )
                            : _defaultAvatar(),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.camera_alt, size: 12, color: Color(0xFF888888)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.username,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F7FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              user.isAdmin ? '管理员' : '会员',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF1989FA),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pushNamed(context, '/setting'),
                    icon: SvgPicture.asset(
                      'assets/icons/settings.svg',
                      width: 15,
                      height: 15,
                      colorFilter: const ColorFilter.mode(Color(0xFF666666), BlendMode.srcIn),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Divider
          Container(height: 1, color: const Color(0xFFF0F0F0)),
          // Stats section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('积分', '${context.watch<AuthService>().user?.points ?? 0}'),
                Container(width: 1, height: 28, color: const Color(0xFFF0F0F0)),
                _statItem('发布', '$_totalPublished'),
                Container(width: 1, height: 28, color: const Color(0xFFF0F0F0)),
                _statItem('通过', '$_totalApproved'),
                Container(width: 1, height: 28, color: const Color(0xFFF0F0F0)),
                _statItem('浏览', '$_totalViews'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE0E0E0), Color(0xFFBDBDBD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Center(
        child: Icon(Icons.person, size: 32, color: Colors.white),
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckinCard() {
    final status = _checkinStatus;
    final checkedIn = status?.checkedIn ?? false;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/checkin'),
      child: Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF55BB8A), Color(0xFF7DD3A4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  SvgPicture.asset('assets/icons/checkin.svg', width: 36, height: 36),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '每日签到',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        checkedIn
                            ? '今日已签到'
                            : '已连续签到 ${status?.streak ?? 0} 天',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: checkedIn
                    ? Colors.white.withOpacity(0.35)
                    : Colors.white,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: (checkedIn || _checkingIn) ? null : _doCheckin,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      _checkingIn
                          ? '签到中...'
                          : checkedIn
                              ? '已签到'
                              : '签到',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: checkedIn ? Colors.white : const Color(0xFF55BB8A),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsSection() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '我的发布',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                '${_filteredPosts.length} 条',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF999999),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(4),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: const Color(0xFF55BB8A),
              unselectedLabelColor: const Color(0xFF666666),
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 13),
              padding: EdgeInsets.zero,
              labelPadding: EdgeInsets.zero,
              tabs: const [
                Tab(text: '全部'),
                Tab(text: '待审核'),
                Tab(text: '已通过'),
                Tab(text: '已驳回'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildPostList(),
        ],
      ),
    );
  }

  Widget _buildPostList() {
    if (_loadingPosts) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(Color(0xFF55BB8A)),
            ),
          ),
        ),
      );
    }

    if (_filteredPosts.isEmpty) {
      return SizedBox(
        width: double.infinity,
        child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              _activeTab == 'all' ? '还没有发布内容' : '暂无数据',
              style: const TextStyle(
                color: Color(0xFF666666),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (_activeTab == 'all') ...[
              const SizedBox(height: 4),
              Text(
                '快来发布第一条优惠信息吧~',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/publish');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF55BB8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                  elevation: 0,
                ),
                child: const Text(
                  '去发布',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        ),
      );
    }

    return Column(
      children: [
        for (final post in _filteredPosts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildPostItem(post),
          ),
      ],
    );
  }

  Widget _buildPostItem(Yangmao post) {
    final canDelete = post.status == 'pending' || post.status == 'rejected';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        post.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _statusTag(post.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  post.earnings,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF55BB8A),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      post.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SvgPicture.asset(
                      'assets/icons/eye.svg',
                      width: 11,
                      height: 11,
                      colorFilter: const ColorFilter.mode(Color(0xFF999999), BlendMode.srcIn),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${post.views}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF999999),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDDDDD),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(post.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
                if (post.status == 'rejected' && post.rejectReason.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2F0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '驳回原因：${post.rejectReason}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFFF4D4F),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (canDelete)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: GestureDetector(
                onTap: () => _deletePost(post),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/delete.svg',
                      width: 15,
                      height: 15,
                      colorFilter: const ColorFilter.mode(Color(0xFFFF4D4F), BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusTag(String status) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'approved':
        bg = const Color(0xFFF0FFF4);
        fg = const Color(0xFF52C41A);
        label = '已通过';
        break;
      case 'rejected':
        bg = const Color(0xFFFFF1F0);
        fg = const Color(0xFFFF4D4F);
        label = '已驳回';
        break;
      default:
        bg = const Color(0xFFFFF7E6);
        fg = const Color(0xFFFAAD14);
        label = '待审核';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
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
