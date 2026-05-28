import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _primaryColor = Color(0xFF10B981);
const Color _primaryDark = Color(0xFF059669);

class LotteryNotifyPage extends StatelessWidget {
  const LotteryNotifyPage({super.key});

  Future<void> _openUrl() async {
    final uri = Uri.parse('https://cpcx.800820882.xyz');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFCFE),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHero(context),
            _buildPainPoint(),
            _buildFeatures(),
            _buildLotteryTypes(),
            _buildSteps(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ===== Hero =====
  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFE0F7FA),
            Color(0xFFE8F5E9),
            Color(0xFFFFF8E1),
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '● 免费通知服务',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF047857),
              ),
            ),
          ),
          const SizedBox(height: 14),
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
                height: 1.3,
              ),
              children: [
                TextSpan(text: '彩票开奖\n'),
                TextSpan(
                  text: '通知助手',
                  style: TextStyle(color: _primaryDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '不再手动查彩票，开奖即刻收到邮件通知',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _openUrl,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primaryColor, _primaryDark],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '立即体验',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== Pain point =====
  Widget _buildPainPoint() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFEF2F2)),
        ),
        child: Row(
          children: [
            // Sad face
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFCA5A5), width: 2),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 14,
                    left: 11,
                    child: _dot(const Color(0xFFEF4444)),
                  ),
                  Positioned(
                    top: 14,
                    right: 11,
                    child: _dot(const Color(0xFFEF4444)),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Transform.rotate(
                        angle: 3.14159,
                        child: Container(
                          width: 14,
                          height: 7,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Color(0xFFEF4444), width: 2),
                              left: BorderSide(color: Color(0xFFEF4444), width: 2),
                              right: BorderSide(color: Color(0xFFEF4444), width: 2),
                            ),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(14),
                              bottomRight: Radius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '你是不是也这样？',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '买了彩票，开奖后忘查看，错过兑奖时间。每次都要打开网页手动输入号码对比…',
                    style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.7),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  // ===== Features =====
  Widget _buildFeatures() {
    final features = [
      {
        'icon': Icons.notifications_active_rounded,
        'color': const Color(0xFF10B981),
        'title': '自动开奖通知',
        'desc': '开奖后系统自动比对号码，第一时间推送',
      },
      {
        'icon': Icons.mark_email_read_rounded,
        'color': const Color(0xFF3B82F6),
        'title': '邮件直达',
        'desc': '中奖结果直达邮箱，无需手动查询',
      },
      {
        'icon': Icons.check_circle_outline_rounded,
        'color': const Color(0xFFF59E0B),
        'title': '精准匹配',
        'desc': '智能比对中奖等级与金额，不错过奖金',
      },
      {
        'icon': Icons.shield_outlined,
        'color': const Color(0xFFEC4899),
        'title': '隐私安全',
        'desc': '彩票信息严格保密，仅用于开奖通知',
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        children: [
          _sectionHeader('核心功能', '为什么选择我们'),
          const SizedBox(height: 16),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _featureItem(
              icon: f['icon'] as IconData,
              color: f['color'] as Color,
              title: f['title'] as String,
              desc: f['desc'] as String,
            ),
          )),
        ],
      ),
    );
  }

  Widget _featureItem({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3F4F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Lottery types =====
  Widget _buildLotteryTypes() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        children: [
          _sectionHeader('支持彩种', '全覆盖主流彩票'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _lotteryCard(
                badge: 'SSQ',
                badgeColor: const Color(0xFFEF4444),
                badgeBg: const Color(0xFFFEF2F2),
                name: '双色球',
                freq: '每周二 / 四 / 日开奖',
                redBalls: ['03', '11', '18', '22', '26', '31'],
                blueBalls: ['09'],
                rule: '6红 + 1蓝',
                borderColor: const Color(0xFFFEE2E2),
              )),
              const SizedBox(width: 12),
              Expanded(child: _lotteryCard(
                badge: 'DLT',
                badgeColor: const Color(0xFFF59E0B),
                badgeBg: const Color(0xFFFFFBEB),
                name: '大乐透',
                freq: '每周一 / 三 / 六开奖',
                redBalls: ['05', '12', '19', '25', '33'],
                blueBalls: ['04', '11'],
                rule: '5前区 + 2后区',
                borderColor: const Color(0xFFFEF3C7),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lotteryCard({
    required String badge,
    required Color badgeColor,
    required Color badgeBg,
    required String name,
    required String freq,
    required List<String> redBalls,
    required List<String> blueBalls,
    required String rule,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: badgeColor)),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2937))),
                  Text(freq, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 5,
            runSpacing: 5,
            children: [
              ...redBalls.map((b) => _miniBall(b, const Color(0xFFEF4444))),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Text('+', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFD1D5DB))),
              ),
              ...blueBalls.map((b) => _miniBall(b, const Color(0xFF3B82F6))),
            ],
          ),
          const SizedBox(height: 8),
          Text(rule, style: const TextStyle(fontSize: 10, color: Color(0xFFD1D5DB))),
        ],
      ),
    );
  }

  Widget _miniBall(String num, Color color) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
        ),
      ),
      child: Center(
        child: Text(num, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }

  // ===== Steps =====
  Widget _buildSteps() {
    final steps = [
      {'num': '01', 'title': '注册账号', 'desc': '访问网站注册并登录'},
      {'num': '02', 'title': '录入彩票', 'desc': '添加你的双色球或大乐透号码'},
      {'num': '03', 'title': '坐等开奖', 'desc': '开奖日系统自动比对号码'},
      {'num': '04', 'title': '收到通知', 'desc': '中奖结果即刻邮件送达'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        children: [
          _sectionHeader('如何使用', '四步搞定'),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: steps.map((s) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['num']!,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: _primaryColor,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(s['title']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
                  const SizedBox(height: 3),
                  Text(s['desc']!, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  // ===== Section header =====
  Widget _sectionHeader(String tag, String title) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(tag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _primaryDark)),
        ),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
      ],
    );
  }
}
