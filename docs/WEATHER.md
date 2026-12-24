# Weather and environmental indicators

The wide desktop sidebar includes a compact weather report above the footer.
It is available in the same six languages as the rest of the app and respects
the saved Celsius/Fahrenheit preference.

## Where the data comes from

- **Forecast and air quality:** [Open-Meteo](https://open-meteo.com/) public
  APIs (forecast, European air quality and CAMS pollen data). No API key is
  needed.
- **Approximate location:** a city-level position derived from the public IP
  address. The app tries, in order, `ipapi.co`, `get.geojs.io`, `ipinfo.io` and
  `ipwho.is`, using the first valid answer. This is not GPS and does not use a
  device location permission. The approximate location is kept only in memory
  for the current session and is not written to preferences.
- Weather requests are made when the app starts and when the user presses
  **Atualizar meteorologia**. The request sends the coordinates and a normal
  HTTP user agent; the providers also see the IP address making the call.

The weather sheet displays the source and the “approximate location by IP”
note. Network access is required; if every location or weather provider is
unavailable, the sidebar shows “Meteorologia indisponível” and a retry action
instead of invented weather.

## What is shown

- Today: temperature, condition, feels-like temperature, maximum/minimum.
- Forecast for today plus the next four days, with precipitation probability.
- Wind speed, gusts and direction in km/h; humidity.
- Mean sea-level pressure (barometer) and its 3-hour trend when available.
- European AQI and category, plus PM2.5.
- Pollen level from the highest concentration among alder, birch, grass,
  mugwort, olive and ragweed (CAMS pollen coverage is strongest in Europe;
  outside its coverage the value is shown as “—” rather than assumed low).
- A derived fire-weather risk and six derived event indicators: extreme heat,
  extreme cold, heavy snow, floods, thunderstorms/tornado and strong wind.
- A °C/°F toggle. The chosen unit is stored locally in the same preferences
  record as the other app settings.

The compact sidebar card shows the current temperature, condition, feels-like,
today's high/low and four upcoming days. Tapping **Ver previsão completa**
opens the full sheet with all indicators.

## Derived indicators, not official warnings

Open-Meteo is a forecast provider and does not issue official severe-weather
warnings. Farol therefore labels these values as **derived indicators**:

| Indicator | Watch | Warning |
|---|---|---|
| Extreme heat | apparent max ≥ 32 °C | ≥ 38 °C |
| Extreme cold | apparent min ≤ 0 °C | ≤ -10 °C |
| Heavy snow | snowfall ≥ 1 cm/day | ≥ 5 cm/day |
| Floods / heavy rain | precipitation ≥ 30 mm/day | ≥ 50 mm/day |
| Thunderstorms / tornado | WMO thunderstorm code ≥ 95, or CAPE ≥ 1500 J/kg without a thunderstorm code | WMO code ≥ 96 (thunderstorm with hail) |
| Strong wind | gust ≥ 60 km/h | ≥ 90 km/h |

The fire-weather risk is a small heuristic combining today's high temperature,
minimum humidity, wind gusts and rain; it is not the full Canadian Fire Weather
Index and must not be used for fire-safety decisions. The storm indicator is
not a tornado forecast: CAPE and thunderstorm codes only indicate conditions
favouring convection. Every derived row carries the on-screen note that it
does not replace official warnings.

## Privacy and limitations

See [PRIVACY.md](PRIVACY.md) for the full data map. Weather location is
approximate and session-only; no account, notification or device permission
is involved. Forecasts, air quality and pollen can be incomplete, delayed or
unavailable, and local conditions can differ from the model grid. Follow the
warnings of the competent local authorities.
