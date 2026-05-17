import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final confirmController =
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

  Future<void> register() async {

    final email =
        emailController.text.trim();

    final password =
        passwordController.text.trim();

    final confirm =
        confirmController.text.trim();

    if (email.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {

      showMessage(
          'Vui lòng nhập đầy đủ thông tin');

      return;
    }

    if (!email.contains('@')) {

      showMessage(
          'Email không hợp lệ');

      return;
    }

    if (password.length < 6) {

      showMessage(
          'Mật khẩu tối thiểu 6 ký tự');

      return;
    }

    if (password != confirm) {

      showMessage(
          'Mật khẩu xác nhận không khớp');

      return;
    }

    try {

      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      showMessage(
        'Đăng ký thành công',
        color: Colors.green,
      );

      Future.delayed(
        const Duration(milliseconds: 700),
        () {

          Navigator.pop(context);
        },
      );

    } on FirebaseAuthException catch (e) {

      if (e.code ==
          'email-already-in-use') {

        showMessage(
            'Email đã tồn tại');

      } else if (e.code ==
          'invalid-email') {

        showMessage(
            'Email không hợp lệ');

      } else if (e.code ==
          'weak-password') {

        showMessage(
            'Mật khẩu quá yếu');

      } else {

        showMessage(
            'Đăng ký thất bại');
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
    confirmController.dispose();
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

      appBar: AppBar(
        title:
            const Text('Đăng ký'),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.all(24),

          child: Column(
            children: [

              const SizedBox(height: 20),

              Container(
                width: 100,
                height: 100,

                decoration: BoxDecoration(
                  color:
                      const Color(0xFF0D8BEA),

                  borderRadius:
                      BorderRadius.circular(
                          30),
                ),

                child: const Icon(
                  Icons.person_add,
                  size: 56,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Tạo tài khoản mới',

                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Đăng ký để sử dụng ứng dụng',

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

              const SizedBox(height: 18),

              TextField(
                controller:
                    confirmController,

                obscureText: true,

                decoration:
                    InputDecoration(

                  labelText:
                      'Xác nhận mật khẩu',

                  prefixIcon:
                      const Icon(
                    Icons.lock_outline,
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

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 56,

                child: ElevatedButton(

                  onPressed: register,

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
                    'Đăng ký',

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}