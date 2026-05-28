import 'package:flutter/material.dart';
import '../widgets/simple_toast.dart';
import '../services/api_service.dart';
import '../widgets/custom_top_bar.dart';

class CheckinPage extends StatefulWidget {
  const CheckinPage({super.key});

  @override
  State<CheckinPage> createState() => _CheckinPageState();
}

class _CheckinPageState extends State<CheckinPage> {
  Map<String, dynamic> _status = {};
  Map<String, dynamic>? _checkinResult;
  bool _loading = false;
  bool _checking = false;
  late DateTime _currentMonth;
  List<String> _checkedDates = [];

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _loadStatus();
    _loadCalendar();
  }

  Future<void> _loadStatus() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/checkin/status');
      if (res['code'] == 0 && res['data'] != null) {
        setState(() {
          _status = res['data'] as Map<String, dynamic>;
        });
      }
    } catch (e) {
      showToast('获取签到状态失败');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadCalendar() async {
    try {
      final res = await ApiService.get(
          '/checkin/calendar?year=${_currentMonth.year}&month=${_currentMonth.month}');
      if (res['code'] == 0 && res['data'] != null) {
        setState(() {
          _checkedDates =
              List<String>.from(res['data']['checkedDates'] as List? ?? []);
        });
      }
    } catch (e) {
      debugPrint('加载日历失败: $e');
    }
  }

  Future<void> _doCheckin() async {
    if (_status['checkedIn'] == true || _checking) return;

    setState(() => _checking = true);
    try {
      final res = await ApiService.post('/checkin');
      if (res['code'] == 0 && res['data'] != null) {
        setState(() {
          _checkinResult = res['data'] as Map<String, dynamic>;
          _status['checkedIn'] = true;
          _status['streak'] = res['data']['streak'] ?? _status['streak'];
          _status['points'] = res['data']['totalPoints'] ?? _status['points'];
          _status['total'] = (_status['total'] ?? 0) + 1;
          final todayStr = DateTime.now().toIso8601String().substring(0, 10);
          if (!_checkedDates.contains(todayStr)) {
            _checkedDates.add(todayStr);
          }
        });
        showToast('签到成功！');
      } else {
        showToast(res['message'] as String? ?? '签到失败');
      }
    } catch (e) {
      showToast('签到失败');
    } finally {
      setState(() => _checking = false);
    }
  }

  void _prevMonth() {
    setState(() {
      if (_currentMonth.month == 1) {
        _currentMonth = DateTime(_currentMonth.year - 1, 12, 1);
      } else {
        _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
      }
      _checkedDates = [];
      _loadCalendar();
    });
  }

  void _nextMonth() {
    setState(() {
      if (_currentMonth.month == 12) {
        _currentMonth = DateTime(_currentMonth.year + 1, 1, 1);
      } else {
        _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
      }
      _checkedDates = [];
      _loadCalendar();
    });
  }

  List<Map<String, dynamic>> _buildCalendarCells() {
    final year = _currentMonth.year;
    final month = _currentMonth.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0).day;

    int startWeekday = firstDay.weekday % 7;

    final cells = <Map<String, dynamic>>[];
    for (int i = 0; i < startWeekday; i++) {
      cells.add({'day': null, 'checked': false, 'isToday': false});
    }

    final checkedSet = _checkedDates.toSet();
    final today = DateTime.now();
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';

    for (int d = 1; d <= lastDay; d++) {
      final dateStr = '$monthStr-${d.toString().padLeft(2, '0')}';
      final isChecked = checkedSet.contains(dateStr);
      final isToday = year == today.year &&
          month == today.month &&
          d == today.day;
      cells.add({'day': d, 'checked': isChecked, 'isToday': isToday});
    }

    return cells;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomTopBar(
        title: '每日签到',
        backgroundColor: Colors.white,
        textColor: Color(0xFF1A1A1A),
      ),
      body: _loading && _status.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 32),
                  child: Column(
                    children: [
                      const Text(
                        '每日签到',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 28),
                      _buildStats(),
                      const SizedBox(height: 28),
                      _buildCheckinButton(),
                      if (_checkinResult != null) ...[
                        const SizedBox(height: 20),
                        _buildCheckinResult(),
                      ],
                      const SizedBox(height: 24),
                      _buildCalendar(),
                      const SizedBox(height: 28),
                      _buildRules(),
                      const SizedBox(height: 20),
                      _buildRedeemEntry(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem('${_status['points'] ?? 0}', '当前积分'),
        _buildStatItem('${_status['streak'] ?? 0}', '连续签到'),
        _buildStatItem('${_status['total'] ?? 0}', '总签到天数'),
      ],
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckinButton() {
    final checkedIn = _status['checkedIn'] == true;

    return SizedBox(
      width: 200,
      height: 48,
      child: ElevatedButton(
        onPressed: checkedIn ? null : _doCheckin,
        style: ElevatedButton.styleFrom(
          backgroundColor: checkedIn ? const Color(0xFFD0D0D0) : null,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD0D0D0),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
        ),
        child: Text(
          checkedIn ? '今日已签到' : '立即签到',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildCheckinResult() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F9FF), Color(0xFFE6F7FF)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: Color(0xFF1A1A1A), width: 4),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎉 签到成功！',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '获得 ${_checkinResult!['pointsEarned'] ?? 0} 积分',
            style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
          ),
          if (_checkinResult!['bonus30'] == true) ...[
            const SizedBox(height: 6),
            const Text(
              '连续签到30天，额外奖励30积分！',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFFFF6B35),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          if (_checkinResult!['bonus365'] == true) ...[
            const SizedBox(height: 6),
            const Text(
              '连续签到365天，额外奖励300积分！',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFFFF6B35),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final cells = _buildCalendarCells();
    final weekdays = ['一', '二', '三', '四', '五', '六', '日'];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _prevMonth,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(Icons.chevron_left,
                    size: 15, color: Color(0xFF666666)),
              ),
            ),
            const SizedBox(width: 24),
            Text(
              '${_currentMonth.year}年${_currentMonth.month}月',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(width: 24),
            GestureDetector(
              onTap: _nextMonth,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(Icons.chevron_right,
                    size: 15, color: Color(0xFF666666)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: weekdays
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFBBBBBB),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Wrap(
          children: cells.map((cell) {
            if (cell['day'] == null) {
              return SizedBox(
                width: (MediaQuery.of(context).size.width - 96) / 7,
                height: 48,
              );
            }

            final isChecked = cell['checked'] as bool;
            final isToday = cell['isToday'] as bool;

            Color bgColor = Colors.transparent;
            Color? borderColor;
            double borderWidth = 0;

            if (isChecked && isToday) {
              bgColor = const Color(0xFFE6FFE6);
              borderColor = const Color(0xFF52C41A);
              borderWidth = 1.5;
            } else if (isChecked) {
              bgColor = const Color(0xFFF0FAF0);
              borderColor = const Color(0xFFD0E8D0);
              borderWidth = 1;
            } else if (isToday) {
              bgColor = const Color(0xFFFFF3E0);
            }

            return SizedBox(
              width: (MediaQuery.of(context).size.width - 96) / 7,
              height: 48,
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: borderWidth > 0
                      ? Border.all(color: borderColor!, width: borderWidth)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${cell['day']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF333333),
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (isChecked)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: const BoxDecoration(
                          color: Color(0xFF52C41A),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF52C41A),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  '已签到',
                  style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFFF6B35), width: 2),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  '今天',
                  style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                ),
              ],
            ),
          ],
        ),
      ],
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
            '签到规则',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 10),
          _buildRuleItem('每日签到可获得 1积分'),
          _buildRuleItem('连续签到30天以上，每次签到额外获得 30积分'),
          _buildRuleItem('连续签到365天，一次性获得 300积分 奖励'),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text) {
    final parts = text.split(RegExp(r'(\d+积分)'));
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
          children: parts.map((part) {
            if (part.contains('积分')) {
              return TextSpan(
                text: part,
                style: const TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontWeight: FontWeight.bold,
                ),
              );
            }
            return TextSpan(text: part);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRedeemEntry() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/redeem'),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_outlined,
                    color: Color(0xFF2E7D32),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '积分兑换',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '1000积分 = 1元红包',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Icon(Icons.chevron_right,
                size: 16, color: Color(0xFF666666)),
          ],
        ),
      ),
    );
  }
}
