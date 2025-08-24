// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  // Helper to determine the weather icon path based on a condition string
  String _getWeatherIconPath(String condition) {
    // Placeholder image paths for demonstration.
    // Replace with your actual image assets.
    if (condition.toLowerCase().contains('rain')) {
      return 'assets/images/cloud_rain.png';
    } else if (condition.toLowerCase().contains('clouds')) {
      return 'assets/images/cloud.png';
    } else if (condition.toLowerCase().contains('clear')) {
      return 'assets/images/sun.png';
    }
    return 'assets/images/cloud_rain.png'; // Default for splash screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          // Gradient background as seen in the image
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2), // Purple start
              Color(0xFF4A00E0), // Darker purple end
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Weather icon - placeholder for an image like in the splash screen
              Image.asset(
                _getWeatherIconPath('rain'), // Example: assuming initial rain icon
                height: 150,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 30),
              // "Weather Forecasts" text
              Text(
                'Weather\nForecasts',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      height: 1.2, // Line height adjustment
                    ),
              ),
              const SizedBox(height: 50),
              // "Get Start" Button
              ElevatedButton(
                onPressed: () {
                  // Navigate to the current weather screen
                  Navigator.pushReplacementNamed(context, '/current_weather');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00), // Yellow button color
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // Rounded pill shape
                  ),
                  shadowColor: Colors.black.withAlpha(102),
                  elevation: 10,
                ),
                child: Text(
                  'Get Start',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.black87, // Dark text for contrast
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
