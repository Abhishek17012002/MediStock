import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/auth_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/validators.dart';

class OwnerRegistrationScreen extends ConsumerStatefulWidget {
  const OwnerRegistrationScreen({super.key});

  @override
  ConsumerState<OwnerRegistrationScreen> createState() => _OwnerRegistrationScreenState();
}

class _OwnerRegistrationScreenState extends ConsumerState<OwnerRegistrationScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 3;

  // Form Keys
  final _personalFormKey = GlobalKey<FormState>();
  final _shopFormKey = GlobalKey<FormState>();
  final _legalFormKey = GlobalKey<FormState>();

  // Controllers - Step 1: Personal
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Controllers - Step 2: Shop
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();

  // Controllers - Step 3: Legal
  final _licenseController = TextEditingController();
  final _gstController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _licenseController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  void _nextStep() {
    bool canProceed = false;

    if (_currentStep == 0) {
      if (_personalFormKey.currentState!.validate()) canProceed = true;
    } else if (_currentStep == 1) {
      if (_shopFormKey.currentState!.validate()) canProceed = true;
    }

    if (canProceed && _currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _handleRegistration() async {
    if (!_legalFormKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).registerOwner(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      shopName: _shopNameController.text.trim(),
      shopAddress: _shopAddressController.text.trim(),
      licenseNumber: _licenseController.text.trim(),
      gstNumber: _gstController.text.trim(),
    );

    if (success && mounted) {
      // Registration successful, navigation is handled by GoRouter redirect logic
      // But we can manually push just in case
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF1976D2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Owner Registration',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance for back button
                  ],
                ),
              ),

              // Progress Indicator
              _buildProgressIndicator(),
              const SizedBox(height: 20),

              // Form Area
              Expanded(
                child: Container(
                  width: size.width > 500 ? 500 : double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(), // Disable swipe
                      children: [
                        _buildPersonalStep(),
                        _buildShopStep(),
                        _buildLegalStep(authState.isLoading, authState.error),
                      ],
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

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_totalSteps * 2 - 1, (index) {
          if (index % 2 != 0) {
            // Line
            int stepIndex = index ~/ 2;
            bool isActive = _currentStep > stepIndex;
            return Expanded(
              child: Container(
                height: 3,
                color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.3),
              ),
            );
          } else {
            // Circle
            int stepIndex = index ~/ 2;
            bool isActive = _currentStep >= stepIndex;
            bool isCompleted = _currentStep > stepIndex;
            return Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.3),
                border: Border.all(
                  color: isActive ? Colors.white : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check_rounded, size: 18, color: AppColors.primary)
                    : Text(
                        '${stepIndex + 1}',
                        style: TextStyle(
                          color: isActive ? AppColors.primary : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            );
          }
        }),
      ),
    );
  }

  Widget _buildPersonalStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _personalFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Personal Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Let\'s start with your basic information.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Enter your full name',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'Enter your email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phoneController,
              label: 'Phone Number',
              hint: 'Enter your phone number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.isEmpty ? 'Phone number is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Create a secure password',
              prefixIcon: Icons.lock_outlined,
              obscureText: _obscurePassword,
              validator: Validators.password,
              textInputAction: TextInputAction.done,
              suffix: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 32),
            AppButton(
              text: 'Continue',
              onPressed: _nextStep,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _shopFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Shop Information',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tell us about your medical store.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _shopNameController,
              label: 'Shop Name',
              hint: 'e.g. MediCare Pharmacy',
              prefixIcon: Icons.local_pharmacy_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.isEmpty ? 'Shop name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _shopAddressController,
              label: 'Shop Address',
              hint: 'Enter complete shop address',
              prefixIcon: Icons.location_on_outlined,
              textInputAction: TextInputAction.done,
              maxLines: 3,
              validator: (value) => value == null || value.isEmpty ? 'Shop address is required' : null,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Back',
                    onPressed: _previousStep,
                    isOutlined: true,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: 'Continue',
                    onPressed: _nextStep,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalStep(bool isLoading, String? error) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _legalFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Legal & Compliance',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Final step! Provide your business licenses.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _licenseController,
              label: 'Drug License Number',
              hint: 'Enter your valid drug license',
              prefixIcon: Icons.verified_user_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.isEmpty ? 'Drug license is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _gstController,
              label: 'GST Number (Optional)',
              hint: 'Enter GST number if applicable',
              prefixIcon: Icons.receipt_long_outlined,
              textInputAction: TextInputAction.done,
              // GST is optional as requested
            ),
            
            if (error != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: const TextStyle(color: AppColors.error, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Back',
                    onPressed: isLoading ? null : _previousStep,
                    isOutlined: true,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: 'Complete Registration',
                    onPressed: _handleRegistration,
                    isLoading: isLoading,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
