import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/image_capture_service.dart';
import '../data/image_prep_service.dart';
import '../data/mlkit_ocr_engine.dart';
import '../data/ocr_coordinator.dart';
import '../data/tesseract_ocr_engine.dart';
import '../domain/image_prep_result.dart';
import '../domain/ocr_engine.dart';

enum ScanStep {
  idle,
  picking,
  permissionDenied,
  cropping,
  preparing,
  qualityWarning,
  ready,
  recognising,
  ocrEmpty,
  ocrError,
  done,
  error,
}

class ScanFlowState {
  const ScanFlowState({
    this.step = ScanStep.idle,
    this.fromCamera = true,
    this.enhancedPath,
    this.quality,
    this.selectedLanguage = DefaultPageLanguage.auto,
    this.ocrResult,
    this.permanentlyDenied = false,
    this.failure,
  });

  final ScanStep step;
  final bool fromCamera;
  final String? enhancedPath;
  final QualityReport? quality;
  final DefaultPageLanguage selectedLanguage;
  final OcrResult? ocrResult;
  final bool permanentlyDenied;
  final AppFailure? failure;

  ScanFlowState copyWith({
    ScanStep? step,
    bool? fromCamera,
    String? enhancedPath,
    QualityReport? quality,
    DefaultPageLanguage? selectedLanguage,
    OcrResult? ocrResult,
    bool? permanentlyDenied,
    AppFailure? failure,
  }) {
    return ScanFlowState(
      step: step ?? this.step,
      fromCamera: fromCamera ?? this.fromCamera,
      enhancedPath: enhancedPath ?? this.enhancedPath,
      quality: quality ?? this.quality,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      ocrResult: ocrResult ?? this.ocrResult,
      permanentlyDenied: permanentlyDenied ?? this.permanentlyDenied,
      failure: failure ?? this.failure,
    );
  }
}

final permissionServiceProvider =
    Provider<PermissionService>((ref) => PermissionService());
final imageCaptureServiceProvider =
    Provider<ImageCaptureService>((ref) => ImageCaptureService());
final imagePrepServiceProvider =
    Provider<ImagePrepService>((ref) => ImagePrepService());
final mlKitOcrEngineProvider = Provider<OcrEngine>((ref) => MlKitOcrEngine());
final tesseractOcrEngineProvider =
    Provider<TesseractOcrEngine>((ref) => TesseractOcrEngine());
final ocrCoordinatorProvider = Provider<OcrCoordinator>((ref) {
  final mlKit = ref.read(mlKitOcrEngineProvider);
  final tess = ref.read(tesseractOcrEngineProvider);
  return OcrCoordinator(
    mlKitEngine: mlKit,
    tesseractEngine: tess,
    tesseractAutoFallback: (path) => tess.recognize(
      path,
      PageLanguage.gu,
      overrideTessLang: 'guj+hin+eng',
    ),
  );
});

class ScanFlowNotifier extends Notifier<ScanFlowState> {
  @override
  ScanFlowState build() => const ScanFlowState();

  Future<bool> startScan({
    required bool fromCamera,
    required String cropTitle,
    required Color toolbarColor,
    required Color toolbarWidgetColor,
  }) async {
    final defaultLang =
        ref.read(settingsProvider).value?.defaultLang ?? DefaultPageLanguage.auto;
    state = ScanFlowState(
      step: ScanStep.picking,
      fromCamera: fromCamera,
      selectedLanguage: defaultLang,
    );

    if (fromCamera) {
      final perm = await ref.read(permissionServiceProvider).requestCamera();
      if (perm is Err<void>) {
        final denied = perm.failure as PermissionDenied;
        state = ScanFlowState(
          step: ScanStep.permissionDenied,
          fromCamera: fromCamera,
          selectedLanguage: defaultLang,
          permanentlyDenied: denied.permanentlyDenied,
          failure: denied,
        );
        return true;
      }
    }

    try {
      final capture = ref.read(imageCaptureServiceProvider);
      final pickedPath = await capture.pickImage(fromCamera: fromCamera);
      if (pickedPath == null) {
        state = const ScanFlowState(step: ScanStep.idle);
        return false;
      }

      state = state.copyWith(step: ScanStep.cropping);
      final croppedPath = await capture.cropAndRotate(
        pickedPath,
        toolbarTitle: cropTitle,
        toolbarColor: toolbarColor,
        toolbarWidgetColor: toolbarWidgetColor,
      );
      if (croppedPath == null) {
        state = const ScanFlowState(step: ScanStep.idle);
        return false;
      }

      state = state.copyWith(step: ScanStep.preparing);
      final prep = await ref.read(imagePrepServiceProvider).prepare(croppedPath);
      state = ScanFlowState(
        step: prep.quality.hasWarning ? ScanStep.qualityWarning : ScanStep.ready,
        fromCamera: fromCamera,
        enhancedPath: prep.enhancedPath,
        quality: prep.quality,
        selectedLanguage: defaultLang,
      );
      return true;
    } catch (e) {
      state = ScanFlowState(
        step: ScanStep.error,
        fromCamera: fromCamera,
        selectedLanguage: defaultLang,
        failure: StorageFailure(e.toString()),
      );
      return true;
    }
  }

  void setLanguage(DefaultPageLanguage lang) {
    state = state.copyWith(selectedLanguage: lang);
  }

  void useAnyway() {
    if (state.enhancedPath != null) {
      state = state.copyWith(step: ScanStep.ready);
    }
  }

  Future<void> runOcr() async {
    final path = state.enhancedPath;
    if (path == null) return;

    state = state.copyWith(step: ScanStep.recognising);
    final coordinator = ref.read(ocrCoordinatorProvider);
    final result = await coordinator.recognize(path, state.selectedLanguage);
    result.when(
      ok: (ocr) {
        state = state.copyWith(step: ScanStep.done, ocrResult: ocr);
      },
      err: (failure) {
        state = state.copyWith(
          step: failure is OcrEmpty ? ScanStep.ocrEmpty : ScanStep.ocrError,
          failure: failure,
        );
      },
    );
  }

  Future<void> openAppSettings() async {
    await ref.read(permissionServiceProvider).openSettings();
  }

  void reset() {
    state = const ScanFlowState();
  }
}

final scanFlowProvider = NotifierProvider<ScanFlowNotifier, ScanFlowState>(
  ScanFlowNotifier.new,
);
