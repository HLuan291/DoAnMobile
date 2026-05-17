import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_button.dart';
import '../widgets/app_input.dart';

class AddCommentScreen extends StatefulWidget {
  const AddCommentScreen({super.key});

  @override
  State<AddCommentScreen> createState() => _AddCommentScreenState();
}

class _AddCommentScreenState extends State<AddCommentScreen> {
  String? selectedStudentId;
  String? selectedStudentName;
  String? selectedClassName;
  String? selectedParentEmail;

  final commentController = TextEditingController();

  final Random random = Random();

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

  Future<List<double>> getStudentScores() async {
    if (selectedStudentId == null) return [];

    final result = await FirebaseFirestore.instance
        .collection('scores')
        .where('studentId', isEqualTo: selectedStudentId)
        .get();

    List<double> scores = [];

    for (var doc in result.docs) {
      final data = doc.data();

      final value = data['score'];

      if (value is num) {
        scores.add(value.toDouble());
      }
    }

    return scores;
  }

  double getAverageScore(List<double> scores) {
    if (scores.isEmpty) return 0;

    double total = 0;

    for (double score in scores) {
      total += score;
    }

    return total / scores.length;
  }

  String randomFrom(List<String> list) {
    return list[random.nextInt(list.length)];
  }

  Future<void> generateCommentByScore() async {
    if (selectedStudentId == null) {
      showMessage('Vui lòng chọn học sinh trước khi nhận xét AI');
      return;
    }

    try {
      final scores = await getStudentScores();

      if (scores.isEmpty) {
        final noScoreComments = [
          '$selectedStudentName hiện chưa có điểm số được cập nhật. Giáo viên cần tiếp tục theo dõi quá trình học tập của em trong thời gian tới.',
          '$selectedStudentName chưa có dữ liệu điểm để đánh giá cụ thể. Cần quan sát thêm thái độ học tập, sự chuyên cần và mức độ tham gia của em.',
          'Hiện chưa có điểm số của $selectedStudentName. Giáo viên có thể bổ sung điểm để nhận xét chính xác hơn.',
        ];

        commentController.text = randomFrom(noScoreComments);
        return;
      }

      final average = getAverageScore(scores);
      final avgText = average.toStringAsFixed(1);

      List<String> comments;

      if (average >= 8) {
        comments = [
          '$selectedStudentName có kết quả học tập tốt, điểm trung bình hiện đạt $avgText. Em tiếp thu bài nhanh, có ý thức học tập và cần tiếp tục phát huy trong các môn học.',
          '$selectedStudentName đạt điểm trung bình $avgText, cho thấy em có năng lực học tập tốt. Em chăm chỉ, tích cực tham gia xây dựng bài và có nhiều tiến bộ.',
          'Với điểm trung bình $avgText, $selectedStudentName đang có kết quả học tập khá nổi bật. Em cần duy trì sự tập trung và phát huy tinh thần học tập hiện tại.',
          '$selectedStudentName học tập nghiêm túc, kết quả điểm trung bình đạt $avgText. Em có khả năng hoàn thành tốt nhiệm vụ học tập được giao.',
        ];
      } else if (average >= 6.5) {
        comments = [
          '$selectedStudentName có kết quả học tập khá, điểm trung bình hiện đạt $avgText. Em cần rèn luyện thêm ở những môn còn hạn chế để đạt kết quả tốt hơn.',
          'Điểm trung bình của $selectedStudentName là $avgText. Em có ý thức học tập, tuy nhiên cần chủ động ôn tập và luyện bài thường xuyên hơn.',
          '$selectedStudentName đạt mức học tập khá với điểm trung bình $avgText. Nếu em duy trì sự cố gắng và tập trung hơn, kết quả sẽ được cải thiện rõ rệt.',
          'Kết quả học tập của $selectedStudentName tương đối ổn định, điểm trung bình $avgText. Em cần phát huy điểm mạnh và khắc phục những nội dung còn yếu.',
        ];
      } else if (average >= 5) {
        comments = [
          '$selectedStudentName có điểm trung bình $avgText, cần cố gắng nhiều hơn trong học tập. Em nên ôn bài thường xuyên và mạnh dạn hỏi giáo viên khi chưa hiểu bài.',
          'Kết quả học tập của $selectedStudentName đang ở mức trung bình với điểm trung bình $avgText. Em cần rèn luyện thêm kỹ năng làm bài và tăng cường tự học.',
          '$selectedStudentName cần tập trung hơn trong giờ học. Với điểm trung bình $avgText, em cần được phụ huynh phối hợp nhắc nhở và hỗ trợ học tập tại nhà.',
          'Điểm trung bình hiện tại của $selectedStudentName là $avgText. Em có thể tiến bộ hơn nếu chăm chỉ luyện tập và hoàn thành đầy đủ bài tập.',
        ];
      } else {
        comments = [
          '$selectedStudentName hiện có điểm trung bình $avgText, cần được quan tâm và hỗ trợ nhiều hơn trong học tập. Em cần ôn lại kiến thức cơ bản và luyện tập thường xuyên.',
          'Kết quả học tập của $selectedStudentName còn thấp với điểm trung bình $avgText. Giáo viên và phụ huynh cần phối hợp để giúp em cải thiện từng bước.',
          '$selectedStudentName cần cố gắng hơn trong các môn học. Điểm trung bình $avgText cho thấy em còn gặp khó khăn, cần được hướng dẫn thêm.',
          'Với điểm trung bình $avgText, $selectedStudentName cần tăng cường ôn tập, chú ý nghe giảng và hoàn thành bài tập đầy đủ hơn.',
        ];
      }

      commentController.text = randomFrom(comments);
    } catch (e) {
      showMessage('Lỗi tạo nhận xét AI');
    }
  }

  Future<void> saveComment() async {
    if (selectedStudentId == null) {
      showMessage('Vui lòng chọn học sinh');
      return;
    }

    if (commentController.text.trim().isEmpty) {
      showMessage('Vui lòng nhập nhận xét');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('comments').add({
        'studentId': selectedStudentId,
        'studentName': selectedStudentName,
        'className': selectedClassName,
        'parentEmail': selectedParentEmail,
        'content': commentController.text.trim(),
        'createdAt': DateTime.now(),
      });

      commentController.clear();

      FocusScope.of(context).unfocus();

      showMessage('Lưu nhận xét thành công', color: Colors.green);
    } catch (e) {
      showMessage('Lỗi lưu nhận xét');
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(title: const Text('Nhập nhận xét')),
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
                      commentController.clear();
                    });
                  },
                ),

                const SizedBox(height: 16),

                AppInput(
                  controller: commentController,
                  label: 'Nội dung nhận xét',
                  icon: Icons.edit_note,
                  maxLines: 6,
                ),

                const SizedBox(height: 16),

                AppButton(
                  text: 'AI nhận xét theo điểm',
                  icon: Icons.auto_awesome,
                  color: Colors.purple,
                  onPressed: generateCommentByScore,
                ),

                const SizedBox(height: 16),

                AppButton(
                  text: 'Lưu nhận xét',
                  icon: Icons.save,
                  onPressed: saveComment,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}