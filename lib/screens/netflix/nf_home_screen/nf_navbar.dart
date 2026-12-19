import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:collection/collection.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:netmirror/widgets/ott_drawer.dart';

class _CustomNavItem {
  const _CustomNavItem({
    required this.icon,
    required this.uIcon,
    required this.label,
  });

  final Widget icon;
  final Widget uIcon;
  final String label;
}

class NfNavBar extends StatelessWidget {
  const NfNavBar({super.key, required this.current});
  final int current;

  @override
  Widget build(BuildContext context) {
    const sClr = Colors.white;
    const usClr = Color(0xFF94A3B8);

    final imgWidget = ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.asset(
        "assets/logos/netflix-profile-logo.png",
        height: 20,
        width: 20,
      ),
    );

    final items = [
      const _CustomNavItem(
        icon: Icon(Icons.home, color: Colors.white),
        uIcon: Icon(Icons.home_outlined, color: usClr),
        label: "Home",
      ),
      const _CustomNavItem(
        uIcon: Icon(HugeIcons.strokeRoundedMenuSquare, color: usClr),
        // icon: Icon(
        //   HugeIcons.strokeRoundedGameController03,
        //   color: Colors.white,
        // ),
        icon: Icon(HugeIcons.strokeRoundedGameController03, color: usClr),
        label: "OTTs",
      ),
      const _CustomNavItem(
        icon: Icon(CupertinoIcons.add, color: Colors.white),
        uIcon: Icon(Icons.search, color: usClr),
        label: "Search",
      ),
      _CustomNavItem(
        icon: Container(
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: Colors.white),
            borderRadius: BorderRadius.circular(3),
          ),
          child: imgWidget,
        ),
        uIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: imgWidget,
        ),
        label: "Profile",
      ),
      //     label: "New & Hot"),
      // CustomNavItem(
      //     icon: Icon(Icons.home, color: Colors.white),
      //     uIcon: Icon(Icons.home, color: usClr),
      //     label: "My Profile"),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.88),
            border: const Border(
              top: BorderSide(color: Color(0xFF334155), width: 0.7),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: items.mapIndexed((i, item) {
                  final isSelected = i == current;
                  return Expanded(
                    child: InkWell(
                      onTap: () {
                        if (i == 0 && current != 0) {
                          GoRouter.of(context).push("/");
                        } else if (i == 1) {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (BuildContext context) {
                              return OttDrawer(selectedOtt: 0);
                            },
                          );
                        } else if (i == 3 && current != 3) {
                          GoRouter.of(context).push("/profile");
                        } else if (i == 2) {
                          GoRouter.of(context).push("/search/0");
                        }
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 3,
                            width: isSelected ? 22 : 0,
                            margin: const EdgeInsets.only(bottom: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE50914),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          isSelected ? item.icon : item.uIcon,
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? sClr : usClr,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
    // return Row(
    //   children: [
    //     BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
    //     BottomNavigationBarItem(icon: Icon(Icons.gamepad), label: "Games"),
    //     BottomNavigationBarItem(icon: Icon(Icons.video_settings), label: "Hot"),
    //     BottomNavigationBarItem(icon: Icon(Icons.home), label: "My Profile"),
    //   ],
    //   currentIndex: 0,
    //   unselectedIconTheme: IconThemeData(color: Colors.white60),
    //   selectedIconTheme: IconThemeData(color: Colors.white),
    //   selectedItemColor: Colors.white,
    //   unselectedItemColor: Colors.white60,
    //   unselectedLabelStyle: TextStyle(color: Colors.white),
    // );
  }
}
