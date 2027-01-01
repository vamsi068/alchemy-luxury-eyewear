/// Supabase & Storefront Configuration for Alchemy Luxury Eyewear.
class SupabaseConfig {
  SupabaseConfig._();

  static const String restBaseUrl =
      'https://ilxcmnovrpwsvhkyuldh.supabase.co/rest/v1';

  static const String publishableKey =
      'sb_publishable_NrMgKr1PunakNsGCkqjGnw_Nir0L9MC';

  /// Standard PostgREST headers for Supabase `sb_publishable_` keys.
  /// Note: Publishable keys are NOT JWTs, so they must be sent only in `apikey`
  /// (never inside `Authorization: Bearer`).
  static Map<String, String> headers({bool preferRepresentation = false}) {
    return {
      'apikey': publishableKey,
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (preferRepresentation) 'Prefer': 'return=representation',
    };
  }

  // Storefront contact details
  static const String brandTitle = 'ALCHEMY';
  static const String brandSubtitle = 'Luxury Eyewear';
  static const String phone = '+91 98765 43210';
  static const String email = 'hello@alchemyeyewear.com';
  static const String address =
      '123, Fashion Street, MG Road, Bengaluru - 560001';
  static const String timings = 'Mon – Sun: 10 AM – 9 PM';
}
