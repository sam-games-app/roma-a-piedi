import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';
import 'route_map.dart';

const kVersion = "1.0.0";

void main() => runApp(const RomaApp());

class RomaApp extends StatelessWidget {
  const RomaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0E6B73);
    return MaterialApp(
      title: "Roma a piedi",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: seed,
          brightness: Brightness.light),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: seed,
          brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

Future<void> openUrl(String url) async {
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

String pinUrl(Stop s) =>
    "https://www.google.com/maps/search/?api=1&query=${s.lat},${s.lng}";

String routeUrl(Day d) {
  final pts = d.stops.where((s) => s.kind != "metro").toList();
  String ll(Stop s) => "${s.lat},${s.lng}";
  final mid = pts.sublist(1, pts.length - 1).map(ll).join("|");
  final wp = mid.isEmpty ? "" : "&waypoints=${Uri.encodeComponent(mid)}";
  return "https://www.google.com/maps/dir/?api=1&origin=${ll(pts.first)}"
      "&destination=${ll(pts.last)}$wp&travelmode=walking";
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  Set<String> done = {};
  Set<String> verified = {};
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      prefs = p;
      if (!mounted) return;
      setState(() {
        done = (p.getStringList("done") ?? []).toSet();
        verified = (p.getStringList("verified") ?? []).toSet();
      });
    });
  }

  void toggleDone(String key) {
    setState(() => done.contains(key) ? done.remove(key) : done.add(key));
    prefs?.setStringList("done", done.toList());
  }

  void toggleVerified(String key) {
    setState(
        () => verified.contains(key) ? verified.remove(key) : verified.add(key));
    prefs?.setStringList("verified", verified.toList());
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      for (final d in days)
        DayPage(day: d, done: done, onToggle: toggleDone),
      VerifyPage(done: verified, onToggle: toggleVerified),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text("Roma a piedi"),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text("v$kVersion",
                  style: Theme.of(context).textTheme.labelSmall),
            ),
          ),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (final d in days)
            NavigationDestination(
              icon: const Icon(Icons.directions_walk),
              label: d.tab,
            ),
          const NavigationDestination(
              icon: Icon(Icons.checklist), label: "Da verificare"),
        ],
      ),
    );
  }
}

class DayPage extends StatelessWidget {
  final Day day;
  final Set<String> done;
  final void Function(String) onToggle;
  const DayPage(
      {super.key, required this.day, required this.done, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    var n = 0;
    final stopCards = <Widget>[];
    for (var i = 0; i < day.stops.length; i++) {
      final s = day.stops[i];
      final key = "${day.id}-$i";
      final isM = s.kind == "metro", isS = s.kind == "start";
      if (!isM && !isS) n++;
      final isDone = done.contains(key);
      final badgeColor = isDone
          ? const Color(0xFF2B7A3D)
          : isM
              ? const Color(0xFFC0392B)
              : isS
                  ? cs.onSurface
                  : cs.primary;
      stopCards.add(Card(
        margin: const EdgeInsets.only(bottom: 4),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: badgeColor,
                    child: isDone
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : Text(isM ? "M" : (isS ? "●" : "$n"),
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: isS ? cs.surface : Colors.white)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(s.name, style: t.textTheme.titleMedium),
                  ),
                  Text(s.time,
                      style: t.textTheme.titleSmall?.copyWith(
                          color: cs.primary, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              Text(s.note,
                  style: t.textTheme.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.map_outlined, size: 18),
                    label: const Text("Apri in Maps"),
                    onPressed: () => openUrl(pinUrl(s)),
                  ),
                  FilterChip(
                    label: Text(isDone ? "Fatto" : "Segna come fatto"),
                    selected: isDone,
                    onSelected: (_) => onToggle(key),
                  ),
                ],
              ),
            ],
          ),
        ),
      ));
      if (s.leg.isNotEmpty) {
        stopCards.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 0, 10),
          child: Text("↓ ${s.leg}",
              style: t.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ));
      } else {
        stopCards.add(const SizedBox(height: 10));
      }
    }

    final tappe = day.stops.where((s) => s.kind == "stop").length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(day.title,
            style: t.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(day.intro,
            style:
                t.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        const SizedBox(height: 12),
        Row(
          children: [
            _Stat("Distanza", "${day.km} km"),
            const SizedBox(width: 8),
            _Stat("Tempo", day.duration),
            const SizedBox(width: 8),
            _Stat("Tappe", "$tappe"),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.tertiaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(day.notice,
              style: t.textTheme.bodyMedium
                  ?.copyWith(color: cs.onTertiaryContainer)),
        ),
        const SizedBox(height: 12),
        RouteMap(day: day),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
              "Schema del percorso, non in scala. Per la mappa vera usa il pulsante.",
              style: t.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ),
        FilledButton.icon(
          onPressed: () => openUrl(routeUrl(day)),
          icon: const Icon(Icons.directions_walk),
          label: const Text("Percorso a piedi in Google Maps"),
        ),
        const SizedBox(height: 16),
        ...stopCards,
        const SizedBox(height: 8),
        Text("Altro per la giornata",
            style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        for (final e in day.extra)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("•  "),
                Expanded(child: Text(e)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: t.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: t.textTheme.labelSmall
                    ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class VerifyPage extends StatelessWidget {
  final Set<String> done;
  final void Function(String) onToggle;
  const VerifyPage({super.key, required this.done, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text("Da verificare prima di partire",
            style: t.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (var i = 0; i < verifyItems.length; i++)
          Card(
            child: CheckboxListTile(
              value: done.contains("v$i"),
              onChanged: (_) => onToggle("v$i"),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(verifyItems[i],
                  style: done.contains("v$i")
                      ? TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: t.colorScheme.onSurfaceVariant)
                      : null),
            ),
          ),
        const SizedBox(height: 16),
        Text(
            "Orari verificati il 23 dicembre 2026 su colosseo.it e Turismo Roma. Le distanze sono stimate su strada.",
            style: t.textTheme.bodySmall
                ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
