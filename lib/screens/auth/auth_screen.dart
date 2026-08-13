import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../customer/customer_home_screen.dart';
import '../worker/worker_home_screen.dart';
import '../worker/worker_profile_screen.dart';
import '../../constants/app_theme.dart';

class AuthScreen extends StatefulWidget {
  final String selectedRole;
  const AuthScreen({super.key, required this.selectedRole});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState == null ||
        !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final l10n = AppLocalizations.of(context)!;
    try {
      if (_isLogin) {
        final cred = await _authService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        final user = cred.user;
        if (user == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.signInFailed)),
            );
          }
          return;
        }
        final role = await _firestoreService.getUserRole(user.uid);
        if (role == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.noRoleFound)),
            );
          }
          return;
        }
        if (mounted) _navigateToHome(role, user.uid);
      } else {
        final cred = await _authService.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        final user = cred.user;
        if (user == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.signUpFailed)),
            );
          }
          return;
        }
        await _firestoreService.createUser(
          uid: user.uid,
          email: _emailController.text.trim(),
          role: widget.selectedRole,
        );
        if (mounted) {
          if (widget.selectedRole == 'worker') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => WorkerProfileScreen(uid: user.uid),
              ),
              (_) => false,
            );
          } else {
            _navigateToHome(widget.selectedRole, user.uid);
          }
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? l10n.signInFailed)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.somethingWentWrongGeneric('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    final l10n = AppLocalizations.of(context)!;
    try {
      final cred = await _authService.signInWithGoogle();
      final user = cred.user;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.googleSignInFailed)),
          );
        }
        return;
      }

      final existingRole = await _firestoreService.getUserRole(user.uid);
      if (existingRole != null) {
        if (mounted) _navigateToHome(existingRole, user.uid);
      } else {
        await _firestoreService.createUser(
          uid: user.uid,
          email: user.email ?? '',
          role: widget.selectedRole,
        );
        if (mounted) {
          if (widget.selectedRole == 'worker') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => WorkerProfileScreen(uid: user.uid),
              ),
              (_) => false,
            );
          } else {
            _navigateToHome(widget.selectedRole, user.uid);
          }
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.accountExistsWithDifferentCredential),
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message ?? l10n.googleSignInFailed)),
          );
        }
      }
    } catch (e) {
      final msg = '$e';
      if (msg.contains('cancelled') || msg.contains('canceled')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.googleSignInCancelled)),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.somethingWentWrongGeneric(msg))),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToHome(String role, String uid) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => role == 'customer'
            ? CustomerHomeScreen(uid: uid)
            : WorkerHomeScreen(uid: uid),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final roleLabel = widget.selectedRole == 'customer'
        ? l10n.customerRole
        : l10n.workerRole;
    final roleIcon = widget.selectedRole == 'customer'
        ? Icons.person_outline
        : Icons.construction;

    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? l10n.login : l10n.signUp)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(roleIcon,
                      size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.joiningAs(roleLabel),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.xl + AppSpacing.sm),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.enterEmail : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (v) => v == null || v.length < 6
                      ? l10n.passwordMinLength
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg + AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_isLogin ? l10n.login : l10n.signUp),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm),
                      child: Text(
                        'or',
                        style: TextStyle(
                            color: context.onSurfaceVariant,
                            fontSize: 14),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.g_mobiledata),
                    onPressed: _isLoading ? null : _handleGoogleSignIn,
                    label: Text(l10n.signInWithGoogle),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () =>
                      setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin
                        ? l10n.dontHaveAccount
                        : l10n.alreadyHaveAccount,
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
