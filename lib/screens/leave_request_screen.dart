import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/app_input.dart';
import '../widgets/app_button.dart';

class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  String? selectedStudentId;
  String? selectedStudentName;
  String? selectedClassName;

  DateTime? selectedLeaveDate;

  final reasonController = TextEditingController();

  String? get parentEmail =>
      FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase();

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

  String formatDate(DateTime? date) {
    if (date == null) return 'Chưa chọn ngày nghỉ';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> pickLeaveDate() async {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 1),
    );

    if (date != null) {
      setState(() {
        selectedLeaveDate = date;
      });
    }
  }

  Future<void> sendRequest() async {
    if (selectedStudentId == null) {
      showMessage('Vui lòng chọn học sinh');
      return;
    }

    if (selectedLeaveDate == null) {
      showMessage('Vui lòng chọn ngày nghỉ');
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final leaveDate = DateTime(
      selectedLeaveDate!.year,
      selectedLeaveDate!.month,
      selectedLeaveDate!.day,
    );

    if (leaveDate.isBefore(today)) {
      showMessage('Ngày nghỉ không được nhỏ hơn ngày hiện tại');
      return;
    }

    if (reasonController.text.trim().isEmpty) {
      showMessage('Vui lòng nhập lý do xin nghỉ');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('leave_requests').add({
        'studentId': selectedStudentId,
        'studentName': selectedStudentName,
        'className': selectedClassName,
        'parentEmail': parentEmail,
        'leaveDate': Timestamp.fromDate(selectedLeaveDate!),
        'leaveDateText': formatDate(selectedLeaveDate),
        'reason': reasonController.text.trim(),
        'status': 'Chờ duyệt',
        'createdAt': DateTime.now(),
      });

      reasonController.clear();

      setState(() {
        selectedLeaveDate = null;
      });

      FocusScope.of(context).unfocus();

      showMessage('Gửi đơn xin nghỉ thành công', color: Colors.green);
    } catch (e) {
      showMessage('Lỗi gửi đơn xin nghỉ');
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Đã duyệt') return Colors.green;
    if (status == 'Từ chối') return Colors.red;
    return Colors.orange;
  }

  String formatTimestamp(dynamic value) {
    if (value == null) return '';

    final date = (value as Timestamp).toDate();

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = parentEmail;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        title: const Text('Đơn xin nghỉ học'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('students')
                  .where('parentEmail', isEqualTo: email)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Đang tải học sinh...');
                }

                final students = snapshot.data!.docs;

                if (students.isEmpty) {
                  return const Text(
                    'Tài khoản phụ huynh chưa được gán với học sinh nào.',
                    textAlign: TextAlign.center,
                  );
                }

                return Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedStudentId,
                      decoration: const InputDecoration(
                        labelText: 'Chọn học sinh',
                      ),
                      items: students.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;

                        return DropdownMenuItem(
                          value: doc.id,
                          onTap: () {
                            selectedStudentName = data['name'];
                            selectedClassName = data['className'];
                          },
                          child: Text(
                            '${data['name']} - ${data['className']}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStudentId = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: pickLeaveDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Color(0xFF0D8BEA),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                formatDate(selectedLeaveDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    AppInput(
                      controller: reasonController,
                      label: 'Lý do xin nghỉ',
                      icon: Icons.assignment,
                      maxLines: 4,
                    ),

                    const SizedBox(height: 20),

                    AppButton(
                      text: 'Gửi đơn',
                      icon: Icons.send,
                      onPressed: sendRequest,
                    ),
                  ],
                );
              },
            ),
          ),

          const Divider(),

          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Lịch sử đơn xin nghỉ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('leave_requests')
                  .where('parentEmail', isEqualTo: email)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: Text('Đang tải dữ liệu...'));
                }

                final requests = snapshot.data!.docs;

                if (requests.isEmpty) {
                  return const Center(child: Text('Chưa có đơn xin nghỉ'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final data = requests[index].data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.orange.withOpacity(0.15),
                            child: const Icon(
                              Icons.assignment,
                              color: Colors.orange,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['studentName'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  'Ngày nghỉ: ${data['leaveDateText'] ?? formatTimestamp(data['leaveDate'])}',
                                ),

                                const SizedBox(height: 4),

                                Text(data['reason'] ?? ''),
                              ],
                            ),
                          ),

                          Text(
                            data['status'] ?? '',
                            style: TextStyle(
                              color: getStatusColor(data['status'] ?? ''),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}