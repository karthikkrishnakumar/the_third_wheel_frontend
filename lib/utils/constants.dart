class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:3000/api';
  static const String socketUrl = 'http://localhost:3000';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String verifyEndpoint = '/auth/verify';
  static const String logoutEndpoint = '/auth/logout';
  
  static const String profileEndpoint = '/users/profile';
  static const String employeesEndpoint = '/users/employees';
  static const String allUsersEndpoint = '/users/all';
  
  static const String createChatEndpoint = '/chats/create';
  static const String myChatsEndpoint = '/chats/my-chats';
  static const String chatMessagesEndpoint = '/chats';
  static const String markReadEndpoint = '/chats';
  
  static const String adminDashboardEndpoint = '/admin/dashboard';
  static const String adminChatsEndpoint = '/admin/chats';
  static const String adminStatsEndpoint = '/admin/chat-stats';
  static const String adminPerformanceEndpoint = '/admin/employee-performance';
  static const String createEmployeeEndpoint = '/admin/create-employee';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'app_theme';
  
  // User Types
  static const String endUser = 'end_user';
  static const String employee = 'employee';
  static const String admin = 'admin';
  
  // Chat Status
  static const String activeStatus = 'active';
  static const String pausedStatus = 'paused';
  static const String closedStatus = 'closed';
  
  // Topics
  static const List<String> topics = [
    'anxiety',
    'depression',
    'relationships',
    'work',
    'family',
    'health',
    'other'
  ];
  
  // Departments
  static const List<String> departments = [
    'Mental Health',
    'Crisis Support',
    'General Support',
    'Specialized Care'
  ];
  
  // App Configuration
  static const String appName = 'Third Wheel Space';
  static const String appVersion = '1.0.0';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  
  // Message Constants
  static const int maxMessageLength = 1000;
  static const int typingTimeout = 3000; // milliseconds
  
  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String authError = 'Authentication failed. Please login again.';
  static const String unknownError = 'An unknown error occurred.';
  
  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String registerSuccess = 'Registration successful!';
  static const String messageSent = 'Message sent successfully!';
  static const String profileUpdated = 'Profile updated successfully!';
  
  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordMinLength = 'Password must be at least 6 characters';
  static const String nameRequired = 'Name is required';
  static const String usernameRequired = 'Username is required';
  static const String usernameMinLength = 'Username must be at least 3 characters';
  static const String messageRequired = 'Message is required';
  static const String messageTooLong = 'Message is too long';
} 