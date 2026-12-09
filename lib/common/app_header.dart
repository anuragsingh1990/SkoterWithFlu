import 'package:flutter/material.dart';
import '../app_text.dart';

class AppHeader extends StatelessWidget {
  /// Background image asset path
  final String imagePath;

  /// Total height of the header
  final double height;

  /// Main title text shown at bottom left
  final String? title;

  /// Subtitle / label text shown under title
  final String? subtitle;

  /// Custom title widget if text is not enough
  final Widget? titleWidget;

  /// Custom bottom content replacing default title/subtitle
  final Widget? bottomWidget;

  /// Control left back button visibility
  final bool showBackButton;

  /// Leading icon (default: Icons.arrow_back)
  final IconData leadingIcon;

  /// Callback when back button is tapped
  final VoidCallback? onBackPressed;

  /// Control right action icons visibility
  final bool showNotificationIcon;
  final VoidCallback? onNotificationTap;

  final bool showFavoriteIcon;
  final VoidCallback? onFavoriteTap;

  final bool showMoreIcon;
  final VoidCallback? onMoreTap;

  /// Custom extra actions widgets
  final List<Widget>? customActions;

  const AppHeader({
    super.key,
    this.imagePath = 'assets/images/dashboard.jpg',
    this.height = 240.0,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.bottomWidget,
    this.showBackButton = true,
    this.leadingIcon = Icons.arrow_back,
    this.onBackPressed,
    this.showNotificationIcon = false,
    this.onNotificationTap,
    this.showFavoriteIcon = false,
    this.onFavoriteTap,
    this.showMoreIcon = false,
    this.onMoreTap,
    this.customActions,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Mutable Background Image
          Image.asset(
            imagePath,
            fit: BoxFit.cover,
          ),

          // 2. Gradient Overlay for Contrast
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.65),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),

          // 3. Top Action Bar
          Positioned(
            top: topPadding + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left Icon (Back Button)
                if (showBackButton)
                  _buildHeaderIconButton(
                    icon: leadingIcon,
                    onTap: onBackPressed ?? () => Navigator.of(context).maybePop(),
                  )
                else
                  const SizedBox.shrink(),

                // Right Action Icons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showNotificationIcon) ...[
                      _buildHeaderIconButton(
                        icon: Icons.notifications_outlined,
                        onTap: onNotificationTap,
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (showFavoriteIcon) ...[
                      _buildHeaderIconButton(
                        icon: Icons.favorite_border,
                        onTap: onFavoriteTap,
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (showMoreIcon) ...[
                      _buildHeaderIconButton(
                        icon: Icons.more_vert,
                        onTap: onMoreTap,
                      ),
                      const SizedBox(width: 8),
                    ],
                    ...?customActions,
                  ],
                ),
              ],
            ),
          ),

          // 4. Bottom Title Section
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: bottomWidget ??
                titleWidget ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null && title!.isNotEmpty)
                      AppText.heading(title!, color: Colors.white),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      AppText.label(subtitle!, color: Colors.white70),
                    ],
                  ],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIconButton({
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          icon: Icon(icon, color: Colors.black87),
          onPressed: onTap,
          constraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          padding: const EdgeInsets.all(8),
        ),
      ),
    );
  }
}
