import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parental consent recipient limit is keyed and service-only', () {
    final sql = File(
      'supabase/migrations/20261116130000_parental_consent.sql',
    ).readAsStringSync();

    expect(sql, contains('create table public.consent_recipient_limit'));
    expect(sql, contains('primary key check (length(recipient_key) = 64)'));
    expect(
      sql,
      contains(
        'revoke all on table public.consent_recipient_limit '
        'from public, anon, authenticated;',
      ),
    );
    expect(sql, contains("return 'recipient_cooldown';"));
    expect(sql, contains("return 'recipient_daily_limit';"));
    expect(
      sql,
      contains(
        'revoke execute on function public._consent_record_send'
        '(uuid, text, text, text, text, interval, int, int, int)\n'
        '  from public, anon, authenticated;',
      ),
    );
  });
}
