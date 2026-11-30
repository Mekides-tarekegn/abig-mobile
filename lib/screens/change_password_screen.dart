import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final currentController = TextEditingController();
  final newController = TextEditingController();

  bool loading = false;
  bool obscureCurrentPassword = true;
  bool obscureNewPassword = true;

  String? currentPasswordError;
  String? newPasswordError;
  String? passwordError;
  String? successMessage;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    super.dispose();
  }

  // FRIENDLY BACKEND ERROR MESSAGE
  String friendlyPasswordError(Object error) {
    final message = error.toString().trim();
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('401') ||
        lowerMessage.contains('unauthorized') ||
        lowerMessage.contains('incorrect current password') ||
        lowerMessage.contains('invalid current password') ||
        lowerMessage.contains('wrong password')) {
      return 'Your current password is incorrect. Please check and try again.';
    }

    if (lowerMessage.contains('403') || lowerMessage.contains('forbidden')) {
      return 'You do not have permission to change this password.';
    }

    if (lowerMessage.contains('password') &&
        (lowerMessage.contains('weak') ||
            lowerMessage.contains('short') ||
            lowerMessage.contains('length') ||
            lowerMessage.contains('policy'))) {
      return 'Your new password does not meet the password requirements. Please choose a stronger password.';
    }

    if (lowerMessage.contains('timeout') ||
        lowerMessage.contains('timed out')) {
      return 'The connection is taking too long. Please try again.';
    }

    if (lowerMessage.contains('socket') ||
        lowerMessage.contains('network') ||
        lowerMessage.contains('connection refused') ||
        lowerMessage.contains('failed host lookup')) {
      return 'Unable to connect to the server. Please check your internet connection.';
    }

    if (lowerMessage.contains('500') ||
        lowerMessage.contains('502') ||
        lowerMessage.contains('503') ||
        lowerMessage.contains('server error')) {
      return 'The server is temporarily unavailable. Please try again later.';
    }

    final cleanMessage = message
        .replaceFirst(
          RegExp(r'^(Exception|Error|Bad state):\s*', caseSensitive: false),
          '',
        )
        .trim();

    if (cleanMessage.isEmpty ||
        cleanMessage.contains('{') ||
        cleanMessage.contains('DioException') ||
        cleanMessage.contains('SocketException') ||
        cleanMessage.contains('Instance of')) {
      return 'Unable to change your password. Please check your current password and try again.';
    }

    return cleanMessage;
  }

  // CHANGE PASSWORD
  Future<void> changePassword() async {
    if (loading) return;

    setState(() {
      currentPasswordError = currentController.text.isEmpty
          ? 'Current password is required'
          : null;

      if (newController.text.isEmpty) {
        newPasswordError = 'New password is required';
      } else if (newController.text.length < 10) {
        newPasswordError = 'New password must be at least 10 characters long';
      } else {
        newPasswordError = null;
      }

      passwordError = null;
      successMessage = null;
    });

    // VALIDATE REQUIRED FIELDS AND PASSWORD LENGTH
    if (currentPasswordError != null || newPasswordError != null) {
      return;
    }

    // PREVENT USING THE SAME PASSWORD
    if (currentController.text == newController.text) {
      setState(() {
        newPasswordError =
            'Your new password must be different from your current password.';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      loading = true;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: currentController.text,
            newPassword: newController.text,
          );

      if (!mounted) return;

      setState(() {
        successMessage = 'Your password has been changed successfully.';
      });

      // DISPLAY SUCCESS MESSAGE BEFORE RETURNING
      await Future.delayed(const Duration(milliseconds: 900));

      if (!mounted) return;

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        passwordError = friendlyPasswordError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // COMMON INPUT DECORATION
  InputDecoration fieldDecoration({
    required String label,
    required IconData icon,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      errorText: errorText,
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        color: Color(0xFFD32F2F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF1755A5), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = DashboardScreen.primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),

                // CONTAINER BORDER
                border: Border.all(color: const Color(0xFFD0D5DD), width: 1.2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // TITLE
                  const Text(
                    'Change Your Password',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF202938),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // SUBTITLE
                  const Text(
                    'Keep your account secure by updating your password.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // CURRENT PASSWORD
                  TextField(
                    controller: currentController,
                    enabled: !loading,
                    obscureText: obscureCurrentPassword,
                    onChanged: (_) {
                      setState(() {
                        currentPasswordError = null;
                        passwordError = null;
                        successMessage = null;
                      });
                    },
                    decoration: fieldDecoration(
                      label: 'Current Password',
                      icon: Icons.lock_outline,
                      errorText: currentPasswordError,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureCurrentPassword = !obscureCurrentPassword;
                          });
                        },
                        icon: Icon(
                          obscureCurrentPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // NEW PASSWORD
                  TextField(
                    controller: newController,
                    enabled: !loading,
                    obscureText: obscureNewPassword,
                    onSubmitted: (_) {
                      if (!loading) {
                        changePassword();
                      }
                    },
                    onChanged: (value) {
                      setState(() {
                        passwordError = null;
                        successMessage = null;

                        if (value.isEmpty) {
                          newPasswordError = null;
                        } else if (value.length < 10) {
                          newPasswordError =
                              'Password must be at least 10 characters long';
                        } else if (value == currentController.text) {
                          newPasswordError = 'New password must be different from your current password.';
                        } else {
                          newPasswordError = null;
                        }
                      });
                    },
                    decoration: fieldDecoration(
                      label: 'New Password',
                      icon: Icons.lock_reset,
                      errorText: newPasswordError,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureNewPassword = !obscureNewPassword;
                          });
                        },
                        icon: Icon(
                          obscureNewPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 7),

                  // PASSWORD LENGTH HINT
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Password must contain at least 10 characters.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF667085)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // BACKEND ERROR MESSAGE
                  if (passwordError != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F0),
                        border: Border.all(color: const Color(0xFFF5B7B1)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Color(0xFFD32F2F),
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              passwordError!,
                              style: const TextStyle(
                                color: Color(0xFFB42318),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // SUCCESS MESSAGE
                  if (successMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7EE),
                        border: Border.all(color: const Color(0xFF9AD2A9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF218838),
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              successMessage!,
                              style: const TextStyle(
                                color: Color(0xFF218838),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // UPDATE PASSWORD BUTTON
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: primary,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: loading ? null : changePassword,
                      child: loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Update Password',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // BACK TO HOME
                  Center(
                    child: TextButton.icon(
                      onPressed: loading ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 17),
                      label: const Text(
                        'Back to Home',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(foregroundColor: primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
