# Avatar Image – Architecture, Changes, APIs, UI Flow

This document explains the avatar image feature end-to-end: what changed in code, which APIs are used, how UI updates propagate, data flow, and how to troubleshoot.

## Goals
- Consistent avatar rendering across the app (Top Bar, Settings, etc.).
- Real-time UI updates after upload/delete without manual refresh.
- Single source of truth for avatar path and URL building.

---

## High-level Architecture

- Backend (Laravel) stores a relative avatar path in `users.photo_profile` and provides:
  - `POST /api/profile-image/update-image` (upload)
  - `DELETE /api/profile-image/delete-image` (delete)
  - `GET /api/user` (fetch current user including `photo_profile`)
  - Public serving: `/profile-image/{filename}`

- Frontend (Flutter) persists the latest `photo_profile` path in `SharedPreferences.user.photo_profile` and builds the public image URL only at render time.
- Frontend uses an event system (`ProfileImageManager`) to broadcast avatar changes so every widget updates automatically.

---

## Files Changed (Flutter)

### 1) `lib/services/profile_service.dart`
Purpose: Single place for avatar path/URL helpers + real-time events.

Key elements:
- `String? getProfileImageUrl(String? imagePath)`
  - Accepts a relative path (e.g. `profile-photos/profile_123_...jpg`) or full URL.
  - Returns a proper URL for image rendering.
- `Future<String?> getCurrentProfileImage()`
  - Reads `photo_profile` from `SharedPreferences.user`.
- `Future<void> updateProfileImage(String? imagePath)`
  - Writes new `photo_profile` to `SharedPreferences` and broadcasts a change event to listeners.
- `Future<void> clearProfileImage()`
  - Clears `photo_profile` and broadcasts a delete event.
- `ProfileImageListenerMixin`
  - Provides `currentProfileImage` and `initProfileImageListener()`.
  - `onProfileImageChanged(ProfileImageEvent event)` is a hook to respond to changes.

Why: Centralizes logic and provides a pub/sub mechanism so Top Bar and any other avatar widgets update immediately after upload/delete.

---

### 2) `lib/services/user_service.dart`
Purpose: API calls and local state sync for user and avatar.

Key items related to avatar:
- `static String getProfileImageUrl(String? imagePath)`
  - Builds public image URL using `/profile-image/{filename}` from a `photo_profile` value.
- `static Future<Map<String, dynamic>> updateProfileImage(dynamic imageData)`
  - Uploads avatar to `POST /api/profile-image/update-image`.
  - Web: `Uint8List` image; Native: `File` image.
  - On success: updates `SharedPreferences.user.photo_profile` and calls `ProfileImageManager().updateProfileImage(...)` so all widgets refresh.
- `static Future<Map<String, dynamic>> deleteProfileImage()`
  - Calls `DELETE /api/profile-image/delete-image`.
  - On success: sets `photo_profile = null` in `SharedPreferences` and calls `ProfileImageManager().clearProfileImage()`.

Why: Keeps server and local cache aligned and triggers UI updates.

---

### 3) `lib/widgets/profile_widget.dart`
Purpose: Render a circular avatar image with loading and fallback initials.

Highlights:
- Uses `ProfileImageListenerMixin` to receive new `currentProfileImage`.
- Builds the final URL via `ProfileImageManager().getProfileImageUrl(currentProfileImage)`.
- Uses `CachedNetworkImage` for image + `placeholder` loader.
- Falls back to initials text if no image or load error.

Why: Unified avatar widget that reacts to global avatar changes, used by Top Bar and Settings.

---

### 4) `lib/widgets/top_nav_bar.dart`
Purpose: Show avatar consistently in the top navigation bar.

Highlights:
- Uses `ProfileImageBuilder.topNavBar(radius: ..., imagePath: currentProfileImage, ...)`.
- Listens for avatar changes using `ProfileImageListenerMixin`.
- Reads initial data from `SharedPreferences` as a fallback.

Why: Ensures Top Bar avatar updates in real-time after upload/delete elsewhere.

---

### 5) `lib/screen/dashboard/account_and_setting/account_and_setting.dart`
Purpose: Screen to edit profile info and update/delete avatar.

Key flow:
- Load user: `UserService.getCurrentUser()` → set controllers and `_imageUrl` via `UserService.getProfileImageUrl(photo_profile)`.
- Pick image:
  - Gallery: `_pickImageFromGallery()`
  - Camera: `_takePhotoWithCamera()` (with permission handling)
- Upload:
  - `_updateProfileImage()` calls `UserService.updateProfileImage(_selectedImage)`.
  - On success: sets `_imageUrl`, clears `_selectedImage`, calls `updateProfileImage(newImagePath)` to propagate to listeners, and reloads user.
- Delete:
  - `_deleteProfileImage()` calls `UserService.deleteProfileImage()`.
  - On success: sets `_imageUrl = null`, calls `updateProfileImage(null)`, and reloads user.
- Render avatar:
  - `ProfileImageBuilder.accountSettings(imagePath: currentProfileImage, fallbackInitials: _getAvatarCircle(), onTap: _showImagePickerModal)`.
  - Shows a progress overlay when saving.

Why: Provides the UI to manage avatar and coordinates global updates.

---

## Backend APIs (Laravel)

Controller: `App\Http\Controllers\api\ProfileImageController`

