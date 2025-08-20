# Local File Operations System Guide

## Overview

The FCI Study Hub app has been successfully converted from a remote API-based file system to a local asset-based system while maintaining the appearance and user experience of a connected application.

## System Architecture

### 🏗️ **Core Components**

1. **LocalAssetService** (`lib/core/services/local_asset_service.dart`)
   - Manages local asset operations
   - Handles file copying from assets to downloads
   - Manages uploaded file metadata
   - Tracks deleted files

2. **MaterialManagementRemoteDataSource** (Updated)
   - Simulates API operations locally
   - Maintains API-like interface
   - Uses LocalAssetService for actual operations

3. **MaterialViewerController** (Enhanced)
   - Improved file name sanitization
   - Better error handling
   - Maintains role-based permissions

## File Operations

### 📥 **Download Operations**

**How it Works**:
1. User selects files and initiates download
2. System converts URL to local asset path
3. Files are copied from `assets/dummy/` to device download folder
4. Progress indicators simulate network download
5. Success/failure messages provide feedback

**Asset Path Mapping**:
```
URL: https://fcihub.onrender.com/assets/dummy/pdf/file.pdf
→ Asset: assets/dummy/pdf/file.pdf
→ Download: /storage/emulated/0/Android/data/.../FCI_Downloads/file.pdf
```

**Features**:
- ✅ Native permission handling
- ✅ Progress indicators with realistic timing
- ✅ File name sanitization
- ✅ Batch download support
- ✅ Error handling for missing assets

### 📤 **Upload Operations (Teachers Only)**

**How it Works**:
1. Teacher selects file using file picker
2. File is copied to local app storage
3. Metadata is saved using SharedPreferences
4. Upload progress is simulated
5. File appears in the material list

**Storage Structure**:
```
/data/data/com.example.fci_app_new/app_flutter/
└── uploaded_materials/
    └── [folderId]/
        └── [uploaded_file.pdf]
```

**Features**:
- ✅ File type restrictions (PDF for books, MP4 for videos)
- ✅ Progress simulation
- ✅ Metadata persistence
- ✅ Role-based access control

### 🗑️ **Delete Operations (Teachers Only)**

**How it Works**:
1. Teacher selects files for deletion
2. Files are marked as deleted in SharedPreferences
3. Physical files are removed from local storage
4. UI updates to reflect changes

**Features**:
- ✅ Soft delete with metadata tracking
- ✅ Batch deletion support
- ✅ Confirmation dialogs
- ✅ Rollback capability

## User Experience Features

### 🎯 **API-Like Interface**
- **Loading States**: Realistic progress indicators
- **Network Delays**: Simulated using `Future.delayed()`
- **Error Messages**: Contextual feedback for different scenarios
- **Success Notifications**: Color-coded snackbars

### 🔐 **Role-Based Permissions**
- **Students**: Download-only access
- **Teachers**: Full CRUD operations
- **Permission Checks**: Native Android dialogs
- **UI Adaptation**: Context-sensitive menus

### 📱 **Native Integration**
- **Storage Permissions**: Android 10-14+ compatibility
- **File Picker**: Camera and gallery access
- **Download Manager**: System-level file management
- **Sharing**: Native Android sharing capabilities

## Testing Scenarios

### Test 1: Student Download Flow
1. Login as student
2. Navigate to any material section
3. Select multiple files
4. Tap download button
5. **Expected**: Native permission dialog → Progress indicators → Success message

### Test 2: Teacher Upload Flow
1. Login as teacher
2. Navigate to material section
3. Tap FAB → "رفع ملف"
4. Select file from device
5. **Expected**: Permission dialog → File picker → Upload progress → Success

### Test 3: Teacher Delete Flow
1. Login as teacher
2. Long-press to select files
3. Choose delete action
4. Confirm deletion
5. **Expected**: Confirmation dialog → Progress → Files removed from UI

### Test 4: Offline Functionality
1. Disable internet connection
2. Perform all file operations
3. **Expected**: All operations work normally (local-only)

### Test 5: Permission Handling
1. Fresh app install
2. Deny storage permission initially
3. Retry file operations
4. **Expected**: Native permission dialogs with settings navigation

## File Structure

### 📁 **Asset Organization**
```
assets/
└── dummy/
    ├── pdf/
    │   ├── E-learning_ch1_Q.pdf
    │   ├── E-Learning_QA_ch1.pdf
    │   └── [other PDF files]
    ├── videos/
    │   └── [MP4 files]
    └── images/
        └── [image files]
```

### 📁 **Local Storage**
```
App Documents/
├── uploaded_materials/
│   └── [folderId]/
│       └── [uploaded files]
└── FCI_Downloads/
    └── [downloaded files]
```

### 📁 **Metadata Storage**
```
SharedPreferences:
├── uploaded_files: Map<fileId, fileInfo>
├── deleted_files: List<fileId>
└── permission_states: Map<permission, status>
```

## Configuration

### 🔧 **Dependencies Added**
```yaml
dependencies:
  shared_preferences: ^2.3.2  # For metadata storage
  # (existing dependencies remain)
```

### 🔧 **Android Permissions**
```xml
<!-- Storage permissions for all Android versions -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />
```

## Performance Considerations

### ⚡ **Optimizations**
- **Chunked Progress**: 8KB chunks for smooth progress bars
- **Async Operations**: Non-blocking UI during file operations
- **Memory Management**: Efficient byte array handling
- **Cache Management**: Automatic cleanup of temporary files

### 📊 **Resource Usage**
- **Storage**: Minimal overhead for metadata
- **Memory**: Efficient streaming for large files
- **CPU**: Lightweight operations with progress simulation
- **Battery**: Optimized for minimal background activity

## Troubleshooting

### 🐛 **Common Issues**

1. **Asset Not Found**
   - **Cause**: Missing file in assets folder
   - **Solution**: Verify asset path in `pubspec.yaml`

2. **Permission Denied**
   - **Cause**: Storage permission not granted
   - **Solution**: Use native permission dialogs

3. **Upload Fails**
   - **Cause**: Insufficient storage space
   - **Solution**: Check available storage before upload

4. **Download Path Issues**
   - **Cause**: Invalid characters in file names
   - **Solution**: File name sanitization implemented

### 🔧 **Debug Tools**
- **Logging**: Comprehensive logs with `LocalAssetService` tag
- **Storage Inspector**: Check SharedPreferences for metadata
- **File Explorer**: Verify physical file operations

## Future Enhancements

### 🚀 **Planned Features**
1. **Sync Capability**: Optional cloud sync for uploaded files
2. **Offline Indicators**: Visual cues for offline mode
3. **File Versioning**: Track file changes and versions
4. **Advanced Search**: Search within downloaded files
5. **Backup/Restore**: Export/import user data

### 🔄 **Migration Path**
When ready to connect to real API:
1. Update `MaterialManagementRemoteDataSource`
2. Replace local operations with API calls
3. Keep LocalAssetService for offline fallback
4. Maintain same UI/UX patterns

## Conclusion

The local file operations system provides:
- ✅ **Full Offline Functionality**: No internet required
- ✅ **Native User Experience**: Feels like a connected app
- ✅ **Role-Based Security**: Proper permission handling
- ✅ **Scalable Architecture**: Easy to extend or migrate
- ✅ **Cross-Platform Compatibility**: Works on all Android versions

The system successfully maintains the appearance of API connectivity while operating entirely with local assets, providing a robust foundation for the FCI Study Hub application.
