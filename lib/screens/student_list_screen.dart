import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentListScreen extends StatelessWidget {
  const StudentListScreen({super.key});

  void showMessage(
    BuildContext context,
    String text, {
    Color color = Colors.red,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(text),
      ),
    );
  }

  String getValue(Map<String, dynamic> data, String key) {
    if (!data.containsKey(key) || data[key] == null) {
      return '';
    }
    return data[key].toString();
  }

  Future<void> deleteStudent(String id, BuildContext context) async {
    try {
      await FirebaseFirestore.instance.collection('students').doc(id).delete();

      showMessage(
        context,
        'Đã xóa học sinh',
        color: Colors.green,
      );
    } catch (e) {
      showMessage(context, 'Xóa thất bại');
    }
  }

  void confirmDelete(String id, BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc muốn xóa học sinh này không?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteStudent(id, context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );
  }

  void showEditDialog(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) {
    final nameController = TextEditingController(text: getValue(data, 'name'));
    final birthDateController =
        TextEditingController(text: getValue(data, 'birthDate'));
    final classController =
        TextEditingController(text: getValue(data, 'className'));
    final parentNameController =
        TextEditingController(text: getValue(data, 'parentName'));
    final parentEmailController =
        TextEditingController(text: getValue(data, 'parentEmail'));

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Sửa thông tin học sinh'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên học sinh',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: birthDateController,
                  decoration: const InputDecoration(
                    labelText: 'Ngày sinh',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: classController,
                  decoration: const InputDecoration(
                    labelText: 'Lớp',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: parentNameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên phụ huynh',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: parentEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Gmail phụ huynh',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final birthDate = birthDateController.text.trim();
                final className = classController.text.trim();
                final parentName = parentNameController.text.trim();
                final parentEmail = parentEmailController.text.trim();

                if (name.isEmpty ||
                    birthDate.isEmpty ||
                    className.isEmpty ||
                    parentName.isEmpty ||
                    parentEmail.isEmpty) {
                  showMessage(context, 'Vui lòng nhập đầy đủ thông tin');
                  return;
                }

                if (!parentEmail.contains('@')) {
                  showMessage(context, 'Gmail phụ huynh không hợp lệ');
                  return;
                }

                try {
                  await FirebaseFirestore.instance
                      .collection('students')
                      .doc(id)
                      .update({
                    'name': name,
                    'birthDate': birthDate,
                    'className': className,
                    'parentName': parentName,
                    'parentEmail': parentEmail,
                    'updatedAt': DateTime.now(),
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    showMessage(
                      context,
                      'Đã cập nhật học sinh',
                      color: Colors.green,
                    );
                  }
                } catch (e) {
                  showMessage(context, 'Cập nhật thất bại');
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  Widget infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        title: const Text('Danh sách học sinh'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Lỗi tải danh sách học sinh'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(
              child: Text('Chưa có học sinh nào'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final doc = students[index];
              final data = doc.data() as Map<String, dynamic>;

              return GestureDetector(
                onLongPress: () {
                  showEditDialog(context, doc.id, data);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.blue.withOpacity(0.15),
                            child: const Icon(
                              Icons.person,
                              color: Colors.blue,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  getValue(data, 'name'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lớp: ${getValue(data, 'className')}',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              confirmDelete(doc.id, context);
                            },
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F7FB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            infoRow(
                              Icons.cake,
                              'Ngày sinh: ${getValue(data, 'birthDate')}',
                            ),
                            infoRow(
                              Icons.family_restroom,
                              'Phụ huynh: ${getValue(data, 'parentName')}',
                            ),
                            infoRow(
                              Icons.email,
                              'Gmail PH: ${getValue(data, 'parentEmail')}',
                            ),
                            const SizedBox(height: 8),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Nhấn giữ để sửa thông tin',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}