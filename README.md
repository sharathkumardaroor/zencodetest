# Document Vault

A secure and organized document management app built with Flutter. Store, organize, and manage your important documents with ease.

## Features

### 📁 Document Management
- **Add Documents**: Import any file type from your device
- **Secure Storage**: Documents are stored in a dedicated vault directory
- **File Organization**: Automatic file type detection and categorization
- **Search & Filter**: Find documents quickly with search and category filters
- **Rename Files**: Easily rename documents while preserving file extensions

### 🏷️ Organization Tools
- **Tags**: Add custom tags to documents for better organization
- **Favorites**: Mark important documents as favorites
- **Categories**: Filter by file types (PDF, Images, Documents, etc.)
- **Recent Files**: Quick access to recently added documents

### 📊 Analytics
- **Vault Statistics**: View total documents, storage usage, and file type breakdown
- **Visual Insights**: Progress bars showing file type distribution
- **Storage Tracking**: Monitor vault size and document count

### 🎨 Modern UI
- **Material Design 3**: Clean, modern interface following Material Design guidelines
- **Dark/Light Theme**: Manual theme switching with System/Light/Dark options
- **Theme Toggle**: Easy theme switching via app bar menu
- **Responsive Layout**: Optimized for different screen sizes
- **Intuitive Navigation**: Tab-based navigation with easy access to all features

### 📷 Camera & Photo Features
- **Take Photos**: Capture photos directly with device camera
- **Gallery Import**: Select images from photo gallery
- **Auto-Save**: Photos automatically saved to document vault
- **Image Support**: Full support for JPG, PNG, and other image formats

## Screenshots

### Main Interface
- **Documents Tab**: Grid view of all documents with file type icons
- **Statistics Tab**: Visual breakdown of vault contents and usage

### Document Details
- **File Information**: Size, type, dates, and file path
- **Metadata Management**: Add descriptions and tags
- **Quick Actions**: Open file, rename, toggle favorite, delete document

## File Support

The app supports a wide variety of file types:

- **Documents**: PDF, DOC, DOCX, TXT, XLS, XLSX, PPT, PPTX
- **Images**: JPG, JPEG, PNG, GIF, BMP, WebP
- **Media**: MP4, AVI, MOV, WMV, MP3, WAV, FLAC, AAC
- **Archives**: ZIP, RAR, 7Z, TAR
- **Code**: HTML, CSS, JS, JSON, XML
- **And many more**: Any file type can be stored

## Technical Features

### Architecture
- **Clean Architecture**: Separation of concerns with models, services, and UI layers
- **State Management**: Efficient state management using StatefulWidget
- **Local Storage**: SharedPreferences for metadata, local file system for documents

### Dependencies
- `file_picker`: File selection from device
- `path_provider`: Access to device directories
- `shared_preferences`: Local data persistence
- `open_file`: Open documents with system apps
- `flutter_staggered_grid_view`: Responsive grid layouts
- `font_awesome_flutter`: Rich icon set
- `intl`: Date formatting
- `image_picker`: Camera and gallery access
- `provider`: State management for themes

### Security & Privacy
- **Local Storage**: All documents stored locally on device
- **No Cloud Sync**: Complete privacy with no external data transmission
- **Secure Access**: Documents stored in app-specific directories

## Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / VS Code
- Android/iOS device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd zencodetest
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Release

**Android APK:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Usage Guide

### Adding Documents
1. Tap the **+** button on the main screen
2. Choose from three options:
   - **Take Photo**: Capture with camera
   - **Choose from Gallery**: Select from photo library
   - **Choose File**: Select any file type from device
3. Documents are automatically copied to the secure vault

### Theme Management
1. Tap the **theme icon** in the app bar (top right)
2. Select from three options:
   - **System**: Follow device theme settings
   - **Light**: Always use light theme
   - **Dark**: Always use dark theme
3. Theme preference is saved automatically

### Organizing Documents
1. Open any document to view details
2. Add **tags** for better categorization
3. Add **descriptions** for context
4. Mark as **favorite** for quick access

### Renaming Documents
1. **From Document Grid**: Tap the three-dot menu on any document card and select "Rename"
2. **From Document Details**: Open a document and tap the three-dot menu in the app bar, then select "Rename"
3. Enter the new name (file extension is preserved automatically)
4. Tap "Rename" to confirm the change

### Finding Documents
1. Use the **search bar** to find documents by name, type, or tags
2. Apply **filters** to show specific categories
3. Access **recent** or **favorite** documents quickly

### Managing Storage
1. View **statistics** tab for storage insights
2. Monitor file type distribution
3. Delete unused documents to free space

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── document.dart         # Document data model
├── providers/
│   └── theme_provider.dart   # Theme state management
├── services/
│   └── document_service.dart # Document management logic
├── screens/
│   ├── home_screen.dart      # Main app screen
│   └── document_detail_screen.dart # Document details
├── widgets/
│   ├── document_grid.dart    # Document grid display
│   ├── search_bar_widget.dart # Search functionality
│   └── stats_card.dart       # Statistics display
└── utils/
    └── file_utils.dart       # File type utilities
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, please open an issue in the GitHub repository or contact the development team.

---

**Document Vault** - Your personal document management solution 📁✨
