import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:netmirror/constants.dart';
import 'package:netmirror/data/options.dart';
import 'package:netmirror/db/db.dart';
import 'package:netmirror/downloader/downloader.dart';
import 'package:netmirror/log.dart';
import 'package:netmirror/routes.dart';
import 'package:netmirror/widgets/ott_drawer.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize MediaKit for video playback
  MediaKit.ensureInitialized();
  L.only = [];
  L.logLevel = LogLevel.debug;
  // L.stackStrace = true;

  if (isDesk) {
    await windowManager.ensureInitialized();
    const WindowOptions windowOptions = WindowOptions(
      size: Size(400, 720),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // if (isDesk) {
  //   databaseFactory = databaseFactoryFfi;
  // }

  await DB.instance.database;
  Downloader.instance;

  // if (!isDesk) {
  //   await Workmanager().initialize(
  //     callbackDispatcher,
  //     isInDebugMode: true,
  //   );
  // }

  runApp(ProviderScope(overrides: [], child: MainApp()));
}

/// NetMirror 3.1 identity palette (from official APK decompiled styles):
/// slate background #0f172a, muted slate #475569/#94a3b8, text #f8fafc,
/// Netflix red #e50914, accents #ff8f00 / #028fdb.
const themeColor = Color(0xFFE50914);
const kAccent = Color(0xFFE50914);
const kBackground = Color(0xFF0F172A);
const kSurface = Color(0xFF1E293B);
const kSurfaceElevated = Color(0xFF334155);
const kMuted = Color(0xFF94A3B8);
const darkScheme = ColorScheme.dark(
  primary: kAccent,
  onPrimary: Colors.white,
  secondary: Color(0xFFFF8F00),
  tertiary: Color(0xFF028FDB),
  surface: kSurface,
  onSurface: Color(0xFFF8FAFC),
  surfaceContainerHighest: kSurfaceElevated,
  outline: Color(0xFF475569),
  error: Color(0xFFFF6B6B),
);

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(handleKeyEvent);
    // WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(handleKeyEvent);
    super.dispose();
  }

  bool handleKeyEvent(KeyEvent e) {
    if (e is! KeyDownEvent) return false;
    final hk = HardwareKeyboard.instance;
    final lk = e.logicalKey;
    final isMeta = Platform.isMacOS ? hk.isMetaPressed : hk.isControlPressed;
    final ottIndex = getOttIndexFromRoute(SettingsOptions.currentScreen);

    if (lk == LogicalKeyboardKey.escape) {
      routes.pop();
      return true;
    } else if (lk == LogicalKeyboardKey.arrowLeft &&
        isMeta &&
        !hk.isAltPressed) {
      routes.pop();
      return true;
    } else if (lk == LogicalKeyboardKey.comma && isMeta) {
      routes.push("/settings");
      return true;
    } else if (lk == LogicalKeyboardKey.keyJ && isMeta) {
      routes.push("/downloads");
      return true;
    } else if (lk == LogicalKeyboardKey.keyF && isMeta) {
      routes.push("/search/$ottIndex");
      return true;
    } else if (lk == LogicalKeyboardKey.keyH && isMeta) {
      routes.push("/history");
      return true;
    } else if (lk == LogicalKeyboardKey.keyU && isMeta) {
      routes.push("/profile");
      return true;
    }
    return false;
  }

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) async {
  //   log("============== App State: $state ==============");
  //   if (state == AppLifecycleState.detached ||
  //       state == AppLifecycleState.paused) {
  // pauseFlags.updateAll((key, value) => true);

  // runs when app closed
  // DownloadHelper.instance.continueDownloadAfterAppOpen();
  // log("Ids: $ids");
  // log("App closed");
  // Workmanager().registerOneOffTask(
  //   "downloadTask",
  //   "downloadTask",
  //   // inputData: {"downloadId": ids[0]},
  //   existingWorkPolicy: ExistingWorkPolicy.replace,
  // );
  // }
  // }

  final theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: darkScheme,
    scaffoldBackgroundColor: kBackground,
    canvasColor: kBackground,
    splashFactory: InkRipple.splashFactory,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: Colors.white, fontSize: 16, height: 1.35),
      bodyMedium: TextStyle(
        color: Color(0xFFF8FAFC),
        fontSize: 14,
        height: 1.35,
      ),
      bodySmall: TextStyle(color: kMuted, fontSize: 12),
      labelLarge: TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    appBarTheme: AppBarTheme(
      toolbarHeight: isDesk ? 28 : 52,
      centerTitle: false,
      backgroundColor: kBackground,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Color(0xFFF8FAFC),
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: isDesk ? 14 : 20,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: kSurface,
      selectedColor: Colors.white,
      labelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.w700,
      ),
      side: const BorderSide(color: Color(0xFF475569)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurface,
      hintStyle: const TextStyle(color: kMuted),
      prefixIconColor: kMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF475569)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF475569)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAccent, width: 1.4),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: kBackground,
      selectedItemColor: Colors.white,
      unselectedItemColor: kMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kBackground,
      indicatorColor: kSurfaceElevated,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? Colors.white : kMuted,
        ),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      showDragHandle: true,
      dragHandleColor: Color(0xFF475569),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: const TextStyle(color: kMuted, fontSize: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: kSurfaceElevated,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: kAccent,
      linearTrackColor: Color(0xFF334155),
      circularTrackColor: Color(0xFF334155),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF334155),
      thickness: 0.7,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Colors.white,
      textColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return kMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return kAccent;
        return const Color(0xFF475569);
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: kBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    return MaterialApp.router(
      title: 'NovaPlay',
      key: GlobalKey(),
      debugShowCheckedModeBanner: false,
      darkTheme: theme,
      theme: theme,
      routerConfig: routes,
    );
  }
}

// @pragma('vm:entry-point')
// void callbackDispatcher() {
//   Workmanager().executeTask((task, inputData) async {
//     if (task == "downloadTask") {
//       logger.f("Download task started");
//       final ids = await DownloadDb.instance.downloadingIds();
//       // final downloadId = inputData!["downloadId"]! as int;
//       await DownloadDb.instance.processDownload(ids[0]);
//       // await DownloadHelper.instance.continueDownloadAfterAppOpen();
//       return true;
//     }
//     return true;
//   });
// }
