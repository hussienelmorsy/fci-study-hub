# Native Permission System Test Guide

## Overview
This guide tests the enhanced native Android permission handling system for the role-based permissions feature in the FCI Study Hub app.

## New Permission Features

### 🔧 **Native System Dialogs**
- ✅ Automatic native Android permission request dialogs
- ✅ System-level "Allow" and "Deny" options
- ✅ Proper handling of permission states (granted, denied, permanently denied)

### 🎯 **Enhanced User Experience**
- ✅ Contextual permission rationale dialogs
- ✅ Automatic app settings navigation for permanently denied permissions
- ✅ Improved feedback messages with color-coded snackbars
- ✅ Progress tracking for multi-file operations

### 🛡️ **Comprehensive Permission Handling**
- ✅ Storage permissions for downloads and uploads
- ✅ Camera permissions for file picker (if needed)
- ✅ Multiple permission requests
- ✅ Android 13+ media permissions support

## Test Scenarios

### Test 1: First-Time Storage Permission Request
**Scenario**: User tries to download files for the first time

**Expected Flow**:
1. User selects files and taps download
2. Native Android permission dialog appears
3. User can choose "Allow" or "Deny"
4. If allowed: download proceeds with progress indicators
5. If denied: informative message with option to retry

**Test Steps**:
1. Fresh app install or clear app data
2. Login as student/teacher
3. Navigate to MaterialViewerScreen
4. Select files for download
5. Tap download button
6. Verify native permission dialog appears
7. Test both "Allow" and "Deny" responses

### Test 2: Upload Permission Request (Teachers Only)
**Scenario**: Teacher tries to upload a file

**Expected Flow**:
1. Teacher taps "رفع ملف" from FAB menu
2. Permission rationale dialog appears (if needed)
3. Native permission dialog appears
4. If allowed: file picker opens with type restrictions
5. If denied: appropriate feedback with retry option

**Test Steps**:
1. Login as teacher
2. Navigate to MaterialViewerScreen
3. Tap FAB menu → "رفع ملف"
4. Verify permission flow
5. Test file type restrictions (PDF for books, MP4 for videos)

### Test 3: Permission Permanently Denied
**Scenario**: User has permanently denied storage permission

**Expected Flow**:
1. User attempts file operation
2. App detects permanently denied status
3. Special dialog appears explaining the situation
4. "فتح الإعدادات" button navigates to app settings
5. User can manually grant permission in settings

**Test Steps**:
1. Deny permission and check "Don't ask again"
2. Try file operation again
3. Verify settings navigation dialog
4. Test manual permission grant in settings

### Test 4: Permission Rationale Dialog
**Scenario**: User denied permission once, trying again

**Expected Flow**:
1. Custom rationale dialog explains why permission is needed
2. User can choose to proceed or cancel
3. If proceed: native permission dialog appears
4. If cancel: operation stops gracefully

**Test Steps**:
1. Deny permission once (without "Don't ask again")
2. Try operation again
3. Verify rationale dialog appears
4. Test both proceed and cancel options

### Test 5: Multiple File Operations
**Scenario**: Downloading multiple files with permission handling

**Expected Flow**:
1. Permission granted once applies to all operations
2. Progress indicators for each file
3. Success/failure count in final message
4. Color-coded feedback (green=success, orange=partial, red=error)

**Test Steps**:
1. Select multiple files (5-10 items)
2. Initiate download
3. Monitor progress indicators
4. Verify final success message
5. Check downloaded files in device storage

### Test 6: Android Version Compatibility
**Scenario**: Testing on different Android versions

**Expected Behavior**:
- Android 13+: Uses specific media permissions (READ_MEDIA_*)
- Android 12 and below: Uses general storage permissions
- All versions: Proper fallback and compatibility

**Test Steps**:
1. Test on Android 13+ device
2. Test on Android 11-12 device
3. Test on Android 10 and below
4. Verify appropriate permissions are requested

## Error Scenarios

### Test 7: Network Errors During Permission Flow
**Expected**: Permission granted but network fails
**Behavior**: Clear error message, permission remains granted for retry

### Test 8: Storage Full During Download
**Expected**: Permission granted but storage insufficient
**Behavior**: Appropriate error message, partial downloads handled gracefully

### Test 9: App Backgrounded During Permission Request
**Expected**: Permission dialog dismissed when app backgrounded
**Behavior**: Graceful handling when app returns to foreground

## UI/UX Verification

### Test 10: Visual Feedback Quality
**Check**:
- ✅ Permission dialogs have clear, Arabic text
- ✅ Rationale explanations are user-friendly
- ✅ Color-coded snackbars (green/orange/red/blue)
- ✅ Progress indicators work smoothly
- ✅ Settings button in permanently denied dialog works

### Test 11: Accessibility
**Check**:
- ✅ Screen readers can read permission dialogs
- ✅ Large text support
- ✅ High contrast mode compatibility

## Performance Testing

### Test 12: Permission Check Performance
**Verify**:
- ✅ Permission status checks are fast (<100ms)
- ✅ No UI blocking during permission requests
- ✅ Smooth animations during permission flow

### Test 13: Memory Usage
**Verify**:
- ✅ No memory leaks from permission dialogs
- ✅ Proper cleanup after permission operations

## Integration Testing

### Test 14: Role-Based Permission Integration
**Verify**:
- ✅ Students only see download-related permissions
- ✅ Teachers see both upload and download permissions
- ✅ Permission flow respects user roles

### Test 15: File Type Restriction Integration
**Verify**:
- ✅ PDF sections request appropriate permissions
- ✅ Video sections request appropriate permissions
- ✅ File picker restrictions work with permissions

## Regression Testing

### Test 16: Existing Functionality
**Verify**:
- ✅ All existing features still work
- ✅ No breaking changes to UI
- ✅ Performance not degraded

## Success Criteria

### ✅ **Must Pass**:
1. Native permission dialogs appear correctly
2. All permission states handled properly
3. User can grant/deny permissions as expected
4. App settings navigation works
5. File operations work after permission granted
6. Appropriate error handling for all scenarios

### ✅ **Should Pass**:
1. Smooth user experience with clear feedback
2. No crashes or freezes during permission flow
3. Consistent behavior across Android versions
4. Good performance and responsiveness

### ✅ **Nice to Have**:
1. Excellent visual design and animations
2. Perfect accessibility support
3. Optimal memory and battery usage

## Known Issues and Workarounds

1. **Android 11 Scoped Storage**: Some file access limitations
   - **Workaround**: Use MediaStore API for better compatibility

2. **Permission Dialog Customization**: Limited customization options
   - **Workaround**: Use rationale dialogs for better explanation

3. **Background Permission Requests**: May be restricted
   - **Workaround**: Only request permissions during active user interaction

## Next Steps After Testing

1. **Performance Optimization**: Based on test results
2. **UI Polish**: Improve visual feedback based on user testing
3. **Documentation**: Update user guides with permission flow
4. **Analytics**: Track permission grant/deny rates
5. **A/B Testing**: Test different rationale messages for better conversion
