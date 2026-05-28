import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/simple_toast.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_top_bar.dart';

class RedeemPage extends StatefulWidget {
  const RedeemPage({super.key});

  @override
  State<RedeemPage> createState() => _RedeemPageState();
}

class _RedeemPageState extends State<RedeemPage> {
  int _currentPoints = 0;
  int? _redeemPoints;
  bool _loading = false;
  Map<String, dynamic>? _redeemResult;
  final _pointsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  @override
  void dispose() {
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _loadPoints() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/checkin/status');
      if (res['code'] == 0 && res['data'] != null) {
        setState(() {
          _currentPoints = res['data']['points'] as int? ?? 0;
        });
      }
    } catch (e) {
      showToast('加载积分失败');
    } finally {
      setState(() => _loading = false);
    }
  }

  bool get _canRedeem {
    if (_redeemPoints == null || _redeemPoints! <= 0) return false;
    if (_redeemPoints! % 1000 != 0) return false;
    if (_redeemPoints! > _currentPoints) return false;
    return true;
  }

  String get _redeemButtonText {
    if (_redeemPoints == null || _redeemPoints! <= 0) return '请输入兑换积分';
    if (_redeemPoints! % 1000 != 0) return '积分必须是1000的倍数';
    if (_redeemPoints! > _currentPoints) return '积分不足';
    return '兑换 ${(_redeemPoints! / 1000).toStringAsFixed(2)} 元红包';
  }

  Future<void> _handleRedeem() async {
    if (!_canRedeem || _loading) return;

    setState(() => _loading = true);
    try {
      final res = await ApiService.post('/checkin/redeem', body: {
        'points': _redeemPoints,
      });
      if (res['code'] == 0 && res['data'] != null) {
        setState(() {
          _redeemResult = res['data'] as Map<String, dynamic>;
          _currentPoints = _redeemResult!['remainingPoints'] as int? ?? 0;
          _redeemPoints = null;
          _pointsController.clear();
        });
        showToast('兑换成功！');
      } else {
        showToast(res['message'] as String? ?? '兑换失败');
      }
    } catch (e) {
      showToast('兑换失败');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomTopBar(
        title: '积分兑换',
        backgroundColor: Colors.white,
        textColor: Color(0xFF1A1A1A),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    '积分兑换',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _buildPointsInfo(),
                const SizedBox(height: 28),
                _buildRedeemForm(),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _canRedeem && !_loading ? _handleRedeem : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canRedeem ? null : const Color(0xFFD0D0D0),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFD0D0D0),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _loading ? '兑换中...' : _redeemButtonText,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                if (_redeemResult != null) ...[
                  const SizedBox(height: 24),
                  _buildRedeemResult(),
                ],
                const SizedBox(height: 28),
                _buildRules(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPointsInfo() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A1A), Color(0xFF444444)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Column(
            children: [
              Text(
                '$_currentPoints',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '当前积分',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '1000 积分 = 1 元红包',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedeemForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '兑换积分',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _pointsController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    hintText: '请输入积分（1000的倍数）',
                    hintStyle: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _redeemPoints = int.tryParse(value);
                    });
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildQuickButton('1000'),
            const SizedBox(width: 8),
            _buildQuickButton('5000'),
            const SizedBox(width: 8),
            _buildQuickButton('10000'),
          ],
        ),
        if (_redeemPoints != null && _redeemPoints! > 0) ...[
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 13, color: Color(0xFF52C41A)),
              children: [
                const TextSpan(text: '可兑换 '),
                TextSpan(
                  text: (_redeemPoints! / 1000).toStringAsFixed(2),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: ' 元红包'),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickButton(String value) {
    return GestureDetector(
      onTap: () {
        _pointsController.text = value;
        setState(() {
          _redeemPoints = int.parse(value);
        });
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        alignment: Alignment.center,
        child: Text(
          value,
          style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
        ),
      ),
    );
  }

  Widget _buildRedeemResult() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F9FF), Color(0xFFE6F7FF)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: Color(0xFF52C41A), width: 4),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎉 兑换成功！',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          _buildResultLine(
              '扣除积分', '${_redeemResult!['redeemedPoints'] ?? 0}'),
          _buildResultLine('获得红包', '${_redeemResult!['yuan'] ?? '0'} 元'),
          _buildResultLine(
              '剩余积分', '${_redeemResult!['remainingPoints'] ?? 0}'),
        ],
      ),
    );
  }

  Widget _buildResultLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label：',
            style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF52C41A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRules() {
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '兑换规则',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 10),
          _buildRuleItem('1000 积分可兑换 1 元红包'),
          _buildRuleItem('兑换积分必须是 1000 的倍数'),
          _buildRuleItem('兑换后的红包将在 1-3 个工作日内发放'),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 20),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF888888),
          height: 1.5,
        ),
      ),
    );
  }
}
