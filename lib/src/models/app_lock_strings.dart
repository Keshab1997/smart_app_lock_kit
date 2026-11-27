/// Built-in English & বাংলা strings for `smart_app_lock_kit`.
class AppLockStrings {
  const AppLockStrings({
    required this.unlockTitle,
    required this.enterPinSubtitle,
    required this.wrongPinMessage,
    required this.cooldownPrefix,
    required this.cooldownSuffix,
    required this.biometricReason,
    required this.biometricButtonLabel,
    required this.setupPinTitle,
    required this.confirmPinTitle,
    required this.pinMismatchMessage,
    required this.pinSavedSnackBar,
    required this.pinDisabledSnackBar,
    required this.settingsTileTitle,
    required this.settingsEnabledSubtitle,
    required this.settingsDisabledSubtitle,
    required this.biometricToggleTitle,
    required this.changePinLabel,
    required this.disableLockLabel,
    required this.cancelLabel,
  });

  const AppLockStrings.en()
    : unlockTitle = 'App Locked',
      enterPinSubtitle = 'Enter your 4-digit PIN to continue',
      wrongPinMessage = 'Incorrect PIN. Please try again.',
      cooldownPrefix = 'Too many attempts. Try again in ',
      cooldownSuffix = 's.',
      biometricReason = 'Verify your identity to unlock the app',
      biometricButtonLabel = 'Use Fingerprint / Face',
      setupPinTitle = 'Create a 4-digit PIN',
      confirmPinTitle = 'Confirm your 4-digit PIN',
      pinMismatchMessage = 'PINs did not match. Start again.',
      pinSavedSnackBar = 'App Lock PIN saved',
      pinDisabledSnackBar = 'App Lock turned off',
      settingsTileTitle = 'App Lock (PIN)',
      settingsEnabledSubtitle = 'Protected with 4-digit PIN',
      settingsDisabledSubtitle = 'Protect private data with a PIN',
      biometricToggleTitle = 'Unlock with Biometrics',
      changePinLabel = 'Change PIN',
      disableLockLabel = 'Turn Off Lock',
      cancelLabel = 'Cancel';

  const AppLockStrings.bn()
    : unlockTitle = 'অ্যাপ লক করা আছে',
      enterPinSubtitle = 'চালিয়ে যেতে আপনার ৪-সংখ্যার পিন দিন',
      wrongPinMessage = 'ভুল পিন দিয়েছেন। আবার চেষ্টা করুন।',
      cooldownPrefix = 'অনেকবার ভুল হয়েছে। ',
      cooldownSuffix = ' সেকেন্ড পর চেষ্টা করুন।',
      biometricReason = 'অ্যাপ আনলক করতে ফিঙ্গারপ্রিন্ট যাচাই করুন',
      biometricButtonLabel = 'ফিঙ্গারপ্রিন্ট ব্যবহার করুন',
      setupPinTitle = 'নতুন ৪-সংখ্যার পিন দিন',
      confirmPinTitle = 'পিনটি আবার লিখে নিশ্চিত করুন',
      pinMismatchMessage = 'দুইবার দেওয়া পিন মেলেনি। আবার দিন।',
      pinSavedSnackBar = 'অ্যাপ লক পিন সেভ হয়েছে',
      pinDisabledSnackBar = 'অ্যাপ লক বন্ধ করা হয়েছে',
      settingsTileTitle = 'অ্যাপ লক (পিন)',
      settingsEnabledSubtitle = '৪-সংখ্যার পিন দিয়ে সুরক্ষিত',
      settingsDisabledSubtitle = 'গোপন তথ্য পিন দিয়ে লক রাখুন',
      biometricToggleTitle = 'ফিঙ্গারপ্রিন্ট আনলক',
      changePinLabel = 'পিন বদলান',
      disableLockLabel = 'লক বন্ধ করুন',
      cancelLabel = 'বাতিল';

  final String unlockTitle;
  final String enterPinSubtitle;
  final String wrongPinMessage;
  final String cooldownPrefix;
  final String cooldownSuffix;
  final String biometricReason;
  final String biometricButtonLabel;
  final String setupPinTitle;
  final String confirmPinTitle;
  final String pinMismatchMessage;
  final String pinSavedSnackBar;
  final String pinDisabledSnackBar;
  final String settingsTileTitle;
  final String settingsEnabledSubtitle;
  final String settingsDisabledSubtitle;
  final String biometricToggleTitle;
  final String changePinLabel;
  final String disableLockLabel;
  final String cancelLabel;

  String formatCooldown(int seconds) =>
      '$cooldownPrefix$seconds$cooldownSuffix';
}
