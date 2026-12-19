import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Custom premium NetMirror logo (glossy red film-ribbon "N" with a play
/// triangle on a deep slate-navy tile, gold rim light), chosen by Rdx.
///
/// The PNG is stored as a base64 text asset
/// (assets/logos/netmirror_premium.b64) because binary files cannot be
/// pushed through the GitHub connector used for this repo. The same file
/// is decoded by the Xcode build phase to generate the iOS AppIcon and
/// LaunchImage, so in-app, launch and home-screen logos all match.
class NetMirrorLogo extends StatelessWidget {
  const NetMirrorLogo({super.key, required this.size, this.borderRadius});

  final double size;
  final double? borderRadius;

  static Future<Uint8List>? _bytesFuture;

  static Future<Uint8List> _load() {
    return _bytesFuture ??= rootBundle
        .loadString('assets/logos/netmirror_premium.b64')
        .then((b64) => base64Decode(b64.replaceAll(RegExp(r'\s'), '')));
  }

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? size * 0.22;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: FutureBuilder<Uint8List>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              height: size,
              width: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            );
          }
          if (snapshot.hasError) {
            // Fall back to the bundled classic logo if decoding fails.
            return Image.asset(
              'assets/logos/netmirror.png',
              height: size,
              width: size,
              fit: BoxFit.cover,
            );
          }
          return SizedBox(height: size, width: size);
        },
      ),
    );
  }
}
