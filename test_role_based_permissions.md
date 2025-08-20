# Role-Based Permissions System Test Guide

## Pre-Test Setup

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Clean Build (if needed)
```bash
flutter clean
flutter pub get
```

### 3. Android Permissions Verification
Ensure the following permissions are in `android/app/src/main/AndroidManifest.xml`:
- ✅ INTERNET
- ✅ ACCESS_NETWORK_STATE  
- ✅ READ_EXTERNAL_STORAGE
- ✅ WRITE_EXTERNAL_STORAGE
- ✅ READ_MEDIA_IMAGES
- ✅ READ_MEDIA_VIDEO
- ✅ READ_MEDIA_AUDIO
- ✅ MANAGE_EXTERNAL_STORAGE
- ✅ CAMERA (for file_picker)
- ✅ FileProvider configuration

## Test Scenarios

### Test 1: Student Role Permissions
**Expected Behavior:**
- ✅ Can view materials (PDFs, videos, books, exams)
- ✅ Can access download functionality
- ❌ Cannot see delete option
- ❌ Cannot see upload option
- ✅ FAB menu shows only "تنزيل" option

**Steps:**
1. Login as student
2. Navigate to MaterialViewerScreen
3. Tap FAB menu
4. Verify only download option appears
5. Select download → verify selection mode works
6. Select materials and download

### Test 2: Teacher Role Permissions  
**Expected Behavior:**
- ✅ Can view materials
- ✅ Can download materials
- ✅ Can delete materials
- ✅ Can upload new materials
- ✅ FAB menu shows "تنزيل", "حذف", "رفع ملف" options

**Steps:**
1. Login as teacher
2. Navigate to MaterialViewerScreen
3. Tap FAB menu
4. Verify all three options appear
5. Test each functionality

### Test 3: File Upload Restrictions
**Expected Behavior:**
- ✅ PDF sections: Only .pdf files allowed
- ✅ Video sections: Only .mp4, .avi, .mov, .mkv allowed
- ✅ File picker shows appropriate filters

**Steps:**
1. Login as teacher
2. Go to different material types (books, exams, videos)
3. Try uploading files
4. Verify file type restrictions work

### Test 4: Selection Mode UI
**Expected Behavior:**
- ✅ Selection indicators appear on tap
- ✅ Selected items show visual feedback
- ✅ App bar shows selection count
- ✅ FAB changes to execution buttons
- ✅ Can select/deselect multiple items

**Steps:**
1. Enter selection mode (download/delete)
2. Tap multiple items
3. Verify visual feedback
4. Check app bar counter
5. Test select all functionality

### Test 5: Download Functionality
**Expected Behavior:**
- ✅ Progress indicators show during download
- ✅ Files saved to FCI_Downloads folder
- ✅ Multiple files download correctly
- ✅ Storage permissions requested if needed

**Steps:**
1. Select multiple materials
2. Initiate download
3. Monitor progress indicators
4. Verify files in device storage

### Test 6: Delete Functionality (Teachers Only)
**Expected Behavior:**
- ✅ Confirmation dialog appears
- ✅ Can cancel deletion
- ✅ Multiple items delete correctly
- ✅ UI updates after deletion
- ✅ Success/error messages show

**Steps:**
1. Login as teacher
2. Select materials for deletion
3. Confirm deletion
4. Verify materials removed from UI
5. Test cancellation flow

## Error Scenarios to Test

### Test 7: Network Errors
- ✅ Upload fails gracefully
- ✅ Download fails gracefully  
- ✅ Delete fails gracefully
- ✅ Appropriate error messages shown

### Test 8: Permission Errors
- ✅ Storage permission denied handled
- ✅ Network permission issues handled
- ✅ File access errors handled

### Test 9: File System Errors
- ✅ Invalid file paths handled
- ✅ Insufficient storage handled
- ✅ File corruption handled

## Performance Tests

### Test 10: Large File Operations
- ✅ Large file uploads work
- ✅ Large file downloads work
- ✅ Multiple simultaneous operations
- ✅ Memory usage reasonable

### Test 11: UI Responsiveness
- ✅ FAB menu animations smooth
- ✅ Selection mode transitions smooth
- ✅ Progress indicators update properly
- ✅ No UI freezing during operations

## Build and Deployment Tests

### Test 12: Android Build
```bash
flutter build apk --debug
```
- ✅ Build completes without errors
- ✅ No path_provider_android errors
- ✅ All dependencies resolve correctly

### Test 13: Release Build
```bash
flutter build apk --release
```
- ✅ Release build works
- ✅ Permissions work in release mode
- ✅ File operations work in release mode

## Checklist for Completion

- [ ] All student permission tests pass
- [ ] All teacher permission tests pass
- [ ] File type restrictions work
- [ ] Selection mode UI works correctly
- [ ] Download functionality works
- [ ] Delete functionality works (teachers)
- [ ] Upload functionality works (teachers)
- [ ] Error handling works
- [ ] Performance is acceptable
- [ ] Android build succeeds
- [ ] Release build works

## Known Issues and Workarounds

1. **Path Provider Android Issue**: Fixed by updating build.gradle
2. **Dio Integration**: Fixed by adding download method to ApiService
3. **AlertDialog in Controller**: Fixed by moving to UI layer
4. **Android Permissions**: Added all required permissions for file operations

## Next Steps After Testing

1. Test on physical Android devices
2. Test on different Android versions
3. Add iOS support if needed
4. Performance optimization if required
5. Add more comprehensive error handling
6. Consider adding offline capabilities
