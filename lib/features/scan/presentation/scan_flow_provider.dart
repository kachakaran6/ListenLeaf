import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/result.dart';
import '../data/image_capture_service.dart';
import '../data/image_prep_service.dart';
import '../domain/image_prep_result.dart';

enum ScanStep {
  idle,
  picking,
  permissionDenied,
  cropping,
  preparing,
  qualityWarning,
  ready,
  error,
}

class ScanFlowState {
  const ScanFlowState({
    this.step = ScanStep.idle,
    this.fromCamera = true,
    this.enhancedPath,
    this.quality,
    this.permanentlyDenied = false,
    this.failure,
  });

  final ScanStep step;
  final bool fromCamera;
  final String? enhancedPath;
  final QualityReport? quality;
  final bool permanentlyDenied;
  final AppFailure? failure;

  ScanFlowState copyWith({
    ScanStep? step,
    bool? fromCamera,
    String? enhancedPath,
    QualityReport? quality,
    bool? permanentlyDenied,
    AppFailure? failure,
  }) {
    return ScanFlowState(
      step: step ?? this.step,
      fromCamera: fromCamera ?? this.fromCamera,
      enhancedPath: enhancedPath ?? this.enhancedPath,
      quality: quality ?? this.quality,
      permanentlyDenied: permanentlyDenied ?? this.permanentlyDenied,
      failure: failure ?? this.failure,
    );
  }
}

final permissionServiceProvider = Provider<PermissionService>((ref) => PermissionService());
final imageCaptureServiceProvider = Provider<ImageCaptureService>((ref) => ImageCaptureService());
final imagePrepServiceProvider = Provider<ImagePrepService>((ref) => ImagePrepService());

class ScanFlowNotifier extends Notifier<ScanFlowState> {
  @override
  ScanFlowState build() => const ScanFlowState();

  Future<bool> startScan({
    required bool fromCamera,
    required String cropTitle,
    required Color toolbarColor,
    required Color toolbarWidgetColor,
  }) async {
    state = ScanFlowState(step: ScanStep.picking, fromCamera: fromCamera);

    if (fromCamera) {
      final perm = await ref.read(permissionServiceProvider).requestCamera();
      if (perm is Err<void>) {
        final denied = perm.failure as PermissionDenied;
        state = ScanFlowState(
          step: ScanStep.permissionDenied,
          fromCamera: fromCamera,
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
      );
      return true;
    } catch (e) {
      state = ScanFlowState(
        step: ScanStep.error,
        fromCamera: fromCamera,
        failure: StorageFailure(e.toString()),
      );
      return true;
    }
  }

  void useAnyway() {
    if (state.enhancedPath != null) {
      state = state.copyWith(step: ScanStep.ready);
    }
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
