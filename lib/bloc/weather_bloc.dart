// lib/bloc/weather_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/bloc/wather_event.dart';
import 'package:weather_app/data/static_weather_repo.dart';
// ignore: depend_on_referenced_packages, unused_import
import 'package:weather_app/data/static_weather_repository.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final StaticWeatherRepository weatherRepository;

  WeatherBloc(this.weatherRepository) : super(WeatherInitial()) {
    on<FetchWeatherForCity>((event, emit) async {
      emit(WeatherLoading());
      try {
        final weather = await weatherRepository.fetchWeather(event.city);
        emit(WeatherLoaded(weather));
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });
  }
}
