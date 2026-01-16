import 'package:alsaqr/features/login/logic/login_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alsaqr/core/router/app_routers.dart';
import 'package:go_router/go_router.dart';
import 'package:alsaqr/core/assets/app_assets.dart';
import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:alsaqr/core/widgets/app_button.dart';
import 'package:alsaqr/core/widgets/app_form_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  bool isPasswordVisible = false;
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(loginProvider, (previous, next) {
      if (next.isLoading) {
        // You could show a loading dialog here if preferred, or rely on button state
      } else if (next.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      } else if (next.isSuccess) {
        context.go(AppRoutes.myFiles);
      }
    });

    final loginState = ref.watch(loginProvider);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.symmetric(
            vertical: 16.h,
            horizontal: 24.w,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: 24.h,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppAssets.logoPath,
                  colorFilter: ColorFilter.mode(
                    AppColors.primaryColor(context),
                    BlendMode.srcIn,
                  ),
                ),
                Text(
                  AppLocalization.welcomeKey.tr(),
                  style: AppTextStyles.fontHeading(context).copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor(context),
                  ),
                ),
                AppTextFormField(
                  hintText: AppLocalization.enterEmailKey.tr(),
                  prefixIcon: Icons.email,
                  isPassword: false,
                  labelText: AppLocalization.emailKey.tr(),
                  controller: _emailController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalization.enterEmailKey.tr();
                    }
                    return null;
                  },
                ),
                Column(
                  spacing: 8.h,
                  children: [
                    AppTextFormField(
                      hintText: AppLocalization.enterPasswordKey.tr(),
                      obscureText: !isPasswordVisible,
                      onShowPassword: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                      prefixIcon: Icons.lock,
                      isPassword: true,
                      labelText: AppLocalization.passwordKey.tr(),
                      controller: _passwordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalization.enterPasswordKey.tr();
                        }
                        return null;
                      },
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () {},
                        child: Text(
                          AppLocalization.forgotPasswordKey.tr(),
                          style: AppTextStyles.fontBody(context).copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textGrey(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                loginState.isLoading
                    ? const CircularProgressIndicator()
                    : AppButton(
                        text: AppLocalization.loginKey.tr(),
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            ref
                                .read(loginProvider.notifier)
                                .login(
                                  _emailController.text,
                                  _passwordController.text,
                                );
                          }
                        },
                      ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalization.dontHaveAccountKey.tr(),
                      style: AppTextStyles.fontBody(context).copyWith(
                        fontSize: 14.sp,
                        color: AppColors.inverseScaffoldBackground(context),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context.push(AppRoutes.register);
                      },
                      child: Text(
                        AppLocalization.registerNowKey.tr(),
                        style: AppTextStyles.fontBody(context).copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
