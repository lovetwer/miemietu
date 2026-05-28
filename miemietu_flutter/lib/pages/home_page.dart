import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/simple_toast.dart';
import '../models/index.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/yangmao_card.dart';

const Color _primaryColor = Color(0xFF55BB8A);
const Color _bgColor = Color(0xFFF5F5F5);

class HomePage extends StatefulWidget {
  final VoidCallback? onLoadComplete;

  const HomePage({super.key, this.onLoadComplete});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> _hotKeywords = ['红包', '外卖', '话费充值', '免费流量', '立减金'];
  final List<String> _categories = ['推荐', '金融薅毛', '电商优惠', '话费流量', '会员权益', '其他'];

  final List<Map<String, dynamic>> _quickActions = [
    {'icon': 'assets/icons/hometoola.png', 'label': '每日签到'},
    {'icon': 'assets/icons/hometoolb.png', 'label': '薅毛攻略'},
    {'icon': 'assets/icons/hometoolc.png', 'label': '平台互助'},
    {'icon': 'assets/icons/hometoold.png', 'label': '新人邀请'},
    {'icon': 'assets/icons/hometoole.png', 'label': '客服帮助'},
  ];

  List<Yangmao> _yangmaoList = <Yangmao>[];
  List<HotActivity> _hotActivities = <HotActivity>[];
  CheckinStatus? _checkinStatus;
  int _pendingProofsCount = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  static const int _pageSize = 10;
  String _currentCategory = '推荐';

  final PageController _bannerController = PageController();
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  Timer? _debounceTimer;
  final TextEditingController _searchController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _debounceTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    if (_hotActivities.length > 1) {
      _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (_hotActivities.isEmpty) return;
        _currentBannerIndex = (_currentBannerIndex + 1) % _hotActivities.length;
        if (_bannerController.hasClients) {
          _bannerController.animateToPage(
            _currentBannerIndex,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadYangmaoList(refresh: true),
      _loadHotActivities(),
      _loadCheckinStatus(),
      _loadPendingProofsCount(),
    ]);
    setState(() => _isLoading = false);
    widget.onLoadComplete?.call();
  }

  String _searchKeyword = '';