1) Upload avatar
- Method: `POST /api/profile-image/update-image`
- Body: `photo_profile` (image: jpeg/png/jpg/gif, max 2MB)
- Behavior:
  - Deletes old image if exists.
  - Stores new image in `storage/app/public/profile-photos`.
  - Updates `users.photo_profile` with stored relative path.
  - Returns `success`, `message`, and updated user payload (often with relationships).

2) Delete avatar
- Method: `DELETE /api/profile-image/delete-image`
- Behavior:
  - Deletes `users.photo_profile` and the file in `public` storage if present.
  - Returns `success`, `message`, and updated user payload.

3) Get current user
- Method: `GET /api/user`
- Behavior: Returns authenticated user, including `photo_profile`.

4) Public file serving
- Route: `GET /profile-image/{filename}`
- Purpose: Serve images publicly; Flutter uses this to display images.

---

## Data Flow

1) Initial load
- App → `GET /api/user` → receive `photo_profile` (relative path)
- Flutter stores it in `SharedPreferences.user.photo_profile`
- Widgets build URL using `getProfileImageUrl(photo_profile)` and render via `CachedNetworkImage`.

2) Upload
- Flutter sends `POST /api/profile-image/update-image` with image bytes.
- On success:
  - Update `SharedPreferences.user.photo_profile`.
  - Call `ProfileImageManager.updateProfileImage(newPath)`.
  - All widgets with `ProfileImageListenerMixin` receive the event and re-render.

3) Delete
- Flutter sends `DELETE /api/profile-image/delete-image`.
- On success:
  - Set `SharedPreferences.user.photo_profile = null`.
  - Call `ProfileImageManager.clearProfileImage()`.
  - All widgets fall back to initials.

---

## Common Pitfalls and Fixes

- Pitfall: Storing a full URL in `SharedPreferences` then rebuilding a URL again → invalid URLs.
  - Fix: Only store the relative path from backend (`photo_profile`). Build the full URL only at render via `getProfileImageUrl()`.

- Pitfall: Top Bar not updating after upload.
  - Fix: Broadcast via `ProfileImageManager.updateProfileImage(...)` and ensure Top Bar uses `ProfileImageListenerMixin` and `imagePath: currentProfileImage`.

- Pitfall: Settings page updates, but other screens don’t.
  - Fix: Use the mixin in all avatar consumers or pass `imagePath: currentProfileImage` via `ProfileImageBuilder`.

- Pitfall: No visual feedback during upload.
  - Fix: Use a local `_isSaving` state to overlay a progress indicator and disable actions.

---

## Minimal Checklist (Frontend)

- [ ] All avatar renders use `ProfileImageBuilder.*(imagePath: currentProfileImage)`.
- [ ] `profile_service.dart` present and imported with lower_snake_case name.
- [ ] `UserService.updateProfileImage()` and `deleteProfileImage()` update `SharedPreferences.user.photo_profile`.
- [ ] After upload/delete, call `ProfileImageManager.updateProfileImage(...)` or `.clearProfileImage()`.
- [ ] Widgets that must auto-refresh mix in `ProfileImageListenerMixin` and call `initProfileImageListener()`.

---

## Minimal Checklist (Backend)

- [ ] `POST /api/profile-image/update-image` validates and stores image to `public` disk.
- [ ] Deletes old image (optional, recommended).
- [ ] Returns updated user including `photo_profile` relative path.
- [ ] `DELETE /api/profile-image/delete-image` clears `photo_profile` and removes the file.
- [ ] Public route `/profile-image/{filename}` serves images.

---

## Example Snippets

Build URL in Flutter from a saved relative path:
```dart
final url = ProfileImageManager().getProfileImageUrl(photoProfilePath);
```

Update avatar after successful upload:
```dart
await ProfileImageManager().updateProfileImage(newPhotoPath);
```

Delete avatar and notify listeners:
```dart
await ProfileImageManager().clearProfileImage();
```

Render avatar in Top Bar:
```dart
ProfileImageBuilder.topNavBar(
  radius: 22,
  imagePath: currentProfileImage, // provided by mixin
  fallbackInitials: 'AB',
)
```

---

## Troubleshooting

- Avatar not updating:
  - Ensure `updateProfileImage(newPath)` (or `clearProfileImage()`) is called after a successful API call.
  - Ensure widgets use `ProfileImageListenerMixin` and call `initProfileImageListener()`.
  - Confirm `SharedPreferences.user.photo_profile` has the correct relative path (not a full URL).

- Image 404:
  - Verify `filename` extraction is correct.
  - Check that the file exists under `storage/app/public/profile-photos` and is linked via `php artisan storage:link`.

- Wrong URL:
  - Inspect the final built URL in Flutter logs.
  - Ensure `Api.baseUrl` without `/api` is used for the public route when building the URL.

---

## What Was Fixed vs. Previous Issues

- Centralized URL and event logic in `profile_service.dart` → no duplication/incorrect URL building.
- Real-time updates via event broadcast → Top Bar and other widgets now react instantly.
- Consistent use of relative `photo_profile` path in storage → avoids malformed URLs.
- Upload/delete flows update both server and local cache → prevents stale UI.

---

## Maintenance Tips
- Keep `profile_service.dart` as the single source for avatar URL building and change events.
- Any place that changes avatar must both update the backend and notify `ProfileImageManager`.
- Prefer using `ProfileImageBuilder` variants for UI consistency and future enhancements.
