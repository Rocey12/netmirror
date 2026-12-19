import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:netmirror/data/options.dart';

class OTTModel {
  final String name;
  final String image;
  final String route;
  final Color accent;
  const OTTModel({
    required this.name,
    required this.image,
    required this.route,
    required this.accent,
  });
}

const ottList = [
  // Accents from the official 3.1 palette: Netflix red, Prime blue,
  // Hotstar blue.
  OTTModel(
    name: "Netflix",
    image: "assets/ott-list/nf.webp",
    route: "/nf-home",
    accent: Color(0xFFE50914),
  ),
  OTTModel(
    name: "Prime Video",
    image: "assets/ott-list/pv.jpg",
    route: "/pv-home",
    accent: Color(0xFF028FDB),
  ),
  OTTModel(
    name: "Jio Hotstar",
    image: "assets/ott-list/jio-hotstar.jpg",
    route: "/hotstar-home",
    accent: Color(0xFF007AFF),
  ),
];

int getOttIndexFromRoute(String route) {
  for (int i = 0; i < ottList.length; i++) {
    if (ottList[i].route == route) {
      return i;
    }
  }
  return -1;
}

class OttDrawer extends StatelessWidget {
  final selectedOtt;
  OttDrawer({super.key, this.selectedOtt = 0});

  final controller = ScrollController();
  @override
  Widget build(BuildContext context) {
    //  dragableScrollableSheet
    return DraggableScrollableSheet(
      expand: false,
      builder: (context, x) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: NotificationListener(
            // onNotification: (notificaion) {
            // if (notificaion is ScrollMetricsNotification) {
            // setState(() {
            //   isExpanded = scrollController.offset > 0;
            // });
            // }
            // return true;
            // },
            child: GridView.builder(
              itemCount: ottList.length,
              controller: x,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.8,
              ),
              itemBuilder: (context, index) {
                final selected = selectedOtt == index;
                return InkWell(
                  onTap: () {
                    // close the bottom sheet
                    Navigator.of(context).pop();
                    if (selectedOtt != index) {
                      SettingsOptions.currentScreen = ottList[index].route;
                      GoRouter.of(context).go(ottList[index].route);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? ottList[index].accent
                            : const Color(0xFF334155),
                        width: selected ? 2.4 : 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: ottList[index].accent.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(ottList[index].image, fit: BoxFit.cover),
                          Positioned(
                            left: 10,
                            bottom: 8,
                            child: Text(
                              ottList[index].name,
                              style: const TextStyle(
                                color: Color(0xFFF8FAFC),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 6),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
