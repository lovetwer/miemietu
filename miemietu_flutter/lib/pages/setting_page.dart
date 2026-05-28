import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/simple_toast.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_top_bar.dart';
import '../main.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool _notificationEnabled = true;
  String _cacheSize = '0 KB';

  String _currentVersion = '';
  int _currentVersionCode = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _currentVersion = info.version;
      _currentVersionCode = int.tryParse(info.buildNumber) ?? 0;
    });
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationEnabled = prefs.getBool('notification_enabled') ?? true;
      _cacheSize = '1.2 MB';
    });
  }

  Future<void> _toggleNotification(bool value) async {
    setState(() => _notificationEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_enabled', value);
    showToast(value ? '通知已开启' : '通知已关闭');
  }

  void _handleClearCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除缓存'),
        content: const Text('确定要清除本地缓存吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      imageCache.clear();
      imageCache.clearLiveImages();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cached_data');
      setState(() => _cacheSize = '0 KB');
      showToast('缓存已清除');
    }
  }

  Future<void> _checkUpdate() async {
    showToast('正在检查更新...');
    try {
      final res = await ApiService.get('/app/latest');
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final latestVersionCode = data['version_code'] as int? ?? 0;
        final latestVersionName = data['version_name'] as String? ?? '';
        final changelog = data['changelog'] as String? ?? '';
        final apkUrl = data['apk_url'] as String? ?? '';
        final forceUpdate = data['force_update'] as int? ?? 0;

        if (latestVersionCode > _currentVersionCode) {
          if (mounted) _showUpdateDialog(latestVersionName, changelog, apkUrl, forceUpdate == 1);
        } else {
          showToast('已是最新版本');
        }
      } else {
        showToast(res['message'] ?? '检查更新失败');
      }
    } catch (e) {
      showToast('网络错误，请稍后重试');
    }
  }

  void _showUpdateDialog(String versionName, String changelog, String apkUrl, bool forceUpdate) {
    showDialog(
      context: context,
      barrierDismissible: !forceUpdate,
      builder: (ctx) => AlertDialog(
        title: const Text('发现新版本'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '版本：v$versionName',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            if (changelog.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('更新内容：', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(changelog, style: const TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.5)),
            ],
            if (forceUpdate) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '此版本为强制更新，请更新后再使用',
                  style: TextStyle(fontSize: 12, color: Color(0xFFE53935)),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!forceUpdate)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('稍后更新'),
            ),
          TextButton(
            onPressed: () async {
              if (apkUrl.isNotEmpty) {
                final uri = Uri.parse(apkUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              }
            },
            child: const Text('立即更新'),
          ),
        ],
      ),
    );
  }

  void _showUsernameDialog() {
    final authService = context.read<AuthService>();
    final user = authService.user;
    final controller = TextEditingController(text: user?.username ?? '');
    String? errorMsg;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('修改用户名'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: '请输入新用户名',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  errorText: errorMsg,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.length < 2) {
                  setDialogState(() => errorMsg = '用户名至少2个字符');
                  return;
                }
                try {
                  final res = await ApiService.post('/auth/profile', body: {
                    'username': newName,
                  });
                  if (res['code'] == 0) {
                    await authService.fetchMe();
                    showToast('用户名已更新');
                    Navigator.of(context).pop();
                  } else {
                    setDialogState(() => errorMsg = res['message'] ?? '更新失败');
                  }
                } catch (e) {
                  setDialogState(() => errorMsg = '网络错误');
                }
              },
              child: const Text('确认修改'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmailDialog() {
    final authService = context.read<AuthService>();
    final user = authService.user;
    final controller = TextEditingController(text: user?.email ?? '');
    String? errorMsg;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('修改邮箱'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: '请输入新邮箱',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  errorText: errorMsg,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final newEmail = controller.text.trim();
                if (newEmail.isEmpty) {
                  setDialogState(() => errorMsg = '请输入邮箱');
                  return;
                }
                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(newEmail)) {
                  setDialogState(() => errorMsg = '邮箱格式不正确');
                  return;
                }
                try {
                  final res = await ApiService.post('/auth/profile', body: {
                    'email': newEmail,
                  });
                  if (res['code'] == 0) {
                    await authService.fetchMe();
                    showToast('邮箱已更新');
                    Navigator.of(context).pop();
                  } else {
                    setDialogState(() => errorMsg = res['message'] ?? '更新失败');
                  }
                } catch (e) {
                  setDialogState(() => errorMsg = '网络错误');
                }
              },
              child: const Text('确认修改'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPasswordDialog() {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('修改密码'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: '原密码',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: '新密码（至少6位）',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: '确认新密码',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  errorText: errorMsg,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                if (oldController.text.isEmpty) {
                  setDialogState(() => errorMsg = '请输入原密码');
                  return;
                }
                if (newController.text.length < 6) {
                  setDialogState(() => errorMsg = '新密码至少6位');
                  return;
                }
                if (newController.text != confirmController.text) {
                  setDialogState(() => errorMsg = '两次密码不一致');
                  return;
                }
                showToast('功能开发中');
              },
              child: const Text('确认修改'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('关于我们'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🐑', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              '咩咩图',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const Text(
              '一个分享薅羊毛攻略的平台',
              style: TextStyle(fontSize: 13, color: Color(0xFF999999)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '在这里，你可以发现各种优惠活动、薅羊毛攻略，也可以分享自己的经验。',
                style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.6),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('隐私政策'),
        content: const SingleChildScrollView(
          child: Text(
            '更新日期：2024年1月1日\n\n'
            '一、信息收集\n'
            '我们仅收集您主动提供的信息，包括：注册信息（用户名、邮箱）、发布内容（您分享的优惠信息、邀请码）、设备信息（浏览器类型、操作系统）。\n\n'
            '二、信息使用\n'
            '您的信息仅用于以下用途：提供和维护平台服务、处理您的反馈和投诉、发送服务相关通知。\n\n'
            '三、信息保护\n'
            '我们采用行业标准的安全措施保护您的个人信息，包括数据加密、访问控制等。\n\n'
            '四、信息共享\n'
            '未经您同意，我们不会向第三方共享您的个人信息，但法律法规要求或保护平台及用户权益的情况除外。\n\n'
            '五、Cookie使用\n'
            '我们使用Cookie来维持登录状态和优化用户体验。',
            style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('用户协议'),
        content: const SingleChildScrollView(
          child: Text(
            '更新日期：2024年1月1日\n\n'
            '一、服务说明\n'
            '咩咩图是一个信息分享平台，用户可在本平台分享优惠活动、薅羊毛攻略等内容。\n\n'
            '二、用户责任\n'
            '用户在使用本平台时应遵守中华人民共和国相关法律法规，不得发布虚假、误导性信息或违法违规内容。\n\n'
            '三、内容规范\n'
            '用户发布的内容应真实有效，尊重原创，文明用语。\n\n'
            '四、免责声明\n'
            '本平台发布的优惠信息来源于用户分享，平台不对信息的真实性、有效性做担保。用户应自行判断优惠活动的风险。\n\n'
            '五、违规处理\n'
            '对于违反本协议的用户，平台有权删除违规内容、暂时或永久封禁账号。',
            style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提示'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认退出'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authService = context.read<AuthService>();
      await authService.logout();
      if (mounted) {
        showToast('已退出登录');
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainShell()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.user;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomTopBar(
        title: '设置',
        backgroundColor: Colors.white,
        textColor: Color(0xFF1A1A1A),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('个人资料'),
            _buildCard([
              _buildProfileItem(
                label: '头像',
                trailing: CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFF0F0F0),
                  child: user?.avatar != null
                      ? ClipOval(
                          child: Image.network(user!.avatar!, width: 36, height: 36, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Text(user.username?.substring(0, 1) ?? '?')))
                      : Text(user?.username?.substring(0, 1) ?? '?', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '用户名',
                value: user?.username ?? '',
                onTap: _showUsernameDialog,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '邮箱',
                value: user?.email ?? '',
                onTap: _showEmailDialog,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '身份',
                value: isAdmin ? '管理员' : '普通用户',
                disabled: true,
              ),
            ]),
            const SizedBox(height: 12),
            _buildSectionTitle('账号设置'),
            _buildCard([
              _buildProfileItem(
                label: '修改密码',
                onTap: _showPasswordDialog,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '消息通知',
                trailing: Switch(
                  value: _notificationEnabled,
                  onChanged: _toggleNotification,
                  activeColor: const Color(0xFF1A1A1A),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            _buildSectionTitle('通用设置'),
            _buildCard([
              _buildProfileItem(
                label: '清除缓存',
                value: _cacheSize,
                onTap: _handleClearCache,
              ),
            ]),
            if (isAdmin) ...[
              const SizedBox(height: 12),
              _buildSectionTitle('管理功能'),
              _buildCard([
                _buildProfileItem(
                  label: '后台管理',
                  onTap: () async {
                    final uri = Uri.parse('https://miemietu.800820882.xyz/admin');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ]),
            ],
            const SizedBox(height: 12),
            _buildSectionTitle('关于'),
            _buildCard([
              _buildProfileItem(
                label: '关于我们',
                onTap: _showAboutDialog,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '当前版本',
                value: 'v$_currentVersion',
                onTap: _checkUpdate,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '意见反馈',
                onTap: () => Navigator.pushNamed(context, '/feedback'),
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '隐私政策',
                onTap: _showPrivacyDialog,
              ),
              _buildDivider(),
              _buildProfileItem(
                label: '用户协议',
                onTap: _showTermsDialog,
              ),
            ]),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _handleLogout,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE53935)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    foregroundColor: const Color(0xFFE53935),
                  ),
                  child: const Text(
                    '退出登录',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '本平台仅提供信息分享服务，所有优惠信息来源于用户分享，不代表本平台立场。',
                    style: TextStyle(fontSize: 11, color: Color(0xFF999999), height: 1.6),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '本平台提及的第三方品牌名称、商标等均属于其各自所有者，仅用于信息描述，不构成任何商业关联。',
                    style: TextStyle(fontSize: 11, color: Color(0xFF999999), height: 1.6),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '使用本平台即表示您同意我们的用户协议和隐私政策。',
                    style: TextStyle(fontSize: 11, color: Color(0xFF999999), height: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF999999),
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildProfileItem({
    required String label,
    String? value,
    Widget? trailing,
    bool disabled = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: disabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (value != null)
                    disabled
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              value,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
                            ),
                          )
                        : Text(
                            value,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
                          ),
                  if (trailing != null) trailing,
                  if (onTap != null && !disabled)
                    const Icon(Icons.chevron_right, size: 16, color: Color(0xFFCCCCCC)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: const Color(0xFFF5F5F5),
      margin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
