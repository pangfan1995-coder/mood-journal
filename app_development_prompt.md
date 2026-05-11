# Software Development Prompt: iPhone Diary App

## Overview

Build an iPhone diary app that lets users capture daily thoughts via voice or text, then uses an LLM to transform those raw inputs into a polished diary entry. The user can then edit the generated text and attach photos before saving.

---

## Core Features

### Entry Creation

- One entry per calendar day. If an entry exists for today, opening the app shows it for editing rather than starting a new one.
- Two input modes:
  - **Voice**: User taps a record button, speaks freely, and the app transcribes the audio using the device's built-in speech recognition (Apple Speech framework). The raw transcript is then sent to an LLM.
  - **Text**: User types directly into a text field.
- Both modes can be combined: the user may type additional context before or after recording.
- A "Generate Entry" button sends the combined input to an LLM, which returns a polished diary entry of approximately 200–300 words in first-person prose.

### Entry Editing & Finalization

- The LLM-generated text is displayed in an editable text field. The user can freely modify it.
- The user can attach one or more photos from the device's photo library or camera.
- A "Save Entry" button finalizes and persists the entry locally.

### Entry Browsing

- Home screen shows a calendar view. Days with a saved entry are visually marked.
- Tapping a date opens that day's entry in read mode, with an option to edit.

### Storage

- All data is stored locally on-device (Core Data or SQLite). No user account or login is required.
- Optional iCloud backup via the device's native iCloud Documents or CloudKit integration, which the user can enable/disable in iOS Settings. This is an enhancement — the app must be fully functional without it.

---

## LLM Integration

- The app calls an external LLM API (recommend Claude via Anthropic API or GPT-4o via OpenAI API) to generate the diary entry from the user's raw input.
- The API key is stored securely (iOS Keychain). On first launch, the user enters their own API key in a settings screen.
- The LLM prompt should instruct the model to: write in first person, maintain the user's emotional tone, keep the output between 200–300 words, and not add information that was not implied by the input.

---

## Technical Requirements

- **Platform**: iOS, targeting iPhone (iOS 16+).
- **Language/Framework**: Recommend SwiftUI with Swift for native performance and best Apple ecosystem integration (speech recognition, photo library, iCloud). React Native or Flutter are acceptable alternatives if cross-platform support may be needed later.
- **Speech-to-text**: Apple's `Speech` framework (`SFSpeechRecognizer`) for on-device transcription.
- **Photo access**: `PhotosUI` (`PHPickerViewController`) and `AVFoundation` for camera capture.
- **Persistence**: Core Data (preferred for iOS) or SQLite via GRDB. Photos stored as files in the app's local documents directory, with file paths referenced in the database.
- **Networking**: URLSession (or Alamofire) for LLM API calls. Handle errors gracefully (no network, API quota exceeded, empty response).

---

## Data Model (minimum)

| Entity  | Fields |
|---------|--------|
| `Entry` | `id`, `date` (unique per day), `rawInput`, `generatedText`, `userEditedText`, `createdAt`, `updatedAt` |
| `Photo` | `id`, `entryId` (FK), `localFilePath`, `takenAt` |

---

## Out of Scope (explicitly excluded)

- Social sharing or any network features beyond LLM API calls
- Mood tagging, search, or analytics
- Notifications or reminders
- Multiple entries per day
- User authentication or server-side storage

---

## Success Criteria

1. A user can open the app, dictate or type a note, tap "Generate", receive a 200–300 word diary entry, edit it, attach a photo, and save — all within one screen flow.
2. The calendar home screen correctly marks days with entries and navigates to them on tap.
3. Entries persist after the app is killed and relaunched.
4. The app functions fully offline (except the LLM generation step, which requires internet and shows a clear error if unavailable).