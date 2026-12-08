import 'package:dio/dio.dart';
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

  String _friendlyLoginError(Object? error) {
    if (error is DioException) {
      final response = error.response;

      debugPrint('========== LOGIN DEBUG ==========');
      debugPrint('ERROR TYPE: ${error.type}');
      debugPrint('ERROR MESSAGE: ${error.message}');
      debugPrint('REQUEST URL: ${error.requestOptions.uri}');
      debugPrint('STATUS CODE: ${response?.statusCode}');
      debugPrint('BACKEND RESPONSE: ${response?.data}');
      debugPrint('=================================');

      if (response?.data is Map) {
        final data = Map<String, dynamic>.from(response!.data);

        return data['message']?.toString() ??
            data['detail']?.toString() ??
            'Login failed. Please try again.';
      }

      return 'Request failed: ${error.message}';
    }

    debugPrint('NON-DIO LOGIN ERROR: $error');

    return error.toString();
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
    const borderRadius = BorderRadius.all(Radius.circular(14));

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF527450)),
      suffixIcon: suffixIcon,
      errorText: errorText,
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        color: Color(0xFFD32F2F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAF7),
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      border: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: Color(0xFFE1E8DF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFFE1E8DF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFF247A22), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F6EF),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F2E5), Color(0xFFF7F9F6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE5ECE2)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x160D3B0C),
                        blurRadius: 32,
                        offset: Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/logos/abig_logonew.png',
                          width: 104,
                          height: 104,
                          fit: BoxFit.contain,
                          semanticLabel: 'ABIG logo',
                        ),
                      ),

                      const Text(
                        'Sign in to access your reports',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color.fromARGB(255, 93, 97, 93),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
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
                          icon: Icons.business_outlined,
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
                          icon: Icons.person_outline,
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
                          icon: Icons.lock_outline,
                          errorText: passwordError,
                          suffixIcon: IconButton(
                            tooltip: obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // CUSTOM LOGIN ERROR
                      if (loginError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F0),
                            border: Border.all(color: const Color(0xFFF5B7B1)),
                            borderRadius: BorderRadius.circular(12),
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
                        const SizedBox(height: 14),
                      ],

                      // LOGIN BUTTON
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: isLoggingIn ? null : handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              28,
                              163,
                              236,
                            ),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color.fromARGB(
                              255,
                              28,
                              163,
                              236,
                            ),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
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
                                  'Sign in',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
