// lib/bloc/weather_event.dart

import 'package:equatable/equatable.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object> get props => [];
}

class FetchWeatherForCity extends WeatherEvent {
  final String city;

  const FetchWeatherForCity(this.city);

  @override
  List<Object> get props => [city];
}
