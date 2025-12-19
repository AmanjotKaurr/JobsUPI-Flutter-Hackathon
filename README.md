# JobsUPI - NSDC Training & Job Platform

A Flutter mobile application system with two interconnected apps that demonstrate a training partner (NSDC) onboarding students into a job platform.

## 📱 Apps Overview

1. **NSDC App** - Training center admin portal for managing students
2. **Job Seeker App** - Student/job seeker application for job browsing and communication

## 🏗️ Project Structure

```
JobsUPI/
├── nsdc_app/              # NSDC Admin App
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/        # Data models (NSDC, Student, Message)
│   │   ├── repositories/  # Data repositories (Hive + Shared Storage)
│   │   ├── providers/     # State management (Provider)
│   │   ├── screens/       # UI screens
│   │   └── utils/         # Shared storage helper
│   └── pubspec.yaml
│
├── job_seeker_app/        # Student App
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/        # Data models (Student, Job, Message, NSDC)
│   │   ├── repositories/  # Data repositories (Hive + Shared Storage)
│   │   ├── providers/     # State management (Provider)
│   │   ├── screens/       # UI screens
│   │   └── utils/         # Shared storage helper
│   └── pubspec.yaml
│
└── README.md
```

## 🚀 Prerequisites

- **Flutter SDK** 3.0 or higher
- **Dart SDK** 3.0 or higher
- **Android Studio** or **VS Code** with Flutter extensions
- **Android Emulator** or physical Android device
- **Android SDK** (for Android development)

## 📦 Installation

### Step 1: Clone the Repository

```bash
git clone <your-repo-url>
cd JobsUPI
```

### Step 2: Install Dependencies for NSDC App

```bash
cd nsdc_app
flutter pub get
```

### Step 3: Install Dependencies for Job Seeker App

```bash
cd ../job_seeker_app
flutter pub get
```

## ▶️ Running the Apps

### Option 1: Run Both Apps on Same Device/Emulator

**Terminal 1 - NSDC App:**
```bash
cd nsdc_app
flutter run
```

**Terminal 2 - Job Seeker App:**
```bash
cd job_seeker_app
flutter run
```

### Option 2: Run on Different Devices

You can run each app on a different device/emulator. However, note that data sharing works best when both apps run on the same device.

### Option 3: Build APK Files

**Build NSDC App:**
```bash
cd nsdc_app
flutter build apk --debug
```

**Build Job Seeker App:**
```bash
cd job_seeker_app
flutter build apk --debug
```

APK files will be in:
- `nsdc_app/build/app/outputs/flutter-apk/app-debug.apk`
- `job_seeker_app/build/app/outputs/flutter-apk/app-debug.apk`

## 📱 App Features

### NSDC App (Admin Portal)

- **Login**: Select training center from dropdown
- **Student Dashboard**: View all students linked to your NSDC
- **Student Tracking**: See registration status (Registered/Not Registered)
- **Student Details**: View individual student information
- **Chat**: Communicate with students in real-time
- **Auto-Refresh**: Automatically syncs student data every 3 seconds

### Job Seeker App (Student Portal)

- **Registration**: Register with name, phone number, and NSDC selection
- **Home**: Browse available job listings
- **Job Details**: View detailed job information and apply
- **Profile**: View student profile and NSDC association
- **Chat**: Communicate with training center
- **Real-time Sync**: Profile updates sync to NSDC app automatically

## 🔄 Data Sharing Mechanism

Both apps share data through a **shared JSON file** located at:
```
/storage/emulated/0/Download/jobsupi_shared_data.json
```

### How It Works:

1. **Job Seeker App** writes student registrations and messages to the shared file
2. **NSDC App** reads from the same file every 3 seconds (auto-refresh)
3. Both apps also maintain local Hive storage for offline functionality

### Data Flow:

```
Student Registers (Job Seeker App)
    ↓
Saved to Shared Storage File
    ↓
NSDC App Auto-Refreshes (every 3 seconds)
    ↓
Student Appears in NSDC Dashboard
```

## 📊 Data Models

