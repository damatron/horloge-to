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
  late TextEditingController _timeCtrl;
  late TextEditingController _labelCtrl;
  late TextEditingController _soundCtrl;
  late FocusNode _timeFocus;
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
    _timeCtrl = TextEditingController(text: a?.time ?? '08:00');
    _labelCtrl = TextEditingController(text: a?.label ?? 'Mon alarme');
    _soundCtrl = TextEditingController(text: a?.sound ?? '');
    _timeFocus = FocusNode()
      ..addListener(() {
        if (_timeFocus.hasFocus) {
          _timeCtrl.selection = TextSelection(
            baseOffset: 0,
            extentOffset: _timeCtrl.text.length,
          );
        }
      });
    _type = a?.type ?? 'Standard';
    _duration = a?.duration ?? 'Arrêt après 20 sec';
    _once = a?.once ?? true;
    _days = a != null ? Map<String, bool>.from(a.days) : AlarmModel.defaultDays();
  }

  @override
  void dispose() {
    _timeFocus.dispose();
    _timeCtrl.dispose();
    _labelCtrl.dispose();
    _soundCtrl.dispose();
    super.dispose();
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
      if (path != null) {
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
      if (path != null) {
        setState(() {
          _soundCtrl.text = path;
        });
      }
    }
  }

  void _submit() {
    final rawTime = _timeCtrl.text.trim();
    final validFormat = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').hasMatch(rawTime);
    if (!validFormat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez entrer une heure valide au format HH:MM (ex: 08:30).',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
      return;
    }

    final alarm = AlarmModel(
      id: widget.existingAlarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      time: rawTime,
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
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _navy, width: 2.2),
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _timeCtrl,
                  focusNode: _timeFocus,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'monospace',
                    fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
                  ),
                  decoration: InputDecoration(
                    labelText: 'Heure (HH:MM)',
                    labelStyle: const TextStyle(
                      color: _labelDark,
                      fontWeight: FontWeight.w800,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: _darkBorder, width: 2),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: _navy, width: 2.5),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: _navy, size: 22),
                      tooltip: 'Effacer l\'heure',
                      onPressed: () {
                        _timeCtrl.clear();
                        _timeFocus.requestFocus();
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _navy, width: 2.2),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                onPressed: () =>
                    setState(() => _type = _type == 'Standard' ? 'To' : 'Standard'),
                child: Text(
                  'Type : $_type',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelCtrl,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
            decoration: const InputDecoration(
              labelText: 'Description / Nom',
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
                borderSide: BorderSide(color: _navy, width: 2.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _soundCtrl,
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
                      borderSide: BorderSide(color: _navy, width: 2.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _navy, width: 2.2),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                ),
                onPressed: _pickAudioFile,
                child: const Text(
                  'Parcourir...',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: _navy,
              side: const BorderSide(color: _navy, width: 2.2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onPressed: () => setState(() {
              _duration = _duration == 'Arrêt après 20 sec'
                  ? 'Sonnerie continue'
                  : 'Arrêt après 20 sec';
            }),
            child: Text(
              'Mode : $_duration',
              style: const TextStyle(
                color: _navy,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            title: const Text(
              'Une seule fois',
              style: TextStyle(
                color: _navy,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            value: _once,
            checkColor: _navy,
            activeColor: _navy,
            side: const BorderSide(color: _navy, width: 2.2),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) {
              setState(() {
                _once = val ?? true;
                if (_once) {
                  _days.updateAll((_, __) => false);
                }
              });
            },
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _days.keys.map((day) {
              final isSelected = _days[day] ?? false;
              return OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: isSelected ? _cream : Colors.white,
                  foregroundColor: _navy,
                  side: BorderSide(
                    color: _navy,
                    width: isSelected ? 2.5 : 1.8,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () {
                  setState(() {
                    _days[day] = !isSelected;
                    _once = !_days.values.any((v) => v);
                  });
                },
                child: Text(
                  isSelected ? '✓ $day' : day,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _darkBorder, width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Annuler',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _navy, width: 2.5),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                ),
                onPressed: _submit,
                child: Text(
                  isEdit ? 'Enregistrer' : 'OK',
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
```[cite: 15]

Faites le commit sur `lib/ui/widgets/alarm_dialog.dart`, lancez la compilation et testez l'`.exe` : est-ce que les bordures, le texte et les boutons de l'écran d'alarme sont maintenant nets et bien lisibles ?
