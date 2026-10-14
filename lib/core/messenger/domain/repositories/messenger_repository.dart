// Package imports:
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';
import 'package:dartz/dartz.dart';
// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class MessengerRepository {
  Future<Either<Failure, void>> sendMessenge(MessengeSending messenge);
}
