class AppConfig {
  AppConfig._();

  /// Change this value to switch between LOCAL and NGROK environments.
static const String baseUrl = 'https://ceroplastic-evaluative-emeline.ngrok-free.dev';
  static const String signupEndpoint = '/auth/signup';
  static const String loginEndpoint = '/auth/login';
  static const String meEndpoint = '/auth/me';
  static const String authTokenKey = 'auth_token';
}
