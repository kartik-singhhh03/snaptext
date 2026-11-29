export type SimplePage = {
  slug: string;
  title: string;
  description: string;
  heading: string;
  paragraphs: string[];
  bullets?: string[];
  relatedLinks?: Array<{ href: string; label: string }>;
  faqs?: Array<{ question: string; answer: string }>;
  reviewedOn?: string;
  audience?: string;
  intent?: string;
};

export const featurePages: SimplePage[] = [
  {
    slug: 'document-scanner',
    title: 'Document scanner',
    description:
      'Capture pages with SnapText Document Scanner or camera import on Android.',
    heading: 'Document capture that stays on your phone',
    reviewedOn: '2026-11-20',
    paragraphs: [
      'SnapText helps you capture printed pages using Google ML Kit Document Scanner when Google Play services support is available, with system camera and gallery import as practical alternatives.',
      'Rotate pages, organise multi-page documents, and keep files in app-private storage for History and export.',
    ],
    bullets: [
      'Document Scanner when available',
      'Gallery import for existing photos',
      'Local storage — no SnapText cloud document server',
    ],
    relatedLinks: [
      { href: '/pdf-tools/', label: 'Explore PDF tools' },
      { href: '/guides/combine-photos-into-a4-assignment-pdf/', label: 'Photos to assignment PDF guide' },
    ],
  },
  {
    slug: 'image-to-text',
    title: 'Image to text',
    description:
      'Convert document photos to editable text with on-device OCR in SnapText.',
    heading: 'From photo to editable text',
    reviewedOn: '2026-11-20',
    paragraphs: [
      'SnapText uses on-device Google ML Kit OCR to extract printed text from page images. Review and edit before you export or share.',
      'OCR can make mistakes. Handwriting is not guaranteed. Complex layouts may need correction.',
    ],
    relatedLinks: [
      { href: '/text-tools/', label: 'Explore text tools' },
      { href: '/guides/extract-clean-text-from-a-scanned-pdf/', label: 'Extract and clean text from a scanned PDF' },
    ],
  },
  {
    slug: 'hindi-ocr',
    title: 'Hindi OCR',
    description:
      'English and Hindi/Devanagari printed text recognition on supported Android devices.',
    heading: 'English and Hindi on supported Android devices',
    reviewedOn: '2026-11-20',
    paragraphs: [
      'SnapText can recognise printed Latin (English) text and printed Devanagari (Hindi) text using Google ML Kit models on supported configurations.',
      'Auto mode helps with mixed-script pages. Always verify critical fields before sharing.',
    ],
    relatedLinks: [
      { href: '/guides/scan-english-hindi/', label: 'English and Hindi scanning tips' },
      { href: '/text-tools/', label: 'Explore text tools' },
    ],
  },
  {
    slug: 'pdf-export',
    title: 'PDF export',
    description: 'Export Text PDF or Scanned PDF from SnapText documents.',
    heading: 'Text PDF or Scanned PDF — choose deliberately',
    reviewedOn: '2026-11-20',
    paragraphs: [
      'Text PDF aims for selectable text. Scanned PDF preserves the visual appearance of page images.',
      'Hindi Text PDF rendering has known shaping limitations. Prefer Scanned PDF when visual fidelity matters most.',
    ],
    relatedLinks: [
      { href: '/guides/text-pdf-vs-scanned-pdf/', label: 'Text PDF versus Scanned PDF' },
      { href: '/pdf-tools/', label: 'Explore PDF tools' },
    ],
  },
  {
    slug: 'document-verification',
    title: 'Document verification',
    description:
      'SnapText Verify helps you review OCR results against the original page.',
    heading: 'SnapText Verify',
    reviewedOn: '2026-11-20',
    paragraphs: [
      'Verification tools help you compare extracted text with the source image so mistakes are easier to catch before export.',
      'Form Mode offers assisted form-field identification using heuristics — helpful, not perfect.',
    ],
    relatedLinks: [
      { href: '/guides/verify-ocr-before-sharing/', label: 'Verify OCR before sharing' },
      { href: '/text-tools/', label: 'Explore text tools' },
    ],
  },
];

