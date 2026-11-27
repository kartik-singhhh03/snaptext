# SnapText — Manual Phase 4A Document Verification

Local SQLite persistence only. No cloud, no uploads.

Mark each item only after performing it on a real Android device.

| # | Test | Expected | Pass? | Notes |
|---|------|----------|-------|-------|
| 1 | Extract English text | Editor shows recognized text | ☐ | |
| 2 | Save Document | Success snackbar; no success before write completes | ☐ | |
| 3 | Close application | App exits cleanly | ☐ | |
| 4 | Reopen application | App launches | ☐ | |
| 5 | History shows document | Title, preview, page count, script, dates | ☐ | |
| 6 | Edit document | Unsaved indicator appears | ☐ | |
| 7 | Save Changes | Updates persist | ☐ | |
| 8 | Reopen and verify edits | Edited text restored | ☐ | |
| 9 | Rename document | Title updates in editor and history | ☐ | |
| 10 | Search by title | Matching docs listed | ☐ | |
| 11 | Search by content | Matching docs listed | ☐ | |
| 12 | Save Hindi OCR document | Devanagari Unicode preserved after reopen | ☐ | Android |
| 13 | Save multi-image document | One document, multiple pages | ☐ | |
| 14 | Verify page ordering | Page order matches selection order | ☐ | |
| 15 | Delete a document | Removed from history | ☐ | |
| 16 | Owned images deleted | `SnapText/documents/{id}/` removed | ☐ | |
| 17 | Selection images remain | `SnapText/selected_images/` untouched | ☐ | |
| 18 | Missing image keeps text | Delete owned image file; reopen — text still shown | ☐ | |

## Sign-off

| Item | Value |
|------|-------|
| Device / OS | |
| Build | |
| Tester | |
| Date | |
| Result | ☐ Critical path passed |
