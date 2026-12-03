import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/alarm_model.dart';

class ParametresView extends StatelessWidget {
  final String leverReelStr;
  final String coucherReelStr;
  final TextEditingController consigneLeverCtrl;
  final TextEditingController consigneCoucherCtrl;
  final String stdTimeStr;
  final String toTimeStr;
  final List<AlarmModel> alarms;
  final VoidCallback onConsignesChanged;
  final VoidCallback onBackToGrandEcran;
  final VoidCallback onAddAlarm;
  final void Function(int index) onEditAlarm;
  final void Function(int index) onDeleteAlarm;
  final void Function(int index, bool active) onToggleAlarm;

  const ParametresView({
    super.key,
    required this.leverReelStr,
    required this.coucherReelStr,
    required this.consigneLeverCtrl,
    required this.consigneCoucherCtrl,
    required this.stdTimeStr,
    required this.toTimeStr,
    required this.alarms,
    required this.onConsignesChanged,
    required this.onBackToGrandEcran,
    required this.onAddAlarm,
    required this.onEditAlarm,
    required this.onDeleteAlarm,
    required this.onToggleAlarm,
  });

  static const _cream = Color(0xFFFFF4B8);
  static const _cardCream = Color(0xFFFFFDF7);
  static const _navy = Color(0xFF002266);
  static const _darkBorder = Color(0xFF1E293B);
  static const _subtitleGray = Color(0xFF1F2937);

