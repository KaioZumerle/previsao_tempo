double? _toDouble(dynamic v) => v == null ? null : (v as num).toDouble();

List<double?> _doubleList(dynamic v) =>
    (v as List<dynamic>? ?? const []).map(_toDouble).toList();

List<DateTime> _dateList(dynamic v) => (v as List<dynamic>? ?? const [])
    .map((e) => DateTime.parse(e as String))
    .toList();

double? _at(List<double?> list, int i) => i < list.length ? list[i] : null;

class CurrentWeather {
  final DateTime time;
  final double? temperature;
  final double? humidity;
  final double? precipitation;
  final double? rain;
  final double? windSpeed;

  const CurrentWeather({
    required this.time,
    this.temperature,
    this.humidity,
    this.precipitation,
    this.rain,
    this.windSpeed,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: DateTime.parse(json['time'] as String),
      temperature: _toDouble(json['temperature_2m']),
      humidity: _toDouble(json['relative_humidity_2m']),
      precipitation: _toDouble(json['precipitation']),
      rain: _toDouble(json['rain']),
      windSpeed: _toDouble(json['wind_speed_10m']),
    );
  }
}

class HourlyForecast {
  final DateTime time;
  final double? temperature;
  final double? precipitationProbability;
  final double? precipitation;
  final double? rain;

  const HourlyForecast({
    required this.time,
    this.temperature,
    this.precipitationProbability,
    this.precipitation,
    this.rain,
  });
}

class DailyForecast {
  final DateTime date;
  final double? tempMax;
  final double? tempMin;
  final double? precipitationSum;
  final double? precipitationProbabilityMax;

  const DailyForecast({
    required this.date,
    this.tempMax,
    this.tempMin,
    this.precipitationSum,
    this.precipitationProbabilityMax,
  });
}

class Forecast {
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const Forecast({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final h = json['hourly'] as Map<String, dynamic>;
    final hTimes = _dateList(h['time']);
    final hTemp = _doubleList(h['temperature_2m']);
    final hProb = _doubleList(h['precipitation_probability']);
    final hPrec = _doubleList(h['precipitation']);
    final hRain = _doubleList(h['rain']);

    final d = json['daily'] as Map<String, dynamic>;
    final dTimes = _dateList(d['time']);
    final dMax = _doubleList(d['temperature_2m_max']);
    final dMin = _doubleList(d['temperature_2m_min']);
    final dSum = _doubleList(d['precipitation_sum']);
    final dProb = _doubleList(d['precipitation_probability_max']);

    return Forecast(
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      hourly: [
        for (var i = 0; i < hTimes.length; i++)
          HourlyForecast(
            time: hTimes[i],
            temperature: _at(hTemp, i),
            precipitationProbability: _at(hProb, i),
            precipitation: _at(hPrec, i),
            rain: _at(hRain, i),
          ),
      ],
      daily: [
        for (var i = 0; i < dTimes.length; i++)
          DailyForecast(
            date: dTimes[i],
            tempMax: _at(dMax, i),
            tempMin: _at(dMin, i),
            precipitationSum: _at(dSum, i),
            precipitationProbabilityMax: _at(dProb, i),
          ),
      ],
    );
  }

  List<HourlyForecast> next24Hours() {
    final now = current.time;
    final hourStart = DateTime(now.year, now.month, now.day, now.hour);
    var start = hourly.indexWhere((e) => !e.time.isBefore(hourStart));
    if (start < 0) start = 0;
    return hourly.skip(start).take(24).toList();
  }
}
