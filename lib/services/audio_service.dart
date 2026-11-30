cd "/home/danielmint22/Documents/Projets Programmation/Python/HTo-Win"
cat << 'EOF' > lib/services/audio_service.dart
import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';

typedef _PlaySoundC = Int32 Function(Pointer<Uint16> pszSound, IntPtr hmod, Uint32 fdwSound);
typedef _PlaySoundDart = int Function(Pointer<Uint16> pszSound, int hmod, int fdwSound);

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  Timer? _stopTimer;
  Pointer<Uint16>? _nativeSoundPtr;

  static const int _sndAsync = 0x0001;
  static const int _sndNodefault = 0x0002;
  static const int _sndLoop = 0x0008;
  static const int _sndFilename = 0x00020000;

  Pointer<Uint16> _toUtf16(String str) {
    final units = str.codeUnits;
    final ptr = calloc<Uint16>(units.length + 1);
    for (var i = 0; i < units.length; i++) {
      ptr[i] = units[i];
    }
    ptr[units.length] = 0;
    return ptr;
  }

  void _freeNativePtr() {
    if (_nativeSoundPtr != null) {
      calloc.free(_nativeSoundPtr!);
      _nativeSoundPtr = null;
    }
  }

  bool _playWinmm(String filePath) {
    if (!Platform.isWindows) return false;
    try {
      final winmm = DynamicLibrary.open('winmm.dll');
      final playSound = winmm.lookupFunction<_PlaySoundC, _PlaySoundDart>('PlaySoundW');
      _freeNativePtr();
      _nativeSoundPtr = _toUtf16(filePath);
      final res = playSound(_nativeSoundPtr!, 0, _sndFilename | _sndAsync | _sndLoop | _sndNodefault);
      return res != 0;
    } catch (_) {
      return false;
    }
  }

  void _stopWinmm() {
    if (!Platform.isWindows) return;
    try {
      final winmm = DynamicLibrary.open('winmm.dll');
      final playSound = winmm.lookupFunction<_PlaySoundC, _PlaySoundDart>('PlaySoundW');
      playSound(nullptr, 0, 0);
    } catch (_) {}
    _freeNativePtr();
  }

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
    return Platform.isWindows ? trimmed.replaceAll('/', '\\') : trimmed;
  }

  Future<void> playAlarm(String soundPath, String durationMode) async {
    await stop();

    final chosenPath = (soundPath.trim().isNotEmpty && File(soundPath.trim()).existsSync())
        ? File(soundPath.trim()).absolute.path
        : _resolveDefaultSoundFile();

    var played = false;

    if (Platform.isWindows && chosenPath != null) {
      played = _playWinmm(_toWindowsPath(chosenPath));
    }

    if (!played) {
      await _player.setReleaseMode(ReleaseMode.loop);
      try {
        if (chosenPath != null) {
          await _player.play(DeviceFileSource(chosenPath));
        } else {
          final assetName = soundPath.trim().startsWith('Sonneries/')
              ? soundPath.trim()
              : 'Sonneries/Cloche W.wav';
          await _player.play(AssetSource(assetName));
        }
      } catch (_) {}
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
    _stopWinmm();
    try {
      await _player.stop();
    } catch (_) {}
  }

  void dispose() {
    _stopTimer?.cancel();
    _stopWinmm();
    _player.dispose();
  }
}

final calloc = _CallocAllocator();

class _CallocAllocator implements Allocator {
  final _msvcrt = DynamicLibrary.open('msvcrt.dll');
  late final _calloc = _msvcrt.lookupFunction<Pointer<Void> Function(IntPtr, IntPtr), Pointer<Void> Function(int, int)>('calloc');
  late final _free = _msvcrt.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('free');

  @override
  Pointer<T> allocate<T extends NativeType>(int byteCount, {int? alignment}) {
    return _calloc(byteCount, 1).cast<T>();
  }

  @override
  void free(Pointer pointer) {
    _free(pointer.cast<Void>());
  }
}
EOF
