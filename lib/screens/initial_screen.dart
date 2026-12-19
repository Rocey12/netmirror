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
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.black,
        title: windowDragArea(),
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.1,
            colors: [Color(0xFF2A0608), Colors.black],
            stops: [0.0, 0.75],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: Tween<double>(begin: 0.75, end: 1).animate(
                CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
              ),
              child: Image.asset(
                "assets/logos/netflix.png",
                height: 110,
                width: 110,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              "NETMIRROR",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 6,
              ),
            ),
            const SizedBox(height: 36),
            if (_failed) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "Couldn't connect. Check your internet and try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _initial,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE50914),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Try Again",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ] else ...[
              const SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(
                  color: Color(0xFFE50914),
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                _slow ? "Still connecting, almost there..." : "Loading...",
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
