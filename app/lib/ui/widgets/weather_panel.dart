import '../../core/material.dart';
import '../../domain/weather.dart';
import '../../l10n/farol_strings.dart';
import '../../state/app_state.dart';

String _temperature(double celsius, bool fahrenheit) {
  final value = fahrenheit ? (celsius * 9 / 5) + 32 : celsius;
  return '${value.round()}°${fahrenheit ? 'F' : 'C'}';
}

String _conditionLabel(FarolStrings s, WeatherCondition condition) {
  final key = switch (condition) {
    WeatherCondition.clear => 'weather_condition_clear',
    WeatherCondition.mostlyClear => 'weather_condition_mostly_clear',
    WeatherCondition.partlyCloudy => 'weather_condition_partly_cloudy',
    WeatherCondition.overcast => 'weather_condition_overcast',
    WeatherCondition.fog => 'weather_condition_fog',
    WeatherCondition.drizzle => 'weather_condition_drizzle',
    WeatherCondition.rain => 'weather_condition_rain',
    WeatherCondition.snow => 'weather_condition_snow',
    WeatherCondition.thunderstorm => 'weather_condition_thunderstorm',
    WeatherCondition.unknown => 'weather_condition_unknown',
  };
  return s.t(key);
}

String _levelLabel(FarolStrings s, int level) {
  final keys = [
    'weather_level_low',
    'weather_level_moderate',
    'weather_level_high',
    'weather_level_very_high',
  ];
  return s.t(keys[level.clamp(0, 3)]);
}

String _windDirection(int degrees) => '${degrees.round() % 360}°';

IconData _conditionIcon(WeatherCondition condition, {bool isDay = true}) {
  return switch (condition) {
    WeatherCondition.clear =>
      isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
    WeatherCondition.mostlyClear => Icons.wb_sunny_outlined,
    WeatherCondition.partlyCloudy => Icons.wb_cloudy_rounded,
    WeatherCondition.overcast => Icons.cloud_rounded,
    WeatherCondition.fog => Icons.blur_on_rounded,
    WeatherCondition.drizzle => Icons.grain_rounded,
    WeatherCondition.rain => Icons.water_drop_rounded,
    WeatherCondition.snow => Icons.ac_unit_rounded,
    WeatherCondition.thunderstorm => Icons.thunderstorm_rounded,
    WeatherCondition.unknown => Icons.cloud_queue_rounded,
  };
}

IconData _riskIcon(WeatherRiskKind kind) {
  return switch (kind) {
    WeatherRiskKind.heat => Icons.wb_sunny_rounded,
    WeatherRiskKind.cold => Icons.severe_cold_rounded,
    WeatherRiskKind.snow => Icons.ac_unit_rounded,
    WeatherRiskKind.flood => Icons.water_rounded,
    WeatherRiskKind.storm => Icons.thunderstorm_rounded,
    WeatherRiskKind.wind => Icons.air_rounded,
  };
}

String _riskLabel(FarolStrings s, WeatherRiskKind kind) {
  return s.t(switch (kind) {
    WeatherRiskKind.heat => 'weather_risk_heat',
    WeatherRiskKind.cold => 'weather_risk_cold',
    WeatherRiskKind.snow => 'weather_risk_snow',
    WeatherRiskKind.flood => 'weather_risk_flood',
    WeatherRiskKind.storm => 'weather_risk_storm',
    WeatherRiskKind.wind => 'weather_risk_wind',
  });
}

Color _riskColor(ColorScheme scheme, int level) {
  if (level >= 2) return scheme.error;
  if (level == 1) return scheme.tertiary;
  return scheme.onSurfaceVariant;
}

/// Compact smartphone-style weather summary shown above the sidebar footer.
class WeatherSidebarCard extends StatelessWidget {
  const WeatherSidebarCard({super.key, required this.state});

  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.l10n;
    final report = state.weatherReport;

