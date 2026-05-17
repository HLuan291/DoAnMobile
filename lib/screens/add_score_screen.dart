import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_button.dart';
import '../widgets/app_input.dart';

class AddScoreScreen extends StatefulWidget {
  const AddScoreScreen({super.key});

  @override
  State<AddScoreScreen> createState() => _AddScoreScreenState();
}

class _AddScoreScreenState extends State<AddScoreScreen> {
  String? selectedStudentId;
  String? selectedStudentName;
  String? selectedClassName;
  String? selectedParentEmail;

  String selectedSubject = 'Toán';

  final scoreController = TextEditingController();
  final noteController = TextEditingController();

  final List<String> subjects = const [
    'Toán',
    'Tiếng Việt',
    'Đạo đức',
    'Tự nhiên và Xã hội',
    'Hoạt động trải nghiệm',
    'Âm nhạc',
    'Mĩ thuật',
    'Giáo dục thể chất',
    'Tiếng Anh',
    'Tin học',
  ];

  void showMessage(String text, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: color, content: Text(text)),
    );
  }

  Future<void> saveScore() async {
    if (selectedStudentId == null) {
      showMessage('Vui lòng chọn học sinh');
      return;
    }

    if (scoreController.text.trim().isEmpty) {
      showMessage('Vui lòng nhập điểm');
      return;
    }

    final score = double.tryParse(scoreController.text.trim());

    if (score == null) {
      showMessage('Điểm không hợp lệ');
      return;
    }

    if (score < 0 || score > 10) {
      showMessage('Điểm phải từ 0 đến 10');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('scores').add({
        'studentId': selectedStudentId,
        'studentName': selectedStudentName,
        'className': selectedClassName,
        'parentEmail': selectedParentEmail,
        'subject': selectedSubject,
        'score': score,
        'note': noteController.text.trim(),
        'createdAt': DateTime.now(),
      });

      scoreController.clear();
      noteController.clear();

      showMessage('Lưu điểm thành công', color: Colors.green);
    } catch (e) {
      showMessage('Lỗi lưu điểm');
    }
  }

  @override
  void dispose() {
    scoreController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(title: const Text('Nhập điểm học sinh')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('students').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: Text('Đang tải danh sách học sinh...'));
          }

          final students = snapshot.data!.docs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: selectedStudentId,
                  decoration: const InputDecoration(labelText: 'Chọn học sinh'),
                  items: students.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    return DropdownMenuItem(
                      value: doc.id,
                      onTap: () {
                        selectedStudentName = data['name'];
                        selectedClassName = data['className'];
                        selectedParentEmail = data['parentEmail'];
                      },
                      child: Text('${data['name']} - ${data['className']}'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStudentId = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(labelText: 'Môn học'),
                  items: subjects.map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedSubject = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                AppInput(
                  controller: scoreController,
                  label: 'Điểm',
                  icon: Icons.score,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                AppInput(
                  controller: noteController,
                  label: 'Nhận xét ngắn',
                  icon: Icons.note,
                ),
                const SizedBox(height: 25),
                AppButton(
                  text: 'Lưu điểm',
                  icon: Icons.save,
                  onPressed: saveScore,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}