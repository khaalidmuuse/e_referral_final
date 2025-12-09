# e-Referral System

A comprehensive Flutter-based e-referral system designed for healthcare facilities to manage patient referrals efficiently and securely.

## 🏥 Features

- **User Authentication**: Secure login system for healthcare professionals
- **Patient Management**: Create, view, and manage patient records
- **Referral System**: Send and receive referrals between healthcare facilities
- **Dashboard**: Comprehensive overview of referrals and patient data
- **Offline Support**: Works offline with local database synchronization
- **Real-time Notifications**: Get notified about new referrals and updates
- **File Attachments**: Attach medical documents and images to referrals
- **Search & Filter**: Advanced search and filtering capabilities

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK (3.9.2 or higher)
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd e_referral_new
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 📱 Screenshots

*Screenshots will be added here*

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── config/              # App configuration
│   │   ├── api_constants.dart
│   │   ├── app_theme.dart
│   │   └── environment.dart
│   ├── models/              # Data models
│   │   ├── facility_model.dart
│   │   ├── patient_model.dart
│   │   ├── referral_model.dart
│   │   └── user_model.dart
│   ├── providers/           # State management
│   │   ├── auth_provider.dart
│   │   ├── facility_provider.dart
│   │   ├── patient_provider.dart
│   │   └── referral_provider.dart
│   ├── screens/             # UI screens
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── facility/
│   │   ├── patient/
│   │   └── settings/
│   ├── services/            # Business logic
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── connectivity_service.dart
│   │   ├── db_service.dart
│   │   └── notification_service.dart
│   ├── utils/               # Utilities
│   │   ├── constants.dart
│   │   ├── helpers.dart
│   │   └── validators.dart
│   └── widgets/             # Reusable widgets
│       ├── custom_button.dart
│       ├── custom_textfield.dart
│       ├── patient_tile.dart
│       └── referral_card.dart
```

## 🛠️ Technologies Used

- **Flutter**: Cross-platform mobile framework
- **Riverpod**: State management
- **SQLite**: Local database
- **HTTP/Dio**: API communication
- **Shared Preferences**: Local storage
- **Connectivity Plus**: Network status monitoring
- **Local Notifications**: Push notifications

## 📋 API Documentation

*API documentation will be added here*

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 🚀 Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support, email support@ereferral.com or create an issue in the repository.

## 🔄 Version History

- **v1.0.0** - Initial release with basic referral functionality
- **v1.0.1** - Bug fixes and performance improvements
- **v1.1.0** - Added offline support and file attachments

---

Made with ❤️ for healthcare professionals
