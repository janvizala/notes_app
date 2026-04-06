# demo

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Offline-First Notes App (Flutter)

## Overview

This is a simple notes app built using Flutter with an offline-first approach.  
The main goal was to make sure the app works smoothly even when there is no internet.

Users can:
- View notes instantly
- Add, like, and delete notes while offline
- Automatically sync data when internet is available again

## Features

### Local-first experience
All notes are stored in SQLite.  
When the app starts, data is loaded from the local database so the UI is fast and works offline.

### Offline support
Users can perform actions without internet:
- Add note
- Like/unlike
- Delete note

These actions are stored locally and synced later.

### Sync queue
Offline actions are saved in a queue table with:
- action type (add, like, delete)
- data (JSON)
- status (pending/done/failed)

When internet comes back, the queue is processed and synced with Firebase.

### Real-time sync
A Firestore listener is used to keep local data updated.  
Whenever data changes in Firebase, it updates the local database.

### Idempotency
Each note uses a unique timestamp-based ID.  
Firebase uses `.doc(id)` so retries do not create duplicate notes.

### Conflict handling
Used Last Write Wins strategy.  
Latest update overrides the previous one.  
This keeps things simple for a notes app.

### Retry logic
If syncing fails, the app retries once.  
This helps handle temporary network issues.

### Network awareness (Toast messages)
The app continuously checks internet connection.

- When internet is lost → shows: "No Internet Connection"  
- When internet is restored → shows: "Back Online"  

This helps the user understand what’s happening in real time.

### Pull to refresh
User can manually refresh data which:
- Processes sync queue
- Reloads local data

## Approach

- Load notes from SQLite first (fast + offline)
- Start Firebase listener when internet is available
- Store offline actions in queue
- Sync queue when connection is restored
- Keep local DB updated with latest data

## Verification

Offline Add:
- Turn off internet
- Add note → visible immediately
- Restart app → still visible
- Turn on internet → synced to Firebase

Offline Like:
- Turn off internet
- Like a note
- Turn on internet → like updated

Retry Case:
- Simulated failure
- Sync retried once
- No duplicate data created

Network Feedback:
- Internet off → toast shown
- Internet on → "Back Online" toast shown

## Tradeoffs

- Used SQLite instead of Hive for better control over queries
- Implemented simple retry instead of full backoff 
- Used Last Write Wins instead of complex merge logic

## Limitations

- No edit note feature
- Retry is basic (only once)
- No UI indicator for sync status
- No batching of sync requests

## Future Improvements

- Add edit functionality
- Show sync status in UI
- Add exponential backoff
- Add unit tests
- Improve sync performance

## Tech Stack

- Flutter
- Firebase Firestore
- SQLite (sqflite)

## Run Instructions

flutter pub get  
flutter run  

Make sure Firebase is configured properly before running.

## Final Note

This project focuses on handling real-world problems like offline usage, syncing data safely, and avoiding duplicates.  

AI was used for guidance and debugging, but the implementation was tested and refined manually.