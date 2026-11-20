import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'subscription helper is service-only; self entitlement stays public',
    () {
      final sql = File(
        'supabase/migrations/20261116120000_subscriptions.sql',
      ).readAsStringSync();

      expect(
        sql,
        contains(
          'revoke execute on function public.is_premium(uuid) '
          'from public, anon, authenticated;',
        ),
      );
      expect(
        sql,
        contains(
          'grant execute on function public.is_premium(uuid) to service_role;',
        ),
      );
      expect(
        sql,
        isNot(
          contains(
            'grant execute on function public.is_premium(uuid) '
            'to authenticated',
          ),
        ),
      );
      expect(
        sql,
        contains(
          'grant execute on function public.my_entitlement() '
          'to authenticated, service_role;',
        ),
      );
    },
  );

  test('voided Play purchases are tombstoned and restore is blocked', () {
    final sql = File(
      'supabase/migrations/20261116120000_subscriptions.sql',
    ).readAsStringSync();

    expect(sql, contains('create table public.play_voided_purchases'));
    expect(sql, isNot(contains('notification_payload')));
    expect(
      sql,
      contains(
        'revoke all on table public.play_voided_purchases '
        'from public, anon, authenticated;',
      ),
    );
    expect(sql, contains('create function public._void_play_purchase'));
    expect(
      sql,
      contains('create trigger subscriptions_block_voided_play_restore'),
    );
    expect(sql, contains("new.status := 'revoked';"));
    expect(
      sql,
      contains(
        'revoke execute on function public._play_purchase_voided(text)\n'
        '  from public, anon, authenticated;',
      ),
    );
  });

  test('subscription entitlement is isolated by deployment environment', () {
    final sql = File(
      'supabase/migrations/20261116120000_subscriptions.sql',
    ).readAsStringSync();

    expect(sql, contains('create table public.subscription_runtime_config'));
    expect(sql, contains("values (true, 'Production');"));
    expect(
      sql,
      contains(
        'revoke all on table public.subscription_runtime_config\n'
        '  from public, anon, authenticated;',
      ),
    );
    expect(
      sql,
      contains('create function public._subscription_environment_allowed'),
    );
    expect(
      sql,
      contains('and public._subscription_environment_allowed(s.environment)'),
    );
  });
}
