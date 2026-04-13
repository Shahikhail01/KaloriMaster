import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_profile.dart';
import '../bloc/user_profile_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class UserProfileSetupPage extends StatefulWidget {
  const UserProfileSetupPage({super.key});

  @override
  State<UserProfileSetupPage> createState() => _UserProfileSetupPageState();
}

class _UserProfileSetupPageState extends State<UserProfileSetupPage> {
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _ageController;

  String? _selectedGender;
  ActivityLevel? _selectedActivityLevel;
  Goal? _selectedGoal;

  late UserProfile _workingProfile;

  bool _isSaving = false;
  bool _profilePopulated = false;

  @override
  void initState() {
    super.initState();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _ageController = TextEditingController();

    _workingProfile = const UserProfile();

    // Load any existing profile to pre-populate fields
    context.read<UserProfileCubit>().loadProfile();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserProfileCubit, UserProfileState>(
      listener: (context, state) {
        if (state is UserProfileLoaded && !_isSaving && !_profilePopulated) {
          _populateFromProfile(state.profile);
        } else if (state is UserProfileLoaded && _isSaving) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile saved!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else if (state is UserProfileIncomplete && _isSaving) {
          setState(() => _isSaving = false);
          Navigator.of(context).pop();
        } else if (state is UserProfileError && _isSaving) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Complete Your Profile'),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Personal Information'),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildHeightField(),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildWeightField(),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildAgeField(),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildGenderSelector(),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildSectionTitle('Activity Level'),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildActivityLevelSelector(),
                    const SizedBox(height: AppConstants.spacingL),
                    _buildSectionTitle('Fitness Goal'),
                    const SizedBox(height: AppConstants.spacingM),
                    _buildGoalSelector(),
                    const SizedBox(height: AppConstants.spacingXl),
                    if (_isFormComplete()) ...[
                      _buildCalculationPreview(),
                      const SizedBox(height: AppConstants.spacingL),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: (_isFormComplete() && !_isSaving)
                            ? _saveProfile
                            : null,
                        child: const Text('Save Profile & Continue'),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingL),
                  ],
                ),
              ),
              if (_isSaving)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x66000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _populateFromProfile(UserProfile profile) {
    _profilePopulated = true;
    _heightController.text = profile.heightCm?.toString() ?? '';
    _weightController.text = profile.weightKg?.toString() ?? '';
    _ageController.text = profile.ageYears?.toString() ?? '';
    setState(() {
      _selectedGender = profile.gender;
      _selectedActivityLevel = profile.activityLevel;
      _selectedGoal = profile.goal;
      _updateProfile();
    });
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildHeightField() {
    return TextField(
      controller: _heightController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Height (cm)',
        hintText: 'e.g., 175',
        prefixIcon: const Icon(Icons.height),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
      ),
      onChanged: (_) => _updateProfile(),
    );
  }

  Widget _buildWeightField() {
    return TextField(
      controller: _weightController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Weight (kg)',
        hintText: 'e.g., 70',
        prefixIcon: const Icon(Icons.scale),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
      ),
      onChanged: (_) => _updateProfile(),
    );
  }

  Widget _buildAgeField() {
    return TextField(
      controller: _ageController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Age (years)',
        hintText: 'e.g., 28',
        prefixIcon: const Icon(Icons.cake),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
      ),
      onChanged: (_) => _updateProfile(),
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _GenderCard(
                label: 'Male',
                icon: Icons.male,
                isSelected: _selectedGender == 'M',
                onTap: () => setState(() {
                  _selectedGender = 'M';
                  _updateProfile();
                }),
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: _GenderCard(
                label: 'Female',
                icon: Icons.female,
                isSelected: _selectedGender == 'F',
                onTap: () => setState(() {
                  _selectedGender = 'F';
                  _updateProfile();
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActivityLevelSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ActivityLevel.values.map((level) {
        return _SelectionChip(
          label: _getActivityLevelLabel(level),
          isSelected: _selectedActivityLevel == level,
          onTap: () => setState(() {
            _selectedActivityLevel = level;
            _updateProfile();
          }),
        );
      }).toList(),
    );
  }

  Widget _buildGoalSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: Goal.values.map((goal) {
        return _SelectionChip(
          label: _getGoalLabel(goal),
          isSelected: _selectedGoal == goal,
          onTap: () => setState(() {
            _selectedGoal = goal;
            _updateProfile();
          }),
        );
      }).toList(),
    );
  }

  Widget _buildCalculationPreview() {
    final tdee = _workingProfile.calculateTDEE();
    final targetCals = _workingProfile.getTargetCalories();
    final macros = _workingProfile.getTargetMacros();
    final bmi = _workingProfile.calculateBMI();
    final bmiCategory = _workingProfile.getBMICategory();

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Personalized Targets',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MetricTile(
                label: 'BMI',
                value: bmi?.toStringAsFixed(1) ?? '—',
                subtitle: bmiCategory ?? '',
              ),
              _MetricTile(
                label: 'TDEE',
                value: tdee?.toStringAsFixed(0) ?? '—',
                subtitle: 'kcal/day',
              ),
              _MetricTile(
                label: 'Goal',
                value: targetCals?.toStringAsFixed(0) ?? '—',
                subtitle: 'kcal/day',
              ),
            ],
          ),
          if (macros != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            const Text(
              'Daily Macro Targets',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MacroTile(
                  label: 'Protein',
                  value: macros['protein']?.toStringAsFixed(0) ?? '0',
                  unit: 'g',
                  color: const Color(0xFFFF6B6B),
                ),
                _MacroTile(
                  label: 'Carbs',
                  value: macros['carbs']?.toStringAsFixed(0) ?? '0',
                  unit: 'g',
                  color: const Color(0xFF4ECDC4),
                ),
                _MacroTile(
                  label: 'Fat',
                  value: macros['fat']?.toStringAsFixed(0) ?? '0',
                  unit: 'g',
                  color: const Color(0xFFFFD93D),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool _isFormComplete() {
    return _heightController.text.isNotEmpty &&
        _weightController.text.isNotEmpty &&
        _ageController.text.isNotEmpty &&
        _selectedGender != null &&
        _selectedActivityLevel != null &&
        _selectedGoal != null;
  }

  void _updateProfile() {
    setState(() {
      _workingProfile = UserProfile(
        heightCm: double.tryParse(_heightController.text),
        weightKg: double.tryParse(_weightController.text),
        ageYears: int.tryParse(_ageController.text),
        gender: _selectedGender,
        activityLevel: _selectedActivityLevel,
        goal: _selectedGoal,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    });
  }

  void _saveProfile() {
    setState(() => _isSaving = true);
    context.read<UserProfileCubit>().updateProfile(_workingProfile);
  }

  String _getActivityLevelLabel(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.lightlyActive:
        return 'Lightly Active';
      case ActivityLevel.moderatelyActive:
        return 'Moderately Active';
      case ActivityLevel.veryActive:
        return 'Very Active';
      case ActivityLevel.extremelyActive:
        return 'Extremely Active';
    }
  }

  String _getGoalLabel(Goal goal) {
    switch (goal) {
      case Goal.loseFat:
        return 'Lose Fat';
      case Goal.maintain:
        return 'Maintain';
      case Goal.gainMuscle:
        return 'Gain Muscle';
    }
  }
}

class _GenderCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor:
            isSelected ? AppColors.primary : AppColors.surface,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: AppColors.textHint),
        ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MacroTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '$value$unit',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
