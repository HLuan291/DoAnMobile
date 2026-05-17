import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/app_input.dart';
import '../widgets/app_button.dart';

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  final nameController = TextEditingController();
  final classController = TextEditingController();

  bool isLoaded = false;

  String get teacherEmail {
    return FirebaseAuth.instance.currentUser?.email ?? 'unknown';
  }

  String get teacherUid {
    return FirebaseAuth.instance.currentUser?.uid ?? 'teacher_demo';
  }

  void showMessage(String text, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: color, content: Text(text)),
    );
  }

  Future<void> loadProfile() async {
    if (isLoaded) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('teacher_profiles')
          .doc(teacherUid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        nameController.text = data['name'] ?? '';
        classController.text = data['className'] ?? '';
      }

      isLoaded = true;
    } catch (e) {
      showMessage('Lỗi tải hồ sơ');
    }
  }

  Future<void> saveProfile() async {
    final name = nameController.text.trim();
    final className = classController.text.trim();

    if (name.isEmpty || className.isEmpty) {
      showMessage('Vui lòng nhập tên giáo viên và lớp phụ trách');
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('teacher_profiles')
          .doc(teacherUid)
          .set({
        'name': name,
        'className': className,
        'email': teacherEmail,
        'updatedAt': DateTime.now(),
      });

      showMessage('Lưu hồ sơ thành công', color: Colors.green);
    } catch (e) {
      showMessage('Lỗi lưu hồ sơ');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    classController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    loadProfile();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(title: const Text('Hồ sơ giáo viên')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0D8BEA),
                    Color(0xFF0066CC),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 52,
                      color: Color(0xFF0D8BEA),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    teacherEmail,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppInput(
              controller: nameController,
              label: 'Tên giáo viên',
              icon: Icons.badge,
            ),
            const SizedBox(height: 16),
            AppInput(
              controller: classController,
              label: 'Lớp phụ trách',
              icon: Icons.class_,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Lưu hồ sơ',
              icon: Icons.save,
              onPressed: saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}