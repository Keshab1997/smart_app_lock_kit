import 'package:flutter/material.dart';

import '../app_lock_controller.dart';
import '../models/app_lock_strings.dart';

/// Two-step modal bottom sheet for creating and confirming a new PIN.
class PinSetupSheet extends StatefulWidget {
  const PinSetupSheet({
    super.key,
    required this.controller,
    this.strings = const AppLockStrings.en(),
  });

  final AppLockController controller;
  final AppLockStrings strings;

  static Future<bool> show(
    BuildContext context, {
    required AppLockController controller,
    AppLockStrings strings = const AppLockStrings.en(),
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext _) =>
          PinSetupSheet(controller: controller, strings: strings),
    );
    return saved ?? false;
  }

  @override
  State<PinSetupSheet> createState() => _PinSetupSheetState();
}

class _PinSetupSheetState extends State<PinSetupSheet> {
  String? _firstPin;
  String _current = '';
  String? _error;

  Future<void> _onDigit(String d) async {
    if (_current.length >= widget.controller.pinLength) return;
    final next = '$_current$d';
    setState(() {
      _current = next;
      _error = null;
    });

    if (next.length < widget.controller.pinLength) return;

    if (_firstPin == null) {
      setState(() {
        _firstPin = next;
        _current = '';
      });
      return;
    }

    if (_firstPin == next) {
      await widget.controller.setPin(next);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _firstPin = null;
        _current = '';
        _error = widget.strings.pinMismatchMessage;
      });
    }
  }

  void _onBackspace() {
    if (_current.isEmpty) return;
    setState(() {
      _current = _current.substring(0, _current.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = _firstPin == null
        ? widget.strings.setupPinTitle
        : widget.strings.confirmPinTitle;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(widget.controller.pinLength, (
              int i,
            ) {
              final filled = i < _current.length;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                ),
              );
            }),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.error, fontSize: 13)),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (final d in <String>[
                '1',
                '2',
                '3',
                '4',
                '5',
                '6',
                '7',
                '8',
                '9',
                '0',
              ])
                SizedBox(
                  width: 68,
                  height: 48,
                  child: FilledButton.tonal(
                    onPressed: () => _onDigit(d),
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              SizedBox(
                width: 68,
                height: 48,
                child: OutlinedButton(
                  onPressed: _onBackspace,
                  child: const Icon(Icons.backspace_outlined, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(widget.strings.cancelLabel),
          ),
        ],
      ),
    );
  }
}
