import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models/alarm_model.dart';

class AlarmDialog extends StatefulWidget {
  final AlarmModel? existingAlarm;

  const AlarmDialog({super.key, this.existingAlarm});

  @override
  State<AlarmDialog> createState() => _AlarmDialogState();
}

class _AlarmDialogState extends State<AlarmDialog> {
  late final TextEditingController _timeCtrl;
  late final TextEditingController _labelCtrl;
  late final TextEditingController _soundCtrl;
  late final FocusNode _labelFocus;
  late final FocusNode _soundFocus;
  late int _hour;
  late int _minute;
  late String _type;
  late String _duration;
  late bool _once;
  late Map<String, bool> _days;

  static const _navy = Color(0xFF002266);
  static const _cream = Color(0xFFFFF4B8);
  static const _cardCream = Color(0xFFFFFDF7);
  static const _darkBorder = Color(0xFF1E293B);
  static const _labelDark = Color(0xFF1F2937);

  @override
  void initState() {
    super.initState();
    final a = widget.existingAlarm;
    final parsed = _parseHHMM(a?.time ?? '08:00');
    _hour = parsed.$1;
    _minute = parsed.$2;
    _timeCtrl = TextEditingController(text: _formatHHMM(_hour, _minute));
    _labelCtrl = TextEditingController(text: a?.label ?? 'Mon alarme');
    _soundCtrl = TextEditingController(text: a?.sound ?? '');
    _labelFocus = FocusNode();
    _soundFocus = FocusNode();
    _type = a?.type ?? 'Standard';
    _duration = a?.duration ?? 'Arrêt après 20 sec';
    _once = a?.once ?? true;
    _days = a != null ? Map<String, bool>.from(a.days) : AlarmModel.defaultDays();
  }

  @override
  void dispose() {
    _labelFocus.dispose();
    _soundFocus.dispose();
    _timeCtrl.dispose();
    _labelCtrl.dispose();
    _soundCtrl.dispose();
    super.dispose();
  }

