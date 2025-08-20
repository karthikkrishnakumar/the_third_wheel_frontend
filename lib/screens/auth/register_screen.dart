import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  
  String _selectedUserType = AppConstants.endUser;
  String? _selectedDepartment;
  int _stressLevel = 5;
  List<String> _selectedTopics = [];
  
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      userType: _selectedUserType,
      department: _selectedDepartment,
      stressLevel: _stressLevel,
      preferredTopics: _selectedTopics,
    );

    if (success && mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmallScreen ? AppTheme.spacingM : AppTheme.spacingL),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Column(
                    children: [
                      Container(
                        width: isSmallScreen ? 80 : 100,
                        height: isSmallScreen ? 80 : 100,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(isSmallScreen ? 20 : 25),
                        ),
                        child: Icon(
                          Icons.person_add_outlined,
                          size: isSmallScreen ? 40 : 50,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? AppTheme.spacingM : AppTheme.spacingL),
                      Text(
                        'Join The Third Wheel Space',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: isSmallScreen ? AppTheme.fontSizeXL : AppTheme.fontSizeXXL,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppTheme.spacingS),
                      Text(
                        'Create your account to get started',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  
                  SizedBox(height: isSmallScreen ? AppTheme.spacingXL : AppTheme.spacingXXL),
                  
                  // Basic Information
                  Text(
                    'Basic Information',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: AppTheme.spacingM),
                  
                  CustomTextField(
                    controller: _usernameController,
                    labelText: 'Username',
                    hintText: 'Enter your username',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Username is required';
                      }
                      if (value.length < 3) {
                        return 'Username must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  
                  SizedBox(height: AppTheme.spacingM),
                  
                  CustomTextField(
                    controller: _emailController,
                    labelText: 'Email',
                    hintText: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  
                  SizedBox(height: AppTheme.spacingM),
                  
                  CustomTextField(
                    controller: _passwordController,
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    obscureText: _obscurePassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        color: AppTheme.textSecondaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  
                  SizedBox(height: AppTheme.spacingM),
                  
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _firstNameController,
                          labelText: 'First Name',
                          hintText: 'Enter your first name',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'First name is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: AppTheme.spacingM),
                      Expanded(
                        child: CustomTextField(
                          controller: _lastNameController,
                          labelText: 'Last Name',
                          hintText: 'Enter your last name',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Last name is required';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: isSmallScreen ? AppTheme.spacingXL : AppTheme.spacingXXL),
                  
                  // User Type Selection
                  Text(
                    'Account Type',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: AppTheme.spacingM),
                  
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppTheme.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RadioListTile<String>(
                            title: const Text('End User'),
                            subtitle: const Text('I need support and want to chat with employees'),
                            value: AppConstants.endUser,
                            groupValue: _selectedUserType,
                            onChanged: (value) {
                              setState(() {
                                _selectedUserType = value!;
                                _selectedDepartment = null;
                                _selectedTopics.clear();
                              });
                            },
                          ),
                          RadioListTile<String>(
                            title: const Text('Employee'),
                            subtitle: const Text('I work for Third Wheel Space and provide support'),
                            value: AppConstants.employee,
                            groupValue: _selectedUserType,
                            onChanged: (value) {
                              setState(() {
                                _selectedUserType = value!;
                                _selectedDepartment = null;
                                _selectedTopics.clear();
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: AppTheme.spacingM),
                  
                  // Department Selection (for employees)
                  if (_selectedUserType == AppConstants.employee) ...[
                    Text(
                      'Department',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: AppTheme.spacingS),
                    DropdownButtonFormField<String>(
                      value: _selectedDepartment,
                      decoration: const InputDecoration(
                        labelText: 'Select Department',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.departments.map((department) {
                        return DropdownMenuItem(
                          value: department,
                          child: Text(department),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDepartment = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a department';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: AppTheme.spacingL),
                  ],
                  
                  // Stress Level and Topics (for end users)
                  if (_selectedUserType == AppConstants.endUser) ...[
                    Text(
                      'Stress Level',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: AppTheme.spacingS),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppTheme.spacingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Current Stress Level: $_stressLevel'),
                                Text(
                                  _getStressLevelText(_stressLevel),
                                  style: TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppTheme.spacingM),
                            Slider(
                              value: _stressLevel.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              activeColor: AppTheme.primaryColor,
                              onChanged: (value) {
                                setState(() {
                                  _stressLevel = value.round();
                                });
                              },
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text('Low'),
                                Text('High'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: AppTheme.spacingL),
                    
                    Text(
                      'Preferred Topics',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: AppTheme.spacingS),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppTheme.spacingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select topics you\'d like to discuss:',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            SizedBox(height: AppTheme.spacingM),
                            Wrap(
                              spacing: AppTheme.spacingS,
                              runSpacing: AppTheme.spacingS,
                              children: AppConstants.topics.map((topic) {
                                final isSelected = _selectedTopics.contains(topic);
                                return FilterChip(
                                  label: Text(topic),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedTopics.add(topic);
                                      } else {
                                        _selectedTopics.remove(topic);
                                      }
                                    });
                                  },
                                  selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                                  checkmarkColor: AppTheme.primaryColor,
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: AppTheme.spacingL),
                  ],
                  
                  SizedBox(height: AppTheme.spacingXL),
                  
                  // Register Button
                  CustomButton(
                    onPressed: authProvider.isLoading ? null : _register,
                    child: authProvider.isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('Create Account'),
                  ),
                  
                  if (authProvider.error.isNotEmpty) ...[
                    SizedBox(height: AppTheme.spacingM),
                    Container(
                      padding: EdgeInsets.all(AppTheme.spacingM),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        authProvider.error,
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: AppTheme.fontSizeS,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  
                  SizedBox(height: AppTheme.spacingL),
                  
                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }

  String _getStressLevelText(int level) {
    if (level <= 3) return 'Low';
    if (level <= 6) return 'Moderate';
    if (level <= 8) return 'High';
    return 'Very High';
  }
} 