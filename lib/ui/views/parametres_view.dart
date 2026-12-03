import 'package:flutter/material.dart';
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
  static const _borderGray = Color(0xFF9AA5B4);
  static const _subtitleGray = Color(0xFF4A5568);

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
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _navy,
                          disabledBackgroundColor: Colors.white,
                          disabledForegroundColor: _navy,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: onAddAlarm,
                        child: const Text(
                          '+',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _navy,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _navy,
                          disabledForegroundColor: Colors.white,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: onBackToGrandEcran,
                        child: const Text(
                          'Grand Écran',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Système : $stdTimeStr  |  To : $toTimeStr',
                    style: const TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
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
                  border: Border.all(color: _borderGray, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Paramètres Solaires & Consignes',
                      style: TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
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
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'Soleil Coucher Réel : $coucherReelStr',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: consigneLeverCtrl,
                            onChanged: (_) => onConsignesChanged(),
                            style: const TextStyle(
                              color: _navy,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Consigne Lever (HH:MM)',
                              labelStyle: TextStyle(color: _subtitleGray),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _borderGray),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _navy, width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: consigneCoucherCtrl,
                            onChanged: (_) => onConsignesChanged(),
                            style: const TextStyle(
                              color: _navy,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Consigne Coucher (HH:MM)',
                              labelStyle: TextStyle(color: _subtitleGray),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _borderGray),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _navy, width: 1.5),
                              ),
                            ),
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
                          style: TextStyle(color: Colors.black87, fontSize: 14),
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
                              side: const BorderSide(color: Color(0xFFD6DCE5)),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: alarm.active,
                                checkColor: Colors.white,
                                fillColor: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return _navy;
                                  }
                                  return Colors.white;
                                }),
                                side: const BorderSide(color: _navy, width: 2),
                                onChanged: (val) => onToggleAlarm(idx, val ?? true),
                              ),
                              title: Text(
                                '${alarm.time}  -  ${alarm.label}',
                                style: const TextStyle(
                                  color: _navy,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${_formatDays(alarm)}  •  [${alarm.type}]',
                                style: const TextStyle(color: _subtitleGray),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: _navy),
                                    tooltip: 'Éditer',
                                    onPressed: () => onEditAlarm(idx),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Color(0xFFD90000)),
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
              const Divider(color: _borderGray, thickness: 1),
              const Text(
                'Prochaines Alarmes :',
                style: TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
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
                style: const TextStyle(color: Colors.black87, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
