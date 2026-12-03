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
                          child: TextField(
                            controller: consigneLeverCtrl,
                            onChanged: (_) => onConsignesChanged(),
                            style: const TextStyle(
                              color: _navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Consigne Lever (HH:MM)',
                              labelStyle: TextStyle(
                                color: _subtitleGray,
                                fontWeight: FontWeight.w700,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _darkBorder, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _navy, width: 2.5),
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
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Consigne Coucher (HH:MM)',
                              labelStyle: TextStyle(
                                color: _subtitleGray,
                                fontWeight: FontWeight.w700,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _darkBorder, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _navy, width: 2.5),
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