export const guidePages: SimplePage[] = [
  {
    slug: 'compress-pdf-under-500-kb-android',
    title: 'How to compress a PDF under 500 KB on Android',
    description:
      'Practical Android steps for compressing a PDF toward a 500 KB upload limit using SnapText, with honest size limits and trade-offs.',
    heading: 'How to compress a PDF under 500 KB on Android',
    audience: 'Students, applicants, freelancers',
    intent: 'compress PDF Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Many college, exam, and job portals ask for a PDF under 500 KB. SnapText can help you reduce image-heavy PDFs on Android with compression controls and honest size reporting.',
      'Start from a clean source. If your PDF is made from high-resolution photos, the best results usually come from reducing DPI and image quality carefully rather than hoping one generic compress button can hit every exact target.',
      'Open SnapText, go to the PDF workspace, and choose Compress PDF. Import the file, set a target size attempt when available, review DPI and quality options, then inspect the resulting file size before you upload.',
      'If the output is still above the limit, try a lower quality setting, remove unnecessary pages, or rebuild the PDF from resized photos. Exact 500 KB results are best-effort and depend on the original content.',
    ],
    bullets: [
      'Use Compress PDF in the PDF workspace',
      'Review the reported output size before uploading',
      'Lower DPI or quality if the portal still rejects the file',
      'Prefer rebuilding from resized photos when the source is extremely image-heavy',
    ],
    faqs: [
      {
        question: 'Can every PDF reach exactly 500 KB?',
        answer:
          'No. SnapText aims for a useful reduction with honest reporting. Exact targets are not guaranteed for every file.',
      },
      {
        question: 'Will compression keep searchable text?',
        answer:
          'Not always. Raster compression can remove searchable text layers. Keep a copy of the original if you need selectable text later.',
      },
    ],
    relatedLinks: [
      { href: '/pdf-tools/', label: 'PDF tools overview' },
      { href: '/guides/organize-certificates-into-one-pdf/', label: 'Organize certificates into one PDF' },
    ],
  },
  {
    slug: 'combine-photos-into-a4-assignment-pdf',
    title: 'How to combine multiple photos into an A4 assignment PDF',
    description:
      'Turn photographed assignment pages into one A4 PDF on Android with SnapText Images to PDF and page organization.',
    heading: 'How to combine multiple photos into an A4 assignment PDF',
    audience: 'Students',
    intent: 'images to PDF Android assignment',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'If your assignment is a stack of phone photos, the usual goal is one clean multi-page PDF that looks like an A4 document and keeps pages in the right order.',
      'In SnapText, import the photos, crop or rotate pages that need cleanup, then use Images to PDF with an A4 layout. Preview the draft before sharing so crooked pages or missing photos are caught early.',
      'For longer submissions, organize the pages first, then compress only if the portal has a file-size limit. Compression after page cleanup usually works better than compressing a messy source file.',
    ],
    bullets: [
      'Import photos in page order',
      'Crop and rotate before PDF creation',
      'Choose A4 when the portal expects standard paper size',
      'Preview, then compress only if needed',
    ],
    faqs: [
      {
        question: 'Should I compress first or build the PDF first?',
        answer:
          'Usually build the PDF after page cleanup, then compress if the upload limit still requires it.',
      },
    ],
    relatedLinks: [
      { href: '/student-tools/', label: 'Student tools overview' },
      { href: '/guides/add-cover-pages-and-page-numbers-to-assignment-pdf/', label: 'Add cover pages and page numbers' },
    ],
  },
  {
    slug: 'add-cover-pages-and-page-numbers-to-assignment-pdf',
    title: 'How to add cover pages and page numbers to an assignment PDF',
    description:
      'Prepare assignment PDFs with cover pages and page numbers using SnapText document workflows on Android.',
    heading: 'How to add cover pages and page numbers to an assignment PDF',
    audience: 'Students',
    intent: 'assignment PDF cover page numbers Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Many course submissions expect more than a raw photo dump. A cover page and page numbers make the file easier to review and look more complete.',
      'In SnapText, start with your ordered pages or images, convert them into a PDF if needed, then use the available assignment packaging or page-organization controls to add a cover and numbering where supported.',
      'Always recheck the final preview. Confirm page order, cover text, and whether compression is still required for the upload portal.',
    ],
    bullets: [
      'Keep pages ordered before packaging',
      'Add a cover page when the workflow supports it',
      'Number pages after the final order is set',
      'Recheck the export before submitting',
    ],
    relatedLinks: [
      { href: '/student-tools/', label: 'Student tools overview' },
      { href: '/pdf-tools/', label: 'PDF tools overview' },
    ],
  },
  {
    slug: 'prepare-photo-and-signature-for-online-application',
    title: 'How to prepare a photograph and signature for an online application',
    description:
      'Resize a photo and signature for common online form requirements using SnapText image tools on Android.',
    heading: 'How to prepare a photograph and signature for an online application',
    audience: 'Job applicants and students',
    intent: 'resize photo signature online application Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Online forms often ask for a photograph and signature with custom pixel sizes, formats, and maximum file sizes. SnapText can help prepare both assets on Android before you upload.',
      'Use the Image workspace to crop the photo, set custom dimensions, convert to the required format, and compress toward the stated KB limit. Prepare the signature separately with a clean crop and user-defined size.',
      'Always verify the final width, height, format, and file size against the form instructions. SnapText helps with local file preparation; it cannot guarantee that every portal will accept every upload.',
    ],
    bullets: [
      'Crop first, then resize',
      'Match the form’s pixel and format requirements',
      'Compress only after the dimensions look correct',
      'Export and recheck both photo and signature files',
    ],
    faqs: [
      {
        question: 'Does SnapText know every country’s form rules?',
        answer:
          'No. You choose the required dimensions and size limits. SnapText prepares the local files against the rules you enter.',
      },
    ],
    relatedLinks: [
      { href: '/image-tools/', label: 'Image tools overview' },
      { href: '/guides/resize-signature-to-custom-pixels-and-file-size/', label: 'Resize a signature guide' },
    ],
  },
  {
    slug: 'resize-signature-to-custom-pixels-and-file-size',
    title: 'How to resize a signature to custom pixels and file size',
    description:
      'Create a clean signature image with custom pixel dimensions and a practical KB target using SnapText on Android.',
    heading: 'How to resize a signature to custom pixels and file size',
    audience: 'Applicants and freelancers',
    intent: 'resize signature pixels KB Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Signature uploads often fail because the file is too large, the wrong format, or the wrong pixel size. Start with a clean crop of the signature on a light background.',
      'In SnapText, open the Image workspace, crop tightly around the signature, set the custom width and height from the form, convert to JPG or PNG as required, then compress toward the maximum size.',
      'If the result becomes too blurry, go back one step: use a cleaner source crop or a slightly higher quality setting, then compress again. Exact KB targets remain best-effort.',
    ],
    relatedLinks: [
      { href: '/image-tools/', label: 'Image tools overview' },
      { href: '/guides/prepare-photo-and-signature-for-online-application/', label: 'Photo and signature preparation' },
    ],
  },
  {
    slug: 'extract-clean-text-from-a-scanned-pdf',
    title: 'How to extract and clean text from a scanned PDF',
    description:
      'Extract text from a scanned PDF on Android, then clean OCR results with SnapText text tools.',
    heading: 'How to extract and clean text from a scanned PDF',
    audience: 'Students and professionals',
    intent: 'extract text from scanned PDF Android OCR',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'A scanned PDF is usually just images of pages. To get editable text, SnapText can extract embedded text when available or fall back to OCR for scanned pages on supported devices.',
      'After extraction, use Clean Text and Find & Replace to tidy OCR artifacts such as broken line breaks, repeated spaces, or common recognition mistakes. Review critical names, dates, and numbers before relying on the result.',
      'If you need a shareable document again, Text to PDF can rebuild a clean file. For visual fidelity of the original scan, keep the scanned PDF as your archive copy.',
    ],
    bullets: [
      'Extract with PDF to Text',
      'Clean OCR artifacts before sharing',
      'Verify names, amounts, and dates',
      'Export TXT or rebuild a Text PDF when needed',
    ],
    relatedLinks: [
      { href: '/text-tools/', label: 'Text tools overview' },
      { href: '/guides/verify-ocr-before-sharing/', label: 'Verify OCR before sharing' },
    ],
  },
  {
    slug: 'create-passport-size-photo-on-android',
    title: 'How to create a passport-size photograph on Android',
    description:
      'Prepare a passport-style photograph and print sheet on Android with SnapText, then review official size requirements yourself.',
    heading: 'How to create a passport-size photograph on Android',
    audience: 'Applicants',
    intent: 'passport photo maker Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Passport and ID photo rules vary by country and issuing authority. SnapText can help you crop, set custom dimensions, choose a background colour, and create print-sheet layouts on Android.',
      'Use the Image workspace Passport & ID Photo Studio path, enter the size you need, review the preview, and export both the digital file and print sheet if required.',
      'Always compare the final result with the official instructions for your application. SnapText does not certify government compliance.',
    ],
    relatedLinks: [
      { href: '/image-tools/', label: 'Image tools overview' },
      { href: '/student-tools/', label: 'Student and application tools' },
    ],
  },
  {
    slug: 'organize-certificates-into-one-pdf',
    title: 'How to organize multiple certificates into one PDF',
    description:
      'Merge marksheets, certificates, and scanned pages into one organized PDF on Android with SnapText.',
    heading: 'How to organize multiple certificates into one PDF',
    audience: 'Students and job applicants',
    intent: 'merge certificates PDF Android',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Application packs often need several certificates in one PDF: degree pages, marksheets, ID proofs, and supporting documents. SnapText can help you merge files, reorder pages, and compress the final pack.',
      'Import the PDFs or images, use Organize Pages or Merge PDFs, remove duplicates, rotate sideways scans, and preview the final order. Compress only after the page structure looks correct.',
      'If a portal also asks for a cover page or page numbers, complete those steps before the final export and size check.',
    ],
    relatedLinks: [
      { href: '/pdf-tools/', label: 'PDF tools overview' },
      { href: '/guides/compress-pdf-under-500-kb-android/', label: 'Compress a PDF under 500 KB' },
    ],
  },
  {
    slug: 'extract-text-from-photo',
    title: 'How to extract text from a photo',
    description:
      'Practical steps to turn a document photo into editable text with SnapText.',
    heading: 'How to extract text from a photo',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Open SnapText on Android, import a clear photo of a printed page, and run OCR. Prefer even lighting and a flat page.',
      'Review the text in the editor. Fix names, amounts, and dates before sharing.',
    ],
    relatedLinks: [
      { href: '/features/image-to-text/', label: 'Image to text' },
      { href: '/text-tools/', label: 'Text tools overview' },
    ],
  },
  {
    slug: 'scan-multiple-pages-pdf',
    title: 'How to scan multiple pages into a PDF',
    description:
      'Capture several pages in SnapText and export a Text PDF or Scanned PDF.',
    heading: 'How to scan multiple pages into a PDF',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Capture or import each page in order. Rotate any upside-down pages before export.',
      'Choose Text PDF for selectable text or Scanned PDF for a visual replica of the pages.',
    ],
    relatedLinks: [
      { href: '/features/document-scanner/', label: 'Document scanner' },
      { href: '/guides/combine-photos-into-a4-assignment-pdf/', label: 'Photos to A4 assignment PDF' },
    ],
  },
  {
    slug: 'verify-ocr-before-sharing',
    title: 'How to verify OCR mistakes before sharing',
    description:
      'Use SnapText Verify and the editor to catch OCR errors before you export.',
    heading: 'How to verify OCR mistakes before sharing',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'After extraction, open Verify to compare text with the original page image.',
      'Pay special attention to numbers, names, and form fields. OCR is assistive — you remain responsible for the final text.',
    ],
    relatedLinks: [
      { href: '/features/document-verification/', label: 'Document verification' },
      { href: '/guides/extract-clean-text-from-a-scanned-pdf/', label: 'Extract and clean scanned PDF text' },
    ],
  },
  {
    slug: 'scan-english-hindi',
    title: 'How to scan English and Hindi documents',
    description:
      'Tips for English, Hindi, and mixed-script pages in SnapText.',
    heading: 'How to scan English and Hindi documents',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Use English (Latin), Hindi (Devanagari), or Auto depending on the page. Mixed pages often work best in Auto on supported devices.',
      'If Hindi Text PDF looks imperfect, export Scanned PDF for visual fidelity.',
    ],
    relatedLinks: [
      { href: '/features/hindi-ocr/', label: 'Hindi OCR' },
      { href: '/text-tools/', label: 'Text tools overview' },
    ],
  },
  {
    slug: 'text-pdf-vs-scanned-pdf',
    title: 'Text PDF versus Scanned PDF',
    description:
      'When to choose selectable Text PDF or appearance-preserving Scanned PDF in SnapText.',
    heading: 'Text PDF versus Scanned PDF',
    reviewedOn: '2026-11-29',
    paragraphs: [
      'Text PDF is for selectable/searchable-style text exports from recognised content.',
      'Scanned PDF keeps the look of the original page images. Use it when layout fidelity matters more than text selection.',
    ],
    relatedLinks: [
      { href: '/features/pdf-export/', label: 'PDF export' },
      { href: '/pdf-tools/', label: 'PDF tools overview' },
    ],
  },
];
