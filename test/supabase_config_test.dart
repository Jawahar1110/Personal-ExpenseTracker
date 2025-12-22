import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Supabase Configuration Check', () async {
    // Mock SharedPreferences for Supabase auth persistence
    SharedPreferences.setMockInitialValues({});

    // 1. Read env.json
    final file = File('env.json');
    if (!file.existsSync()) {
      fail('env.json not found in project root');
    }
    final content = file.readAsStringSync();
    final env = json.decode(content);

    final url = env['SUPABASE_URL'];
    final anonKey = env['SUPABASE_ANON_KEY'];

    // Checking Supabase Configuration...
    // URL: $url

    if (url == null || url == "https://dummy.supabase.co") {
      fail('Invalid or Dummy Supabase URL found');
    }
    if (anonKey == null || anonKey == "dummykey.updateyourkkey.here") {
      fail('Invalid or Dummy Supabase Key found');
    }

    // 2. Attempt Initialization
    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );

      final client = Supabase.instance.client;
      // Logging skipped

      expect(client, isNotNull);
    } catch (e) {
      fail('Failed to initialize Supabase: $e');
    }
  });
}
