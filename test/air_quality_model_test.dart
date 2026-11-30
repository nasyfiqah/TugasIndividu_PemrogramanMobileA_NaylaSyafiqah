import 'package:flutter_test/flutter_test.dart';

import 'package:air_quality_app/models/air_quality_model.dart';

void main() {
  test('fromJson membaca data WAQI dengan benar', () {
    final json = {
      'status': 'ok',
      'data': {
        'aqi': 57,
        'dominentpol': 'pm25',
        'city': {'name': 'Jakarta'},
        'iaqi': {
          'pm25': {'v': 57},
          't': {'v': 29.5},
          'h': {'v': 78},
        },
        'time': {'s': '2026-11-30 21:00:00'},
      },
    };

    final result = AirQuality.fromJson(json);

    expect(result.aqi, 57);
    expect(result.cityName, 'Jakarta');
    expect(result.pm25, 57);
    expect(result.pm10, isNull); // tidak ada di JSON
    expect(result.temperature, 29.5);
    expect(result.category, 'Sedang');
  });

  test('aqi berupa "-" dianggap tidak tersedia', () {
    final json = {
      'status': 'ok',
      'data': {'aqi': '-', 'city': {'name': 'X'}},
    };

    final result = AirQuality.fromJson(json);

    expect(result.aqi, -1);
    expect(result.category, 'Data tidak tersedia');
  });
}
