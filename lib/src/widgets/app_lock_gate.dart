import 'dart:async';

import 'package:flutter/material.dart';

import '../app_lock_controller.dart';
import '../models/app_lock_strings.dart';

/// Wraps an app or screen, auto-locking after backgrounding and presenting a
/// Material 3 PIN keypad + biometric button whenever [controller.isLocked].
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.controller,
    required this.child,
    this.strings = const AppLockStrings.en(),
  });

  final AppLockController controller;
  final Widget child;
  final AppLockStrings strings;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  String _entered = '';
  String? _errorText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      widget.controller.onAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      widget.controller.onAppResumed();
    }
  }

  void _onDigit(String digit) {
    if (widget.controller.isInCooldown) {
      setState(() {
        _errorText = widget.strings.formatCooldown(
          widget.controller.cooldownSecondsRemaining,
        );
      });
      return;
    }
    if (_entered.length >= widget.controller.pinLength) return;

    final next = '$_entered$digit';
    setState(() {
      _entered = next;
      _errorText = null;
    });

    if (next.length == widget.controller.pinLength) {
      final unlocked = widget.controller.verifyAndUnlock(next);
      if (!unlocked) {
        setState(() {
          _entered = '';
          _errorText = widget.controller.isInCooldown
              ? widget.strings.formatCooldown(
                  widget.controller.cooldownSecondsRemaining,
                )
              : widget.strings.wrongPinMessage;
        });
      } else {
        setState(() {
          _entered = '';
          _errorText = null;
        });
      }
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _entered = _entered.substring(0, _entered.length - 1);
      _errorText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        if (!widget.controller.isLocked) {
          return widget.child;
        }
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.lock_rounded, size: 44, color: colors.primary),
                      const SizedBox(height: 12),
                      Text(
                        widget.strings.unlockTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.strings.enterPinSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(
                          widget.controller.pinLength,
                          (int i) {
                            final filled = i < _entered.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: filled
                                    ? colors.primary
                                    : colors.surfaceContainerHighest,
                                border: Border.all(
                                  color: filled
                                      ? colors.primary
                                      : colors.outlineVariant,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 22,
                        child: _errorText == null
                            ? null
                            : Text(
                                _errorText!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                      ),
                      const SizedBox(height: 16),
                      _PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
                      if (widget.controller.isBiometricEnabled) ...<Widget>[
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () {
                            unawaited(
                              widget.controller.unlockWithBiometrics(
                                localizedReason: widget.strings.biometricReason,
                              ),
                            );
                          },
                          icon: const Icon(Icons.fingerprint_rounded),
                          label: Text(widget.strings.biometricButtonLabel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PinKeypad extends StatelessWidget {
  const _PinKeypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', '9'],
      <String>['', '0', '<'],
    ];

    return Column(
      children: rows.map((List<String> row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((String key) {
              if (key.isEmpty) {
                return const SizedBox(width: 68, height: 56);
              }
              if (key == '<') {
                return SizedBox(
                  width: 68,
                  height: 56,
                  child: IconButton(
                    tooltip: 'Backspace',
                    onPressed: onBackspace,
                    icon: const Icon(Icons.backspace_outlined),
                  ),
                );
              }
              return SizedBox(
                width: 68,
                height: 56,
                child: FilledButton.tonal(
                  onPressed: () => onDigit(key),
                  child: Text(
                    key,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