    if (report == null) {
      if (state.weatherFailed && !state.isLoadingWeather) {
        return _WeatherShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeatherEyebrow(s: s),
              const SizedBox(height: 7),
              Text(
                s.t('weather_unavailable'),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: state.refreshWeather,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(s.t('retry')),
              ),
            ],
          ),
        );
      }
      return _WeatherShell(
        child: Row(
          children: [
            const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                s.t('weather_loading'),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
            ),
          ],
        ),
      );
    }

    final today = report.days.first;
    final fahrenheit = state.preferences.useFahrenheit;
    final temp = _temperature(report.temperatureC, fahrenheit);
    final high = _temperature(today.maxC, fahrenheit);
    final low = _temperature(today.minC, fahrenheit);
    final feels = _temperature(report.apparentC, fahrenheit);

    return _WeatherShell(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showWeatherDetailsSheet(context, state),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _WeatherEyebrow(s: s)),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  report.location.city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      _conditionIcon(report.condition, isDay: report.isDay),
                      size: 35,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            temp,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _conditionLabel(s, report.condition),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.t('weather_feels_like', {'temp': feels}),
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  s.t('weather_high_low', {'high': high, 'low': low}),
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final day in report.days.skip(1).take(4))
                      Expanded(
                        child: _ForecastMini(
                          day: day,
                          fahrenheit: fahrenheit,
                          s: s,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  s.t('weather_details'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherEyebrow extends StatelessWidget {
  const _WeatherEyebrow({required this.s});

  final FarolStrings s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.cloud_outlined, size: 14, color: scheme.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            s.t('weather_title').toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.05,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeatherShell extends StatelessWidget {
  const _WeatherShell({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
      ),
      child: child,
    );
  }
}

class _ForecastMini extends StatelessWidget {
  const _ForecastMini({
    required this.day,
    required this.fahrenheit,
    required this.s,
  });

  final WeatherDay day;
  final bool fahrenheit;
  final FarolStrings s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s.shortWeekday(day.date),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 3),
        Icon(
          _conditionIcon(weatherConditionFromCode(day.weatherCode)),
          size: 17,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 3),
        Text(
          '${_temperature(day.maxC, fahrenheit).replaceAll('°C', '°').replaceAll('°F', '°')}/'
          '${_temperature(day.minC, fahrenheit).replaceAll('°C', '°').replaceAll('°F', '°')}',
          maxLines: 1,
          style: theme.textTheme.labelSmall?.copyWith(fontSize: 9.5),
        ),
      ],
    );
  }
}

Future<void> showWeatherDetailsSheet(
  BuildContext context,
  FarolAppState state,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 760),
    builder: (context) => ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final report = state.weatherReport;
        if (report == null) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(context.l10n.t('weather_unavailable')),
          );
        }
        return _WeatherDetailsBody(state: state, report: report);
      },
    ),
  );
}

class _WeatherDetailsBody extends StatelessWidget {
  const _WeatherDetailsBody({required this.state, required this.report});

