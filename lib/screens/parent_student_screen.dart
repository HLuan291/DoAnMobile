import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ParentStudentScreen extends StatelessWidget {
  const ParentStudentScreen({super.key});

  String getValue(Map<String, dynamic> data, String key) {
    if (!data.containsKey(key) || data[key] == null) return '';
    return data[key].toString();
  }

  @override
  Widget build(BuildContext context) {
    final parentEmail =
        FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        title: const Text('Thông tin học sinh'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .where('parentEmail', isEqualTo: parentEmail)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Lỗi tải thông tin học sinh'));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Đang tải dữ liệu...'));
          }

          final students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Tài khoản phụ huynh chưa được liên kết với học sinh nào.\n\nVui lòng kiểm tra Gmail phụ huynh khi giáo viên thêm học sinh.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final data = students[index].data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.07),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.blue.withOpacity(0.15),
                      child: const Icon(
                        Icons.person,
                        color: Colors.blue,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      getValue(data, 'name'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      leading: const Icon(Icons.cake),
                      title: const Text('Ngày sinh'),
                      subtitle: Text(getValue(data, 'birthDate')),
                    ),
                    ListTile(
                      leading: const Icon(Icons.class_),
                      title: const Text('Lớp'),
                      subtitle: Text(getValue(data, 'className')),
                    ),
                    ListTile(
                      leading: const Icon(Icons.family_restroom),
                      title: const Text('Phụ huynh'),
                      subtitle: Text(getValue(data, 'parentName')),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('Gmail phụ huynh'),
                      subtitle: Text(getValue(data, 'parentEmail')),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}