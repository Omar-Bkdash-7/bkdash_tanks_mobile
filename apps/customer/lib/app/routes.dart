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

  static const preparing = '/preparing';
  static const pending = '/pending';
  static const blocked = '/blocked';

  static const catalogue = '/catalogue';
  static const orders = '/orders';
  static const statement = '/statement';
  static const account = '/account';

  /// Locations a signed-out visitor may stay on.
  static const Set<String> public = {welcome, login, register};

  /// Bootstrap locations that are shown before the session decides anything.
  static const Set<String> startup = {splash, startupError, update};
}
