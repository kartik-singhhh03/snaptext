# Synthetic OCR fixtures (safe for Git)

These fixtures are **synthetic** and contain no personal data.

Private/consented real documents belong under `tools/ocr_eval/private_samples/`
(gitignored). Never commit IDs, signatures, phone numbers, or student records.

Each sample folder should contain:

- `image.png` — source image
- `truth.txt` — ground-truth transcription (UTF-8)
- `meta.json` — category metadata

Example `meta.json`:

```json
{
  "id": "synth_en_print_01",
  "script": "printed_english",
  "layout": "paragraph",
  "handwriting": false,
  "fields": {}
}
```
