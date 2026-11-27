export type SimplePage = {
  slug: string;
  title: string;
  description: string;
  heading: string;
  paragraphs: string[];
  bullets?: string[];
};

export const featurePages: SimplePage[] = [
  {
    slug: 'document-scanner',
    title: 'Document scanner',
    description: 'Capture pages with SnapText Document Scanner or camera import on Android.',
    heading: 'Document capture that stays on your phone',
    paragraphs: [
      'SnapText helps you capture printed pages using Google ML Kit Document Scanner when Google Play services support is available, with system camera and gallery import as practical alternatives.',
      'Rotate pages, organise multi-page documents, and keep files in app-private storage for History and export.',
    ],
    bullets: [
      'Document Scanner when available',
      'Gallery import for existing photos',
      'Local storage — no SnapText cloud document server',
    ],
  },
  {
    slug: 'image-to-text',
    title: 'Image to text',
    description: 'Convert document photos to editable text with on-device OCR in SnapText.',
    heading: 'From photo to editable text',
    paragraphs: [
      'SnapText uses on-device Google ML Kit OCR to extract printed text from page images. Review and edit before you export or share.',
      'OCR can make mistakes. Handwriting is not guaranteed. Complex layouts may need correction.',
    ],
  },
  {
    slug: 'hindi-ocr',
    title: 'Hindi OCR',
    description: 'English and Hindi/Devanagari printed text recognition on supported Android devices.',
    heading: 'English and Hindi on supported Android devices',
    paragraphs: [
      'SnapText can recognise printed Latin (English) text and printed Devanagari (Hindi) text using Google ML Kit models on supported configurations.',
      'Auto mode helps with mixed-script pages. Always verify critical fields before sharing.',
    ],
  },
  {
    slug: 'pdf-export',
    title: 'PDF export',
    description: 'Export Text PDF or Scanned PDF from SnapText documents.',
    heading: 'Text PDF or Scanned PDF — choose deliberately',
    paragraphs: [
      'Text PDF aims for selectable text. Scanned PDF preserves the visual appearance of page images.',
      'Hindi Text PDF rendering has known shaping limitations. Prefer Scanned PDF when visual fidelity matters most.',
    ],
  },
  {
    slug: 'document-verification',
    title: 'Document verification',
    description: 'SnapText Verify helps you review OCR results against the original page.',
    heading: 'SnapText Verify',
    paragraphs: [
      'Verification tools help you compare extracted text with the source image so mistakes are easier to catch before export.',
      'Form Mode offers assisted form-field identification using heuristics — helpful, not perfect.',
    ],
  },
];

export const guidePages: SimplePage[] = [
  {
    slug: 'extract-text-from-photo',
    title: 'How to extract text from a photo',
    description: 'Practical steps to turn a document photo into editable text with SnapText.',
    heading: 'How to extract text from a photo',
    paragraphs: [
      'Open SnapText on Android, import a clear photo of a printed page, and run OCR. Prefer even lighting and a flat page.',
      'Review the text in the editor. Fix names, amounts, and dates before sharing.',
    ],
  },
  {
    slug: 'scan-multiple-pages-pdf',
    title: 'How to scan multiple pages into a PDF',
    description: 'Capture several pages in SnapText and export a Text PDF or Scanned PDF.',
    heading: 'How to scan multiple pages into a PDF',
    paragraphs: [
      'Capture or import each page in order. Rotate any upside-down pages before export.',
      'Choose Text PDF for selectable text or Scanned PDF for a visual replica of the pages.',
    ],
  },
  {
    slug: 'verify-ocr-before-sharing',
    title: 'How to verify OCR mistakes before sharing',
    description: 'Use SnapText Verify and the editor to catch OCR errors before you export.',
    heading: 'How to verify OCR mistakes before sharing',
    paragraphs: [
      'After extraction, open Verify to compare text with the original page image.',
      'Pay special attention to numbers, names, and form fields. OCR is assistive — you remain responsible for the final text.',
    ],
  },
  {
    slug: 'scan-english-hindi',
    title: 'How to scan English and Hindi documents',
    description: 'Tips for English, Hindi, and mixed-script pages in SnapText.',
    heading: 'How to scan English and Hindi documents',
    paragraphs: [
      'Use English (Latin), Hindi (Devanagari), or Auto depending on the page. Mixed pages often work best in Auto on supported devices.',
      'If Hindi Text PDF looks imperfect, export Scanned PDF for visual fidelity.',
    ],
  },
  {
    slug: 'text-pdf-vs-scanned-pdf',
    title: 'Text PDF versus Scanned PDF',
    description: 'When to choose selectable Text PDF or appearance-preserving Scanned PDF in SnapText.',
    heading: 'Text PDF versus Scanned PDF',
    paragraphs: [
      'Text PDF is for selectable/searchable-style text exports from recognised content.',
      'Scanned PDF keeps the look of the original page images. Use it when layout fidelity matters more than text selection.',
    ],
  },
];
