/// Build-time settings from `env.json` (not committed):
/// `flutter run --dart-define-from-file=env.json`. See `env.example.json`.
abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Telegram bot username without "@" (optional). When set, shared QR
  /// messages and the QR dialog point members to the bot.
  static const telegramBotUsername = String.fromEnvironment('TELEGRAM_BOT_USERNAME');

  /// Without Supabase keys the app keeps data in memory only (lost on restart)
  /// and skips the login screen.
  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  /// Kiosk exit PIN until admin PINs exist.
  static const kioskExitPin = '0000';
}
