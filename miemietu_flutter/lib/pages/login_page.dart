import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'dart:math';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_dialog.dart';
import '../widgets/toast.dart';
import 'account_login_page.dart';
import 'email_login_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _loading = false;

  Future<void> _pushLogin(Widget page) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted && result == true) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleOneClickLogin() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      String deviceId = prefs.getString('device_id') ?? '';
      if (deviceId.isEmpty) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rng = Random();
        deviceId = List.generate(32, (_) => chars[rng.nextInt(chars.length)]).join();
        await prefs.setString('device_id', deviceId);
      }

      final response = await ApiService.post('/auth/device', body: {
        'device_id': deviceId,
        'platform': 'android',
        'user_agent': 'miemietu-flutter',
      });

      if (response['code'] == 0 && response['data'] != null) {
        final data = response['data'];
        await ApiService.setToken(data['token'] as String);

        // 更新 AuthService 登录状态
        final authService = context.read<AuthService>();
        authService.updateUser(data['user']);

        if (mounted) {
          if (data['isNew'] == true && data['credentials'] != null) {
            _showCredentialsDialog(
              data['credentials']['username'],
              data['credentials']['password'],
            );
          } else {
            Navigator.of(context).pop(true);
          }
        }
      } else {
        if (mounted) {
          Toast.show(context, response['message'] ?? '登录失败');
        }
      }
    } catch (e) {
      if (mounted) {
        Toast.show(context, '网络错误，请重试');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showCredentialsDialog(String username, String password) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: '注册成功',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '请保存您的账号密码，可用于其他方式登录',
              style: TextStyle(fontSize: 14, color: Color(0xFF666666), height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildCredentialRow('账号', username),
            const SizedBox(height: 8),
            _buildCredentialRow('密码', password),
          ],
        ),
        confirmText: '我已保存，进入首页',
        barrierDismissible: false,
        onConfirm: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop(true);
        },
      ),
    );
  }

  Widget _buildCredentialRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(value, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: IconButton(
                  icon: const Icon(Icons.close, size: 24, color: Color(0xFF94A3B8)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildLogo(),
                    const SizedBox(height: 40),
                    _buildPrimaryButton(),
                    const SizedBox(height: 32),
                    _buildDivider(),
                    const SizedBox(height: 28),
                    _buildLoginOptions(),
                    const SizedBox(height: 40),
                    _buildRegisterLink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(10),
          child: Image.asset(
            'assets/icons/logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            children: [
              TextSpan(
                text: '咩咩',
                style: TextStyle(color: Color(0xFF1E293B)),
              ),
              TextSpan(
                text: '兔',
                style: TextStyle(color: Color(0xFF55BB8A)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _loading ? null : _handleOneClickLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF55BB8A),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flash_on, size: 18),
            SizedBox(width: 6),
            Text(
              '一键登录',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '其他方式登录',
            style: TextStyle(
              fontSize: 12,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
      ],
    );
  }

  Widget _buildLoginOptions() {
    return Row(
      children: [
        Expanded(
          child: _buildOptionButton(
            icon: 'assets/icons/account_login.svg',
            label: '账号登录',
            onTap: () => _pushLogin(const AccountLoginPage()),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildOptionButton(
            icon: 'assets/icons/email_login.svg',
            label: '邮箱登录',
            onTap: () => _pushLogin(const EmailLoginPage()),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            SvgPicture.asset(icon, width: 32, height: 32),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '还没有账号？',
          style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegisterPage()),
            );
          },
          child: const Text(
            ' 立即注册',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF55BB8A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
