import 'package:flutter/material.dart';
import '../models/index.dart';

class YangmaoCard extends StatelessWidget {
  final Yangmao item;
  final VoidCallback onTap;

  const YangmaoCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCoverImage(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle(),
                  const SizedBox(height: 6),
                  _buildEarnings(),
                  const SizedBox(height: 8),
                  _buildFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverImage() {
    if (item.coverImage.isNotEmpty) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              item.coverImage,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: _buildCategoryBadge(item.category),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5F0), Color(0xFFFFE8DC)],
          ),
        ),
        child: const Center(
          child: Text('🐑', style: TextStyle(fontSize: 36)),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      item.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
        height: 1.4,
      ),
    );
  }

  Widget _buildEarnings() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        item.earnings,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFEA580C),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: item.authorAvatar != null && item.authorAvatar!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.network(
                          item.authorAvatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 12,
                            color: Color(0xFF999999),
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        size: 12,
                        color: Color(0xFF999999),
                      ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  item.authorName ?? '匿名',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(
              Icons.remove_red_eye,
              size: 12,
              color: Color(0xFFBBBBBB),
            ),
            const SizedBox(width: 2),
            Text(
              '${item.views}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFBBBBBB),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryBadge(String category) {
    Color bgColor;
    Color textColor;

    switch (category) {
      case '金融薅毛':
        bgColor = const Color(0xFF3B82F6);
        textColor = Colors.white;
        break;
      case '电商优惠':
        bgColor = const Color(0xFF8B5CF6);
        textColor = Colors.white;
        break;
      case '话费流量':
        bgColor = const Color(0xFF06B6D4);
        textColor = Colors.white;
        break;
      case '会员权益':
        bgColor = const Color(0xFFF59E0B);
        textColor = Colors.white;
        break;
      default:
        bgColor = const Color(0xFF6B7280);
        textColor = Colors.white;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
