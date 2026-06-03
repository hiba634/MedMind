class AppConstants {
  static const String appName = 'MedMind';
  static const String appTagline = 'AI-Powered Medicine Management';

  // Groq API
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String groqApiKey = 'gsk_PLACEHOLDER_API_KEY_CHANGE_ME';
  static const String groqModel = 'llama-3.3-70b-versatile';

  // Toba Tek Singh Defaults (Updated from Faisalabad)
  static const double defaultLat = 30.9743;
  static const double defaultLng = 72.4827;

  // Open Food Facts / OpenFDA (barcode scanning)
  static const String openFdaBaseUrl = 'https://api.fda.gov/drug';
  static const String openFoodFactsUrl = 'https://world.openfoodfacts.org/api/v0/product';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String dispensersCollection = 'dispensers';
  static const String medicinesCollection = 'medicines';
  static const String storesCollection = 'stores';

  // User roles
  static const String roleUser = 'user';
  static const String roleDispenser = 'dispenser';

  // Shared Prefs keys
  static const String prefUserRole = 'user_role';
  static const String prefUserId = 'user_id';
  static const String prefOnboarded = 'onboarded';
}
