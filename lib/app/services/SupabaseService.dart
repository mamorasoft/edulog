import 'package:dahsboard_admin_edulog/Globals.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> init() async {
    await Supabase.initialize(
        url: Globals.URL_SUPABASE, anonKey: Globals.ANON_KEY);
  }
}
