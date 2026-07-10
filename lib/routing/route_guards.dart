import '../providers/auth_provider.dart';

/// Stateless helper functions used by [AppRouter] to decide whether a
/// route transition should be allowed or redirected.
///
/// All methods are pure -- they only read from [AuthProvider] and never
/// mutate state.
class RouteGuards {
  RouteGuards._(); // Prevent instantiation.

  // ---------------------------------------------------------------------------
  // Paths that should be accessible without authentication
  // ---------------------------------------------------------------------------

  /// Auth-related paths that never require an authenticated user.
  static const _publicPaths = [
    '/splash',
    '/login',
    '/register',
    '/forgot-password',
    '/reset-password',
    '/verify-email',
    '/onboarding',
  ];

  // ---------------------------------------------------------------------------
  // Predicates
  // ---------------------------------------------------------------------------

  /// Returns `true` when the user has a valid authenticated session.
  static bool isAuthenticated(AuthProvider auth) => auth.isAuthenticated;

  /// Returns `true` when the user has completed the onboarding flow.
  ///
  /// Checks that the user exists, is authenticated, and has no outstanding
  /// missing step (particularly `onboarding_info`).
  static bool isOnboardingComplete(AuthProvider auth) {
    if (!auth.isAuthenticated) return false;
    if (auth.missingStep == 'onboarding_info') return false;
    // Additionally verify the user profile has the required onboarding fields.
    final user = auth.user;
    if (user == null) return false;
    return user.isSetupCompleted;
  }

  // ---------------------------------------------------------------------------
  // Redirect logic
  // ---------------------------------------------------------------------------

  /// Returns a redirect path when the current [currentPath] should not be
  /// accessible, or `null` when the navigation is allowed.
  ///
  /// Rules (evaluated in order):
  ///
  /// 1. If the user **is authenticated** and tries to visit a public-only
  ///    path (e.g. `/login`, `/register`), redirect to `/dashboard`.
  ///
  /// 2. If the user **is not authenticated** and tries to visit a protected
  ///    path, redirect to `/login`.
  ///
  /// 3. If the user **is authenticated but onboarding is incomplete**, redirect
  ///    to `/onboarding` (unless already on that path).
  ///
  /// 4. Otherwise, return `null` (allow navigation).
  static String? authRedirect(AuthProvider auth, String currentPath) {
    final authenticated = isAuthenticated(auth);
    final isPublic = _publicPaths.any((p) => currentPath.startsWith(p));

    // 1. Authenticated user on a public page -> send to dashboard.
    if (authenticated && isPublic) {
      // Allow `/verify-email` and `/onboarding` when the user still has a
      // missing step to complete.
      if (auth.missingStep == 'email_verification' &&
          currentPath == '/verify-email') {
        return null;
      }
      if (auth.missingStep == 'onboarding_info' &&
          currentPath == '/onboarding') {
        return null;
      }
      return '/dashboard';
    }

    // 2. Unauthenticated user on a protected page -> send to login.
    if (!authenticated && !isPublic) {
      return '/login';
    }

    // 3. Authenticated but onboarding incomplete.
    if (authenticated && !isOnboardingComplete(auth)) {
      if (currentPath != '/onboarding') {
        return '/onboarding';
      }
    }

    // 4. Navigation is allowed.
    return null;
  }
}
