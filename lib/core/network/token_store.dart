/// Simple in-memory token storage that works reliably on Flutter Web.
/// SharedPreferences on Flutter Web uses localStorage which can be
/// unreliable in debug mode with hot restarts.
class TokenStore {
  static String? _token;

  static String? get token => _token;

  static void setToken(String? value) {
    _token = value;
    print('=== TokenStore: token ${value != null ? "SET (${value.substring(0, 20)}...)" : "CLEARED"} ===');
  }
}
