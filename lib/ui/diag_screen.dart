import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/engine_data.dart';
import '../services/dashboard_controller.dart';
import '../services/kline_service.dart';
import '../services/vag_decoder.dart';
import 'theme.dart';

/// Libellés des codes défaut VAG courants (Simos 2/3, Motronic M3.8/ME7.5, Marelli, TDI).
const _faultNames = <int, String>{
  281: 'Capteur de vitesse véhicule (G68)',
  282: 'Actuateur de papillon (V60)',
  512: 'Capteur de Hall hors tolérances (G40)',
  513: 'Capteur régime moteur (G28)',
  514: 'Capteur de point d\'allumage (G4)',
  515: 'Capteur de Hall (G40)',
  516: 'Contacteur de ralenti (F60)',
  518: 'Potentiomètre papillon (G69)',
  519: 'Capteur pression collecteur (G71)',
  520: 'Débitmètre d\'air massique (G70)',
  522: 'Sonde temp. liquide refroidissement (G62)',
  523: 'Sonde temp. air admission (G42)',
  524: 'Capteur cliquetis 1 (G61)',
  525: 'Sonde lambda (G39)',
  526: 'Contacteur feux stop (F)',
  527: 'Sonde temp. air admission (G72)',
  528: 'Capteur altitude (F96)',
  529: 'Information régime manquante',
  530: 'Potentiomètre actuateur papillon (G88)',
  532: 'Tension d\'alimentation',
  533: 'Régulation ralenti',
  534: 'Sonde temp. d\'huile (G8)',
  535: 'Première régulation cliquetis',
  537: 'Régulation lambda',
  539: 'Sonde temp. carburant (G81)',
  540: 'Capteur cliquetis 2 (G66)',
  542: 'Capteur levée d\'aiguille (G80)',
  543: 'Régime maxi dépassé',
  545: 'Liaison moteur / boîte de vitesses',
  550: 'Régulation début d\'injection (TDI)',
  552: 'Débitmètre d\'air (G19)',
  553: 'Débitmètre d\'air massique (G70)',
  557: 'Pressostat de direction assistée (F88)',
  561: 'Adaptation du mélange',
  575: 'Pression collecteur d\'admission',
  588: 'Détonateur airbag conducteur (N95)',
  609: 'Sortie allumage 1',
  610: 'Sortie allumage 2',
  625: 'Signal vitesse',
  635: 'Chauffage sonde lambda amont',
  668: 'Tension borne 30',
  670: 'Transmetteur actuateur papillon (G127)',
  741: 'Surveillance pédale de frein',
  777: 'Transmetteur position accélérateur (G79)',
  1087: 'Réglage de base non effectué',
  1117: 'Signal charge borne DF alternateur',
  1120: 'Réglage arbre à cames 1',
  1165: 'Unité de commande papillon (J338)',
  1176: 'Clé / Antidémarrage',
  1177: 'Calculateur moteur bloqué (antidémarrage)',
  1237: 'Électrovanne coupure carburant (N109)',
  1242: 'Étages finaux dans le calculateur',
  1243: 'Soupape volet tubulure admission (N156)',
  1247: 'Électrovanne canister (N80)',
  1249: 'Injecteur cylindre 1 (N30)',
  1250: 'Injecteur cylindre 2 (N31)',
  1251: 'Injecteur cylindre 3 (N32)',
  1252: 'Injecteur cylindre 4 (N33)',
  1255: 'Injecteur cylindre 7 / Relais pompe',
  1259: 'Relais de pompe à carburant (J17)',
  1262: 'Électrovanne pression suralimentation (N75)',
  1265: 'Électrovanne EGR (N18)',
  1266: 'Relais bougies de préchauffage (J52)',
  1268: 'Régulateur de débit (N146)',
  1269: 'Électrovanne début d\'injection (N108)',
  1314: 'Calculateur moteur (communication)',
  16486: 'P0102 — Débitmètre d\'air (G70) : signal trop faible',
  16487: 'P0103 — Débitmètre d\'air (G70) : signal trop fort',
  16497: 'P0113 — Sonde temp. air (G42) : signal trop fort',
  16500: 'P0116 — Sonde temp. eau (G62) : signal implausible',
  16502: 'P0118 — Sonde temp. eau (G62) : signal trop fort',
  16514: 'P0130 — Sonde lambda B1 S1 : défaut électrique',
  16518: 'P0134 — Sonde lambda B1 S1 : aucune activité',
  16555: 'P0171 — Mélange trop pauvre (Banc 1)',
  16556: 'P0172 — Mélange trop riche (Banc 1)',
  16684: 'P0300 — Ratés de combustion détectés',
  16685: 'P0301 — Ratés de combustion cylindre 1',
  16686: 'P0302 — Ratés de combustion cylindre 2',
  16687: 'P0303 — Ratés de combustion cylindre 3',
  16688: 'P0304 — Ratés de combustion cylindre 4',
  16705: 'P0321 — Capteur régime (G28) : signal implausible',
  16706: 'P0322 — Capteur régime (G28) : aucun signal',
  16725: 'P0341 — Capteur arbre à cames (G40) : signal implausible',
  16804: 'P0420 — Rendement catalyseur trop faible',
  17535: 'P1127 — Mélange trop riche (mult.)',
  17536: 'P1128 — Mélange trop pauvre (mult.)',
  17953: 'P1545 — Dysfonctionnement commande papillon',
  17964: 'P1556 — Pression suralimentation : limite non atteinte',
  17965: 'P1557 — Pression suralimentation : limite dépassée',
  17978: 'P1570 — Calculateur moteur bloqué (antidémarrage)',
  65535: 'Erreur mémoire interne calculateur',
};

