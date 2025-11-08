import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mohamed_hassan_trips/core/helpers/extensions.dart';
import 'package:mohamed_hassan_trips/core/routing/routes.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/entities/user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final AppUser user;
  AuthAuthenticated(this.user);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
class AuthUnauthenticated extends AuthState {}

class AuthViewModel extends StateNotifier<AuthState> {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;

  AuthViewModel({required this.signInUseCase, required this.signUpUseCase})
      : super(AuthInitial());

  Future<void> signIn(
      BuildContext context, String email, String password) async
  {
    try {
      state = AuthLoading();
      final user = await signInUseCase(email, password);
      if (user != null) {
        await HiveService.saveUser(
          email: user.email,
          name: user.name,
        );
        state = AuthAuthenticated(user);

        debugPrint("✅ Login successful for ${user.email}");

        // ✅ success login
        context.pushReplacementNamed(Routes.tripsScreen);
      } else {
        state = AuthError("Login failed");
      }
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> signUp(
      BuildContext context,
      String email,
      String password, {
        required String name,
        File? imageFile,
        Uint8List? webImage,
      }) async {
    try {
      state = AuthLoading();
      debugPrint("🔵 Starting signup process...");

      // Create user
      final user = await signUpUseCase(email, password, name: name);
      if (user == null) {
        state = AuthError("Signup failed - user creation returned null");
        return;
      }

      String imageUrl = ''; // default: empty, fallback if upload fails

      // Try upload image only if provided
      try {
        if (kIsWeb && webImage != null) {
          // imageUrl = await _uploadWebImage(user.uid, webImage) ?? '';
        } else if (!kIsWeb && imageFile != null) {
          // imageUrl = await _uploadMobileImage(user.uid, imageFile) ?? '';
        }
      } catch (_) {
        debugPrint("⚠️ Skipping image upload. Using default placeholder.");
      }
      imageUrl=user.name.toString();
      // Save user data to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name,
        'email': email,
        'imageUrl': imageUrl, // can be '' if no image
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Save to Hive
      await HiveService.saveUser(email: email, name: name);
      final box = Hive.box(HiveService.userBoxName);
      if (imageUrl.isNotEmpty) await box.put('imageUrl', imageUrl);

      state = AuthAuthenticated(user);

      // Navigate to Trips screen
      context.pushReplacementNamed(Routes.tripsScreen);

    } catch (e) {
      state = AuthError(e.toString());
      debugPrint("❌ Signup failed: $e");
    }
  }


  /// Upload image for web platform
  Future<String?> _uploadWebImage(String uid, Uint8List webImage) async {
    try {
      // Check image size
      final sizeInMB = webImage.length / (1024 * 1024);
      debugPrint("📏 Image size: ${sizeInMB.toStringAsFixed(2)} MB");

      if (sizeInMB > 5) {
        throw Exception("Image size exceeds 5MB limit");
      }

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('users/$uid/profile.jpg');

      debugPrint("📤 Uploading web image to: users/$uid/profile.jpg");
      debugPrint("🔧 Storage bucket: ${FirebaseStorage.instance.bucket}");

      // Use putData for web with metadata and timeout
      final UploadTask uploadTask = storageRef.putData(
        webImage,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'uploadedBy': uid},
        ),
      );

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        debugPrint("📊 Upload progress: ${(progress * 100).toStringAsFixed(2)}%");
      });

      // Wait for upload to complete with timeout
      final TaskSnapshot snapshot = await uploadTask.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          uploadTask.cancel();
          throw Exception("Upload timeout - please check your internet connection");
        },
      );

      debugPrint("✅ Web image uploaded successfully");
      debugPrint("📦 Bytes transferred: ${snapshot.bytesTransferred}");

      // Get download URL with retry
      String? downloadUrl;
      for (int i = 0; i < 3; i++) {
        try {
          downloadUrl = await snapshot.ref.getDownloadURL();
          debugPrint("✅ Download URL obtained: $downloadUrl");
          break;
        } catch (e) {
          debugPrint("⚠️ Retry $i getting download URL: $e");
          if (i == 2) rethrow;
          await Future.delayed(Duration(seconds: i + 1));
        }
      }

      return downloadUrl;
    } catch (e) {
      debugPrint("❌ Web image upload error: $e");
      rethrow;
    }
  }

  /// Upload image for mobile platform
  Future<String?> _uploadMobileImage(String uid, File imageFile) async {
    try {
      // Check file exists
      if (!await imageFile.exists()) {
        throw Exception("Image file does not exist");
      }

      // Check image size
      final fileSize = await imageFile.length();
      final sizeInMB = fileSize / (1024 * 1024);
      debugPrint("📏 Image size: ${sizeInMB.toStringAsFixed(2)} MB");

      if (sizeInMB > 5) {
        throw Exception("Image size exceeds 5MB limit");
      }

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('users/$uid/profile.jpg');

      debugPrint("📤 Uploading mobile image to: users/$uid/profile.jpg");
      debugPrint("🔧 Storage bucket: ${FirebaseStorage.instance.bucket}");

      // Use putFile for mobile with metadata and timeout
      final UploadTask uploadTask = storageRef.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'uploadedBy': uid},
        ),
      );

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        debugPrint("📊 Upload progress: ${(progress * 100).toStringAsFixed(2)}%");
      });

      // Wait for upload to complete with timeout
      final TaskSnapshot snapshot = await uploadTask.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          uploadTask.cancel();
          throw Exception("Upload timeout - please check your internet connection");
        },
      );

      debugPrint("✅ Mobile image uploaded successfully");
      debugPrint("📦 Bytes transferred: ${snapshot.bytesTransferred}");

      // Get download URL with retry
      String? downloadUrl;
      for (int i = 0; i < 3; i++) {
        try {
          downloadUrl = await snapshot.ref.getDownloadURL();
          debugPrint("✅ Download URL obtained: $downloadUrl");
          break;
        } catch (e) {
          debugPrint("⚠️ Retry $i getting download URL: $e");
          if (i == 2) rethrow;
          await Future.delayed(Duration(seconds: i + 1));
        }
      }

      return downloadUrl;
    } catch (e) {
      debugPrint("❌ Mobile image upload error: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await HiveService.logout();
    signUpUseCase.repository.signOut();
    state = AuthUnauthenticated();
  }

  Stream<AuthState> authStateChanges() async* {
    final isLogged = HiveService.isLoggedIn();
    if (isLogged) {
      final email = HiveService.getEmail();
      final uId = HiveService.getUid();
      final name = HiveService.getName();
      yield AuthAuthenticated(AppUser(email: email!, name: name!, uid: uId!));
    } else {
      yield AuthUnauthenticated();
    }
  }
}