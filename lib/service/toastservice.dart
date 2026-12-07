import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/service/Exceptions/authexception.dart';
import 'package:flutterapp/service/Exceptions/firestoreexception.dart';

enum _ToastType { success, error }

class Toastservice {
  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_activeEntry?.mounted ?? false) {
      _activeEntry?.remove();
    }
    _activeEntry = null;
  }

  Future<bool> useToastWithUserInfo(
    BuildContext context,
    String successMessage,
    String defaultErrorMessage,
    Future<User?> Function() function, {
    bool closeOnSuccess = true,
  }) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    final navigator = Navigator.of(context);

    try {
      final user = await function();
      if (closeOnSuccess && context.mounted && navigator.canPop()) {
        navigator.pop();
      }
      _showOverlayToast(
        overlay,
        '$successMessage ${user?.displayName ?? "User"}',
        _ToastType.success,
      );
      return true;
    } on AuthException catch (error) {
      _showOverlayToast(overlay, error.message, _ToastType.error);
      return false;
    } on FirestoreException catch (error) {
      _showOverlayToast(overlay, error.message, _ToastType.error);
      return false;
    } catch (_) {
      _showOverlayToast(overlay, defaultErrorMessage, _ToastType.error);
      return false;
    }
  }

  Future<bool> useToast(
    BuildContext context,
    String successMessage,
    String defaultErrorMessage,
    Future<void> Function() function, {
    bool closeOnSuccess = false,
  }) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    final navigator = Navigator.of(context);

    try {
      await function();
      if (closeOnSuccess && context.mounted && navigator.canPop()) {
        navigator.pop();
      }
      _showOverlayToast(overlay, successMessage, _ToastType.success);
      return true;
    } on AuthException catch (error) {
      _showOverlayToast(overlay, error.message, _ToastType.error);
      return false;
    } on FirestoreException catch (error) {
      _showOverlayToast(overlay, error.message, _ToastType.error);
      return false;
    } catch (_) {
      _showOverlayToast(overlay, defaultErrorMessage, _ToastType.error);
      return false;
    }
  }

  void _showOverlayToast(
    OverlayState overlay,
    String message,
    _ToastType type,
  ) {
    if (!overlay.mounted) return;
    dismiss();

    final isSuccess = type == _ToastType.success;
    final duration = isSuccess
        ? const Duration(milliseconds: 2500)
        : const Duration(seconds: 4);

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSuccess ? AppColors.guestTeal : AppColors.error,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSuccess
                              ? Icons.check_circle_outline
                              : Icons.error_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            message,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          visualDensity: VisualDensity.compact,
                          onPressed: dismiss,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(duration, () {
      if (_activeEntry == entry) {
        dismiss();
      } else if (entry.mounted) {
        entry.remove();
      }
    });
  }
}
