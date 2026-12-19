import 'dart:convert';
import 'dart:developer';

import 'package:netmirror/api/get_initial.dart';
import 'package:netmirror/constants.dart';

class CookiesManager {
  static final CookiesManager _instance = CookiesManager._internal();
  factory CookiesManager() => _instance;
  CookiesManager._internal();

  static String? _tHashT;
  static DateTime? _tHashTExpire;
  static String? _addhash;
  static String? _resourceKey;
  static DateTime? _resourceExpire;

  static Future<void> initialize() async {
    final cookiesJson = sp?.getString("cookies");
    if (cookiesJson != null && cookiesJson.isNotEmpty) {
      try {
        final data = jsonDecode(cookiesJson);
        _tHashT = data["tHashT"];
        _tHashTExpire = data["tHashTExpire"] != null
            ? DateTime.parse(data["tHashTExpire"])
            : null;
        _addhash = data["addhash"];
        _resourceKey = data["resourceKey"];
        _resourceExpire = data["resourceExpire"] != null
            ? DateTime.parse(data["resourceExpire"])
            : null;
      } catch (e) {
        log("Error parsing cookies JSON: $e");
        // _clearData();
      }
    }
  }

  // Getters
  static String? get tHashT => _tHashT;
  static String? get resourceKey => _resourceKey;

  static set tHashT(String? tHashT) {
    if (tHashT == null) throw Exception("tHashT cannot be null while setting");
    _tHashT = tHashT;
    _tHashTExpire = DateTime.now().add(const Duration(hours: 18, minutes: 30));
    _save();
  }

  static set resourceKey(String? resourceKey) {
    if (resourceKey == null) {
      throw Exception("resourceKey cannot be null while setting");
    }
    _resourceKey = resourceKey;
    _resourceExpire = DateTime.now().add(const Duration(days: 1));
    _save();
  }

  static set addHash(String addhash) {
    _addhash = addhash;
    _save();
  }

  static bool get isExpired {
    return _tHashT == null ||
        _tHashTExpire == null ||
        _tHashT!.isEmpty ||
        _tHashTExpire!.isBefore(DateTime.now());
  }

  static bool get isValidResourceKey =>
      _resourceKey != null &&
      _resourceExpire != null &&
      _resourceKey!.isNotEmpty &&
      _resourceKey!.length > 5 &&
      _resourceExpire!.isAfter(DateTime.now()) &&
      !_resourceKey!.contains("unknown");

  static Future<bool>? _validating;

  /// Silent session refresh. No ad page is opened and no countdown is
  /// shown: when the stored cookie is expired we perform the server
  /// handshake in the background and poll for the issued cookie at short
  /// intervals, succeeding as soon as the server provides it. If the
  /// server itself enforces a wait, polling simply continues until it
  /// issues the cookie (bounded, then [onFailure] is called).
  static Future<void> validate({
    Function()? onSuccess,
    Function()? onFailure,
  }) async {
    if (!isExpired) {
      onSuccess?.call();
      return;
    }
    _validating ??= _refreshSilently();
    final ok = await _validating!;
    _validating = null;
    if (ok) {
      onSuccess?.call();
    } else {
      onFailure?.call();
    }
  }

  static Future<bool> _refreshSilently() async {
    // A few full handshake cycles; each cycle polls verify every 3s.
    for (var cycle = 0; cycle < 3; cycle++) {
      try {
        addHash = await getInitial();
      } catch (e) {
        log("session refresh: initial request failed (cycle $cycle)");
        await Future.delayed(const Duration(seconds: 3));
        continue;
      }
      try {
        // Background server handshake only (plain HTTP request);
        // nothing is opened in a browser and nothing is shown to the user.
        await openAdd(_addhash!);
      } catch (e) {
        log("session refresh: handshake request failed (cycle $cycle)");
        // Still poll below; the server may issue the cookie regardless.
      }
      for (var poll = 0; poll < 25; poll++) {
        await Future.delayed(const Duration(seconds: 3));
        try {
          final newTHashT = await verifyAdd(_addhash!);
          if (newTHashT != null && newTHashT.isNotEmpty) {
            tHashT = newTHashT;
            return true;
          }
        } catch (e) {
          log("session refresh: verify pending (cycle $cycle, poll $poll)");
        }
      }
    }
    return false;
  }

  static Future<String> get validTHashT async {
    if (isExpired) {
      await validate();
    }
    return _tHashT!;
  }

  static void _save() {
    final data = {
      "tHashT": _tHashT,
      "tHashTExpire": _tHashTExpire?.toIso8601String(),
      "addhash": _addhash,
      "resourceKey": _resourceKey,
      "resourceExpire": _resourceExpire?.toIso8601String(),
    };
    sp?.setString("cookies", jsonEncode(data));
  }

  static void _clearData() {
    _tHashT = null;
    _tHashTExpire = null;
    _addhash = null;
    _resourceKey = null;
    _resourceExpire = null;
  }
}
