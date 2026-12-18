/// Centralised user-visible strings for ListenLeaf (v1).
class AppStrings {
  AppStrings._();

  static const appName = 'ListenLeaf';
  static const tagline = 'Read it. Hear it. Learn it.';

  // Navigation
  static const navHome = 'Home';
  static const navLibrary = 'Library';
  static const navSettings = 'Settings';

  // Home
  static const homeHeroTitle = 'Turn any page into calm audio';
  static const homeHeroSubtitle =
      'Photograph a book page to read it aloud line by line, completely offline.';
  static const scanPage = 'Scan Page';
  static const uploadImage = 'Upload Image';
  static const offlineBadge = '100% Offline';
  static const devThemeGallery = 'Theme Gallery (Debug)';

  // States
  static const loadingDefault = 'Loading...';
  static const emptyDefault = 'Nothing here yet';
  static const errorDefault = 'Something went wrong';
  static const retry = 'Try again';

  // Library
  static const libraryTitle = 'Library';
  static const libraryEmptyTitle = 'No saved pages yet';
  static const libraryEmptySubtitle =
      'Scan or upload a book page from Home to save it here.';
  static const libraryNoMatchesTitle = 'No matching pages';
  static const librarySearchHint = 'Search saved pages...';
  static const libraryFavoritesFilter = 'Favorites';
  static const libraryGridTooltip = 'Grid view';
  static const libraryListTooltip = 'List view';
  static const libraryRenameTitle = 'Rename page';
  static const libraryRenameHint = 'Page title';
  static const save = 'Save';
  static const rename = 'Rename';
  static const delete = 'Delete';
  static const undo = 'Undo';
  static const moreOptions = 'More options';
  static const libraryDeleted = 'Page deleted';
  static const saveToLibrary = 'Save to Library';
  static const savedToLibrary = 'Saved to Library';

  // Reader
  static const readerTitle = 'Reader';
  static const readerDraftTitle = 'Scanned Page';
  static const readerFocusMode = 'Focus mode';
  static const readerOpenReader = 'Open Reader';
  static const readerNoLines = 'No lines to read';
  static const readerPlay = 'Play';
  static const readerPause = 'Pause';
  static const readerPrev = 'Previous line';
  static const readerNext = 'Next line';
  static const readerRepeat = 'Repeat line';
  static const readerShowOriginal = 'Original';
  static const readerShowTranslated = 'Translated';
  static const readerEditText = 'Edit text';
  static const readerEditHint = 'One line per sentence or verse';
  static const readerShare = 'Share text';
  static const readerSavedChanges = 'Changes saved';
  static const voiceMissingTitle = 'Offline voice not installed';
  static const voiceMissingBodyPrefix =
      'ListenLeaf only uses offline voices. Install the ';
  static const voiceMissingBodySuffix =
      ' voice pack in your device Text-to-Speech settings, then try again.';
  static const openVoiceSettings = 'Open voice settings';

  // Settings
  static const settingsTitle = 'Settings';
  static const settingsAppearance = 'Appearance';
  static const settingsThemeMode = 'Theme';
  static const settingsThemeSystem = 'System';
  static const settingsThemeLight = 'Light';
  static const settingsThemeDark = 'Dark';
  static const settingsAccentColor = 'Accent colour';
  static const settingsTypography = 'Reading text';
  static const settingsPreviewLabel = 'Live preview';
  static const settingsPreviewSample =
      'Calm, distraction-free reading aloud. नमस्ते। નમસ્તે.';
  static const settingsFontSize = 'Font size';
  static const settingsLineSpacing = 'Line spacing';
  static const settingsDyslexiaFont = 'Dyslexia-friendly font';
  static const settingsDyslexiaSubtitle = 'Use Atkinson Hyperlegible for reading';
  static const settingsAudioSection = 'Language & audio';
  static const settingsDefaultLang = 'Default page language';
  static const settingsLangAuto = 'Auto';
  static const settingsLangEn = 'English';
  static const settingsLangHi = 'हिंदी';
  static const settingsLangGu = 'ગુજરાતી';
  static const settingsSpeechSpeed = 'Speech speed';
  static const settingsSpeechPitch = 'Speech pitch';
  static const settingsDictationGap = 'Pause between lines';
  static const settingsAutoAdvance = 'Auto-advance to next line';
  static const settingsFocusMode = 'Focus mode';
  static const settingsFocusSubtitle = 'Dim surrounding lines while reading';
  static const settingsOfflineData = 'Offline packs & data';
  static const settingsManagePacks = 'Download language packs';
  static const settingsManagePacksSubtitle = 'Manage offline translation models';
  static const settingsClearData = 'Clear all data';
  static const settingsClearDataSubtitle = 'Remove saved pages and reset preferences';
  static const settingsClearConfirmTitle = 'Clear all data?';
  static const settingsClearConfirmBody =
      'This deletes your saved pages and resets all preferences. Downloaded translation packs are kept.';
  static const settingsClearConfirmAction = 'Clear';
  static const cancel = 'Cancel';
  static const settingsClearedNotice = 'Preferences reset';

