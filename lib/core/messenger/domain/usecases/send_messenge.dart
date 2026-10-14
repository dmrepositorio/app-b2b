// Package imports:
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';
import 'package:app_jspecas/core/messenger/domain/repositories/messenger_repository.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';

class SendMessenge extends UseCase<void, SendMessengeParams> {
  final MessengerRepository repository;
  SendMessenge({required this.repository});

  @override
  Future<Either<Failure, void>> call(SendMessengeParams params) async {
    return await repository.sendMessenge(params.messengeSending);
  }
}

class SendMessengeParams {
  final MessengeSending messengeSending;
  SendMessengeParams({
    required this.messengeSending,
  });
}
