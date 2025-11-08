import 'dart:io';
import 'dart:typed_data' as typed;
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mohamed_hassan_trips/core/helpers/extensions.dart';
import 'package:mohamed_hassan_trips/core/routing/routes.dart';
import 'package:mohamed_hassan_trips/core/widgets/app_button.dart';
import 'package:mohamed_hassan_trips/core/widgets/app_text_field.dart';
import '../providers/auth_providers.dart';
import '../viewmodels/auth_viewmodel.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  File? _selectedImage;
  typed.Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  bool _isCompressing = false;

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() => _isCompressing = true);

        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          // Compress for web
          final compressed = await FlutterImageCompress.compressWithList(
            bytes,
            minWidth: 800,
            minHeight: 800,
            quality: 80,
          );

          debugPrint("📏 Original size: ${(bytes.length / 1024).toStringAsFixed(2)} KB");
          debugPrint("📏 Compressed size: ${(compressed.length / 1024).toStringAsFixed(2)} KB");

          setState(() {
            _webImage = compressed;
            _isCompressing = false;
          });
        } else {
          // Compress for mobile
          final compressedFile = await FlutterImageCompress.compressAndGetFile(
            pickedFile.path,
            '${pickedFile.path}_compressed.jpg',
            quality: 80,
            minWidth: 800,
            minHeight: 800,
          );

          if (compressedFile != null) {
            final originalSize = await File(pickedFile.path).length();
            final compressedSize = await compressedFile.length();

            debugPrint("📏 Original size: ${(originalSize / 1024).toStringAsFixed(2)} KB");
            debugPrint("📏 Compressed size: ${(compressedSize / 1024).toStringAsFixed(2)} KB");

            setState(() {
              _selectedImage = File(compressedFile.path);
              _isCompressing = false;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Image pick/compress error: $e");
      setState(() => _isCompressing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);

    ref.listen<AuthState>(authViewModelProvider, (previous, next) {
      if (next is AuthAuthenticated) {
        context.pushNamedAndRemoveUntil(Routes.tripsScreen);
      } else if (next is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    GestureDetector(
                      onTap: _isCompressing ? null : _pickImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: kIsWeb
                            ? (_webImage != null ? MemoryImage(_webImage!) : null)
                            : (_selectedImage != null ? FileImage(_selectedImage!) : null) as ImageProvider<Object>?,
                        child: (_selectedImage == null && _webImage == null)
                            ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                            : null,
                      ),
                    ),
                    if (_isCompressing)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _isCompressing
                      ? 'Compressing image...'
                      : 'Tap to select profile picture',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                AppTextFormField(
                  controller: nameController,
                  hintText: 'Enter your name',
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter your name' : null,
                  keyboardType: TextInputType.name,
                  backgroundColor: Colors.white,
                  type: AppTextFieldType.name,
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
                AppTextFormField(
                  controller: passwordController,
                  hintText: 'Enter your password',
                  validator: (value) =>
                  value!.length < 6 ? 'Password must be at least 6 characters' : null,
                  keyboardType: TextInputType.text,
                  backgroundColor: Colors.white,
                  type: AppTextFieldType.password,
                ),
                const SizedBox(height: 16),
                authState is AuthLoading
                    ? Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(
                      'Creating account...',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                )
                    : AppButton(
                  text: "Sign Up",
                  onPressed: _isCompressing
                      ? null
                      : () {
                    if (_formKey.currentState!.validate()) {
                      if ((kIsWeb && _webImage == null) ||
                          (!kIsWeb && _selectedImage == null)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select a profile picture'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }

                      ref.read(authViewModelProvider.notifier).signUp(
                        context,
                        emailController.text.trim(),
                        passwordController.text.trim(),
                        name: nameController.text.trim(),
                        imageFile: kIsWeb ? null : _selectedImage,
                        webImage: _webImage,
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    context.pushReplacementNamed(Routes.loginScreen);
                  },
                  child: const Text("Already have an account? Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}