import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClassCommentScreen extends StatelessWidget {
  const ClassCommentScreen({super.key});

  String formatDate(dynamic value) {
    if (value == null) {
      return '';
    }

    final date =
        (value as Timestamp).toDate();

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF3F7FB),

      appBar: AppBar(
        title: const Text(
            'Nhận xét cả lớp'),
      ),

      body:
          StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore
            .instance
            .collection('comments')
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {

            return const Center(
              child:
                  Text('Lỗi tải dữ liệu'),
            );
          }

          if (!snapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final comments =
              snapshot.data!.docs;

          if (comments.isEmpty) {

            return const Center(
              child: Text(
                  'Chưa có nhận xét'),
            );
          }

          return ListView.builder(

            padding:
                const EdgeInsets.all(16),

            itemCount:
                comments.length,

            itemBuilder:
                (context, index) {

              final data =
                  comments[index]
                          .data()
                      as Map<String,
                          dynamic>;

              return Container(

                margin:
                    const EdgeInsets.only(
                        bottom: 16),

                padding:
                    const EdgeInsets.all(
                        16),

                decoration:
                    BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                          24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.07),
                      blurRadius: 12,
                    ),
                  ],
                ),

                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    CircleAvatar(
                      radius: 28,

                      backgroundColor:
                          Colors.pink
                              .withOpacity(
                                  0.15),

                      child:
                          const Icon(
                        Icons.comment,
                        color:
                            Colors.pink,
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
                            data[
                                'studentName'],
                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                              height: 6),

                          Text(
                            data[
                                'content'],
                            style:
                                const TextStyle(
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(
                              height: 10),

                          Text(
                            formatDate(
                              data[
                                  'createdAt'],
                            ),

                            style:
                                TextStyle(
                              color: Colors
                                  .grey
                                  .shade600,
                            ),
                          ),
                        ],
                      ),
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