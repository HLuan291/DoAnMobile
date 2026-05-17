import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/home_feature_item.dart';

import 'login_screen.dart';
import 'parent_student_screen.dart';
import 'view_score_screen.dart';
import 'view_comment_screen.dart';
import 'leave_request_screen.dart';
import 'view_notification_screen.dart';

class ParentHomeScreen extends StatelessWidget {
  const ParentHomeScreen({super.key});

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
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email =
        FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase() ?? '';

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
                    Icons.family_restroom,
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
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Xin chào Phụ huynh',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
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
                  icon: const Icon(Icons.logout, color: Colors.white),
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
                    'Chức năng phụ huynh',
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
                          title: 'Thông tin học sinh',
                          icon: Icons.person,
                          color: Colors.blue,
                          onTap: () {
                            openPage(context, const ParentStudentScreen());
                          },
                        ),
                        HomeFeatureItem(
                          title: 'Xem điểm học tập',
                          icon: Icons.score,
                          color: Colors.green,
                          onTap: () {
                            openPage(context, const ViewScoreScreen());
                          },
                        ),
                        HomeFeatureItem(
                          title: 'Nhận xét giáo viên',
                          icon: Icons.comment,
                          color: Colors.pink,
                          onTap: () {
                            openPage(context, const ViewCommentScreen());
                          },
                        ),
                        HomeFeatureItem(
                          title: 'Thông báo',
                          icon: Icons.notifications,
                          color: Colors.deepPurple,
                          onTap: () {
                            openPage(context, const ViewNotificationScreen());
                          },
                        ),
                        HomeFeatureItem(
                          title: 'Gửi đơn xin nghỉ',
                          icon: Icons.assignment,
                          color: Colors.orange,
                          onTap: () {
                            openPage(context, const LeaveRequestScreen());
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