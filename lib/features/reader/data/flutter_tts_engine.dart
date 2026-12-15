import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../domain/tts_engine.dart';

class FlutterTtsEngine implements TtsEngine {
  FlutterTtsEngine([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<bool> isOfflineVoiceAvailable(String locale) async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final installed = await _tts.isLanguageInstalled(locale);
        if (installed != true) return false;

        final voicesRaw = await _tts.getVoices;
        if (voicesRaw is List) {
          final prefix = locale.split('-').first.toLowerCase();
          final matching = voicesRaw.whereType<Map>().where((v) {
            final vLocale = (v['locale']?.toString() ?? '').toLowerCase();
            return vLocale.startsWith(prefix);
          }).toList();
          if (matching.isNotEmpty) {
            final hasOffline = matching.any((v) {
              final netReq = v['network_required']?.toString().toLowerCase();
              return netReq != 'true';
            });
            return hasOffline;
          }
        }
        return true;
      }

      final available = await _tts.isLanguageAvailable(locale);
      return available == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setLanguage(String locale) async {
    await _tts.setLanguage(locale);
  }

  @override
  Future<void> setSpeechRate(double uiSpeed) async {
    // Map UI 0.5x..1.5x to flutter_tts 0.25..0.75 (where 0.5 is 1.0x normal).
    final mapped = (uiSpeed * 0.5).clamp(0.1, 1.0);
    await _tts.setSpeechRate(mapped);
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch.clamp(0.5, 2.0));
  }

  @override
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  void setHandlers({
    required void Function() onComplete,
    required void Function(String message) onError,
  }) {
    _tts.setCompletionHandler(onComplete);
    _tts.setErrorHandler((msg) => onError(msg?.toString() ?? 'TTS error'));
  }

  @override
  Future<void> openVoiceSettings() async {
    if (!kIsWeb && Platform.isAndroid) {
      const intent = AndroidIntent(action: 'com.android.settings.TTS_SETTINGS');
      await intent.launch();
      return;
    }
    await openAppSettings();
  }

  @override
  void dispose() {
    _tts.stop();
  }
}
