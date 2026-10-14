import 'dart:async';

import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerificationCodeResendButton extends StatefulWidget {
  final bool isLoading;

  const VerificationCodeResendButton({
    super.key,
    required this.isLoading,
  });

  @override
  State<VerificationCodeResendButton> createState() =>
      _VerificationCodeResendButtonState();
}

class _VerificationCodeResendButtonState
    extends State<VerificationCodeResendButton> {
  int _secondsRemaining = 0;
  Timer? _timer;

  late final SignInCubit _cubit;
  @override
  void initState() {
    _cubit = context.read<SignInCubit>();
    super.initState();
  }

  void setTimer() {
    setState(() {
      _secondsRemaining = 60; // Set the countdown duration in seconds
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TextButton(
          onPressed: _secondsRemaining == 0
              ? () async {
                  await _cubit.resendVerificationCode();
                  setTimer();
                }
              : null,
          child: Text(
            _secondsRemaining == 0
                ? 'Reenviar código'
                : 'Reenviar em $_secondsRemaining s',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        widget.isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
