import 'package:flutter/material.dart';
import '../widgets/custom_top_bar.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final List<Map<String, dynamic>> _faqList = [
    {
      'question': '羊毛信息靠谱吗？',
      'answer': '平台上的羊毛信息均由用户分享，管理员审核后展示。优惠活动具有时效性，请以官方渠道信息为准，建议参与前自行核实。',
      'open': false,
    },
    {
      'question': '如何发布羊毛信息？',
      'answer': '登录后点击底部导航栏的发布按钮，填写标题、收益、分类和详细内容即可提交，等待管理员审核通过后即可展示。',
      'open': false,
    },
    {
      'question': '发布后多久能审核通过？',
      'answer': '审核通常在24小时内完成。如果长时间未通过，可能是内容不符合规范，请检查标题是否清晰、内容是否完整。',
      'open': false,
    },
    {
      'question': '如何获得积分？',
      'answer': '积分可以通过以下方式获得：每日签到、邀请新用户注册（每位+100积分）、发布优质羊毛内容被管理员推荐等。',
      'open': false,
    },
    {
      'question': '积分有什么用？',
      'answer': '积分可以兑换现金红包，1000积分可兑换1元。前往"积分兑换"页面即可操作。',
      'open': false,
    },
    {
      'question': '如何邀请好友？',
      'answer': '登录后进入"新人邀请"页面，复制你的专属邀请链接发给好友，好友通过链接注册成功后你将获得100积分奖励。',
      'open': false,
    },
    {
      'question': '忘记密码怎么办？',
      'answer': '目前暂不支持自助找回密码，请联系管理员重置。建议使用常用邮箱注册，后续将上线密码找回功能。',
      'open': false,
    },
    {
      'question': '平台收费吗？',
      'answer': '平台完全免费，不向用户收取任何费用。所有羊毛信息均可免费浏览和使用。',
      'open': false,
    },
  ];

  void _toggleFaq(int index) {
    setState(() {
      _faqList[index]['open'] = !(_faqList[index]['open'] as bool);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: const CustomTopBar(
        title: '客服帮助',
        backgroundColor: Colors.white,
        textColor: const Color(0xFF1A1A1A),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHero(),
            _buildFaqSection(),
            _buildContactSection(),
            _buildTipsSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEFF6FF), Color(0xFFF0FDF4)],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF55BB8A).withOpacity(0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.headset_mic_outlined,
              size: 30,
              color: Color(0xFF55BB8A),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '需要帮助吗？',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '我们随时为你解答问题',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF888888),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.help_outline,
                    size: 18,
                    color: Color(0xFF55BB8A),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  '常见问题',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          ..._faqList.asMap().entries.map((entry) {
            final index = entry.key;
            final faq = entry.value;
            final isOpen = faq['open'] as bool;
            final isLast = index == _faqList.length - 1;

            return Column(
              children: [
                if (index > 0)
                  const Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Color(0xFFF0F0F0),
                  ),
                InkWell(
                  onTap: () => _toggleFaq(index),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                faq['question'] as String,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF333333),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedRotation(
                              turns: isOpen ? 0.5 : 0,
                              duration: const Duration(milliseconds: 250),
                              child: const Icon(
                                Icons.keyboard_arrow_down,
                                size: 20,
                                color: Color(0xFF999999),
                              ),
                            ),
                          ],
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              faq['answer'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF666666),
                                height: 1.7,
                              ),
                            ),
                          ),
                          crossFadeState: isOpen
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline,
                  size: 18,
                  color: Color(0xFF55BB8A),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                '联系渠道',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildContactItem(
            icon: Icons.feedback_outlined,
            title: '意见反馈',
            subtitle: '提交建议、报告问题或举报内容',
            onTap: () => Navigator.pushNamed(context, '/feedback'),
          ),
          const Divider(height: 1, indent: 56, color: Color(0xFFF5F5F5)),
          _buildContactItem(
            icon: Icons.email_outlined,
            title: '邮箱联系',
            subtitle: 'miemietu2026@outlook.com',
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF666666)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: Color(0xFFCCCCCC),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection() {
    final tips = [
      {
        'title': '关注分类筛选',
        'desc': '首页顶部有分类标签，可以按"金融薅毛"、"电商优惠"等分类快速找到感兴趣的羊毛。',
      },
      {
        'title': '善用搜索功能',
        'desc': '首页搜索框支持关键词搜索，输入关键词即可快速定位相关羊毛信息。',
      },
      {
        'title': '查看详情和评论',
        'desc': '点击任意羊毛卡片可以查看详细操作步骤、用户反馈和成功率，帮你判断是否值得参与。',
      },
      {
        'title': '分享你的经验',
        'desc': '成功薅到羊毛后，欢迎发布分享让更多人受益，优质内容还会获得额外积分奖励。',
      },
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  size: 18,
                  color: Color(0xFF55BB8A),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                '使用技巧',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...tips.asMap().entries.map((entry) {
            final index = entry.key;
            final tip = entry.value;
            final isLast = index == tips.length - 1;

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF55BB8A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip['title']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip['desc']!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF888888),
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  const Padding(
                    padding: EdgeInsets.only(left: 40, top: 14, bottom: 14),
                    child: Divider(height: 1, color: Color(0xFFF5F5F5)),
                  ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}