/// Table officielle VAG KWP1281 des codes d'élaboration (octet statut & 0x7F).
const _faultStatusNames = <int, String>{
  1: 'Signal trop fort',
  2: 'Signal trop faible',
  3: 'Aucun signal',
  4: 'Défaut mécanique',
  6: 'Signal trop fort',
  7: 'Signal trop faible',
  8: 'Limite de régulation dépassée',
  9: 'Limite d\'adaptation dépassée',
  10: 'Limite d\'adaptation non atteinte',
  11: 'Limite de régulation non atteinte',
  14: 'Limite d\'adaptation (add.) dépassée',
  15: 'Limite d\'adaptation (add.) non atteinte',
  16: 'Signal hors tolérances',
  17: 'Différence de régulation',
  18: 'Limite supérieure atteinte',
  19: 'Limite inférieure atteinte',
  25: 'État indéfini du contacteur',
  26: 'Sortie ouverte',
  27: 'Signal implausible',
  28: 'Court-circuit au pôle +',
  29: 'Court-circuit à la masse',
  30: 'Coupure / court-circuit au pôle +',
  31: 'Coupure / court-circuit à la masse',
  32: 'Résistance trop élevée',
  33: 'Résistance trop faible',
  35: 'Défaut présent',
  36: 'Coupure du circuit',
  37: 'Défectueux',
  44: 'Court-circuit',
  46: 'Fuite',
  49: 'Aucune communication',
};

String faultLabel(int code) {
  if (_faultNames.containsKey(code)) return _faultNames[code]!;
  if (code >= 16384 && code < 16384 + 10000) {
    return 'OBD P${(code - 16384).toString().padLeft(4, '0')}';
  }
  return 'Code VAG ${code.toString().padLeft(5, '0')}';
}

String faultStatusLabel(int status) {
  final type = status & 0x7F;
  final sporadic = (status & 0x80) != 0;
  final suffix = sporadic ? '10' : '00';
  final codeStr = '${type.toString().padLeft(2, '0')}-$suffix';
  final desc = _faultStatusNames[type];
  if (desc != null) {
    return '$codeStr — $desc${sporadic ? ' (sporadique)' : ''}';
  }
  return '$codeStr — Type $type${sporadic ? ' (sporadique)' : ''}';
}

class DiagScreen extends StatefulWidget {
  const DiagScreen({super.key, required this.c});
  final DashboardController c;

  @override
  State<DiagScreen> createState() => _DiagScreenState();
}

class _DiagScreenState extends State<DiagScreen> {
  final _groupCtrl = TextEditingController();

  @override
  void dispose() {
    final c = widget.c;
    if (c.exploreGroup != null) c.explore(null);
    _groupCtrl.dispose();
    super.dispose();
  }

