import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:face_auth/authenticate_user/scanning_animation/animated_view.dart';
import 'package:face_auth/authenticate_user/user_authenticated_page.dart';
import 'package:face_auth/common/capture_face_view.dart';
import 'package:face_auth/common/custom_button.dart';
import 'package:face_auth/common/snack_bars.dart';
import 'package:face_auth/constants/colors.dart';
import 'package:face_auth/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_face_api/face_api.dart' as regula;

class AuthenticateUserPage extends StatefulWidget {
  const AuthenticateUserPage({super.key});

  @override
  State<AuthenticateUserPage> createState() => _AuthenticateUserPageState();
}

class _AuthenticateUserPageState extends State<AuthenticateUserPage> {
  final image1 = regula.MatchFacesImage();
  final image2 = regula.MatchFacesImage();

  bool canAuthenticate = false;
  bool faceMatched = false;
  bool isMatching = false;

  String similarity = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Authenticate User'),
      ),
      bottomNavigationBar: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: primaryGrey,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            topLeft: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Stack(
                children: [
                  CaptureFaceView(
                    onImageCaptured: (imageBytes) {
                      image1.bitmap = base64Encode(imageBytes);
                      image1.imageType = regula.ImageType.PRINTED;

                      setState(() {
                        canAuthenticate = true;
                      });
                    },
                  ),
                  if (isMatching)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 52),
                        child: AnimatedView(),
                      ),
                    ),
                ],
              ),
              Spacer(),
              if (canAuthenticate)
                CustomButton(
                  label: 'Authenticate',
                  onTap: () {
                    setState(() {
                      isMatching = true;
                    });

                    FirebaseFirestore.instance
                        .collection('users')
                        .get()
                        .then((snap) async {
                      if (snap.docs.isNotEmpty) {
                        for (var doc in snap.docs) {
                          final user = User.fromJson(doc.data());

                          image2.bitmap = user.image;
                          image2.imageType = regula.ImageType.PRINTED;

                          var request = regula.MatchFacesRequest();
                          request.images = [image1, image2];

                          var value = await regula.FaceSDK.matchFaces(
                              jsonEncode(request));
                          var response = regula.MatchFacesResponse.fromJson(
                              json.decode(value));

                          var str = await regula.FaceSDK
                              .matchFacesSimilarityThresholdSplit(
                                  jsonEncode(response!.results), 0.75);

                          var split = regula.MatchFacesSimilarityThresholdSplit
                              .fromJson(json.decode(str));

                          similarity = split!.matchedFaces.length > 0
                              ? (split.matchedFaces[0]!.similarity! * 100)
                                  .toStringAsFixed(2)
                              : "error";

                          if (similarity != 'error' &&
                              double.parse(similarity) > 90.00) {
                            faceMatched = true;
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    UserAuthenticatedPage(name: user.name),
                              ),
                            );
                            break;
                          }
                        }

                        setState(() {
                          isMatching = false;
                        });

                        if (!faceMatched) {
                          errorSnackBar(context, 'User not found');
                        }
                      } else {
                        errorSnackBar(context, 'No users Registered');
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
