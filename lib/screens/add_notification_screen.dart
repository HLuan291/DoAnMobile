import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_input.dart';
import '../widgets/app_button.dart';

class AddNotificationScreen extends StatefulWidget {
  const AddNotificationScreen({super.key});

  @override
  State<AddNotificationScreen> createState() =>
      _AddNotificationScreenState();
}

class _AddNotificationScreenState extends State<AddNotificationScreen> {
  final titleController = TextEditingController();
  final classController = TextEditingController();
  final contentController = TextEditingController();

  void showMessage(String text, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: color, content: Text(text)),
    );
  }

  Future<void> sendNotification() async {
    final title = titleController.text.trim();
    final className = classController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || className.isEmpty || content.isEmpty) {
      showMessage('Vui lòng nhập đầy đủ thông tin');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'title': title,
        'className': className,
        'content': content,
        'createdAt': DateTime.now(),
      });

      titleController.clear();
      classController.clear();
      contentController.clear();

      showMessage('Gửi thông báo thành công', color: Colors.green);
    } catch (e) {
      showMessage('Gửi thông báo thất bại');
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    classController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(title: const Text('Gửi thông báo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AppInput(
              controller: titleController,
              label: 'Tiêu đề thông báo',
              icon: Icons.title,
            ),
            const SizedBox(height: 16),
            AppInput(
              controller: classController,
              label: 'Lớp nhận thông báo',
              icon: Icons.class_,
            ),
            const SizedBox(height: 16),
            AppInput(
              controller: contentController,
              label: 'Nội dung thông báo',
              icon: Icons.message,
              maxLines: 5,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Gửi thông báo',
              icon: Icons.send,
              color: Colors.deepPurple,
              onPressed: sendNotification,
            ),
          ],
        ),
      ),
    );
  }
}