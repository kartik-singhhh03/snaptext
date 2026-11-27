# SDK data inventory (Phase 7A)

Confirm each row against the vendor’s current disclosure before Data Safety submission.

| SDK / component | Purpose | Network? | Doc images / OCR text sent by SnapText? | Notes |
|-----------------|---------|----------|------------------------------------------|-------|
| Google ML Kit Text Recognition | On-device OCR | Possibly for model delivery | No | Latin + Devanagari packaging |
| Google ML Kit Document Scanner | Capture UI | Play services / models possible | No | First-use download possible |
| image_picker / system picker | Capture & import | No (local) | N/A | User-initiated |
| sqflite / path_provider | Local persistence | No | Stored locally | allowBackup=false |
| share_plus | Share exports | Via destination app | Only if user shares | |
| google_mobile_ads + UMP | Home ad + consent | Yes when ads enabled | No | Test IDs in debug |
| purchases_flutter (RevenueCat) | Subscriptions | Yes for validation | No | Public SDK key only |
| url_launcher | Open Play manage / policies | Yes | No | |
| webview_flutter (ads transitive) | Ad rendering | Yes with ads | No | |

## Permissions observed (merged debug)

INTERNET, ACCESS_NETWORK_STATE, AD_ID / AdServices-related, WAKE_LOCK, plus app-specific flows for camera/photos via modern pickers — re-check merged **release** manifest before shipping.
