enum AppEnvironment {
  local,
  dev,
  staging,
  prod,
}

class Environment {
  // Configured default environment (currently 'staging')
  static AppEnvironment _current = AppEnvironment.staging;

  static void setEnvironment(AppEnvironment env) {
    _current = env;
  }

  static AppEnvironment get current => _current;

  static String get baseUrl {
    switch (_current) {
      case AppEnvironment.local:
        // Note: For Android Emulator, localhost is 10.0.2.2.
        // Change to 'http://10.0.2.2:8081' if running Android simulator.
        return 'http://localhost:8081';
      case AppEnvironment.dev:
        return 'https://dev-api.networkmover.com';
      case AppEnvironment.staging:
        return 'https://network-movers-backend-production.up.railway.app';
      case AppEnvironment.prod:
        return 'https://api.networkmover.com';
    }
  }

  static String get name => _current.name.toUpperCase();
}
