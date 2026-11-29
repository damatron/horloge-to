import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  Timer? _stopTimer;
  Process? _fallbackProcess;

  String? _resolveDefaultSoundFile() {
    final candidates = [
      '${Directory.current.path}${Platform.pathSeparator}Sonneries${Platform.pathSeparator}Cloche W.wav',
      '${File(Platform.resolvedExecutable).parent.path}${Platform.pathSeparator}Sonneries${Platform.pathSeparator}Cloche W.wav',
      'Sonneries/Cloche W.wav',
    ];
    for (final path in candidates) {
      if (File(path).existsSync()) {
        return File(path).absolute.path;
      }
    }
    return null;
  }

  String _toWindowsPath(String path) {
    final trimmed = path.trim();
    if (Platform.isWindows && trimmed.startsWith('/')) {
      return 'Z:${trimmed.replaceAll('/', '\\')}';
    }
    if (Platform.isWindows) {
      return trimmed.replaceAll('/', '\\');
    }
    return trimmed;
  }

  Future<void> _playFallbackWindowsSound(String filePath) async {
    if (!Platform.isWindows) return;
    final winPath = _toWindowsPath(filePath);
    try {
      final escaped = winPath.replaceAll("'", "''");
      _fallbackProcess = await Process.start(
        'powershell',
        [
          '-NoProfile',
          '-Command',
          "\$p = New-Object System.Media.SoundPlayer '$escaped'; \$p.PlaySync();",
        ],
        mode: ProcessStartMode.detached,
      );
    } catch (_) {}
  }

  Future<void> playAlarm(String soundPath, String durationMode) async {
    await stop();
    await _player.setReleaseMode(ReleaseMode.loop);

    final chosenPath = (soundPath.trim().isNotEmpty && File(soundPath.trim()).existsSync())
        ? File(soundPath.trim()).absolute.path
        : _resolveDefaultSoundFile();

    var played = false;

    try {
      if (chosenPath != null) {
        await _player.play(DeviceFileSource(chosenPath));
        played = true;
      } else {
        final assetName = soundPath.trim().startsWith('Sonneries/')
            ? soundPath.trim()
            : 'Sonneries/Cloche W.wav';
        await _player.play(AssetSource(assetName));
        played = true;
      }
    } catch (_) {
      played = false;
    }

    if (!played && chosenPath != null) {
      await _playFallbackWindowsSound(chosenPath);
    }

    if (durationMode == 'Arrêt après 20 sec') {
      _stopTimer = Timer(const Duration(seconds: 20), () {
        stop();
      });
    }
  }

  Future<void> stop() async {
    _stopTimer?.cancel();
    _stopTimer = null;
    try {
      await _player.stop();
    } catch (_) {}
    try {
      _fallbackProcess?.kill();
    } catch (_) {}
    _fallbackProcess = null;
  }

  void dispose() {
    _stopTimer?.cancel();
    _fallbackProcess?.kill();
    _player.dispose();
  }
}
