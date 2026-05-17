import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'register_screen.dart';
import 'teacher_home_screen.dart';
import 'parent_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  String role = 'parent';

  void showMessage(
    String text, {
    Color color = Colors.red,
  }) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        backgroundColor: color,
        content: Text(text),
      ),
    );
  }

  Future<void> login() async {

    final email =
        emailController.text.trim();

    final password =
        passwordController.text.trim();

    if (email.isEmpty ||
        password.isEmpty) {

      showMessage(
          'Vui lòng nhập đầy đủ thông tin');

      return;
    }

    try {

      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      showMessage(
        'Đăng nhập thành công',
        color: Colors.green,
      );

      Future.delayed(
        const Duration(milliseconds: 500),
        () {

          if (role == 'teacher') {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const TeacherHomeScreen(),
              ),
            );

          } else {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const ParentHomeScreen(),
              ),
            );
          }
        },
      );

    } on FirebaseAuthException catch (e) {

      if (e.code == 'user-not-found') {

        showMessage(
            'Tài khoản không tồn tại');

      } else if (e.code ==
          'wrong-password') {

        showMessage('Sai mật khẩu');

      } else if (e.code ==
          'invalid-email') {

        showMessage(
            'Email không hợp lệ');

      } else {

        showMessage(
            'Đăng nhập thất bại');
      }

    } catch (e) {

      showMessage(
          'Có lỗi xảy ra');
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget roleButton(
    String value,
    String title,
    IconData icon,
  ) {

    final selected =
        role == value;

    return Expanded(
      child: GestureDetector(

        onTap: () {

          setState(() {
            role = value;
          });
        },

        child: Container(

          padding:
              const EdgeInsets.symmetric(
            vertical: 14,
          ),

          decoration: BoxDecoration(

            color: selected
                ? const Color(0xFF0D8BEA)
                : Colors.white,

            borderRadius:
                BorderRadius.circular(
                    18),

            border: Border.all(
              color:
                  const Color(0xFF0D8BEA),
            ),
          ),

          child: Column(
            children: [

              Icon(
                icon,

                color: selected
                    ? Colors.white
                    : const Color(
                        0xFF0D8BEA),
              ),

              const SizedBox(height: 6),

              Text(
                title,

                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : const Color(
                          0xFF0D8BEA),

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF3F7FB),

      body: SafeArea(

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.all(24),

          child: Column(
            children: [

              const SizedBox(height: 40),

              Container(
                width: 110,
                height: 110,

                decoration: BoxDecoration(
                  color:
                      const Color(0xFF0D8BEA),

                  borderRadius:
                      BorderRadius.circular(
                          30),
                ),

                child: const Icon(
                  Icons.school,
                  size: 60,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Sổ liên lạc điện tử',

                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Kết nối giáo viên và phụ huynh',

                style: TextStyle(
                  color:
                      Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 30),

              Row(
                children: [

                  roleButton(
                    'teacher',
                    'Giáo viên',
                    Icons.school,
                  ),

                  const SizedBox(width: 14),

                  roleButton(
                    'parent',
                    'Phụ huynh',
                    Icons.family_restroom,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              TextField(
                controller:
                    emailController,

                keyboardType:
                    TextInputType
                        .emailAddress,

                decoration:
                    InputDecoration(

                  labelText: 'Email',

                  prefixIcon:
                      const Icon(
                    Icons.email,
                  ),

                  filled: true,

                  fillColor:
                      Colors.white,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller:
                    passwordController,

                obscureText: true,

                decoration:
                    InputDecoration(

                  labelText:
                      'Mật khẩu',

                  prefixIcon:
                      const Icon(
                    Icons.lock,
                  ),

                  filled: true,

                  fillColor:
                      Colors.white,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 56,

                child: ElevatedButton(

                  onPressed: login,

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(
                            0xFF0D8BEA),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),
                  ),

                  child: const Text(
                    'Đăng nhập',

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  const Text(
                      'Chưa có tài khoản?'),

                  TextButton(

                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const RegisterScreen(),
                        ),
                      );
                    },

                    child: const Text(
                      'Đăng ký',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}