  Future<void> _chooseRole(int g, int i) async {
    final c = widget.c;
    final key = '$g:$i';
    final current = c.mapping.entries.where((e) => e.value == key).map((e) => e.key).toList();
    final res = await showModalBottomSheet<EngineRole?>(
      context: context,
      builder: (ctx) => ListView(
        children: [
          ListTile(title: Text('Groupe $g – champ ${i + 1} : utiliser comme…')),
          for (final r in EngineRole.values)
            ListTile(
              title: Text(r.label),
              trailing: c.mapping[r] == key ? const Icon(Icons.check, color: Retro.red) : null,
              onTap: () => Navigator.pop(ctx, r),
            ),
        ],
      ),
    );
    if (res == null) return;
    if (current.contains(res)) {
      c.assignRole(res, null);
    } else {
      c.assignRole(res, key);
    }
  }

  Future<void> _copyReport() async {
    final report = widget.c.buildDiagReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rapport complet copié dans le presse-papiers (et sauvegardé) !')),
      );
    }
  }

  Future<void> _confirmAction({
    required String title,
    required String body,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Retro.surface,
        title: Text(title, style: Retro.title(15)),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(color: Retro.silver, fontSize: 13, height: 1.4)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Retro.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Diagnostic & Atelier Moteur',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Copier le rapport de diagnostic',
            icon: const Icon(Icons.copy_all),
            onPressed: _copyReport,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) {
            final canAct = (c.isEngineConnected || c.mode == SourceMode.sim) && !c.serviceBusy;
            final readTime = c.faultsReadAt != null
                ? '${c.faultsReadAt!.hour.toString().padLeft(2, '0')}:${c.faultsReadAt!.minute.toString().padLeft(2, '0')}:${c.faultsReadAt!.second.toString().padLeft(2, '0')}'
                : null;
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _card('Connexion & Export Debug', [
                  Text('État : ${c.status}'),
                  if (c.ecuId != null) Text('Calculateur : ${c.ecuId}'),
                  if (!KLineService.supported)
                    const Text('Le câble USB ne fonctionne que dans l\'application Android.',
                        style: TextStyle(color: Retro.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _copyReport,
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('Copier le rapport complet'),
                      ),
                      OutlinedButton.icon(
                        onPressed: c.clearLogs,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Vider le journal'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Le journal est sauvegardé automatiquement dans la mémoire du téléphone : '
                    'même si tu fermes l\'application dans la voiture, il reste disponible et exportable via le bouton Copier.',
                    style: TextStyle(color: Retro.grey, fontSize: 11),
                  ),
                ]),
                _card('Bilan mécanique enregistré (Trajet réel)', [
                  Text(
                    'Régime max : ${c.s.maxRpm.toStringAsFixed(0)} tr/min  •  '
                    'MAF max : ${c.s.maxMaf.toStringAsFixed(1)} g/s',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Retro.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Papillon min / max : ${c.s.minThrottle >= 0 ? c.s.minThrottle.toStringAsFixed(1) : "--"} ° / ${c.s.maxThrottle.toStringAsFixed(1)} °',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Retro.silver),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Eau max : ${c.s.maxCoolant.toStringAsFixed(0)} °C  •  '
                    'Batt min : ${c.s.minBattery > 0 ? c.s.minBattery.toStringAsFixed(2) : "--"} V',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Retro.silver),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lambda min / max : ${c.s.minLambda.toStringAsFixed(1)} % / +${c.s.maxLambda.toStringAsFixed(1)} %',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Retro.silver),
                  ),
                ]),
                _card('Codes défaut moteur (${c.s.profile.ecuLabel} – 0x01)', [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: canAct && !c.readingFaults ? c.readFaults : null,
                        icon: const Icon(Icons.search, size: 18),
                        label: Text(c.readingFaults ? 'Lecture…' : 'Lire les codes défaut'),
                      ),
                      OutlinedButton.icon(
                        onPressed: canAct
                            ? () => _confirmAction(
                                  title: 'Effacer les codes défaut moteur ?',
                                  body: 'Envoie la commande KWP1281 (0x05) au calculateur moteur pour vider la mémoire '
                                      'des défauts et éteindre le voyant.',
                                  confirmLabel: 'Effacer les défauts',
                                  onConfirm: c.clearFaults,
                                )
                            : null,
                        icon: const Icon(Icons.cleaning_services_outlined, size: 18, color: Retro.red),
                        label: const Text('Effacer les codes (0x05)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (c.readingFaults)
                    const Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Retro.blue),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Lecture des codes défaut en cours (0x07)…',
                            style: TextStyle(color: Retro.silver, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  if (c.faultsError != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Retro.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Retro.red),
                      ),
                      child: Text(
                        'Échec de lecture : ${c.faultsError}',
                        style: const TextStyle(color: Retro.red, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  if (!c.readingFaults && c.faults == null && c.faultsError == null)
                    Text(
                      c.mode == SourceMode.car && !c.isEngineConnected
                          ? 'Connexion au calculateur moteur (0x01) en cours — les défauts seront lus automatiquement.'
                          : 'Les défauts moteur sont lus automatiquement dès la connexion au calculateur (0x01).',
                      style: const TextStyle(color: Retro.grey, fontSize: 12),
                    ),
                  if (c.faults != null && c.faults!.isEmpty)
                    Text(
                      'Aucun code défaut mémorisé ✔${readTime != null ? '  (lu à $readTime)' : ''}',
                      style: const TextStyle(color: Retro.green, fontWeight: FontWeight.w700),
                    ),
                  if (c.faults != null && c.faults!.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${c.faults!.length} code(s) défaut mémorisé(s)${readTime != null ? '  •  lu à $readTime' : ''}',
                        style: const TextStyle(color: Retro.red, fontWeight: FontWeight.w800, fontSize: 12.5),
                      ),
                    ),
                    for (final f in c.faults!)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Retro.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Retro.red.withValues(alpha: 0.45)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: Retro.red.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                f.code.toString().padLeft(5, '0'),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: Retro.red,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    faultLabel(f.code),
                                    style: const TextStyle(
                                      color: Retro.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    faultStatusLabel(f.status),
                                    style: const TextStyle(color: Retro.silver, fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ]),
                _card('Atelier Moteur – ${c.s.profile.headerShort} (${c.s.profile.ecuLabel})', [
                  if (c.serviceMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Retro.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.serviceBusy ? Retro.blue : Retro.green),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.serviceMessage!,
                            style: const TextStyle(color: Retro.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                          ),
                          if (c.throttleProgress != null) ...[
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: c.throttleProgress,
                              backgroundColor: Retro.border,
                              color: Retro.blue,
                            ),
                          ],
                          if (c.throttleValues.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Groupe ${(c.s.profile.throttleBasicGroup ?? 98).toString().padLeft(3, '0')} : ${c.throttleValues.map((v) => v.display).join("  |  ")}',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Retro.silver),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (c.s.profile.throttleBasicGroup != null) ...[
                    _workshopAction(
                      title:
                          '1. Recalibrer le boîtier papillon (Groupe ${c.s.profile.throttleBasicGroup!.toString().padLeft(3, '0')})',
                      subtitle:
                          'Corrige le ralenti instable après débranchement batterie ou nettoyage papillon.\n'
                          '⚠️ À faire MOTEUR COUPÉ, contact mis, sans toucher la pédale d\'accélérateur.',
                      button: FilledButton(
                        onPressed: canAct
                            ? () => _confirmAction(
                                  title:
                                      'Calibrer le boîtier papillon (Groupe ${c.s.profile.throttleBasicGroup!.toString().padLeft(3, '0')}) ?',
                                  body: 'Conditions obligatoires avant de lancer :\n\n'
                                      '• Moteur COUPÉ (0 tr/min), contact mis (voyants allumés)\n'
                                      '• Ne PAS toucher la pédale d\'accélérateur\n'
                                      '• Température moteur entre 5 et 95 °C\n\n'
                                      'Le papillon va bouger tout seul en butée min/max pendant ~10 secondes.',
                                  confirmLabel: 'Lancer le calibrage',
                                  onConfirm: c.startThrottleAlign,
                                )
                            : null,
                        child: const Text('Calibrer'),
                      ),
                    ),
                    const Divider(color: Retro.borderSubtle, height: 20),
                  ],
                  _workshopAction(
                    title: '2. Réinitialiser les auto-adaptations moteur (Canal 00)',
                    subtitle:
                        'Remet à zéro les corrections d\'enrichissement (Lambda) et de ralenti apprises par le calculateur '
                        '(utile après remplacement d\'une sonde, du débitmètre ou réparation d\'une prise d\'air).',
                    button: OutlinedButton(
                      onPressed: canAct
                          ? () => _confirmAction(
                                title: 'Réinitialiser les auto-adaptations (Canal 00) ?',
                                body: 'Envoie la commande KWP1281 (0x2A Canal 00) au calculateur moteur '
                                    '(${c.s.profile.ecuLabel}) pour remettre les valeurs d\'apprentissage du mélange '
                                    'et du ralenti aux paramètres d\'usine.',
                                confirmLabel: 'Réinitialiser',
                                onConfirm: c.resetAdaptations,
                              )
                          : null,
                      child: const Text('RAZ Canal 00'),
                    ),
                  ),
                ]),
                _card('Explorer un groupe de mesures', [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: _groupCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Groupe'),
                        ),
                      ),
                      FilledButton(
                        onPressed: c.isEngineConnected
                            ? () {
                                final g = int.tryParse(_groupCtrl.text);
                                if (g != null && g >= 0 && g <= 255) c.explore(g);
                              }
                            : null,
                        child: const Text('Lire en continu'),
                      ),
                      if (c.exploreGroup != null)
                        OutlinedButton(onPressed: () => c.explore(null), child: const Text('Stop')),
                    ],
                  ),
                ]),
                _card('Blocs de mesures (toucher un champ pour l\'affecter)', [
                  if (c.groups.isEmpty && c.groupOk.isEmpty)
                    const Text('Aucune donnée.', style: TextStyle(color: Retro.grey)),
                  for (final g in ({...c.groups.keys, ...c.groupOk.keys}.toList()..sort()))
                    _groupBlock(c, g),
                ]),
                _card('Journal (${c.logs.length} lignes)', [
                  SizedBox(
                    height: 220,
                    child: ListView(
                      reverse: true,
                      children: [
                        for (final l in c.logs.reversed)
                          Text(l, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Retro.grey)),
                      ],
                    ),
                  ),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _workshopAction({
    required String title,
    required String subtitle,
    required Widget button,
  }) {
    return LayoutBuilder(
      builder: (context, box) {
        final textCol = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Retro.title(13)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Retro.grey, fontSize: 11.5, height: 1.35)),
          ],
        );
        if (box.maxWidth >= 460) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: textCol),
              const SizedBox(width: 12),
              button,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            textCol,
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: button),
          ],
        );
      },
    );
  }

  Widget _groupBlock(DashboardController c, int g) {
    final fields = c.groups[g];
    final failed = c.groupOk[g] == false || (fields?.isEmpty ?? true);

    Widget cell(int i) {
      final roles = c.mapping.entries
          .where((e) => e.value == '$g:$i')
          .map((e) => e.key.label)
          .join(', ');
      return InkWell(
        onTap: () => _chooseRole(g, i),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: Retro.surfaceElevated,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Retro.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  fields![i].display,
                  maxLines: 1,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Retro.white),
                ),
              ),
              if (roles.isNotEmpty)
                Text(
                  roles,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Retro.red, fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 420;
        final badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: Retro.red.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            g.toString().padLeft(3, '0'),
            style: const TextStyle(fontFamily: 'monospace', color: Retro.red, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        );

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (failed)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badge,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.groupRawInfo[g] ?? 'Échec lecture (ok=false)',
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Retro.grey),
                      ),
                    ),
                  ],
                )
              else if (narrow) ...[
                badge,
                const SizedBox(height: 6),
                for (var row = 0; row < fields!.length; row += 2) ...[
                  if (row > 0) const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: cell(row)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: row + 1 < fields.length ? cell(row + 1) : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badge,
                    const SizedBox(width: 8),
                    for (var i = 0; i < fields!.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(child: cell(i)),
                    ],
                  ],
                ),
              if (c.groupF4Raw[g] != null && c.groupF4Raw[g]!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(left: narrow ? 0 : 46, top: 4),
                  child: Text(
                    formatF4Raw(c.groupF4Raw[g]!),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Retro.silver),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _card(String title, List<Widget> children) => Card(
        color: Retro.surface,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toUpperCase(), style: Retro.title(12.5, c: Retro.titleWhite)),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      );
}