  final FarolAppState state;
  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.l10n;
    final fahrenheit = state.preferences.useFahrenheit;
    final today = report.days.first;
    final countryCode = report.location.countryCode.trim();
    final country = countryCode.isEmpty
        ? report.location.country
        : s.countryName(countryCode);
    final place = country.isEmpty
        ? report.location.city
        : '${report.location.city}, $country';
    final pressureTrend = report.pressureTrend3h;
    final pressureLabel = pressureTrend == null
        ? null
        : pressureTrend > 0.5
        ? s.t('weather_pressure_rising')
        : pressureTrend < -0.5
        ? s.t('weather_pressure_falling')
        : s.t('weather_pressure_steady');
    final aqi = report.europeanAqi;
    final aqiLevel = report.airQualityLevel;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('weather_title'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (state.isLoadingWeather)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                IconButton(
                  onPressed: state.isLoadingWeather
                      ? null
                      : state.refreshWeather,
                  tooltip: s.t('weather_refresh'),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            Text(
              place,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              s.t('weather_location_approx'),
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _conditionIcon(report.condition, isDay: report.isDay),
                  size: 56,
                  color: scheme.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _temperature(report.temperatureC, fahrenheit),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontSize: 46,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _conditionLabel(s, report.condition),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.t('weather_feels_like', {'temp': _temperature(report.apparentC, fahrenheit)})} · '
                        '${s.t('weather_high_low', {'high': _temperature(today.maxC, fahrenheit), 'low': _temperature(today.minC, fahrenheit)})}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('°C')),
                    ButtonSegment(value: true, label: Text('°F')),
                  ],
                  selected: {fahrenheit},
                  onSelectionChanged: (values) =>
                      state.setWeatherFahrenheit(values.first),
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: WidgetStatePropertyAll(
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(s.t('weather_next_days'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < report.days.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _ForecastTile(
                        day: report.days[i],
                        label: i == 0
                            ? s.t('weather_today')
                            : s.shortWeekday(report.days[i].date),
                        fahrenheit: fahrenheit,
                        selected: i == 0,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              s.t('weather_details_section'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MetricCard(
                      width: width,
                      icon: Icons.air_rounded,
                      label: s.t('weather_wind'),
                      value: '${report.windKph.round()} km/h',
                      detail:
                          '${s.t('weather_gusts', {'speed': '${report.windGustKph.round()} km/h'})} · '
                          '${_windDirection(report.windDirectionDegrees)}',
                    ),
                    _MetricCard(
                      width: width,
                      icon: Icons.speed_rounded,
                      label: s.t('weather_pressure'),
                      value: '${report.pressureHpa.round()} hPa',
                      detail: pressureLabel,
                    ),
                    _MetricCard(
                      width: width,
                      icon: Icons.water_drop_outlined,
                      label: s.t('weather_humidity'),
                      value: '${report.humidityPercent.round()}%',
                    ),
                    _MetricCard(
                      width: width,
                      icon: Icons.eco_outlined,
                      label: s.t('weather_air_quality'),
                      value: aqi == null ? '—' : '$aqi EAQI',
                      detail: aqiLevel == null
                          ? null
                          : s.t('weather_aqi_$aqiLevel'),
                    ),
                    _MetricCard(
                      width: width,
                      icon: Icons.local_florist_outlined,
                      label: s.t('weather_pollen'),
                      value: report.pollenLevel == null
                          ? '—'
                          : _levelLabel(s, report.pollenLevel!),
                      detail: report.pollenMax == null
                          ? null
                          : '${report.pollenMax!.round()} gr/m³',
                    ),
                    _MetricCard(
                      width: width,
                      icon: Icons.local_fire_department_outlined,
                      label: s.t('weather_fire_risk'),
                      value: _levelLabel(s, report.fireRisk),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            Text(s.t('weather_risks'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Column(
              children: [
                for (final risk in report.risks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          _riskIcon(risk.kind),
                          size: 18,
                          color: _riskColor(scheme, risk.level),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _riskLabel(s, risk.kind),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _riskColor(
                              scheme,
                              risk.level,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.t('weather_risk_level_${risk.level.clamp(0, 2)}'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _riskColor(scheme, risk.level),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              s.t('weather_risk_note'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${s.t('weather_data_source')} · ${s.t('weather_location_approx')}',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.t('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastTile extends StatelessWidget {
  const _ForecastTile({
    required this.day,
    required this.label,
    required this.fahrenheit,
    required this.selected,
  });

  final WeatherDay day;
  final String label;
  final bool fahrenheit;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.7)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? scheme.primary.withValues(alpha: 0.45)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Icon(
            _conditionIcon(weatherConditionFromCode(day.weatherCode)),
            size: 21,
            color: scheme.primary,
          ),
          const SizedBox(height: 4),
          Text(
            '${_temperature(day.maxC, fahrenheit)} / '
            '${_temperature(day.minC, fahrenheit)}',
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
          ),
          if (day.precipitationProbability > 0) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop_outlined,
                  size: 10,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 2),
                Text(
                  '${day.precipitationProbability.round()}%',
                  style: theme.textTheme.labelSmall?.copyWith(fontSize: 9),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: scheme.primary),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 2),
              Text(
                detail!,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