  Future<void> _loadYangmaoList({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    if (!_hasMore && !refresh) return;

    final categoryParam = _currentCategory == '推荐' ? '' : _currentCategory;

    try {
      final params = <String, String>{
        'page': _currentPage.toString(),
        'size': _pageSize.toString(),
      };
      if (categoryParam.isNotEmpty) {
        params['category'] = categoryParam;
      }
      if (_searchKeyword.isNotEmpty) {
        params['keyword'] = _searchKeyword;
      }
      final res = await ApiService.get('/yangmao', params: params);
      if (res['code'] == 0 && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final list = (data['list'] as List<dynamic>?)
                ?.map((e) => Yangmao.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        final total = data['total'] as int? ?? 0;
        if (mounted) {
          setState(() {
            if (refresh) {
              _yangmaoList = list;
            } else {
              _yangmaoList.addAll(list);
            }
            _hasMore = _yangmaoList.length < total;
            _currentPage++;
          });
        }
      }
    } catch (e) {
      debugPrint('加载羊毛列表失败: $e');
    }
  }

  Future<void> _loadHotActivities() async {
    try {
      final res = await ApiService.get('/hot-activities');
      if (res['code'] == 0 && res['data'] != null) {
        final list = (res['data'] as List<dynamic>?)
                ?.map((e) => HotActivity.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        if (mounted) {
          setState(() => _hotActivities = list);
          _startBannerTimer();
        }
      }
    } catch (e) {
      debugPrint('加载热门活动失败: $e');
    }
  }

  Future<void> _loadCheckinStatus() async {
    try {
      final authService = context.read<AuthService>();
      if (!authService.isLoggedIn) return;
      final res = await ApiService.get('/checkin/status');
      if (res['code'] == 0 && res['data'] != null) {
        if (mounted) {
          setState(() {
            _checkinStatus = CheckinStatus.fromJson(res['data'] as Map<String, dynamic>);
          });
        }
      }
    } catch (e) {
      debugPrint('加载签到状态失败: $e');
    }
  }

  Future<void> _loadPendingProofsCount() async {
    try {
      final authService = context.read<AuthService>();
      if (!authService.isLoggedIn) return;
      final res = await ApiService.get('/proofs/pending-count');
      if (res['code'] == 0 && res['data'] != null) {
        if (mounted) {
          setState(() {
            _pendingProofsCount = res['data']['count'] as int? ?? 0;
          });
        }
      }
    } catch (e) {
      debugPrint('加载待审核数量失败: $e');
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        setState(() => _isLoadingMore = true);
        _loadYangmaoList().then((_) {
          if (mounted) setState(() => _isLoadingMore = false);
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    await _loadInitialData();
  }

  void _onSearch(String keyword) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchKeyword = keyword;
      _loadYangmaoList(refresh: true);
    });
  }

  void _onQuickActionTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamed(context, '/checkin');
        break;
      case 1:
        Navigator.pushNamed(context, '/guide');
        break;
      case 2:
        Navigator.pushNamed(context, '/help');
        break;
      case 3:
        Navigator.pushNamed(context, '/invite');
        break;
      case 4:
        Navigator.pushNamed(context, '/support');
        break;
    }
  }

  void _onBannerTap(HotActivity activity) {
    if (activity.linkUrl.startsWith('/')) {
      if (activity.linkUrl.startsWith('/detail/')) {
        final idStr = activity.linkUrl.replaceAll('/detail/', '');
        final id = int.tryParse(idStr);
        if (id != null) {
          Navigator.pushNamed(context, '/detail', arguments: id);
          return;
        }
      }
      Navigator.pushNamed(context, activity.linkUrl);
    } else if (activity.linkUrl.isNotEmpty) {
      _launchExternalUrl(activity.linkUrl);
    }
  }

  void _launchExternalUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      showToast('无法打开链接: $url');
    }
  }

  void _navigateToDetail(Yangmao yangmao) {
    Navigator.pushNamed(context, '/detail', arguments: yangmao.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: _primaryColor,
        child: CustomScrollView(
          clipBehavior: Clip.none,
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            if (_hotActivities.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildBannerCard(),
                ),
              ),
            SliverToBoxAdapter(child: _buildCategoryTabs()),
            if (_yangmaoList.isEmpty && !_isLoading)
              SliverFillRemaining(child: _buildEmptyView())
            else
              _buildWaterfallGrid(),
            if (_isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_rounded, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 12),
              Text(
                '暂无内容',
                style: TextStyle(fontSize: 15, color: Colors.grey[400]),
              ),
              const SizedBox(height: 6),
              Text(
                '快去发布第一条薅羊毛攻略吧',
                style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            Color(0xFFC2F8DE),
            Color(0xFFEDF9F3),
          ],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00FFFFFF),
              Color(0xFFF5F5F5),
            ],
          ),
        ),
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                bottom: 6,
              ),
              child: _buildTitleRow(),
            ),
            _buildSearchBar(),
            _buildHotKeywords(),
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      children: [
        Transform.translate(
          offset: const Offset(-6, 0),
          child: Row(
            children: [
              Transform.translate(
                offset: const Offset(4, 0),
                child: Image.asset(
                  'assets/icons/logohome.png',
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: '咩咩',
                      style: TextStyle(
                        color: const Color(0xFF1A1A1A),
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1,
                      ),
                    ),
                    const TextSpan(
                      text: '兔',
                      style: TextStyle(
                        color: Color(0xFF55BB8A),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Transform.translate(
                offset: const Offset(0, 4),
                child: const Text(
                  '薅羊毛攻略平台',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF999999),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/checkin'),
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Image.asset('assets/icons/hometopa.png', width: 22, height: 22),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/messages'),
          child: Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Image.asset('assets/icons/hometopb.png', width: 22, height: 22),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.search, size: 16, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _onSearch,
                style: const TextStyle(fontSize: 13, color: Color(0xFF333333)),
                decoration: const InputDecoration(
                  hintText: '搜索优惠、薅羊毛攻略...',
                  hintStyle: TextStyle(fontSize: 13, color: Color(0xFF999999)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onSearch(_searchController.text),
              child: const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('|', style: TextStyle(fontSize: 13, color: Color(0xFFCCCCCC))),
                    SizedBox(width: 8),
                    Text('搜索', style: TextStyle(fontSize: 13, color: Color(0xFF1A1A1A), fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotKeywords() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: List.generate(_hotKeywords.length, (index) {
          return GestureDetector(
            onTap: () {
              _searchController.text = _hotKeywords[index];
              _onSearch(_hotKeywords[index]);
            },
            child: Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? 0 : 12,
                right: 0,
              ),
              child: Text(
                _hotKeywords[index],
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF999999),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_quickActions.length, (index) {
          final action = _quickActions[index];
          return GestureDetector(
            onTap: () => _onQuickActionTap(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Image.asset(
                      action['icon'] as String,
                      width: 32,
                      height: 32,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Text(
                    action['label'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF333333),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBannerCard() {
    if (_hotActivities.isEmpty) return const SizedBox.shrink();
    final sorted = List<HotActivity>.from(_hotActivities);
    final rightItems = sorted.take(2).toList();
    final leftItems = sorted.length > 2 ? sorted.sublist(2) : <HotActivity>[];
    return SizedBox(
      height: 170,
      child: Row(
        children: [
          if (leftItems.isNotEmpty) ...[
            Expanded(
              flex: 3,
              child: _buildLeftCarousel(leftItems),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 4,
            child: Column(
              children: List.generate(rightItems.length, (i) {
                final activity = rightItems[i];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < rightItems.length - 1 ? 8 : 0),
                    child: _buildActivityCard(activity),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftCarousel(List<HotActivity> items) {
    if (items.length == 1) return _buildActivityCard(items[0], showTag: true);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: PageView.builder(
        controller: _bannerController,
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _buildActivityCard(items[index], showTag: true);
        },
      ),
    );
  }

  Widget _buildActivityCard(HotActivity activity, {bool showTag = false}) {
    return GestureDetector(
      onTap: () => _onBannerTap(activity),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Color(int.parse(activity.color.replaceFirst('#', '0xFF'))),
          image: activity.imageUrl.isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(activity.imageUrl),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: SizedBox(
                  height: 70,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (showTag)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF4757),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '热门',
                            style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      if (showTag) const SizedBox(height: 6),
                      Text(
                        activity.title,
                        style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activity.description,
                        style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.85)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1),
        ),
      ),
      child: SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            final isSelected = category == _currentCategory;
            return GestureDetector(
              onTap: () {
                setState(() => _currentCategory = category);
                _loadYangmaoList(refresh: true);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? _primaryColor : const Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isSelected)
                      Container(
                        width: 20,
                        height: 3,
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWaterfallGrid() {
    final leftItems = <Yangmao>[];
    final rightItems = <Yangmao>[];
    for (var i = 0; i < _yangmaoList.length; i++) {
      if (i % 2 == 0) {
        leftItems.add(_yangmaoList[i]);
      } else {
        rightItems.add(_yangmaoList[i]);
      }
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: leftItems
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: YangmaoCard(
                            item: item,
                            onTap: () => _navigateToDetail(item),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                children: rightItems
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: YangmaoCard(
                            item: item,
                            onTap: () => _navigateToDetail(item),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}