/// Normalises text for name search.
///
/// Uzbek Latin is typed with several look-alike apostrophes (oʻ, o', o‘);
/// they are all treated as `'`. Must match the `search_name` column in
/// `supabase/schema.sql`.
abstract final class SearchText {
  static final _apostrophes = RegExp('[ʻʼ‘’`]');

  static String normalize(String input) => input.toLowerCase().replaceAll(_apostrophes, "'");
}