  String _formatDays(AlarmModel a) {
    if (a.once) return 'Une seule fois';
    final activeDays = a.days.entries
        .where((e) => e.value)
        .map((e) => e.key.substring(0, 3))
        .toList();
    if (activeDays.length == 7) return 'Tous les jours';
    return activeDays.isEmpty ? 'Aucun jour' : activeDays.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final activeAlarms = alarms.where((a) => a.active).toList();

    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barre supérieure responsive
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: _navy,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        onPressed: onAddAlarm,
                        child: const Text(
                          '[ + ]',
                          style: TextStyle(
                            color: _navy,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: _navy,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        onPressed: onBackToGrandEcran,
                        child: const Text(
                          '[ Grand Écran ]',
                          style: TextStyle(
                            color: _navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Système : $stdTimeStr  |  To : $toTimeStr',
                    style: const TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bloc Paramètres Solaires & Consignes
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _cardCream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _darkBorder, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Paramètres Solaires & Consignes',
                      style: TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      children: [
                        Text(
                          'Soleil Lever Réel : $leverReelStr',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          'Soleil Coucher Réel : $coucherReelStr',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _TimeConsigneEditor(
                            label: 'Consigne Lever (HH:MM)',
                            controller: consigneLeverCtrl,
                            onChanged: onConsignesChanged,
                            navyColor: _navy,
                            borderColor: _darkBorder,
                            labelColor: _subtitleGray,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TimeConsigneEditor(
                            label: 'Consigne Coucher (HH:MM)',
                            controller: consigneCoucherCtrl,
                            onChanged: onConsignesChanged,
                            navyColor: _navy,
                            borderColor: _darkBorder,
                            labelColor: _subtitleGray,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Liste des alarmes
              Expanded(
                child: alarms.isEmpty
                    ? const Center(
                        child: Text(
                          "Aucune alarme programmée. Cliquez sur '+' pour en ajouter.",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: alarms.length,
                        itemBuilder: (context, idx) {
                          final alarm = alarms[idx];
                          return Card(
                            color: Colors.white,
                            surfaceTintColor: Colors.transparent,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: _darkBorder, width: 2),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: alarm.active,
                                checkColor: _navy,
                                activeColor: _navy,
                                side: const BorderSide(color: _navy, width: 2.2),
                                onChanged: (val) => onToggleAlarm(idx, val ?? true),
                              ),
                              title: Text(
                                '${alarm.time}  -  ${alarm.label}',
                                style: const TextStyle(
                                  color: _navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(
                                '${_formatDays(alarm)}  •  [${alarm.type}]',
                                style: const TextStyle(
                                  color: _subtitleGray,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: _navy, size: 22),
                                    tooltip: 'Éditer',
                                    onPressed: () => onEditAlarm(idx),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Color(0xFFD90000), size: 22),
                                    tooltip: 'Supprimer',
                                    onPressed: () => onDeleteAlarm(idx),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Résumé des prochaines alarmes
              const Divider(color: _darkBorder, thickness: 2),
              const Text(
                'Prochaines Alarmes :',
                style: TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                activeAlarms.isEmpty
                    ? 'Aucune alarme active.'
                    : activeAlarms
                        .take(3)
                        .map((a) => '• ${a.time} (${a.type}) - ${a.label} [${_formatDays(a)}]')
                        .join('\n'),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeConsigneEditor extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final Color navyColor;
  final Color borderColor;
  final Color labelColor;

  const _TimeConsigneEditor({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.navyColor,
    required this.borderColor,
    required this.labelColor,
  });

  @override
  State<_TimeConsigneEditor> createState() => _TimeConsigneEditorState();
}

class _TimeConsigneEditorState extends State<_TimeConsigneEditor> {
  late final TextEditingController _hourCtrl;
  late final TextEditingController _minuteCtrl;
  bool _syncingFromParent = false;

  @override
  void initState() {
    super.initState();
    final parts = _parseParts(widget.controller.text);
    _hourCtrl = TextEditingController(text: _twoDigits(parts.$1));
    _minuteCtrl = TextEditingController(text: _twoDigits(parts.$2));
    widget.controller.addListener(_handleParentChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleParentChanged);
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    super.dispose();
  }

  (int, int) _parseParts(String raw) {
    final match = RegExp(r'(\d{1,2})\s*:\s*(\d{1,2})').firstMatch(raw.trim());
    if (match != null) {
      final h = (int.tryParse(match.group(1)!) ?? 0).clamp(0, 23);
      final m = (int.tryParse(match.group(2)!) ?? 0).clamp(0, 59);
      return (h, m);
    }
    return (0, 0);
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  void _handleParentChanged() {
    if (_syncingFromParent) return;
    final parts = _parseParts(widget.controller.text);
    final hStr = _twoDigits(parts.$1);
    final mStr = _twoDigits(parts.$2);
    if (_hourCtrl.text != hStr) {
      _hourCtrl.text = hStr;
    }
    if (_minuteCtrl.text != mStr) {
      _minuteCtrl.text = mStr;
    }
  }

  void _commitValues(int hour, int minute, {bool formatInputs = false}) {
    final clampedH = hour.clamp(0, 23);
    final clampedM = minute.clamp(0, 59);
    final formatted = '${_twoDigits(clampedH)}:${_twoDigits(clampedM)}';

    if (formatInputs) {
      _hourCtrl.value = TextEditingValue(
        text: _twoDigits(clampedH),
        selection: TextSelection.collapsed(offset: _twoDigits(clampedH).length),
      );
      _minuteCtrl.value = TextEditingValue(
        text: _twoDigits(clampedM),
        selection: TextSelection.collapsed(offset: _twoDigits(clampedM).length),
      );
    }

    if (widget.controller.text != formatted) {
      _syncingFromParent = true;
      widget.controller.text = formatted;
      _syncingFromParent = false;
      widget.onChanged();
    }
  }

  void _onHourTextChanged(String val) {
    if (val.isEmpty) return;
    final parsed = int.tryParse(val);
    if (parsed == null) return;
    if (parsed > 23) {
      _commitValues(23, int.tryParse(_minuteCtrl.text) ?? 0, formatInputs: true);
      return;
    }
    _commitValues(parsed, int.tryParse(_minuteCtrl.text) ?? 0, formatInputs: false);
  }

  void _onMinuteTextChanged(String val) {
    if (val.isEmpty) return;
    final parsed = int.tryParse(val);
    if (parsed == null) return;
    if (parsed > 59) {
      _commitValues(int.tryParse(_hourCtrl.text) ?? 0, 59, formatInputs: true);
      return;
    }
    _commitValues(int.tryParse(_hourCtrl.text) ?? 0, parsed, formatInputs: false);
  }

  void _stepHour(int delta) {
    final currentH = int.tryParse(_hourCtrl.text) ?? 0;
    final currentM = int.tryParse(_minuteCtrl.text) ?? 0;
    final nextH = (currentH + delta) % 24;
    _commitValues(nextH < 0 ? nextH + 24 : nextH, currentM, formatInputs: true);
  }

  void _stepMinute(int delta) {
    final currentH = int.tryParse(_hourCtrl.text) ?? 0;
    final currentM = int.tryParse(_minuteCtrl.text) ?? 0;
    final nextM = (currentM + delta) % 60;
    _commitValues(currentH, nextM < 0 ? nextM + 60 : nextM, formatInputs: true);
  }

  @override
  Widget build(BuildContext context) {
    const timeStyle = TextStyle(
      color: Color(0xFF002266),
      fontSize: 18,
      fontWeight: FontWeight.w900,
      fontFamily: 'monospace',
      fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
      letterSpacing: 1.5,
    );

    return InputDecorator(
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: TextStyle(
          color: widget.labelColor,
          fontWeight: FontWeight.w800,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.navyColor, width: 2.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegmentBox(
            controller: _hourCtrl,
            hint: 'HH',
            style: timeStyle,
            onChanged: _onHourTextChanged,
            onEditingComplete: () => _commitValues(
              int.tryParse(_hourCtrl.text) ?? 0,
              int.tryParse(_minuteCtrl.text) ?? 0,
              formatInputs: true,
            ),
            onIncrement: () => _stepHour(1),
            onDecrement: () => _stepHour(-1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              ':',
              style: TextStyle(
                color: widget.navyColor,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _buildSegmentBox(
            controller: _minuteCtrl,
            hint: 'MM',
            style: timeStyle,
            onChanged: _onMinuteTextChanged,
            onEditingComplete: () => _commitValues(
              int.tryParse(_hourCtrl.text) ?? 0,
              int.tryParse(_minuteCtrl.text) ?? 0,
              formatInputs: true,
            ),
            onIncrement: () => _stepMinute(1),
            onDecrement: () => _stepMinute(-1),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentBox({
    required TextEditingController controller,
    required String hint,
    required TextStyle style,
    required ValueChanged<String> onChanged,
    required VoidCallback onEditingComplete,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: widget.borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.only(left: 8, right: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 2,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: style,
              onChanged: onChanged,
              onEditingComplete: onEditingComplete,
              onTapOutside: (_) => onEditingComplete(),
              decoration: InputDecoration(
                counterText: '',
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: onIncrement,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_drop_up, size: 16, color: widget.navyColor),
                ),
              ),
              InkWell(
                onTap: onDecrement,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_drop_down, size: 16, color: widget.navyColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
