import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TabBarWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int unreadCount;

  const TabBarWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadCount = 0,
  });

  static const _selectedColor = Color(0xFF1A1A1A);
  static const _unselectedColor = Color(0xFF999999);
  static const _accentColor = Color(0xFF55BB8A);

  static const _tabs = [
    _TabData(icon: 'assets/icons/tab_home.svg', label: '首页'),
    _TabData(icon: 'assets/icons/tab_deal.svg', label: '优惠'),
    _TabData(icon: 'assets/icons/tab_publish.svg', label: '发布'),
    _TabData(icon: 'assets/icons/tab_message.svg', label: '消息'),
    _TabData(icon: 'assets/icons/tab_profile.svg', label: '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 60 + bottomPadding,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Row(
          children: List.generate(_tabs.length, (index) {
            if (index == 2) {
              return Expanded(
                child: _buildPublishButton(),
              );
            }
            return Expanded(
              child: _buildTabItem(context, index),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTabItem(BuildContext context, int index) {
    final isSelected = currentIndex == index;
    final tab = _tabs[index];
    final mainColor = isSelected ? _selectedColor : _unselectedColor;
    final accentColor = isSelected ? _accentColor : _unselectedColor;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _ColoredSvgIcon(
                assetPath: tab.icon,
                mainColor: mainColor,
                accentColor: accentColor,
                isSelected: isSelected,
              ),
              if (index == 3 && unreadCount > 0)
                Positioned(
                  right: -8,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.all(Radius.circular(9)),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 14),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          if (isSelected)
            Text(
              tab.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: _selectedColor,
              ),
            )
          else
            Text(
              tab.label,
              style: const TextStyle(
                fontSize: 11,
                color: _unselectedColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPublishButton() {
    return GestureDetector(
      onTap: () => onTap(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/tab_publish.svg',
            width: 48,
            height: 48,
          ),
        ],
      ),
    );
  }
}

class _ColoredSvgIcon extends StatefulWidget {
  final String assetPath;
  final Color mainColor;
  final Color accentColor;
  final bool isSelected;

  const _ColoredSvgIcon({
    required this.assetPath,
    required this.mainColor,
    required this.accentColor,
    required this.isSelected,
  });

  @override
  State<_ColoredSvgIcon> createState() => _ColoredSvgIconState();
}

class _ColoredSvgIconState extends State<_ColoredSvgIcon> {
  String? _svgString;

  @override
  void initState() {
    super.initState();
    _loadSvg();
  }

  @override
  void didUpdateWidget(_ColoredSvgIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath ||
        oldWidget.mainColor != widget.mainColor ||
        oldWidget.accentColor != widget.accentColor) {
      _loadSvg();
    }
  }

  Future<void> _loadSvg() async {
    final svgString = await rootBundle.loadString(widget.assetPath);
    if (mounted) {
      setState(() {
        _svgString = svgString;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_svgString == null) {
      return const SizedBox(width: 24, height: 24);
    }

    final mainColorHex = '#${widget.mainColor.value.toRadixString(16).substring(2)}';
    final accentColorHex = '#${widget.accentColor.value.toRadixString(16).substring(2)}';
    final strokeWidth = widget.isSelected ? '1.5' : '1';

    String processedSvg = _svgString!;
    processedSvg = processedSvg.replaceAll('#1f1f1f', mainColorHex);
    processedSvg = processedSvg.replaceAll('#55BB8A', accentColorHex);
    processedSvg = processedSvg.replaceAll('#999999', mainColorHex);
    processedSvg = processedSvg.replaceAll('stroke-width="1.5"', 'stroke-width="$strokeWidth"');
    processedSvg = processedSvg.replaceAll('stroke-width="1"', 'stroke-width="$strokeWidth"');

    return SvgPicture.string(
      processedSvg,
      width: 24,
      height: 24,
    );
  }
}

class _TabData {
  final String icon;
  final String label;

  const _TabData({
    required this.icon,
    required this.label,
  });
}