  (int, int) _parseHHMM(String raw) {
    final match = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch(raw.trim());
    if (match != null) {
      final h = (int.tryParse(match.group(1)!) ?? 8).clamp(0, 23);
      final m = (int.tryParse(match.group(2)!) ?? 0).clamp(0, 59);
      return (h, m);
    }
    return (8, 0);
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _formatHHMM(int h, int m) => '${_two(h)}:${_two(m)}';

  void _setTime(int newHour, int newMinute) {
    final h = newHour.clamp(0, 23);
    final m = newMinute.clamp(0, 59);
    setState(() {
      _hour = h;
      _minute = m;
      _timeCtrl.text = _formatHHMM(h, m);
    });
  }

  void _stepHour(int delta) {
    final nextH = (_hour + delta) % 24;
    _setTime(nextH < 0 ? nextH + 24 : nextH, _minute);
  }

  void _stepMinute(int delta) {
    final nextM = (_minute + delta) % 60;
    _setTime(_hour, nextM < 0 ? nextM + 60 : nextM);
  }

  String? _defaultSonneriesDirectory() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final dir = Directory('$exeDir${Platform.pathSeparator}Sonneries');
    if (dir.existsSync()) {
      return dir.path;
    }
    return null;
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'ogg'],
        initialDirectory: _defaultSonneriesDirectory(),
      );
      final path = result?.single.path;
      if (path != null && mounted) {
        setState(() {
          _soundCtrl.text = path;
        });
      }
    } catch (_) {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'ogg'],
      );
      final path = result?.single.path;
      if (path != null && mounted) {
        setState(() {
          _soundCtrl.text = path;
        });
      }
    }
  }

  void _submit() {
    final formatted = _formatHHMM(_hour, _minute);
    _timeCtrl.text = formatted;

    final alarm = AlarmModel(
      id: widget.existingAlarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      time: formatted,
      label: _labelCtrl.text.trim().isEmpty ? 'Mon alarme' : _labelCtrl.text.trim(),
      sound: _soundCtrl.text.trim(),
      duration: _duration,
      once: _once,
      active: true,
      type: _type,
      days: _days,
    );
    Navigator.of(context).pop(alarm);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingAlarm != null;

    return Container(
      constraints: const BoxConstraints(maxWidth: 580),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _navy, width: 2.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEdit ? "Éditer l'alarme" : "Programmer une alarme",
            style: const TextStyle(
              color: _navy,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "⚠ ATTENTION : Ne pas utiliser le mode 'Type: To' pour les rendez-vous synchronisés.",
            style: TextStyle(
              color: Color(0xFFB90000),
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),

          // Heure rapide sans latence + Type Standard / To
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _darkBorder, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Heure : ',
                      style: TextStyle(
                        color: _labelDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    _StepButton(label: '-', onPressed: () => _stepHour(-1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        _two(_hour),
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                          fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
                        ),
                      ),
                    ),
                    _StepButton(label: '+', onPressed: () => _stepHour(1)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        ':',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    _StepButton(label: '-', onPressed: () => _stepMinute(-1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        _two(_minute),
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                          fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
                        ),
                      ),
                    ),
                    _StepButton(label: '+', onPressed: () => _stepMinute(1)),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _navy,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () =>
                    setState(() => _type = _type == 'Standard' ? 'To' : 'Standard'),
                child: Text(
                  '[ Type : $_type ]',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description / Nom avec curseur bien visible
          TextField(
            controller: _labelCtrl,
            focusNode: _labelFocus,
            cursorColor: _navy,
            cursorWidth: 3,
            cursorHeight: 22,
            showCursor: true,
            style: const TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
            decoration: InputDecoration(
              labelText: 'Description / Nom',
              labelStyle: const TextStyle(
                color: _labelDark,
                fontWeight: FontWeight.w900,
              ),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: _darkBorder, width: 2.2),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: _navy, width: 3),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear, color: _navy, size: 20),
                tooltip: 'Effacer le nom',
                onPressed: () {
                  _labelCtrl.clear();
                  _labelFocus.requestFocus();
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Sonnerie
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _soundCtrl,
                  focusNode: _soundFocus,
                  cursorColor: _navy,
                  cursorWidth: 3,
                  cursorHeight: 20,
                  showCursor: true,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Fichier Sonnerie (.mp3, .wav, .ogg)',
                    labelStyle: TextStyle(
                      color: _labelDark,
                      fontWeight: FontWeight.w800,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: _darkBorder, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: _navy, width: 2.8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _navy,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                onPressed: _pickAudioFile,
                child: const Text(
                  '[ Parcourir... ]',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Mode durée
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: _navy,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onPressed: () => setState(() {
                _duration = _duration == 'Arrêt après 20 sec'
                    ? 'Sonnerie continue'
                    : 'Arrêt après 20 sec';
              }),
              child: Text(
                '[ Mode : $_duration ]',
                style: const TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Une seule fois (marqueur texte toujours visible sous Wine)
          InkWell(
            onTap: () {
              setState(() {
                _once = !_once;
                if (_once) {
                  _days.updateAll((_, __) => false);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                _once ? '[✓] Une seule fois' : '[ ] Une seule fois',
                style: const TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Jours de la semaine (toujours visibles avec marqueur clair)
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: _days.keys.map((day) {
              final isSelected = _days[day] ?? false;
              return InkWell(
                onTap: () {
                  setState(() {
                    _days[day] = !isSelected;
                    _once = !_days.values.any((v) => v);
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    isSelected ? '[✓ $day]' : '[  $day]',
                    style: TextStyle(
                      color: _navy,
                      backgroundColor: isSelected ? _cream : Colors.transparent,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Actions Annuler / OK
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _navy,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  '[ Annuler ]',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _navy,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onPressed: _submit,
                child: Text(
                  isEdit ? '[ Enregistrer ]' : '[ OK ]',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _StepButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          '[$label]',
          style: const TextStyle(
            color: Color(0xFF002266),
            fontSize: 15,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}
