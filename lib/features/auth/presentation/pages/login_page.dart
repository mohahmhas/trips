import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mohamed_hassan_trips/core/helpers/extensions.dart';
import 'package:mohamed_hassan_trips/core/widgets/app_button.dart';
import 'package:mohamed_hassan_trips/core/widgets/app_text_field.dart';
import 'package:mohamed_hassan_trips/generated/assets.dart';
import '../../../../core/routing/routes.dart';
import '../providers/auth_providers.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);

    ref.listen(authViewModelProvider, (previous, next) {
      if (next is AuthAuthenticated) {
        context.pushNamedAndRemoveUntil(Routes.tripsScreen);
      }
    });

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(Assets.imagesLogo),
                SizedBox(
                  height: 15,
                ),
                AppTextFormField(
                  controller: emailController,
                  hintText: 'Enter your email',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                        .hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                  backgroundColor: Colors.white,
                  type: AppTextFieldType.email,
                ),
                SizedBox(height: 15,),
                AppTextFormField(
                  controller: passwordController,
                  hintText: 'Enter your password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    } else if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                  keyboardType: TextInputType.text,
                  backgroundColor: Colors.white,
                  type: AppTextFieldType.password,
                ),
                const SizedBox(height: 16),
                authState is AuthLoading
                    ? const CircularProgressIndicator()
                    : AppButton(
                  text: "Login",
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ref
                          .read(authViewModelProvider.notifier)
                          .signIn(
                        context,
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                if (authState is AuthError)
                  const Text(
                    'Wrong email or password',
                    style: TextStyle(color: Colors.red),
                  ),
                TextButton(
                  onPressed: () {
                    context.pussNamed(Routes.signUpScreen);
                  },
                  child: const Text("Don't have an account? Sign Up"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
