# The Third Wheel Frontend

A Flutter application for The Third Wheel Space - a chat platform connecting stressed individuals with dedicated support staff.

## Features

- **Real-time messaging** using Socket.IO
- **User authentication** with JWT tokens
- **Role-based interfaces** (End User, Employee, Admin)
- **Clean, Slack-like design** with modern UI
- **Chat management** with status tracking
- **Typing indicators** and read receipts
- **Rating system** for chat sessions
- **Responsive design** for mobile and desktop

## User Types

### End Users
- Register and create accounts
- Select support staff and topics
- Start conversations with support staff
- Rate their chat experiences
- View chat history

### Employees (Support Staff)
- View assigned conversations
- Manage chat status (active, paused, closed)
- Respond to user messages
- View user stress levels and topics
- Track conversation statistics

### Admin
- Manage all users and employees
- View system statistics
- Monitor chat activity
- Create new employees
- Access analytics dashboard

## Tech Stack

- **Flutter** - Cross-platform UI framework
- **Provider** - State management
- **Socket.IO** - Real-time communication
- **HTTP** - REST API communication
- **Go Router** - Navigation
- **Shared Preferences** - Local storage

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Backend server running (see backend README)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd the_third_wheel_frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoints**
   
   Edit `lib/utils/constants.dart` and update:
   ```dart
   static const String baseUrl = 'http://localhost:3000/api';
   static const String socketUrl = 'http://localhost:3000';
   ```

4. **Run the application**
   ```bash
   # For development
   flutter run
   
   # For production build
   flutter build apk
   flutter build ios
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user.dart
│   ├── chat.dart
│   └── message.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── chat_provider.dart
│   └── socket_provider.dart
├── screens/                  # UI screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── chat/
│   │   ├── chat_list_screen.dart
│   │   └── chat_screen.dart
│   ├── admin/
│   │   └── admin_dashboard_screen.dart
│   └── employee/
│       └── employee_dashboard_screen.dart
├── utils/                    # Utilities
│   ├── theme.dart
│   └── constants.dart
└── widgets/                  # Reusable widgets
    ├── custom_button.dart
    └── custom_text_field.dart
```

## Key Features

### Authentication
- Login/Register with email and password
- JWT token management
- Automatic token refresh
- Role-based access control

### Real-time Chat
- Instant message delivery
- Typing indicators
- Read receipts
- Message timestamps
- Chat status management

### User Interface
- Clean, modern design inspired by Slack
- Responsive layout
- Dark/Light theme support
- Intuitive navigation
- Loading states and error handling

### Chat Features
- Message bubbles with sender info
- Unread message indicators
- Chat status banners
- Rating system for end users
- Stress level tracking

## API Integration

The app communicates with the backend through:

- **REST API** for authentication, user management, and chat operations
- **Socket.IO** for real-time messaging and typing indicators
- **JWT tokens** for secure authentication

## State Management

Uses Provider pattern for state management:

- **AuthProvider** - Handles authentication state
- **ChatProvider** - Manages chat data and operations
- **SocketProvider** - Handles real-time connections

## Navigation

Uses Go Router for navigation with:

- Route protection based on authentication
- Role-based routing
- Deep linking support
- Clean URL structure

## Styling

Custom theme with warm and inviting design:

- **Primary Color** - Coral pink (#F0595F)
- **Secondary Color** - Coral pink (#F0595F)
- **Accent Color** - Coral pink (#F0595F)
- **Background** - White (#FFFFFF)
- **Text** - Dark gray for contrast

## Development

### Running in Development Mode
```bash
flutter run
```

### Building for Production
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

### Testing
```bash
flutter test
```

## Dependencies

Key dependencies include:

- `provider: ^6.0.5` - State management
- `http: ^1.1.0` - HTTP requests
- `socket_io_client: ^2.0.3+1` - Real-time communication
- `shared_preferences: ^2.2.0` - Local storage
- `go_router: ^10.1.2` - Navigation
- `flutter_form_builder: ^9.1.1` - Form handling

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

ISC License

## Support

For support and questions, please refer to the project documentation or create an issue in the repository. 