  // Packs
  static const packsTitle = 'Language packs';
  static const packsWifiHint =
      'Download packs once over Wi-Fi. After that, translation works 100% offline.';
  static const packsDependencyNote =
      'Translating between हिंदी and ગુજરાતી also requires the English pack.';
  static const packsStatusReady = 'Ready offline';
  static const packsStatusDownloading = 'Downloading...';
  static const packsStatusMissing = 'Not downloaded';
  static const packsDownload = 'Download';
  static const packsDelete = 'Delete';
  static const packsDownloadFailed = 'Download failed. Check Wi-Fi and try again.';
  static const packsPromptTitle = 'Language pack needed';
  static const packsPromptBody =
      'Download the offline translation pack to read this page in another language. Original text remains available offline.';
  static const packsOpenManager = 'Download language packs';
  static const translating = 'Translating...';

  // Scan & review
  static const scanReviewTitle = 'Scan & review';
  static const cropPageTitle = 'Crop & rotate';
  static const scanStepPhoto = 'Photo';
  static const scanStepDetect = 'Detect';
  static const scanStepReview = 'Review';
  static const scanStepRead = 'Read';
  static const scanOpeningCamera = 'Opening camera...';
  static const scanOpeningGallery = 'Loading photo...';
  static const scanCropping = 'Applying crop...';
  static const scanPicking = 'Opening image...';
  static const scanPreparing = 'Detecting page edges & enhancing clarity...';
  static const scanPageDetected = 'Page edges auto-detected';
  static const scanFullImageReady = 'Page ready for reading';
  static const scanAdjustCrop = 'Adjust crop';
  static const scanPermissionTitle = 'Camera permission needed';
  static const scanPermissionBody =
      'ListenLeaf needs camera access to photograph book pages. Nothing is uploaded.';
  static const scanPermissionPermanentBody =
      'Camera permission is disabled. Open app settings to allow camera access.';
  static const openSettings = 'Open settings';
  static const scanQualityBlurryDark =
      'This photo looks blurry and dark. Retake for clearer text, or use anyway.';
  static const scanQualityBlurry =
      'This photo looks a bit blurry. Retake for clearer text, or use anyway.';
  static const scanQualityDark =
      'This photo looks dark. Retake in better light, or use anyway.';
  static const retake = 'Retake';
  static const useAnyway = 'Use anyway';
  static const readPage = 'Read Page';
  static const scanCancelled = 'No image selected';
  static const scanRecognising = 'Reading text from page...';
  static const scanOcrEmptyTitle = 'No text found';
  static const scanOcrEmptyBody =
      'Try retaking the photo in brighter light or cropping closer to the text.';
  static const scanOcrErrorTitle = 'Could not read this page';
  static const scanOcrErrorBody = 'Please try again or choose another photo.';
  static const scanLanguageLabel = 'Page language';
  static const scanExtractedTitle = 'Extracted lines';

  // Dev Theme Gallery
  static const themeGalleryTitle = 'Theme Gallery';
  static const themeGalleryLight = 'Light';
  static const themeGalleryDark = 'Dark';
  static const themeGallerySampleLine =
      'Reading aloud helps ideas stick. नमस्ते। નમસ્તે.';
}
