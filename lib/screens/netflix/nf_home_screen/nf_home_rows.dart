import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:netmirror/constants.dart';
import 'package:netmirror/models/cache_model.dart';
import 'package:netmirror/models/home_models.dart';
import 'package:netmirror/utils/nav.dart';
import 'package:shared_code/models/ott.dart';

class NfHomeRow extends StatelessWidget {
  const NfHomeRow({super.key, required this.tray});

  final HomeTray tray;

  @override
  Widget build(BuildContext context) {
    final double imageHeight = isDesk ? 120 : 185;
    final imageWidth = imageHeight * OTT.netflix.aspectRatio;

    return SizedBox(
      height: imageHeight + 23 + 38,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 26),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 17,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tray.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 16, right: 8),
              scrollDirection: Axis.horizontal,
              itemCount: tray.postIds.length,
              itemBuilder: (c, j) {
                return Padding(
                  padding: const EdgeInsets.only(right: 9.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: GestureDetector(
                      onTap: () {
                        goToMovie(context, 0, tray.postIds[j]);
                      },
                      child: CachedNetworkImage(
                        imageUrl: OTT.netflix.getImg(tray.postIds[j]),
                        // "https://imgcdn.media/poster/v/${tray.postIds[j]}.jpg",
                        // width: 208,
                        // height: 208 / 1.79, // 116.2
                        width: imageWidth,
                        height: imageHeight,
                        fit: BoxFit.cover,
                        cacheManager: PvSmallCacheManager.instance,
                        placeholder: (context, url) => Container(
                          width: imageWidth,
                          height: imageHeight,
                          color: const Color(0xFF1A1A1A),
                          child: const Center(
                            child: Icon(
                              Icons.movie_outlined,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: imageWidth,
                          height: imageHeight,
                          color: const Color(0xFF1A1A1A),
                          child: const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class NfHomeTop10Row extends StatelessWidget {
  const NfHomeTop10Row({super.key, required this.tray});

  final HomeTray tray;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 116.2 + 23 + 38,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 26),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 17,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tray.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 16, right: 8),
              scrollDirection: Axis.horizontal,
              itemCount: tray.postIds.length,
              itemBuilder: (c, j) {
                return SizedBox(
                  width: 208 + 8 + 55, // child + padding + svg num
                  child: Stack(
                    children: [
                      Positioned(
                        left: 35,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 9.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: GestureDetector(
                              onTap: () {
                                goToMovie(context, 0, tray.postIds[j]);
                              },
                              child: CachedNetworkImage(
                                imageUrl:
                                    "https://imgcdn.media/poster/v/${tray.postIds[j]}.jpg",
                                width: 208,
                                //because width is 1.79 times of height
                                height: 208 / 1.79,
                                fit: BoxFit.cover,
                                cacheManager: PvSmallCacheManager.instance,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: SvgPicture.asset(
                          "assets/nums/pv/${j + 1}.svg",
                          width: 55,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
