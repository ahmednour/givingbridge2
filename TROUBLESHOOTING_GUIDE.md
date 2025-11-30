# Troubleshooting Guide

## Current Issues and Solutions

### 1. Missing `csrf-csrf` Module Error ✅ RESOLVED

**Error Message:**
```
Error: Cannot find module 'csrf-csrf'
```

**Status:** ✅ **RESOLVED** - Server is now running successfully

**Cause:** The Docker container's node_modules were out of sync with package.json.

**Solution Applied:**
The container was restarted and dependencies were reinstalled automatically.

---

### 2. File Upload Validation Error

**Error Message:**
```
File rejected: Invalid MIME type
mimetype: 'application/octet-stream'
extension: ''
```

**Cause:** The Flutter app is sending files without proper extension or MIME type.

**Backend Fix Applied:**
- Enhanced validation with clearer error messages
- Better handling of files without extensions

**Frontend Fix Needed:**

The issue is in `frontend/lib/services/api_service.dart` around line 1100 in the `uploadImage` method.

**Problem:** When creating the `XFile` object, the filename is a UUID without extension (e.g., `b8922729-0716-40c9-805c-2e55ffa1fb77`), causing:
- No file extension detected
- MIME type defaults to `application/octet-stream`

**Solution:** Ensure the `XFile` is created with a proper filename that includes the extension.

Find where `XFile` is created (likely in image picker or upload widget) and ensure it has a proper filename:

```dart
// Bad - UUID without extension
final xFile = XFile(file.path); // Results in UUID filename

// Good - Preserve or add extension
final xFile = XFile(
  file.path,
  name: 'image_${DateTime.now().millisecondsSinceEpoch}.jpg', // Add extension
  mimeType: 'image/jpeg', // Explicitly set MIME type
);
```

Or when calling `uploadImage`, ensure the XFile has proper metadata:

```dart
// Before uploading, ensure XFile has extension
final properXFile = XFile(
  xFile.path,
  name: xFile.name.contains('.') 
    ? xFile.name 
    : '${xFile.name}.jpg', // Add .jpg if no extension
  mimeType: xFile.mimeType ?? 'image/jpeg',
);

await ApiService.uploadImage(properXFile);
```

---

## Quick Health Check

After applying fixes, verify the backend is working:

```bash
# Check if backend is running
curl http://localhost:3000/health

# Check logs
docker-compose logs backend --tail=50

# Check if all services are up
docker-compose ps
```

---

## Common Commands

```bash
# View real-time logs
docker-compose logs -f backend

# Restart backend only
docker-compose restart backend

# Rebuild and restart everything
docker-compose down && docker-compose up -d --build

# Check running containers
docker-compose ps

# Access backend shell
docker-compose exec backend sh
```
