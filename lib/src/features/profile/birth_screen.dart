import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../chart/cities.dart';
import '../chart/natal_chart.dart';

/// First screen of the app, and later the place to correct birth data.
class BirthScreen extends ConsumerStatefulWidget {
  const BirthScreen({super.key});

  @override
  ConsumerState<BirthScreen> createState() => _BirthScreenState();
}

class _BirthScreenState extends ConsumerState<BirthScreen> {
  late final BirthData? _saved = ref.read(appStateProvider).birth;
  late DateTime? _date = _saved?.date;
  late int? _minutes = _saved?.minutes;
  late bool _timeUnknown = _saved != null && _saved.minutes == null;
  late City? _city = _saved?.city;

  bool get _complete =>
      _date != null && _city != null && (_minutes != null || _timeUnknown);

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider)();
    // Minimum age: see docs/design.md.
    final last = DateTime(now.year - 16, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(1995),
      firstDate: DateTime(1920),
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.input,
      helpText: 'Doğum tarihin',
      errorInvalidText: 'Astro 16 yaş ve üzeri içindir',
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final minutes = _minutes ?? 12 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: 'Doğum saatin',
    );
    if (picked != null) {
      setState(() {
        _minutes = picked.hour * 60 + picked.minute;
        _timeUnknown = false;
      });
    }
  }

  Future<void> _pickCity() async {
    final picked = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CityList(),
    );
    if (picked != null) setState(() => _city = picked);
  }

  Future<void> _save() async {
    await ref
        .read(appStateProvider.notifier)
        .saveBirth(
          BirthData(
            date: _date!,
            minutes: _timeUnknown ? null : _minutes,
            city: _city!,
          ),
        );
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final minutes = _minutes;
    return Scaffold(
      appBar: _saved == null ? null : AppBar(title: const Text('Doğum bilgim')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_saved == null) ...[
              const SizedBox(height: 32),
              Text(
                'Merhaba.',
                style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                'Haritanı çıkarmam için üç şey lazım. '
                'Hepsi telefonunda kalır, kimseye gönderilmez.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 32),
            ],
            _Field(
              label: 'Doğum tarihi',
              value: _date == null
                  ? null
                  : localizations.formatCompactDate(_date!),
              onTap: _pickDate,
            ),
            _Field(
              label: 'Doğum saati',
              value: _timeUnknown
                  ? 'Bilmiyorum'
                  : minutes == null
                  ? null
                  : localizations.formatTimeOfDay(
                      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
                      alwaysUse24HourFormat: true,
                    ),
              onTap: _pickTime,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Saatimi bilmiyorum'),
              subtitle: const Text(
                'Yükselen burcun hesaplanmaz, gerisi çalışır',
              ),
              value: _timeUnknown,
              onChanged: (value) => setState(() => _timeUnknown = value!),
            ),
            _Field(
              label: 'Doğduğun şehir',
              value: _city?.name,
              onTap: _pickCity,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _complete ? _save : null,
              child: Text(_saved == null ? 'Haritamı çıkar' : 'Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, required this.onTap});

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(
      value ?? 'Seç',
      style: Theme.of(context).textTheme.titleLarge,
    ),
    trailing: const Icon(Icons.chevron_right),
    shape: const Border(bottom: BorderSide(color: Color(0x331E2A32))),
    onTap: onTap,
  );
}

/// Lets "istanbul", "Istanbul" and "İstanbul" find the same city.
String _fold(String text) {
  const from = 'İIıŞşĞğÜüÖöÇç';
  const to = 'iiissgguuoocc';
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char.toLowerCase() : to[i]);
  }
  return buffer.toString();
}

class _CityList extends StatefulWidget {
  const _CityList();

  @override
  State<_CityList> createState() => _CityListState();
}

class _CityListState extends State<_CityList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = cities
        .where((c) => _fold(c.name).contains(_fold(_query)))
        .toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Şehir ara',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          Expanded(
            child: found.isEmpty
                ? const Center(
                    child: Text(
                      'Listede yok. En yakın büyük şehri seçebilirsin.',
                    ),
                  )
                : ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (context, i) => ListTile(
                      title: Text(found[i].name),
                      onTap: () => Navigator.pop(context, found[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
