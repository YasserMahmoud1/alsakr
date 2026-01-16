import 'package:alsaqr/core/router/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:alsaqr/core/localization/app_localization.dart';

class HomeLayout extends StatelessWidget {
  const HomeLayout({super.key, required this.child});
  final Widget child;

  int _locationToIndex(String location) {
    if (location.startsWith(AppRoutes.profile)) return 3;
    if (location.startsWith(AppRoutes.agentPlates)) return 2;
    if (location.startsWith(AppRoutes.recordPlate)) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _locationToIndex(location),
          type:
              BottomNavigationBarType.fixed, // Ensure labels show for >3 items
          onTap: (index) {
            switch (index) {
              case 0:
                context.go(AppRoutes.myFiles);
                break;
              case 1:
                context.go(AppRoutes.recordPlate);
                break;
              case 2:
                context.go(AppRoutes.agentPlates);
                break;
              case 3:
                context.go(AppRoutes.profile);
                break;
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.featured_play_list_outlined),
              activeIcon: Icon(Icons.featured_play_list),
              label: AppLocalization.myFilesKey.tr(),
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: AppLocalization.recordPlateKey.tr(),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.business_center_outlined),
              activeIcon: Icon(Icons.business_center),
              label: AppLocalization.agentPlatesKey.tr(),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: AppLocalization.profileKey.tr(),
            ),
          ],
        ),
        body: SafeArea(child: child),
      ),
    );
  }
}
