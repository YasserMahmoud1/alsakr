import 'dart:async';
import 'package:alsaqr/core/services/auth_service.dart';
import 'package:alsaqr/features/agent_plates/presentation/agent_plates.dart';
import 'package:alsaqr/features/home/presentation/home_layout.dart';
import 'package:alsaqr/features/login/presentation/login_screen.dart';
import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';
import 'package:alsaqr/features/my_files/presentation/collection_details_screen.dart';
import 'package:alsaqr/features/my_files/presentation/my_files_screen.dart';
import 'package:alsaqr/features/profile/presentation/profile_screen.dart';
import 'package:alsaqr/features/draft_collection/presentation/draft_collection_screen.dart';
import 'package:alsaqr/features/register/presentation/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _navigationKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceProvider);
  return GoRouter(
    navigatorKey: _navigationKey,
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final session = authService.currentSession;
      final isLoggedIn = session != null;
      final isLoggingIn = state.uri.toString() == AppRoutes.login;
      final isRegistering = state.uri.toString().startsWith(AppRoutes.register);

      if (!isLoggedIn && !isLoggingIn && !isRegistering) {
        return AppRoutes.login;
      }

      if (isLoggedIn && (isLoggingIn || isRegistering)) {
        return AppRoutes
            .myFiles; // Redirect to home/myFiles if already logged in
      }

      return null;
    },
    routes: [
      GoRoute(
        name: RouteName.login.value,
        path: AppRoutes.login,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        name: RouteName.register.value,
        path: AppRoutes.register,
        builder: (context, state) => RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return HomeLayout(child: child);
        },
        routes: [
          GoRoute(
            name: RouteName.myFiles.value,
            path: AppRoutes.myFiles,
            builder: (context, state) {
              return MyFilesScreen();
            },
          ),
          GoRoute(
            name: RouteName.recordPlate.value,
            path: AppRoutes.recordPlate,
            builder: (context, state) {
              return RecordPlateScreen();
            },
          ),
          GoRoute(
            name: RouteName.agentPlates.value,
            path: AppRoutes.agentPlates,
            builder: (context, state) {
              return AgentPlates();
            },
          ),
          GoRoute(
            name: RouteName.profile.value,
            path: AppRoutes.profile,
            builder: (context, state) {
              return ProfileScreen();
            },
          ),
        ],
      ),
      GoRoute(
        name: RouteName.collectionDetails.value,
        path: AppRoutes.collectionDetails,
        builder: (context, state) {
          return CollectionDetailsScreen(collection: state.extra as CollectionModel);
        },
      ),
    ],
    refreshListenable: GoRouterRefreshStream(authService.authStateChanges),
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRoutes {
  // ... rest of file
  static const String splash = '/';

  static final String login = '/${RouteName.login.value}';

  static final String forgetPassword =
      '/${RouteName.login.value}/${RouteName.forgetPassword.value}';
  static final String forgetPasswordOTP =
      '/${RouteName.login.value}/${RouteName.forgetPassword.value}/${RouteName.forgetPasswordOTP.value}';
  static final String resetPassword =
      '/${RouteName.login.value}/${RouteName.resetPassword.value}';

  static final String register = '/${RouteName.register.value}';
  static final String registerOTP =
      '/${RouteName.register.value}/${RouteName.registerOTP.value}';

  static final String myFiles = '/${RouteName.myFiles.value}';
  static final String agentPlates = '/${RouteName.agentPlates.value}';
  static final String recordPlate = '/${RouteName.recordPlate.value}';
  static final String profile = '/${RouteName.profile.value}';

  static final String collectionDetails = '/${RouteName.collectionDetails.value}';

  const AppRoutes._();
}

enum RouteName {
  login("login"),
  forgetPassword("forget-password"),
  forgetPasswordOTP("forget-password-otp"),
  resetPassword("reset-password"),

  register("register"),
  registerOTP("register-otp"),

  myFiles("my-files"),
  agentPlates("agent-plates"),
  recordPlate("record-plate"),
  profile("profile"),

  collectionDetails("collection-details");

  final String value;
  const RouteName(this.value);
}
