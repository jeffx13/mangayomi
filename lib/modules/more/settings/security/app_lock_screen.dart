import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// What to tell the user when the device's authentication failed with
/// [error]; null when they backed out themselves.
String? authFailureMessage(Object error, AppLocalizations l10n) {
  if (error is LocalAuthException) {
    switch (error.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.userRequestedFallback:
      case LocalAuthExceptionCode.authInProgress:
        return null;
      case LocalAuthExceptionCode.biometricLockout:
      case LocalAuthExceptionCode.temporaryLockout:
        return l10n.auth_locked_out;
      default:
    }
  }
  return l10n.auth_failed;
}

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key, this.authenticate, this.onUnlocked});

  /// Asks the user to prove who they are, giving [reason]; true when they
  /// did. The device's own authentication when null.
  @visibleForTesting
  final Future<bool> Function(String reason)? authenticate;

  /// Runs once the user unlocks the app, even if this screen is gone by then.
  final VoidCallback? onUnlocked;

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAuthenticating = false;
  late final l10n = context.l10n;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<bool> _deviceAuthenticate(String reason) => _localAuth.authenticate(
    localizedReason: reason,
    biometricOnly: false,
    persistAcrossBackgrounding: true,
  );

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);
    // Taken now: this screen may be gone by the time the user is done, as
    // the system's prompt takes the app off screen. Their success still
    // unlocks the app, rather than being dropped and asked for again.
    final unlocked = ref.read(appUnlockedStateProvider.notifier);
    final lock = ref.read(appLockEnabledStateProvider.notifier);
    final onUnlocked = widget.onUnlocked;
    final authenticate = widget.authenticate ?? _deviceAuthenticate;
    final turnedOff = l10n.app_lock_turned_off_no_passcode;

    try {
      if (await authenticate(l10n.auth_unlock_msg)) {
        unlocked.unlock();
        onUnlocked?.call();
      }
    } on LocalAuthException catch (error, stack) {
      // With no passcode left on the device, nothing could ever unlock the app
      // again, so the lock is turned off with a message. Removing the passcode
      // requires the passcode, so this opens nothing to anyone without it.
      if (error.code == LocalAuthExceptionCode.noCredentialsSet) {
        lock.set(false);
        unlocked.unlock();
        onUnlocked?.call();
        botToast(turnedOff, tone: ShioriToastTone.warning, second: 6);
      } else {
        recordError(error, stack: stack, source: 'app_lock');
        _tell(error);
      }
    } catch (error, stack) {
      // No way to authenticate, or a prompt already up: the button stays
      // for another try, and the reason is kept.
      recordError(error, stack: stack, source: 'app_lock');
      _tell(error);
    } finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  void _tell(Object error) {
    final message = authFailureMessage(error, l10n);
    if (message != null) botToast(message, tone: ShioriToastTone.warning);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpace.s24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: ShioriSpace.s8,
              children: [
                Icon(
                  Symbols.lock_rounded,
                  fill: 1,
                  size: context.shiori.scaled(72),
                  color: context.shiori.color.accentInk,
                ),
                const SizedBox(height: ShioriSpace.s16),
                Text(
                  l10n.app_locked,
                  textAlign: TextAlign.center,
                  style: context.shiori.text.screenTitle.copyWith(
                    color: context.shiori.color.fg,
                  ),
                ),
                Text(
                  l10n.auth_unlock_msg,
                  textAlign: TextAlign.center,
                  style: context.shiori.text.body.copyWith(
                    color: context.shiori.color.fgMuted,
                  ),
                ),
                const SizedBox(height: ShioriSpace.s24),
                ShioriButton(
                  autofocus: true,
                  icon: Symbols.fingerprint_rounded,
                  label: _isAuthenticating ? l10n.authenticating : l10n.unlock,
                  onPressed: _isAuthenticating ? null : _authenticate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
