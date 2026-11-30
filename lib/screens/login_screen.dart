import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final companyController = TextEditingController(text: 'ASKU');
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoggingIn = false;

  String? companyError;
  String? usernameError;
  String? passwordError;
  String? loginError;

  @override
  void dispose() {
    companyController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // FRIENDLY LOGIN ERROR MESSAGES
  String _friendlyLoginError(Object? error) {
    final message = error?.toString().trim() ?? '';
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('401') ||
        lowerMessage.contains('unauthorized') ||
        lowerMessage.contains('invalid credential') ||
        lowerMessage.contains('incorrect password') ||
        lowerMessage.contains('invalid password') ||
        lowerMessage.contains('user not found')) {
      return 'The username or password is incorrect. Please check and try again.';
    }

    if (lowerMessage.contains('company') &&
        (lowerMessage.contains('invalid') ||
            lowerMessage.contains('not found') ||
            lowerMessage.contains('does not exist'))) {
      return 'The company code is incorrect or does not exist.';
    }

    if (lowerMessage.contains('403') || lowerMessage.contains('forbidden')) {
      return 'You do not have permission to access this account.';
    }

    if (lowerMessage.contains('inactive') ||
        lowerMessage.contains('disabled')) {
      return 'Your account is inactive. Please contact your administrator.';
    }

    if (lowerMessage.contains('timeout') ||
        lowerMessage.contains('timed out')) {
      return 'The connection is taking too long. Please try again.';
    }

    if (lowerMessage.contains('socket') ||
        lowerMessage.contains('connection refused') ||
        lowerMessage.contains('failed host lookup') ||
        lowerMessage.contains('network')) {
      return 'Unable to connect to the server. Please check your internet connection.';
    }

    if (lowerMessage.contains('500') ||
        lowerMessage.contains('502') ||
        lowerMessage.contains('503') ||
        lowerMessage.contains('server error') ||
        lowerMessage.contains('internal server')) {
      return 'The server is temporarily unavailable. Please try again later.';
    }

    if (lowerMessage.contains('too many requests') ||
        lowerMessage.contains('429')) {
      return 'Too many login attempts. Please wait a moment and try again.';
    }

    // Use a meaningful backend message if one exists.
    var cleanMessage = message
        .replaceFirst(
          RegExp(r'^(Exception|Error|Bad state):\s*', caseSensitive: false),
          '',
        )
        .trim();

    // Do not display technical error details.
    if (cleanMessage.isEmpty ||
        cleanMessage.contains('{') ||
        cleanMessage.contains('DioException') ||
        cleanMessage.contains('SocketException') ||
        cleanMessage.contains('Instance of')) {
      return 'Unable to log in. Please check your company code, username, and password, then try again.';
    }

    return cleanMessage;
  }

  // LOGIN VALIDATION AND AUTHENTICATION
  Future<void> handleLogin() async {
    if (isLoggingIn) return;

    setState(() {
      companyError = companyController.text.trim().isEmpty
          ? 'Company code is required'
          : null;

      usernameError = usernameController.text.trim().isEmpty
          ? 'Username is required'
          : null;

      passwordError = passwordController.text.isEmpty
          ? 'Password is required'
          : null;

      loginError = null;
    });

    // Stop if any field is empty.
    if (companyError != null ||
        usernameError != null ||
        passwordError != null) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoggingIn = true;
    });

    try {
      final success = await ref
          .read(authProvider.notifier)
          .login(
            companyCode: companyController.text.trim(),
            username: usernameController.text.trim(),
            password: passwordController.text,
          );

      if (!mounted) return;

      if (!success) {
        final error = ref.read(authProvider).error;

        setState(() {
          loginError = _friendlyLoginError(error);
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loginError = _friendlyLoginError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoggingIn = false;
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
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD0D5DD), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // TITLE
                const Text(
                  'ABIG Reports',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Sign in to access your reports',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 30),

                // COMPANY CODE
                TextField(
                  controller: companyController,
                  enabled: !isLoggingIn,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) {
                    setState(() {
                      companyError = null;
                      loginError = null;
                    });
                  },
                  decoration: fieldDecoration(
                    label: 'Company Code',
                    icon: Icons.business,
                    errorText: companyError,
                  ),
                ),

                const SizedBox(height: 16),

                // USERNAME
                TextField(
                  controller: usernameController,
                  enabled: !isLoggingIn,
                  onChanged: (_) {
                    setState(() {
                      usernameError = null;
                      loginError = null;
                    });
                  },
                  decoration: fieldDecoration(
                    label: 'Username',
                    icon: Icons.person,
                    errorText: usernameError,
                  ),
                ),

                const SizedBox(height: 16),

                // PASSWORD
                TextField(
                  controller: passwordController,
                  enabled: !isLoggingIn,
                  obscureText: obscurePassword,
                  onSubmitted: (_) {
                    if (!isLoggingIn) {
                      handleLogin();
                    }
                  },
                  onChanged: (_) {
                    setState(() {
                      passwordError = null;
                      loginError = null;
                    });
                  },
                  decoration: fieldDecoration(
                    label: 'Password',
                    icon: Icons.lock,
                    errorText: passwordError,
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // CUSTOM LOGIN ERROR
                if (loginError != null) ...[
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
                            loginError!,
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

                // LOGIN BUTTON
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoggingIn ? null : handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1755A5),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF1755A5),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoggingIn
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
