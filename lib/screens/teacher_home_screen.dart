import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/home_feature_item.dart';

import 'login_screen.dart';
import 'add_student_screen.dart';
import 'student_list_screen.dart';
import 'add_score_screen.dart';
import 'class_score_screen.dart';
import 'add_comment_screen.dart';
import 'class_comment_screen.dart';
import 'leave_manage_screen.dart';
import 'teacher_profile_screen.dart';
import 'add_notification_screen.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key});

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 14, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D8BEA),
                  Color(0xFF0066CC),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.school,
                    color: Color(0xFF0D8BEA),
                    size: 34,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sổ liên lạc điện tử',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Xin chào Giáo viên',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        email.isEmpty ? 'Quản lý lớp học' : email,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  tooltip: 'Đăng xuất',
                  onPressed: () {
                    logout(context);
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chức năng giáo viên',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.05,
                      children: [
                        HomeFeatureItem(
                          title: 'Hồ sơ giáo viên',
                          icon: Icons.person,
                          color: Colors.indigo,
                          onTap: () {
                            openPage(
                              context,
                              const TeacherProfileScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Thêm học sinh',
                          icon: Icons.person_add_alt_1,
                          color: Colors.green,
                          onTap: () {
                            openPage(
                              context,
                              const AddStudentScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Danh sách học sinh',
                          icon: Icons.groups,
                          color: Colors.blue,
                          onTap: () {
                            openPage(
                              context,
                              const StudentListScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Nhập điểm',
                          icon: Icons.edit_note,
                          color: Colors.orange,
                          onTap: () {
                            openPage(
                              context,
                              const AddScoreScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Bảng điểm cả lớp',
                          icon: Icons.table_chart,
                          color: Colors.deepPurple,
                          onTap: () {
                            openPage(
                              context,
                              const ClassScoreScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Nhập nhận xét',
                          icon: Icons.comment,
                          color: Colors.pink,
                          onTap: () {
                            openPage(
                              context,
                              const AddCommentScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Nhận xét cả lớp',
                          icon: Icons.list_alt,
                          color: Colors.teal,
                          onTap: () {
                            openPage(
                              context,
                              const ClassCommentScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Gửi thông báo',
                          icon: Icons.notifications_active,
                          color: Colors.cyan,
                          onTap: () {
                            openPage(
                              context,
                              const AddNotificationScreen(),
                            );
                          },
                        ),

                        HomeFeatureItem(
                          title: 'Duyệt đơn nghỉ',
                          icon: Icons.fact_check,
                          color: Colors.red,
                          onTap: () {
                            openPage(
                              context,
                              const LeaveManageScreen(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}