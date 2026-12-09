import 'package:flutter/material.dart';
import '../app_text.dart';

/// A reusable setting tile item representing one row.
class AppSettingTile extends StatelessWidget {
  /// The main title label on the left (e.g., "Age", "Weight", "Gender")
  final String title;

  /// Optional value text displayed on the right (e.g., "35", "190 kg", "Male")
  final String? value;

  /// Custom trailing widget (replaces default arrow / switch if provided)
  final Widget? trailing;

  /// If true, displays a Switch button on the right
  final bool isSwitch;

  /// State of the switch if [isSwitch] is true
  final bool switchValue;

  /// Callback when the switch is toggled
  final ValueChanged<bool>? onSwitchChanged;

  /// Show right arrow icon when [isSwitch] is false and [trailing] is null
  final bool showArrow;

  /// Custom arrow icon (default: Icons.east / arrow_forward)
  final IconData arrowIcon;

  /// Tap callback for the entire row
  final VoidCallback? onTap;

  /// Show bottom divider line (default: true)
  final bool showDivider;

  /// Styling options
  final Color? titleColor;
  final Color? valueColor;
  final Color? arrowColor;
  final Color? dividerColor;

  const AppSettingTile({
    super.key,
    required this.title,
    this.value,
    this.trailing,
    this.isSwitch = false,
    this.switchValue = false,
    this.onSwitchChanged,
    this.showArrow = true,
    this.arrowIcon = Icons.east,
    this.onTap,
    this.showDivider = true,
    this.titleColor,
    this.valueColor,
    this.arrowColor,
    this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: isSwitch ? null : onTap,
          borderRadius: BorderRadius.circular(4),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48.0),
            padding: EdgeInsets.symmetric(
              vertical: isSwitch ? 4.0 : 12.0,
              horizontal: 4.0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Left Title using AppText
                Expanded(
                  child: AppText.label(
                    title,
                    color: titleColor ?? Colors.grey,
                  ),
                ),

                const SizedBox(width: 12),

                // 2. Right Value Text using AppText
                if (value != null && value!.isNotEmpty) ...[
                  AppText.label(
                    value!,
                    color: valueColor ?? Colors.grey,
                  ),
                  const SizedBox(width: 12),
                ],

                // 3. Trailing Action Widget (Custom Widget vs Switch vs Arrow)
                if (trailing != null)
                  trailing!
                else if (isSwitch)
                  SizedBox(
                    height: 32,
                    child: Switch.adaptive(
                      value: switchValue,
                      onChanged: onSwitchChanged,
                      activeTrackColor: const Color(0xFF0F2240),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                else if (showArrow)
                  Icon(
                    arrowIcon,
                    size: 20,
                    color: arrowColor ?? const Color(0xFF0F2240),
                  ),
              ],
            ),
          ),
        ),

        // 4. Bottom Divider
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.8,
            color: dividerColor ?? Colors.grey.shade300,
          ),
      ],
    );
  }
}

/// A section block with a header title (e.g. "ADDITIONAL DATA") and a list of setting tiles.
class AppSettingSection extends StatelessWidget {
  /// Section header title (e.g., "ADDITIONAL DATA")
  final String? title;

  /// Custom Color for the section header
  final Color? titleColor;

  /// List of setting tiles / widgets
  final List<Widget> children;

  /// Padding around the entire section
  final EdgeInsetsGeometry padding;

  const AppSettingSection({
    super.key,
    this.title,
    this.titleColor,
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section Header Title using AppText
          if (title != null && title!.isNotEmpty) ...[
            AppText.subHeading(
              title!.toUpperCase(),
              color: titleColor ?? const Color(0xFF0F2240),
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 12),
          ],

          // List of Tiles
          ...children,
        ],
      ),
    );
  }
}
