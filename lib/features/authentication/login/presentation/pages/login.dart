import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:iconly/iconly.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/resources/strings_manager.dart';
import 'package:squeak/core/resources/values_manager.dart';
import 'package:squeak/core/service/service_locator.dart';
import 'package:squeak/core/widgets/elevated_button.dart';
import 'package:squeak/core/widgets/my_form_field.dart';
import 'package:squeak/core/widgets/text_btn.dart';
import 'package:squeak/core/widgets/toast_state.dart';
import 'package:squeak/features/availability/presentation/control/appointments/appointments_cubit.dart';
import 'package:squeak/features/layout/layout.dart';
import 'package:squeak/features/setting/profile/presentation/pages/contact_us.dart';

import '../../../../../generated/l10n.dart';

import '../../../register/register_as_a_user/presentation/pages/register.dart';
import '../controller/cubit/login_cubit.dart';
import '../controller/cubit/login_state.dart';
import 'forgot_password.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({Key? key}) : super(key: key);
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) => sl<LoginCubit>(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is GetLoginUserSuccessState) {
            if (state.login.status) {
              CacheHelper.saveData(
                  key: 'token', value: state.login.data!.token);
              CacheHelper.saveData(key: 'role', value: state.login.data!.role);
              CacheHelper.saveData(key: 'clintId', value: state.login.data!.id);
              CacheHelper.saveData(
                  key: 'refreshToken', value: state.login.data!.refreshToken);
              CacheHelper.saveData(
                  key: 'phone', value: state.login.data!.phone);
              CacheHelper.saveData(
                  key: 'name', value: state.login.data!.fullName);
              CacheHelper.saveData(
                  key: 'clientName', value: state.login.data!.fullName);
              print(
                  '`````````````````````````````````login get mobile from cache`````````````````````````````````');
              print(CacheHelper.getData('phone'));
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LayoutScreen(),
                ),
                (route) => false,
              );
            }
            print('123456');
            if (!state.login.status) {
              print(state.login.messages);

              showToast(
                context: context,
                text: state.login.messages,
                state: ToastState.info,
              );
            }
          }
        },
        builder: (context, state) {
          var cubit = LoginCubit.get(context);
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: ColorManager.sWhite,
            appBar: AppBar(
              backgroundColor: appColorBtn,
              iconTheme: const IconThemeData(
                color: ColorManager.black_54,
              ),
              elevation: 0,
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ContactUsScreen(),
                        ));
                  },
                  icon: const Icon(Icons.help),
                )
              ],
            ),
            bottomNavigationBar: bottomNav(context),
            body: SingleChildScrollView(
              child: Form(
                key: cubit.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              _buildProfile(context),
                              _buildProfileDtl(context)
                            ],
                          ),
                          SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 100),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 70),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8.0,
                                    ),
                                  ],
                                ),
                                child: buildColumnForm(cubit, context, state),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> signInWithFacebook(context) async {
    try {
      // Perform Facebook login
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        print("Facebook login successful. Token: ${result.accessToken!.token}");
        FacebookAuth.instance.getUserData().then((value) {
          print(value);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Facebook login successful"),
          ),
        );
      } else {
        // Handle the case where Facebook login failed
        print("Facebook login failed. Status: ${result.status}");
      }
    } catch (e) {
      // Handle errors
      print("Error during Facebook authentication: $e");
    }
  }

  final GoogleSignIn googleSignIn = GoogleSignIn();

  Future<void> _handleSignIn(context) async {
    try {
      await googleSignIn.signIn();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Google login successful"),
        ),
      );
      print("Google login successful. User: ${googleSignIn.currentUser}");
    } catch (error) {
      print("Google login successful. User: ${googleSignIn.currentUser}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Google login successful"),
        ),
      );
      print(error);
    }
  }

  Column buildColumnForm(
      LoginCubit cubit, BuildContext context, LoginState state) {
    return Column(
      children: [
        MyFormField(
          controller: cubit.emailController,
          type: TextInputType.emailAddress,
          label: AppStrings.email,
          validator: (value) {
            if (value!.isEmpty) {
              return AppStrings.enterUrEmail;
            }
            return null;
          },
          isUpperCase: false,
          suffix: const Icon(IconlyLight.message),
          fillColor: Colors.white,
        ),
        const SizedBox(
          height: AppSize.s50,
        ),
        MyFormField(
            fillColor: Colors.white,
            controller: cubit.passwordController,
            type: TextInputType.visiblePassword,
            label: AppStrings.password,
            validator: (value) {
              if (value!.isEmpty) {
                return AppStrings.enterUrPassword;
              } else if (value.length < 6) {
                return AppStrings.enterCharPassword;
              }
              return null;
            },
            isPassword: cubit.isPassword,
            suffix: IconButton(
              icon: Icon(cubit.suffix),
              onPressed: () {
                cubit.changeLoginPasswordVisibility();
              },
            )),
        const SizedBox(
          height: AppSize.s10,
        ),
        Row(
          children: [
            MyTextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ForgotPasswordScreen(),
                  ),
                );
              },
              text: S.of(context).forgotPass,
              colors: ColorManager.sBlack,
            ),
          ],
        ),
        const SizedBox(
          height: AppSize.s10,
        ),
        ConditionalBuilder(
          condition: state is! GetLoginUserLoadingState,
          builder: (context) => MyElevatedButton(
            onPressed: () {
              print("000000000000000000000000000000000000000000000000");
              print("print(CacheHelper.getData('done reservations'));");
              print('done reservations= ${CacheHelper.getData('donereservations')}');
              print('appointment reviewed= ${CacheHelper.getData('appointmentreviewed')}');
              if (cubit.formKey.currentState!.validate()) {
                cubit.getLoginUser(
                  email: cubit.emailController.text,
                  password: cubit.passwordController.text,
                );
              }
            },
            colors: appColorBtn,
            text: S.of(context).login,
          ),
          fallback: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        const SizedBox(
          height: 30.0,
        ),
        // login with facebook and google
        // const Row(
        //   children: [
        //     Expanded(
        //       child: Divider(
        //         height: 1,
        //         color: Colors.grey,
        //       ),
        //     ),
        //     Text(
        //       'Or',
        //       style: TextStyle(fontSize: 16),
        //     ),
        //     Expanded(
        //       child: Divider(
        //         height: 1,
        //         color: Colors.grey,
        //       ),
        //     ),
        //   ],
        // ),
        // const SizedBox(
        //   height: 15,
        // ),

        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     InkWell(
        //         onTap: () {
        //           signInWithFacebook(context);
        //         },
        //         child: Container(
        //           height: 55,
        //           width: 55,
        //           padding: const EdgeInsets.all(8),
        //           decoration: BoxDecoration(
        //             borderRadius: BorderRadius.circular(12),
        //             image: const DecorationImage(
        //               image: CachedNetworkImageProvider(
        //                   'https://firebasestorage.googleapis.com/v0/b/socail-app-99ae9.appspot.com/o/face.png?alt=media&token=f60958ee-a266-4d4a-8e62-13c2d05817af'),
        //               fit: BoxFit.cover,
        //             ),
        //           ),
        //         )),
        //     const SizedBox(
        //       width: 100,
        //     ),
        //     InkWell(
        //       onTap: () {
        //         _handleSignIn(context);
        //       },
        //       child: Container(
        //         height: 52,
        //         width: 52,
        //         padding: const EdgeInsets.all(8),
        //         decoration: BoxDecoration(
        //           borderRadius: BorderRadius.circular(12),
        //           image: const DecorationImage(
        //             image: CachedNetworkImageProvider(
        //                 'https://firebasestorage.googleapis.com/v0/b/socail-app-99ae9.appspot.com/o/119930_google_512x512.png?alt=media&token=1860c01d-6fee-4ce0-8570-008e72211d9d'),
        //             fit: BoxFit.cover,
        //           ),
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  bottomNav(context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        greyText(
          S.of(context).haveNotAccount,
        ),
        MyTextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => RegisterScreen(),
              ),
            );
          },
          colors: Colors.black,
          text: S.of(context).signUp,
        )
      ],
    );
  }

  Widget _buildProfile(context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.35,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: appColorBtn,
      child: Text(
        S.of(context).login,
        style: const TextStyle(fontSize: 40, color: Colors.white),
      ),
    );
  }

  Widget _buildProfileDtl(context) {
    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.45,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [],
      ),
    );
  }
}
