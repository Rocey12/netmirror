import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:netmirror/constants.dart';
import 'package:netmirror/data/cookies_manager.dart';
import 'package:netmirror/data/options.dart';
import 'package:netmirror/log.dart';
import 'package:netmirror/provider/AudioTrackProvider.dart';
import 'package:netmirror/widgets/windows_titlebar_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InitialScreen extends ConsumerStatefulWidget {
  const InitialScreen({super.key});

  @override
  ConsumerState<InitialScreen> createState() => _InitialScreenState();
}

const l = L("initial");

class _InitialScreenState extends ConsumerState<InitialScreen>
    with SingleTickerProviderStateMixin {
  bool _failed = false;
  bool _slow = false;
  Timer? _slowTimer;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _initial();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _initial() async {
    if (mounted) {
      setState(() {
        _failed = false;
        _slow = false;
      });
    }
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 12), () {
      if (mounted) setState(() => _slow = true);
    });

    sp = await SharedPreferences.getInstance();
    if (!mounted) return;
    ref.read(audioTrackProvider.notifier).initial();
    SettingsOptions.initialize(sp!);
    CookiesManager.initialize();

    // Silent session check/refresh in the background. No ad page is
    // opened and no countdown is shown; we enter home as soon as a
    // valid session cookie is available.
    await CookiesManager.validate(
      onSuccess: () {
        if (!mounted) return;
        _slowTimer?.cancel();
        GoRouter.of(context).go(SettingsOptions.currentScreen, extra: 0);
      },
      onFailure: () {
        if (!mounted) return;
        _slowTimer?.cancel();
        setState(() => _failed = true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // NetMirror 3.1 identity: slate #0f172a loader/error screens, red "N"
    // logo, red spinner, and the official "Something Went Wrong / Retry"
    // error state (styles taken from the 3.1 APK decompiled bundle).
    // Session logic above is unchanged: no login ad, no counter.
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        surfaceTintColor: const Color(0xFF0F172A),
        title: windowDragArea(),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_failed) ...[
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 60,
                  color: Color(0xFF475569),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Something Went Wrong",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text.rich(
                  TextSpan(
                    text:
                        "We couldn't load the content.\n"
                        "Please visit our Website to Download New App.\n\n",
                    children: [
                      TextSpan(
                        text: "https://netmirror.app",
                        style: TextStyle(
                          color: Colors.yellow,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _initial,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF0000),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.refresh, size: 20),
                  label: const Text(
                    "Retry",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ] else ...[
                FadeTransition(
                  opacity: Tween<double>(begin: 0.75, end: 1).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: Image.asset(
                    "assets/logos/netmirror.png",
                    height: 110,
                    width: 110,
                  ),
                ),
                const SizedBox(height: 18),
                const Text.rich(
                  TextSpan(
                    text: "Net",
                    style: TextStyle(color: Color(0xFFE50914)),
                    children: [
                      TextSpan(
                        text: "Mirror",
                        style: TextStyle(color: Color(0xFFF8FAFC)),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 55,
                  height: 55,
                  child: CircularProgressIndicator(
                    color: Color(0xFFE50914),
                    strokeWidth: 4,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  _slow ? "Still connecting, almost there..." : "Loading...",
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
