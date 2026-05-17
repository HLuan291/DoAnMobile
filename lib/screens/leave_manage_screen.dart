import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveManageScreen extends StatelessWidget {
  const LeaveManageScreen({super.key});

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

  Future<void> updateStatus(
    BuildContext context,
    String id,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('leave_requests')
          .doc(id)
          .update({
        'status': status,
        'updatedAt': DateTime.now(),
      });

      showMessage(
        context,
        'Đã cập nhật trạng thái',
        color: Colors.green,
      );
    } catch (e) {
      showMessage(context, 'Cập nhật thất bại');
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Đã duyệt') {
      return Colors.green;
    }

    if (status == 'Từ chối') {
      return Colors.red;
    }

    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),

      appBar: AppBar(
        title: const Text('Duyệt đơn nghỉ'),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('leave_requests')
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Lỗi tải dữ liệu'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final requests = snapshot.data!.docs;

          if (requests.isEmpty) {
            return const Center(
              child: Text('Chưa có đơn xin nghỉ'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: requests.length,

            itemBuilder: (context, index) {
              final doc = requests[index];

              final data =
                  doc.data() as Map<String, dynamic>;

              return Container(
                margin:
                    const EdgeInsets.only(bottom: 16),

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.07),
                      blurRadius: 12,
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        CircleAvatar(
                          radius: 28,

                          backgroundColor:
                              Colors.orange.withOpacity(0.15),

                          child: const Icon(
                            Icons.assignment,
                            color: Colors.orange,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              Text(
                                data['studentName'] ?? '',

                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                'Lớp: ${data['className'] ?? ''}',
                              ),

                              const SizedBox(height: 10),

                              Text(
                                data['reason'] ?? '',
                                style: const TextStyle(
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),

                                decoration: BoxDecoration(
                                  color: getStatusColor(
                                    data['status'] ?? '',
                                  ).withOpacity(0.12),

                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),

                                child: Text(
                                  data['status'] ?? '',

                                  style: TextStyle(
                                    color: getStatusColor(
                                      data['status'] ?? '',
                                    ),

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [

                        Expanded(
                          child: ElevatedButton.icon(

                            onPressed: () {
                              updateStatus(
                                context,
                                doc.id,
                                'Đã duyệt',
                              );
                            },

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.green,
                            ),

                            icon: const Icon(
                              Icons.check,
                            ),

                            label:
                                const Text('Duyệt'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton.icon(

                            onPressed: () {
                              updateStatus(
                                context,
                                doc.id,
                                'Từ chối',
                              );
                            },

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.red,
                            ),

                            icon: const Icon(
                              Icons.close,
                            ),

                            label:
                                const Text('Từ chối'),
                          ),
                        ),
                      ],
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