import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/forecast.dart';
import '../services/open_meteo_service.dart';
import '../utils/format.dart';

class ForecastScreen extends StatefulWidget {
  final City city;

  const ForecastScreen({super.key, required this.city});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final _service = OpenMeteoService();
  late Future<Forecast> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Forecast> _load() =>
      _service.getForecast(widget.city.latitude, widget.city.longitude);

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.city.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _refresh,
          ),
        ],
      ),
      body: FutureBuilder<Forecast>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: _ForecastView(city: widget.city, forecast: snapshot.data!),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 56),
                    const SizedBox(height: 12),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _ForecastView extends StatelessWidget {
  final City city;
  final Forecast forecast;

  const _ForecastView({required this.city, required this.forecast});

  @override
  Widget build(BuildContext context) {
    final hours = forecast.next24Hours();
    final today = forecast.current.time;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _CurrentCard(
          city: city,
          current: forecast.current,
          today: forecast.daily.isNotEmpty ? forecast.daily.first : null,
        ),
        const SizedBox(height: 24),
        const _SectionTitle('Próximas 24 horas'),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hours.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => _HourCard(hour: hours[i], isNow: i == 0),
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle('Próximos ${forecast.daily.length} dias'),
        const SizedBox(height: 8),
        for (final day in forecast.daily) _DayTile(day: day, today: today),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _CurrentCard extends StatelessWidget {
  final City city;
  final CurrentWeather current;
  final DailyForecast? today;

  const _CurrentCard({required this.city, required this.current, this.today});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(city.subtitle, style: text.bodyMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${fmtNum(current.temperature)}°C',
                  style: text.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                if (today != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '↑ ${fmtNum(today!.tempMax)}°  ↓ ${fmtNum(today!.tempMin)}°',
                      style: text.titleMedium,
                    ),
                  ),
              ],
            ),
            Text('Atualizado às ${timeLabel(current.time)}',
                style: text.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoChip(
                  icon: Icons.water_drop_outlined,
                  label: 'Umidade',
                  value: '${fmtNum(current.humidity)}%',
                ),
                _InfoChip(
                  icon: Icons.air,
                  label: 'Vento',
                  value: '${fmtNum(current.windSpeed, decimals: 1)} km/h',
                ),
                _InfoChip(
                  icon: Icons.umbrella_outlined,
                  label: 'Precipitação',
                  value: '${fmtNum(current.precipitation, decimals: 1)} mm',
                ),
                _InfoChip(
                  icon: Icons.grain,
                  label: 'Chuva',
                  value: '${fmtNum(current.rain, decimals: 1)} mm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                Text(value,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourCard extends StatelessWidget {
  final HourlyForecast hour;
  final bool isNow;

  const _HourCard({required this.hour, required this.isNow});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 84,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isNow ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(isNow ? 'Agora' : hourLabel(hour.time),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Icon(_rainIcon(hour.precipitationProbability)),
          Text('${fmtNum(hour.temperature)}°',
              style: Theme.of(context).textTheme.titleMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.water_drop, size: 14, color: Colors.blue),
              Text(' ${fmtNum(hour.precipitationProbability)}%',
                  style: const TextStyle(fontSize: 12)),
            ],
          ),
          Text('${fmtNum(hour.precipitation, decimals: 1)} mm',
              style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final DailyForecast day;
  final DateTime today;

  const _DayTile({required this.day, required this.today});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(weekdayLabel(day.date, today),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(dayMonth(day.date), style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        title: Text(
            'Máx ${fmtNum(day.tempMax)}°  ·  Mín ${fmtNum(day.tempMin)}°'),
        subtitle: Text(
          'Chuva: ${fmtNum(day.precipitationProbabilityMax)}%  ·  '
          '${fmtNum(day.precipitationSum, decimals: 1)} mm',
        ),
        trailing: Icon(_rainIcon(day.precipitationProbabilityMax), size: 32),
      ),
    );
  }
}

IconData _rainIcon(double? probability) {
  final p = probability ?? 0;
  if (p >= 70) return Icons.thunderstorm_outlined;
  if (p >= 40) return Icons.umbrella;
  if (p >= 20) return Icons.cloud_outlined;
  return Icons.wb_sunny_outlined;
}
