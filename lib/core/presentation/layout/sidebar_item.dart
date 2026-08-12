import 'package:flutter/material.dart';

class SidebarItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final bool isCollapsed;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool isPinned;

  const SidebarItem({
    super.key,
    required this.title,
    required this.icon,
    this.isSelected = false,
    required this.isCollapsed,
    required this.onTap,
    this.badgeCount,
    this.isPinned = false,
  });

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Microsoft Admin Center Style colors
    final bgColor = widget.isSelected
        ? colorScheme.primaryContainer.withValues(alpha: 0.5)
        : _isHovered ? colorScheme.surfaceContainerHighest : Colors.transparent;

    final iconColor = widget.isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant;
    final textColor = widget.isSelected ? colorScheme.primary : colorScheme.onSurface;

    Widget itemContent = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6.0),
        border: Border(
          left: BorderSide(
            color: widget.isSelected ? colorScheme.primary : Colors.transparent,
            width: 3.0,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (value) => setState(() => _isHovered = value),
          borderRadius: BorderRadius.circular(6.0),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.isCollapsed ? 0 : 12.0),
            child: Row(
              mainAxisAlignment: widget.isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(widget.icon, size: 20, color: iconColor),
                if (!widget.isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: textColor,
                        fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.isPinned)
                    Icon(Icons.push_pin, size: 14, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                  if (widget.badgeCount != null && widget.badgeCount! > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.badgeCount.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return widget.isCollapsed
        ? Tooltip(message: widget.title, preferBelow: false, child: itemContent)
        : itemContent;
  }
}