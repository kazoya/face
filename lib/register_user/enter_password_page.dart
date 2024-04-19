import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:face_auth/common/custom_button.dart';
import 'package:face_auth/common/custom_text_form_field.dart';
import 'package:face_auth/common/snack_bars.dart';
import 'package:face_auth/register_user/register_user_page.dart';
import 'package:flutter/material.dart';

class EnterPasswordPage extends StatelessWidget {
  EnterPasswordPage({super.key});

  final TextEditingController passwordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Enter Password"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomTextFormField(
                controller: passwordCtrl,
                hintText: 'Password',
              ),
              SizedBox(height: 20),
              CustomButton(
                label: 'Continue',
                onTap: () {
                  FirebaseFirestore.instance
                      .collection('password')
                      .doc('Xfs65WeHisPPYIsPGJaB')
                      .get()
                      .then((snap) {
                    final password = snap.data()!['password'];

                    if (passwordCtrl.text.isNotEmpty) {
                      if (passwordCtrl.text == password) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => RegisterUserPage(),
                          ),
                        );
                      } else {
                        errorSnackBar(context, 'Wrong Password');
                      }
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
