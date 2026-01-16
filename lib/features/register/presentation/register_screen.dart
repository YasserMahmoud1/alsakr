import 'package:alsaqr/features/register/logic/register_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alsaqr/core/assets/app_assets.dart';
import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:alsaqr/core/widgets/app_button.dart';
import 'package:alsaqr/core/widgets/app_form_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = true;
  bool _isConfirmPasswordVisible = true;
  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(registerProvider, (previous, next) {
      if (next.isLoading) {
      } else if (next.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      } else if (next.isSuccess) {
        // Show success message and navigate to login
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully!'),
          ),
        );
      }
    });

    final registerState = ref.watch(registerProvider);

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
                  height: 100
                      .h, // Slightly smaller logo for register screen if needed
                ),
                Text(
                  AppLocalization.createAccountKey.tr(),
                  style: AppTextStyles.fontHeading(context).copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor(context),
                  ),
                ),
                Column(
                  spacing: 16.h, // Tighter spacing between fields
                  children: [
                    AppTextFormField(
                      hintText: AppLocalization.enterFullNameKey.tr(),
                      prefixIcon: Icons.person,
                      isPassword: false,
                      labelText: AppLocalization.fullNameKey.tr(),
                      controller: _fullNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalization.enterFullNameKey.tr();
                        }
                        return null;
                      },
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
                    AppTextFormField(
                      hintText: AppLocalization.enterPasswordKey.tr(),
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
                      onShowPassword: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      obscureText: _isPasswordVisible,
                    ),
                    AppTextFormField(
                      hintText: AppLocalization.enterConfirmPasswordKey.tr(),
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      labelText: AppLocalization.confirmPasswordKey.tr(),
                      controller: _confirmPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalization.enterConfirmPasswordKey.tr();
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                      onShowPassword: (){
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                      obscureText: _isConfirmPasswordVisible,
                    ),
                  ],
                ),
                registerState.isLoading
                    ? const CircularProgressIndicator()
                    : AppButton(
                        text: AppLocalization.createAccountKey.tr(),
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            ref
                                .read(registerProvider.notifier)
                                .register(
                                  fullName: _fullNameController.text,
                                  email: _emailController.text,
                                  password: _passwordController.text,
                                );
                          }
                        },
                      ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalization.alreadyHaveAccountKey.tr(),
                      style: AppTextStyles.fontBody(context).copyWith(
                        fontSize: 14.sp,
                        color: AppColors.inverseScaffoldBackground(context),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context.pop();
                      },
                      child: Text(
                        AppLocalization.loginKey.tr(),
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
