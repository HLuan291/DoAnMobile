import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClassScoreScreen extends StatelessWidget {
  const ClassScoreScreen({super.key});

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

  Color getScoreColor(String value) {

    if (value == 'Trống') {
      return Colors.grey;
    }

    final score =
        double.tryParse(value);

    if (score == null) {
      return Colors.grey;
    }

    if (score >= 8) {
      return Colors.green;
    }

    if (score >= 5) {
      return Colors.orange;
    }

    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF3F7FB),

      appBar: AppBar(
        title:
            const Text('Bảng điểm cả lớp'),
      ),

      body:
          StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore
            .instance
            .collection('students')
            .snapshots(),

        builder: (context, studentSnapshot) {

          if (!studentSnapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final students =
              studentSnapshot.data!.docs;

          if (students.isEmpty) {

            return const Center(
              child: Text(
                  'Chưa có học sinh'),
            );
          }

          return ListView.builder(

            padding:
                const EdgeInsets.all(16),

            itemCount:
                students.length,

            itemBuilder:
                (context, index) {

              final student =
                  students[index];

              final studentData =
                  student.data()
                      as Map<String,
                          dynamic>;

              return StreamBuilder<
                  QuerySnapshot>(

                stream: FirebaseFirestore
                    .instance
                    .collection(
                        'scores')

                    .where(
                      'studentId',
                      isEqualTo:
                          student.id,
                    )

                    .snapshots(),

                builder:
                    (context, scoreSnapshot) {

                  Map<String, String>
                      scoreMap = {};

                  if (scoreSnapshot
                      .hasData) {

                    final scores =
                        scoreSnapshot
                            .data!
                            .docs;

                    for (var item
                        in scores) {

                      final data =
                          item.data()
                              as Map<String,
                                  dynamic>;

                      scoreMap[
                          data['subject']] =
                          data['score']
                              .toString();
                    }
                  }

                  return Container(

                    margin:
                        const EdgeInsets.only(
                            bottom: 18),

                    padding:
                        const EdgeInsets.all(
                            16),

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                              24),

                      boxShadow: [
                        BoxShadow(
                          color: Colors
                              .black
                              .withOpacity(
                                  0.07),
                          blurRadius: 12,
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Row(
                          children: [

                            CircleAvatar(
                              radius: 28,

                              backgroundColor:
                                  Colors.blue
                                      .withOpacity(
                                          0.15),

                              child:
                                  const Icon(
                                Icons.person,

                                color: Colors
                                    .blue,
                              ),
                            ),

                            const SizedBox(
                                width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(
                                    studentData[
                                        'name'],

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          18,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),

                                  const SizedBox(
                                      height:
                                          4),

                                  Text(
                                    'Lớp: ${studentData['className']}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                            height: 16),

                        ...subjects.map(
                          (subject) {

                            final value =
                                scoreMap[
                                        subject] ??
                                    'Trống';

                            return Container(

                              margin:
                                  const EdgeInsets.only(
                                      bottom:
                                          8),

                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal:
                                    14,
                                vertical:
                                    12,
                              ),

                              decoration:
                                  BoxDecoration(
                                color:
                                    const Color(
                                        0xFFF3F7FB),

                                borderRadius:
                                    BorderRadius.circular(
                                        14),
                              ),

                              child: Row(
                                children: [

                                  Expanded(
                                    child:
                                        Text(
                                      subject,
                                      style:
                                          const TextStyle(
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  Text(
                                    value,

                                    style:
                                        TextStyle(
                                      fontWeight:
                                          FontWeight.bold,

                                      color:
                                          getScoreColor(
                                              value),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}