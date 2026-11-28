import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  Timer? _stopTimer;

  String? _resolveDefaultSoundFile() {
    final candidates = [
      '${Directory.current.path}${Platform.pathSeparator}Sonneries${Platform.pathSeparator}Cloche W.wav',
      '${File(Platform.resolvedExecutable).parent.path}${Platform.pathSeparator}Sonneries${Platform.pathSeparator}Cloche W.wav',
      'Sonneries/Cloche W.wav',
    ];
    for (final path in candidates) {
      if (File(path).existsSync()) {
        return path;
      }
    }
    return null;
  }

  Future<void> playAlarm(String soundPath, String durationMode) async {
    await stop();
    await _player.setReleaseMode(ReleaseMode.loop);

    try {
      if (soundPath.trim().isNotEmpty && File(soundPath.trim()).existsSync()) {
        await _player.play(DeviceFileSource(soundPath.trim()));
      } else {
        final defaultFile = _resolveDefaultSoundFile();
        if (defaultFile != null) {
          await _player.play(DeviceFileSource(defaultFile));
        } else {
          final assetName = soundPath.trim().startsWith('Sonneries/')
              ? soundPath.trim()
              : 'Sonneries/Cloche W.wav';
          await _player.play(AssetSource(assetName));
        }
      }

      if (durationMode == 'Arrêt après 20 sec') {
        _stopTimer = Timer(const Duration(seconds: 20), () {
          stop();
        });
      }
    } catch (_) {}
  }

  Future<void> stop() async {
    _stopTimer?.cancel();
    _stopTimer = null;
    try {
      await _player.stop();
    } catch (_) {}
  }

  void dispose() {
    _stopTimer?.cancel();
    _player.dispose();
  }
}
