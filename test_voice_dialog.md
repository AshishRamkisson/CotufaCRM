# Voice Recording Dialog Test Scenarios

## Test 1: Empty Transcription (Your Case)
**Steps:**
1. Tap "Record Voice Note"
2. Record audio (speak something)
3. Stop recording
4. Dialog should appear with:
   ✅ Orange warning: "Speech-to-text is not available"
   ✅ Empty text field with hint: "Type your voice note transcription here..."
   ✅ Button shows: "Save Without Text"

**Actions to Test:**
- Type something → Button should change to "Confirm" ✅
- Delete text → Button should change back to "Save Without Text" ✅
- Click "Save Without Text" → Should save voice note without transcription ✅
- Click "Discard Recording" → Should remove voice note entirely ✅
- Click "Cancel" → Should return to form with voice note still attached ✅

## Test 2: With Transcription
**Steps:**
1. If speech-to-text works and provides text
2. Dialog shows transcribed text
3. Button shows "Confirm"
4. Can edit and save

## Test 3: Web Platform
**Steps:**
1. Open web version
2. Try to record
3. Should show orange snackbar: "Voice recording is only available on Android"

