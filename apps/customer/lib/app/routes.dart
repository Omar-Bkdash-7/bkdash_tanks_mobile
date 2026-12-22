/// Every location the customer app knows, in one place.
///
/// The navigation map of design/02 is the source: the shell branches are the
/// four bottom-nav destinations, the account-gate screens sit outside it, and
/// the auth screens are public.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const startupError = '/startup-error';
  static const update = '/update';

  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';

  /// The code entry shared by a new registration and a returning login.
  static const otp = '/otp';

  /// The first-run introduction, before Welcome.
  static const onboarding = '/onboarding';

  static const preparing = '/preparing';
  static const pending = '/pending';
  static const blocked = '/blocked';

  static const accountError = '/account-error';

  static const catalogue = '/catalogue';

  /// One catalogue row, opened from the list or by a deep link with its SKU.
  static const catalogueItem = '$catalogue/item';

  static const orders = '/orders';

  /// One order's detail, reached from the list and after checkout.
  static const order = '/order';

  /// The local cart and its checkout.
  static const cart = '/cart';
  static const checkout = '/checkout';

  static const statement = '/statement';
  static const account = '/account';

  /// Language and appearance, opened from Account.
  static const settings = '/settings';

  /// The explanation, re-authentication and deletion of the signed-in account.
  static const deleteAccount = '/account/delete';

  /// Locations a signed-out visitor may stay on.
  static const Set<String> public = {welcome, login, register, otp};

  /// Bootstrap locations that are shown before the session decides anything.
  static const Set<String> startup = {splash, startupError, update};

  /// The account-gate explanations.
  static const Set<String> gate = {preparing, pending, blocked, accountError};

  /// The signed-in shell and its branches; the only deep links that survive a
  /// login or a gate transition.
  static const Set<String> signedInOnly = {
    catalogue,
    orders,
    order,
    cart,
    checkout,
    statement,
    account,
    settings,
    deleteAccount,
  };

  /// Whether [path] belongs to the signed-in area, including a catalogue item's
  /// and an order's deeper link.
  static bool isSignedInLocation(String path) =>
      signedInOnly.contains(path) ||
      path.startsWith('$catalogueItem/') ||
      path.startsWith('$order/');

  /// Whether [path] is a signed-in destination a deep link may carry.
  ///
  /// Segment `..` (including its percent-encoded form, which [Uri.path]
  /// decodes) is rejected so a crafted link cannot climb out of a permitted
  /// prefix and land on sign-in or another gate.
  static bool isIntendedPath(String path) {
    final List<String> segments = path.split('/');
    if (segments.contains('.') || segments.contains('..')) return false;
    return isSignedInLocation(path);
  }

  /// Whether [uri] is an in-app path or an https link on this build's host.
  ///
  /// The Android App Links filter already restricts the host; this check is
  /// the second line of defence for an explicit intent that bypasses it and
  /// for warm link updates that arrive after launch.
  static bool isTrustedLinkUri(Uri uri, {required String linkHost}) {
    if (uri.hasScheme || uri.hasAuthority) {
      return uri.scheme == 'https' &&
          uri.hasAuthority &&
          uri.host == linkHost &&
          uri.userInfo.isEmpty &&
          (!uri.hasPort || uri.port == 443);
    }
    return uri.path.startsWith('/') && !uri.path.startsWith('//');
  }

  /// The in-app location a platform cold-start route asks for, or null.
  ///
  /// Android hands the launch intent URI to Flutter as its initial route: a
  /// path-only route (`/order/o-1`) or a full https App Link
  /// (`https://<host>/order/o-1`). Only this deployment's host and a signed-in
  /// destination are honoured; anything else starts the app normally.
  static String? coldStartLocation(String? raw, {required String linkHost}) {
    if (raw == null) return null;
    final String trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '/') return null;
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (!isTrustedLinkUri(uri, linkHost: linkHost)) return null;
    final String candidate = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    return intendedTarget(candidate);
  }

  /// Every route this app defines, used to tell an unknown deep link from a
  /// destination a redirect may compute.
  static const Set<String> known = {...startup, ...public, onboarding, ...gate, ...signedInOnly};

  /// One item's location. The SKU is encoded once, so a code with a slash or a
  /// space stays one path segment.
  static String catalogueItemFor(String sku) =>
      Uri(path: '$catalogueItem/${Uri.encodeComponent(sku)}').toString();

  /// One order's location; the id is one path segment.
  static String orderFor(String orderId) =>
      Uri(path: '$order/${Uri.encodeComponent(orderId)}').toString();

  /// A target a redirect may carry through Welcome or a gate, or null.
  ///
  /// Only a signed-in shell location is accepted: a crafted `from` must not be
  /// able to send the user to an auth screen, another gate, or another origin.
  static String? intendedTarget(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (!raw.startsWith('/') || raw.startsWith('//')) return null;

    final Uri? uri = Uri.tryParse(raw);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    if (!isIntendedPath(uri.path)) return null;
    return uri.toString();
  }

  /// [route] carrying [from] as its `from` query, encoded once.
  static String withFrom(String route, String? from) {
    if (from == null) return route;
    return Uri(path: route, queryParameters: <String, String>{'from': from}).toString();
  }

  /// The OTP step for [email], carrying the deep link's target.
  ///
  /// The email is the contract's address, the one the code is sent to; the
  /// OTP screen (C1.3) shows it and asks for the code.
  static String otpFor({required String email, String? from}) {
    return Uri(
      path: otp,
      queryParameters: <String, String>{'email': email, 'from': ?from},
    ).toString();
  }

  /// Login with the address already filled in.
  ///
  /// A duplicate registration and, from C1.4, an expired session both hand the
  /// person a login form that knows who they are.
  static String loginFor(String email, {String? from}) {
    return Uri(
      path: login,
      queryParameters: <String, String>{if (email.isNotEmpty) 'email': email, 'from': ?from},
    ).toString();
  }
}