### NSDC Model
- `nsdcId`: Unique identifier (e.g., "NSDC001")
- `name`: Training center name
- `location`: Location text

### Student Model
- `studentId`: Unique identifier
- `fullName`: Student's full name
- `phoneNumber`: Unique phone number (used for tracking)
- `nsdcId`: Link to associated NSDC
- `registeredAt`: Registration timestamp (null if not registered)

### Message Model
- `messageId`: Unique identifier
- `from`: Sender (nsdcId or phoneNumber)
- `to`: Recipient
- `text`: Message content
- `timestamp`: Message timestamp

### Job Model (Job Seeker App only)
- `jobId`: Unique identifier
- `title`: Job title
- `company`: Company name
- `location`: Job location
- `salaryRange`: Salary range (optional)
- `description`: Job description

## 🛠️ Technologies Used

- **Flutter** 3.x - Cross-platform framework
- **Provider** - State management
- **Hive** - Local NoSQL database
- **path_provider** - File system access
- **intl** - Date/time formatting
- **Material Design 3** - UI framework

## 🎨 UI/UX Features

- Modern Material Design 3 with custom color schemes
- Smooth animations and transitions
- Responsive layouts for different screen sizes
- Beautiful gradient backgrounds
- Card-based layouts
- Real-time data synchronization indicators

## 🔐 Authentication

- **NSDC App**: Simple dropdown selection (no password required for demo)
- **Job Seeker App**: Phone number-based registration (uniqueness enforced)

## 💬 Chat System

- Real-time-like messaging interface
- Message persistence using shared storage
- Chat history maintained per conversation
- Clean bubble UI with timestamps
- Auto-refresh for new messages

## 📝 Important Notes

### Data Persistence

- **Local Storage**: Each app uses Hive for local data storage
- **Shared Storage**: Both apps read/write to a shared JSON file for inter-app communication
- **Sample Data**: Apps initialize with sample NSDCs and jobs on first launch

### Android Permissions

The apps require storage permissions to access the shared file:
- `WRITE_EXTERNAL_STORAGE`
- `READ_EXTERNAL_STORAGE`

These are already configured in `AndroidManifest.xml` files.

### Troubleshooting

**Issue**: Data not syncing between apps
- **Solution**: Ensure both apps are running on the same device/emulator
- Check Android Studio Logcat for debug messages
- Verify storage permissions are granted

**Issue**: Overflow errors in dropdown
- **Solution**: Already fixed - dropdown uses ellipsis for long text

**Issue**: Apps not appearing on emulator
- **Solution**: Check if apps are installed: `adb shell pm list packages | grep jobsupi`
- Reinstall: `flutter run` or install APK manually

## 🧪 Testing

Run tests for both apps:

```bash
# NSDC App tests
cd nsdc_app
flutter test

# Job Seeker App tests
cd ../job_seeker_app
flutter test
```

## 📸 Demo Flow

1. **Start NSDC App** → Select "Mumbai Training Institute" → View empty student list
2. **Start Job Seeker App** → Register new student (e.g., "John Doe", "+919999999999") → Select "Mumbai Training Institute"
3. **Back to NSDC App** → Wait 3 seconds or tap refresh → New student appears
4. **Job Seeker App** → Apply for a job → Student status changes to "Registered"
5. **NSDC App** → Refresh → Student status updates to "Registered"
6. **Both Apps** → Open chat → Send messages → Messages sync in real-time

## 🚀 Deployment

### Build Release APKs

```bash
# NSDC App
cd nsdc_app
flutter build apk --release

# Job Seeker App
cd ../job_seeker_app
flutter build apk --release
```

### Build App Bundles (for Play Store)

```bash
# NSDC App
cd nsdc_app
flutter build appbundle --release

# Job Seeker App
cd ../job_seeker_app
flutter build appbundle --release
```

## 📄 License

This project is created for demonstration purposes.

## 🤝 Contributing

Feel free to extend this project with:
- Real backend integration (Firebase, REST API)
- Enhanced authentication (OAuth, JWT)
- Push notifications
- Advanced job search and filters
- Resume upload functionality
- Offline mode improvements

---

**Made with ❤️ using Flutter**
