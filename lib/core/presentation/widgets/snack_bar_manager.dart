import 'dart:collection';

import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';

class _SnackBarData {
  final String message;
  final CustomBarType type;
  final Function()? onTap;

  _SnackBarData({
    required this.message,
    required this.type,
    required this.onTap,
  });
}

class SnackBarManager extends StatefulWidget {
  final CustomBarType type;
  final String message;

  const SnackBarManager({
    super.key,
    this.type = CustomBarType.error,
    required this.message,
  });

  @override
  State<SnackBarManager> createState() => _SnackBarManagerState();

  static bool _isSnackBarShowing = false;
  static final Queue<_SnackBarData> _snackBarQueue = Queue();

  static void show(
    BuildContext context, {
    required String message,
    CustomBarType type = CustomBarType.error,
    Function()? onTap,
  }) {
    if (_snackBarQueue.isNotEmpty &&
        _snackBarQueue.last.message == message &&
        _snackBarQueue.last.type == type) {
      return;
    }
    if (_snackBarQueue.length < 3) {
      _snackBarQueue.add(
        _SnackBarData(
          message: message,
          type: type,
          onTap: onTap,
        ),
      );
      _processQueue(context);
    }
  }

  static void _processQueue(BuildContext context) {
    if (!_isSnackBarShowing && _snackBarQueue.isNotEmpty) {
      _isSnackBarShowing = true;
      final snackBarData = _snackBarQueue.removeFirst();

      context
          .showFlash(
        duration: const Duration(seconds: 10),
        builder: (context, controller) {
          return CustomBar(
            message: snackBarData.message,
            icon: Icons.warning_amber_rounded,
            type: snackBarData.type,
            controller: controller,
            showDetails: snackBarData.onTap == null,
            trailing: snackBarData.onTap == null
                ? null
                : Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: MaterialTheme.lime500.value,
                  ),
            onTap: () {
              controller.dismiss();
              snackBarData.onTap?.call();
            },
          );
        },
      )
          .then((_) {
        _isSnackBarShowing = false;
        if (!context.mounted) return;
        _processQueue(context); // Process the next snackbar in the queue
      });
    }
  }
}

class _SnackBarManagerState extends State<SnackBarManager> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!SnackBarManager._isSnackBarShowing) {
        SnackBarManager._isSnackBarShowing = true;
        context
            .showFlash(
          duration: const Duration(seconds: 10),
          builder: (context, controller) {
            return CustomBar(
              message: widget.message,
              icon: widget.type == CustomBarType.success
                  ? Icons.check_circle_outline_rounded
                  : Icons.warning_amber_rounded,
              type: widget.type,
              controller: controller,
            );
          },
        )
            .then((_) {
          SnackBarManager._isSnackBarShowing = false;
        });
      }
    });

    return const SizedBox.shrink();
  }
}
