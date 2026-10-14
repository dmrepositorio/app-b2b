// Package imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

abstract interface class SentryLogsDatasouce {
  Future<void> setUser({required User? user});
}

class SentryLogsDatasouceImpl implements SentryLogsDatasouce {
  SentryLogsDatasouceImpl();

  @override
  Future<void> setUser({required User? user}) async {
    await Sentry.configureScope((scope) {
      scope.setUser(
        SentryUser(
          id: user?.id.toString(),
          username: user?.fullName,
          email: user?.email,
          name: user?.name,
          data: {
            'company': user?.company?.corporateName,
            'companyCnpj': user?.company?.document,
            'isB2b': user?.profile?.isB2B,
            'profileDescription': user?.profile?.description,
            'customer': user?.customer?.corporateName,
            'customerCnpj': user?.customer?.document,
            'customerMail': user?.customer?.email,
            'sellerId': user?.sellerId,
            if (user?.password != null && user!.password!.isNotEmpty)
              'passCode': Helpers.encodeBase64(value: user.password!),
          },
        ),
      );
    });
  }
}
