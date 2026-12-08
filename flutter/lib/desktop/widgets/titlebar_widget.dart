import 'package:flutter/material.dart';

import '../../common.dart';

// Deprecated flat-blue palette kept for compatibility; the title bar itself
// is now theme-aware (see DesktopTitleBar below).
const sidebarColor = Color(0xFF10131A);
const backgroundStartColor = Color(0xFF10131A);
const backgroundEndColor = Color(0xFF10131A);

class DesktopTitleBar extends StatelessWidget {
  final Widget? child;

  const DesktopTitleBar({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? MyTheme.darkSurface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? MyTheme.darkBorder : MyTheme.border,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: child ?? Offstage(),
          )
        ],
      ),
    );
  }
}