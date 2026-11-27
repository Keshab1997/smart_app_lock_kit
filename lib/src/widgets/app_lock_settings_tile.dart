import 'dart:async';

import 'package:flutter/material.dart';

import '../app_lock_controller.dart';
import '../models/app_lock_strings.dart';
import 'pin_setup_sheet.dart';

/// Drop-in Settings widget for enabling, changing, or disabling App Lock PIN
/// and toggling biometric unlock when hardware is available.
class AppLockSettingsTile extends StatelessWidget {
  const AppLockSettingsTile({
    super.key,
    required this.controller,
    this.strings = const AppLockStrings.en(),
  });

  final AppLockController controller;
  final AppLockStrings strings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final enabled = controller.isPinEnabled;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SwitchListTile(
              secondary: Icon(
                enabled ? Icons.lock_rounded : Icons.lock_open_rounded,
              ),
              title: Text(strings.settingsTileTitle),
              subtitle: Text(
                enabled
                    ? strings.settingsEnabledSubtitle
                    : strings.settingsDisabledSubtitle,
              ),
              value: enabled,
              onChanged: (bool next) async {
                if (next) {
                  final saved = await PinSetupSheet.show(
                    context,
                    controller: controller,
                    strings: strings,
                  );
                  if (saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.pinSavedSnackBar)),
                    );
                  }
                } else {
                  await controller.disableLock();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.pinDisabledSnackBar)),
                    );
                  }
                }
              },
            ),
            if (enabled)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: () async {
                        final saved = await PinSetupSheet.show(
                          context,
                          controller: controller,
                          strings: strings,
                        );
                        if (saved && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(strings.pinSavedSnackBar)),
                          );
                        }
                      },
                      icon: const Icon(Icons.password_rounded, size: 18),
                      label: Text(strings.changePinLabel),
                    ),
                  ],
                ),
              ),
            if (enabled && controller.biometricHardwareAvailable)
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint_rounded),
                title: Text(strings.biometricToggleTitle),
                value: controller.isBiometricEnabled,
                onChanged: (bool val) {
                  unawaited(controller.setBiometricEnabled(val));
                },
              ),
          ],
        );
      },
    );
  }
}
