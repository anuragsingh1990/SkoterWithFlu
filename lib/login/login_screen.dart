import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../AppTextField.dart';
import '../app_router.dart';
import 'bloc/login_bloc.dart';
import 'bloc/login_event.dart';
import 'bloc/login_state.dart';
import 'model/login_request_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<LoginBloc>().add(
      LoginReqEvent(
        loginRequest: LoginRequest(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          rememberMe: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      // BlocConsumer = BlocListener (side effects) + BlocBuilder (UI)
      body: BlocConsumer<LoginBloc, LoginState>(
        // Runs outside of build, so navigation and snackbars are safe here.
        listener: (context, state) {
          if (state.isSuccess) {
            context.go(AppRoutes.dashboard);
          } else if (state.isFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.message ?? 'Login Failed')),
              );
          }
        },
        builder: (context, state) {
          final isLoading = state.isLoading;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Background
              Image.asset(
                'assets/images/app_background.png',
                fit: BoxFit.cover,
              ),

              // 2. The form is ALWAYS shown, whatever the state
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      16 + MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppTextField(
                            label: 'Email',
                            hint: 'Enter your email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(v?.trim() ?? '');
                              return ok ? null : 'Invalid email address.';
                            },
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'Password',
                            hint: 'Enter your password',
                            controller: _passwordController,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Minimum 6 characters.'
                                : null,
                          ),
                          const SizedBox(height: 64),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton(
                              // null disables the button while loading
                              onPressed: isLoading ? null : _submit,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.white.withOpacity(0.10),
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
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

              // 3. Loader on top of the form
              if (isLoading) ...[
                const ModalBarrier(dismissible: false, color: Colors.black45),
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
