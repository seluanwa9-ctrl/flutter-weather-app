// lib/screens/current_weather_screen.dart

// ignore_for_file: duplicate_import

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/bloc/weather_bloc.dart';
import 'package:weather_app/bloc/weather_state.dart';
import 'package:weather_app/bloc/weather_bloc.dart';
import 'package:weather_app/bloc/weather_state.dart';
import 'package:weather_app/models/weather_models.dart'; // Import models

class CurrentWeatherScreen extends StatelessWidget {
  const CurrentWeatherScreen({super.key});

  // Helper to determine the weather icon path based on OpenWeatherMap condition codes
  String _getWeatherIconPath(int code) {
    // These are placeholder paths. You need to provide your image assets.
    // Ensure you have these images in 'assets/images/' folder.
    if (code >= 200 && code < 300) return 'assets/images/thunderstorm.png'; // Thunderstorm
    if (code >= 300 && code < 400) return 'assets/images/drizzle.png';     // Drizzle
    if (code >= 500 && code < 600) return 'assets/images/rain.png';         // Rain
    if (code >= 600 && code < 700) return 'assets/images/snow.png';         // Snow
    if (code >= 700 && code < 800) return 'assets/images/mist.png';         // Atmosphere (Mist/Fog)
    if (code == 800) return 'assets/images/sun.png';                     // Clear sky
    if (code > 800) return 'assets/images/cloud.png';                   // Clouds
    return 'assets/images/sun_cloud_rain.png'; // Default
  }

  // Placeholder for hourly forecast icons (you can refine this based on actual conditions)
  String _getHourlyIconPath(String condition) {
    if (condition.toLowerCase().contains('rain')) {
      return 'assets/images/small_rain.png';
    } else if (condition.toLowerCase().contains('clouds')) {
      return 'assets/images/small_cloud.png';
    } else if (condition.toLowerCase().contains('clear')) {
      return 'assets/images/small_sun.png';
    }
    return 'assets/images/small_rain.png'; // Default
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          // Dynamic gradient based on weather condition
          Color startColor = const Color(0xFF8E2DE2); // Default purple
          Color endColor = const Color(0xFF4A00E0);   // Default dark purple

          if (state is WeatherLoaded) {
            if (state.weather.main.toLowerCase().contains('rain') ||
                state.weather.main.toLowerCase().contains('drizzle') ||
                state.weather.main.toLowerCase().contains('thunderstorm')) {
              startColor = const Color(0xFF283593); // Darker blue for rain
              endColor = const Color(0xFF1A237E);
            } else if (state.weather.main.toLowerCase().contains('clear')) {
              startColor = const Color(0xFFFF8C00); // Orange for clear
              endColor = const Color(0xFFFF7043);
            } else if (state.weather.main.toLowerCase().contains('clouds')) {
              startColor = const Color(0xFF42A5F5); // Lighter blue for clouds
              endColor = const Color(0xFF2196F3);
            }
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [startColor, endColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView( // Make the entire screen scrollable
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Bar (Location, Search, Menu)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('North America', style: Theme.of(context).textTheme.headlineSmall),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.search, size: 28),
                              onPressed: () {
                                // Implement search functionality (e.g., show dialog)
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.menu, size: 28),
                              onPressed: () {
                                // Implement menu functionality
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Main Weather Display (Image, Temp, Precipitations)
                    if (state is WeatherLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (state is WeatherLoaded)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Image.asset(
                              _getWeatherIconPath(state.weather.conditionCode),
                              height: 150,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "${state.weather.tempC.round()}°",
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 80),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Precipitations', // This text is hardcoded from image
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'Max: ${state.weather.tempMaxC.round()}° Min: ${state.weather.tempMinC.round()}°',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                        ],
                      )
                    else if (state is WeatherError)
                      Center(child: Text(state.message, style: const TextStyle(color: Colors.red))),

                    const SizedBox(height: 40),

                    // "Today" and Date Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Today', style: Theme.of(context).textTheme.headlineSmall),
                        if (state is WeatherLoaded)
                          Text(
                            DateFormat('MMM d, EEE').format(state.weather.date), // "July 21, Mon"
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white70),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Hourly Forecast List
                    if (state is WeatherLoaded)
                      SizedBox(
                        height: 120, // Fixed height for horizontal ListView
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.weather.hourlyForecast.length,
                          itemBuilder: (context, index) {
                            final hourly = state.weather.hourlyForecast[index];
                            return Card(
                              margin: const EdgeInsets.only(right: 12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Text(
                                      DateFormat('HH:mm').format(hourly.time), // e.g., "10:00"
                                      style: Theme.of(context).textTheme.bodyLarge,
                                    ),
                                    Image.asset(
                                      _getHourlyIconPath(hourly.condition),
                                      height: 40,
                                      width: 40,
                                      fit: BoxFit.contain,
                                    ),
                                    Text(
                                      "${hourly.temp.round()}°C",
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 18),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 40),

                    // Button to 7-Day Forecast Screen
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to the 7-day forecast screen
                          Navigator.pushNamed(context, '/seven_day_forecast');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8E2DE2), // Purple button
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          shadowColor: Colors.black.withAlpha((255 * 0.4).round()),
                          elevation: 8,
                        ),
                        child: Text(
                          'View 7-Day Forecast',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
