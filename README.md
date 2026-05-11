# Mood Journal — iOS App

A personal iPhone diary app. Speak or type your thoughts, let AI (Claude) turn them into a polished diary entry, attach photos, and save — one entry per day.

---

## What the App Looks Like

```
┌─────────────────────────┐
│  Mood Journal    ⚙  ✏️  │   ← Home: calendar screen
│                          │
│  ◀  May 2026  ▶          │
│  Sun Mon Tue Wed Thu ... │
│   •   •        •    ...  │   ← dot under days with entries
│  [11] 12  13  14  15 ... │   ← today is highlighted
│                          │
└─────────────────────────┘
           ↓ tap today or ✏️
┌─────────────────────────┐
│  ✕  May 11, 2026   Save │   ← Entry editor
│                          │
│  What's on your mind?    │
│  ┌──────────────────┐   │
│  │ Type here...     │   │   ← text input
│  └──────────────────┘   │
│                          │
│  🎤  Record Voice        │   ← tap to speak
│                          │
│  [ Generate Entry ]      │   ← sends to Claude AI
│                          │
│  ─── Your Diary Entry ── │
│  ┌──────────────────┐   │
│  │ Today was a long │   │   ← editable AI output
│  │ day, but...      │   │
│  └──────────────────┘   │
│                          │
│  📷 Attach Photos        │
│  [photo] [photo]         │
└─────────────────────────┘
           ↓ tap a past date
┌─────────────────────────┐
│  Done  May 10, 2026 Edit │   ← Read-only view
│                          │
│  Today I finally found   │
│  time to sit quietly...  │
│                          │
│  [photo]                 │
└─────────────────────────┘
```

---

## Setup on Your Mac — Step by Step

### Step 1: Install Prerequisites

Open **Terminal** on your Mac (search "Terminal" in Spotlight).

**Install Homebrew** (a free package manager — skip if already installed):
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

**Install xcodegen** (turns our project config into an Xcode project):
```bash
brew install xcodegen
```

**Install Xcode** from the Mac App Store if you haven't already (it's free, ~7 GB download).

---

### Step 2: Get the Code

In Terminal:
```bash
cd ~/Desktop
git clone https://github.com/pangfan1995-coder/mood-journal.git
cd mood-journal
```

---

### Step 3: Generate the Xcode Project

Still in Terminal, inside the `mood-journal` folder:
```bash
xcodegen generate
```

You should see: `✓ Generated: MoodJournal.xcodeproj`

---

### Step 4: Open in Xcode

```bash
open MoodJournal.xcodeproj
```

---

### Step 5: Set Your Development Team

This is required to run the app (even on the Simulator).

1. In Xcode, click **MoodJournal** in the left sidebar (the blue icon at the very top).
2. Click the **MoodJournal** target in the middle panel.
3. Click the **Signing & Capabilities** tab.
4. Under **Team**, select your Apple ID from the dropdown.
   - If no Apple ID is listed: go to **Xcode → Settings → Accounts** and add your Apple ID (free account is fine).

---

### Step 6: Run the App

- **On the Simulator** (no iPhone needed): At the top of Xcode, select a simulator like "iPhone 16" from the device dropdown, then press the ▶ Play button.
- **On your iPhone**: Connect your iPhone with a USB cable, select it from the device dropdown, press ▶.
  - First time: your iPhone will ask you to trust the computer — tap Trust.

---

### Step 7: Add Your Anthropic API Key

When the app launches for the first time, it will open the **Settings** screen automatically.

1. Go to **console.anthropic.com**, sign in, and create an API key.
2. Copy the key (it starts with `sk-ant-`).
3. Paste it into the Settings screen in the app and tap **Save**.

Your key is stored securely on-device (iOS Keychain) and never sent anywhere except directly to Anthropic's servers when generating an entry.

---

## How to Use the App

1. **Tap the pencil icon** (top right) or tap today's date on the calendar.
2. **Type** what's on your mind, or tap **Record Voice** to speak.
   - You can do both: type a bit, record more, type again.
3. Tap **Generate Entry** — Claude will write a polished 200–300 word diary entry.
4. **Edit** the generated text if you want to change anything.
5. Tap **Attach Photos** to add photos from your library.
6. Tap **Save**.

To read a past entry, tap that day on the calendar. Tap **Edit** to update it.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| "No API key" error when generating | Open Settings (top-left gear icon) and save your Anthropic API key |
| Voice recording doesn't work | Go to iPhone Settings → Privacy → Microphone/Speech Recognition and enable Mood Journal |
| App won't run on iPhone | Make sure your Development Team is set in Xcode Signing & Capabilities |
| Build errors after cloning | Make sure you ran `xcodegen generate` before opening Xcode |
