import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_input.dart';
import '../widgets/app_button.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final nameController = TextEditingController();
  final birthDateController = TextEditingController();
  final classController = TextEditingController();
  final parentNameController = TextEditingController();
  final parentEmailController = TextEditingController();

  bool isSaving = false;

  void showMessage(String text, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        content: Text(text),
      ),
    );
  }

  Future<void> pickBirthDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime(2017),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      birthDateController.text = '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<bool> isStudentExists({
    required String name,
    required String birthDate,
    required String className,
  }) async {
    final result = await FirebaseFirestore.instance
        .collection('students')
        .where('nameLower', isEqualTo: name.toLowerCase())
        .where('birthDate', isEqualTo: birthDate)
        .where('classNameLower', isEqualTo: className.toLowerCase())
        .get();

    return result.docs.isNotEmpty;
  }

  Future<void> addStudent() async {
    if (isSaving) return;

    final name = nameController.text.trim();
    final birthDate = birthDateController.text.trim();
    final className = classController.text.trim();
    final parentName = parentNameController.text.trim();
    final parentEmail = parentEmailController.text.trim().toLowerCase();

    if (name.isEmpty ||
        birthDate.isEmpty ||
        className.isEmpty ||
        parentName.isEmpty ||
        parentEmail.isEmpty) {
      showMessage('Vui lòng nhập đầy đủ thông tin học sinh');
      return;
    }

    if (!parentEmail.contains('@') || !parentEmail.contains('.')) {
      showMessage('Gmail phụ huynh không hợp lệ');
      return;
    }

    try {
      setState(() {
        isSaving = true;
      });

      final exists = await isStudentExists(
        name: name,
        birthDate: birthDate,
        className: className,
      );

      if (exists) {
        showMessage('Học sinh này đã tồn tại trong lớp');
        setState(() {
          isSaving = false;
        });
        return;
      }

      await FirebaseFirestore.instance.collection('students').add({
        'name': name,
        'nameLower': name.toLowerCase(),
        'birthDate': birthDate,
        'className': className,
        'classNameLower': className.toLowerCase(),
        'parentName': parentName,
        'parentEmail': parentEmail,
        'createdAt': DateTime.now(),
      });

      nameController.clear();
      birthDateController.clear();
      classController.clear();
      parentNameController.clear();
      parentEmailController.clear();

      FocusScope.of(context).unfocus();

      showMessage(
        'Lưu học sinh thành công',
        color: Colors.green,
      );
    } catch (e) {
      showMessage('Lỗi lưu học sinh: $e');
    }

    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    birthDateController.dispose();
    classController.dispose();
    parentNameController.dispose();
    parentEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        title: const Text('Thêm học sinh'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AppInput(
              controller: nameController,
              label: 'Họ tên học sinh',
              icon: Icons.person,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: birthDateController,
              readOnly: true,
              onTap: pickBirthDate,
              decoration: const InputDecoration(
                labelText: 'Ngày sinh',
                prefixIcon: Icon(Icons.calendar_month),
              ),
            ),

            const SizedBox(height: 16),

            AppInput(
              controller: classController,
              label: 'Lớp',
              icon: Icons.class_,
            ),

            const SizedBox(height: 16),

            AppInput(
              controller: parentNameController,
              label: 'Tên phụ huynh',
              icon: Icons.family_restroom,
            ),

            const SizedBox(height: 16),

            AppInput(
              controller: parentEmailController,
              label: 'Gmail phụ huynh',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 25),

            AppButton(
              text: isSaving ? 'Đang lưu...' : 'Lưu học sinh',
              icon: Icons.save,
              onPressed: addStudent,
            ),
          ],
        ),
      ),
    );
  }
}