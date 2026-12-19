import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:netmirror/constants.dart';

class TopbarButtons {
  static final TopbarButtons _instance = TopbarButtons._internal();
  factory TopbarButtons() => _instance;
  TopbarButtons._internal();

  static Widget _glass({
    required VoidCallback onPressed,
    required IconData icon,
    required String tooltip,
  }) {
    if (isDesk) {
      return IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 18, color: Colors.white),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: const Color(0xFF0F172A).withValues(alpha: 0.55),
        shape: const CircleBorder(side: BorderSide(color: Color(0xFF475569))),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 21, color: Colors.white),
        ),
      ),
    );
  }

  static Widget settingsBtn(BuildContext context) {
    return _glass(
      onPressed: () => context.push("/settings"),
      icon: Icons.settings_outlined,
      tooltip: "Settings",
    );
  }

  static Widget downloadsBtn(BuildContext context) {
    return _glass(
      onPressed: () => GoRouter.of(context).push("/downloads"),
      icon: HugeIcons.strokeRoundedDownload05,
      tooltip: "Downloads",
    );
  }

  static Widget searchBtn(BuildContext context, int ottId) {
    return _glass(
      onPressed: () => GoRouter.of(context).push("/search/$ottId"),
      icon: Icons.search,
      tooltip: "Search",
    );
  }
}
