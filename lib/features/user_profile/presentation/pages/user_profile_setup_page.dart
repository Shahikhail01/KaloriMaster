import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/user_profile_cubit.dart';
import '../../domain/entities/user_profile.dart';

class UserProfileSetupPage extends StatefulWidget {
  const UserProfileSetupPage({super.key});

  @override
  State<UserProfileSetupPage> createState() => _UserProfileSetupPageState();
}

class _UserProfileSetupPageState extends State<UserProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();

  // Form fields
  double? _height;
  double? _weight;
  int? _age;
  String? _gender = 'M';
  ActivityLevel _activityLevel = ActivityLevel.sedentary;
  Goal _goal = Goal.maintain;

  @override
  void initState() {
    super.initState();
    final state = context.read<UserProfileCubit>().state;
    if (state is UserProfileLoaded) {
      final p = state.profile;
      _height = p.heightCm;
      _weight = p.weightKg;
      _age = p.ageYears;
      _gender = p.gender ?? 'M';
      _activityLevel = p.activityLevel ?? ActivityLevel.sedentary;
      _goal = p.goal ?? Goal.maintain;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        elevation: 0,
      ),
      body: BlocConsumer<UserProfileCubit, UserProfileState>(
        listener: (context, state) {
          if (state is UserProfileLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile saved successfully!')),
            );
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          bool isLoading = state is UserProfileLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader('Biometrics'),
                  const SizedBox(height: 16),
                  _buildBiometricsGrid(),
                  const SizedBox(height: 24),
                  _buildHeader('Gender'),
                  _buildGenderSelector(),
                  const SizedBox(height: 24),
                  _buildHeader('Activity Level'),
                  _buildActivitySelector(),
                  const SizedBox(height: 24),
                  _buildHeader('Your Goal'),
                  _buildGoalSelector(),
                  const SizedBox(height: 32),
                  _buildTDEECard(),
                  const SizedBox(height: 32),
                  _buildSaveButton(isLoading),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildBiometricsGrid() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            initialValue: _height?.toString(),
            decoration: const InputDecoration(labelText: 'Height (cm)', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() => _height = double.tryParse(v)),
            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            initialValue: _weight?.toString(),
            decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() => _weight = double.tryParse(v)),
            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            initialValue: _age?.toString(),
            decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() => _age = int.tryParse(v)),
            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return RadioGroup<String>(
      groupValue: _gender,
      onChanged: (v) => setState(() => _gender = v),
      child: Column(
        children: [
          RadioListTile<String>(
            title: const Text('Male'),
            value: 'M',
          ),
          RadioListTile<String>(
            title: const Text('Female'),
            value: 'F',
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySelector() {
    return DropdownButtonFormField<ActivityLevel>(
      initialValue: _activityLevel,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      items: ActivityLevel.values.map((level) {
        return DropdownMenuItem(
          value: level,
          child: Text(level.name.replaceAll(RegExp(r'(?=[A-Z])'), ' ').toUpperCase()),
        );
      }).toList(),
      onChanged: (v) => setState(() => _activityLevel = v!),
    );
  }

  Widget _buildGoalSelector() {
    return SegmentedButton<Goal>(
      segments: [
        ButtonSegment(value: Goal.loseFat, label: const Text('Lose Fat'), icon: const Icon(Icons.trending_down)),
        ButtonSegment(value: Goal.maintain, label: const Text('Maintain'), icon: const Icon(Icons.remove)),
        ButtonSegment(value: Goal.gainMuscle, label: const Text('Build Muscle'), icon: const Icon(Icons.trending_up)),
      ],
      selected: {_goal},
      onSelectionChanged: (Set<Goal> newSelection) {
        setState(() => _goal = newSelection.first);
      },
    );
  }

  Widget _buildTDEECard() {
    final tempProfile = UserProfile(
      heightCm: _height,
      weightKg: _weight,
      ageYears: _age,
      gender: _gender,
      activityLevel: _activityLevel,
      goal: _goal,
    );

    if (!tempProfile.isCalculationReady) return const SizedBox.shrink();

    final targetCals = tempProfile.getTargetCalories()?.toInt() ?? 0;
    final bmi = tempProfile.calculateBMI()?.toStringAsFixed(1) ?? '0';

    return Card(
      color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text('Your Daily Target', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              '$targetCals kcal',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMiniStat('BMI', bmi),
                _buildMiniStat('Category', tempProfile.getBMICategory() ?? '-'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSaveButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: isLoading ? null : () {
          if (_formKey.currentState!.validate()) {
            final profile = UserProfile(
              heightCm: _height,
              weightKg: _weight,
              ageYears: _age,
              gender: _gender,
              activityLevel: _activityLevel,
              goal: _goal,
              updatedAt: DateTime.now(),
            );
            context.read<UserProfileCubit>().updateProfile(profile);
          }
        },
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Save Profile', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
