// ignore_for_file: deprecated_member_use, use_build_context_synchronously, unnecessary_brace_in_string_interps, duplicate_ignore

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // For date and time formatting
import 'package:shared_preferences/shared_preferences.dart'; // For storing last city

// You no longer need:
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:geolocator/geolocator.dart'; // If you're not using geolocation

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Ensures Flutter binding is initialized for SharedPreferences
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather Forecast App',
      // Define a custom theme for a more cohesive and beautiful look
      theme: ThemeData(
        brightness: Brightness.dark, // Overall dark theme
        primarySwatch: Colors.blue, // Primary color for app
        scaffoldBackgroundColor: Colors.transparent, // Transparent to show gradient background
        fontFamily: 'Inter', // Custom font if available, otherwise default
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // Transparent app bar
          elevation: 0, // No shadow
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        cardTheme: CardThemeData(
          // ignore: deprecated_member_use
          color: Colors.white.withOpacity(0.1), // Slightly transparent white for frosted look
          elevation: 8, // More pronounced shadow for depth
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), // More rounded corners for cards
          ),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: Colors.white, fontSize: 96, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.w600),
          displaySmall: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w500),
          headlineMedium: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w500),
          headlineSmall: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: Colors.white70, fontSize: 16),
          bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
          labelLarge: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white), // Default icon color for consistency
      ),
      home: const WelcomePage(),
    );
  }
}

/// ---------------------- PAGE 1: WELCOME -------------------------
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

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
              // You'll need to add 'assets/images/cloud_rain.png' to your project assets
              Image.asset(
                'assets/images/cloud_rain.png', // Placeholder icon for welcome
                height: 150,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.cloud_queue, size: 150, color: Colors.white); // Fallback icon
                },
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
                  // Navigate to the weather page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WeatherPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00), // Yellow button color
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // Rounded pill shape
                  ),
                  shadowColor: Colors.black.withOpacity(0.4),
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

/// ---------------------- PAGE 2: WEATHER -------------------------
class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();
  Map<String, dynamic>? currentWeather;
  Map<String, dynamic>? forecast;
  bool _isLoading = false;
  String _currentCity = "Addis Ababa"; // Default city

  // IMPORTANT: Replace 'YOUR_OPENWEATHERMAP_API_KEY' with your actual API key
  static const String apiKey = '178bf8a405ec1c885d2145644b6f19c6'; // Placeholder key

  @override
  void initState() {
    super.initState();
    _loadAndFetchWeather(); // Load last city and fetch weather on start
  }

  // Function to load the last searched city from SharedPreferences
  Future<void> _loadAndFetchWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_searched_city');
    if (lastCity != null && lastCity.isNotEmpty) {
      _currentCity = lastCity;
      _cityController.text = lastCity; // Set text controller if last city exists
      fetchWeather(lastCity);
    } else {
      // If no last city, fetch for the default city
      _cityController.text = _currentCity; // Set text controller to default
      fetchWeather(_currentCity);
    }
  }

  // Function to save the last searched city to SharedPreferences
  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_searched_city', city);
  }

  // Helper to determine the weather icon path based on OpenWeatherMap icon codes
  // Uses NetworkImage as per your original code's approach for live icons.
  // If you prefer local assets, you'll need to download icons and switch to Image.asset.
  String _getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }

  // Helper for weather icons that match the main weather conditions
  // Used for the large main weather icon
  String _getLargeWeatherIconPath(int conditionCode) {
    if (conditionCode >= 200 && conditionCode < 300) return 'assets/images/thunderstorm.png';
    if (conditionCode >= 300 && conditionCode < 400) return 'assets/images/drizzle.png';
    if (conditionCode >= 500 && conditionCode < 600) return 'assets/images/rain.png';
    if (conditionCode >= 600 && conditionCode < 700) return 'assets/images/snow.png';
    if (conditionCode >= 700 && conditionCode < 800) return 'assets/images/mist.png';
    if (conditionCode == 800) return 'assets/images/sun.png';
    if (conditionCode > 800) return 'assets/images/cloud.png';
    return 'assets/images/sun_cloud_rain.png'; // Default if none match
  }

  Future<void> fetchWeather(String city) async {
    if (apiKey == 'YOUR_OPENWEATHERMAP_API_KEY') { // Check if API key is default placeholder
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please replace YOUR_OPENWEATHERMAP_API_KEY with your actual API key!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      currentWeather = null; // Clear previous data
      forecast = null;
    });

    try {
      // Step 1: Get current weather to fetch coordinates
      final urlCurrent =
          "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
      final responseCurrent = await http.get(Uri.parse(urlCurrent));

      if (responseCurrent.statusCode == 200) {
        final data = json.decode(responseCurrent.body);
        final lat = data['coord']['lat'];
        final lon = data['coord']['lon'];

        // Step 2: Get One Call forecast using coordinates
        // Exclude hourly here as we are building a separate hourly list
        final urlForecast =
            "https://api.openweathermap.org/data/2.5/onecall?lat=$lat&lon=$lon&exclude=minutely,alerts&appid=$apiKey&units=metric";
        final responseForecast = await http.get(Uri.parse(urlForecast));

        if (responseForecast.statusCode == 200) {
          setState(() {
            currentWeather = data;
            forecast = json.decode(responseForecast.body);
            _currentCity = city; // Update the current city being displayed
          });
          _saveLastCity(city); // Save the successfully searched city
        } else {
          throw Exception('Failed to load forecast data: ${responseForecast.statusCode}');
        }
      } else {
        throw Exception('City not found or failed to load current weather: ${responseCurrent.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}')),
      );
      setState(() {
        currentWeather = null;
        forecast = null;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Helper to get hourly icon (using network images based on OpenWeatherMap icon code)
  Widget _buildHourlyIcon(String iconCode) {
    return Image.network(
      _getWeatherIconUrl(iconCode),
      height: 40,
      width: 40,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(Icons.cloud, color: Colors.white, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic gradient background based on current weather condition
    Color startColor = const Color(0xFF8E2DE2); // Default purple
    Color endColor = const Color(0xFF4A00E0);   // Default dark purple

    if (currentWeather != null) {
      String mainCondition = currentWeather!['weather'][0]['main'].toLowerCase();
      if (mainCondition.contains('rain') || mainCondition.contains('drizzle') || mainCondition.contains('thunderstorm')) {
        startColor = const Color(0xFF283593); // Darker blue for rain
        endColor = const Color(0xFF1A237E);
      } else if (mainCondition.contains('clear')) {
        startColor = const Color(0xFFFF8C00); // Orange for clear
        endColor = const Color(0xFFFF7043);
      } else if (mainCondition.contains('clouds')) {
        startColor = const Color(0xFF42A5F5); // Lighter blue for clouds
        endColor = const Color(0xFF2196F3);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentCity, style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: Colors.transparent, // AppBar background matches body gradient
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 28),
            onPressed: () {
              fetchWeather(_cityController.text);
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline, size: 28),
            onPressed: () {
              if (forecast != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailsPage(forecast: forecast!),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please search for a city first!')),
                );
              }
            },
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, // Stretch children to fill width
              children: [
                // Search bar
                TextField(
                  controller: _cityController,
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      fetchWeather(value);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Enter city',
                    labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                    hintText: 'e.g. London, New York',
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none, // No border for cleaner look
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white, width: 2), // Highlight on focus
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.15), // Semi-transparent fill
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _isLoading ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2.0),
                    ) : null,
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 30),

                // Current weather display
                if (currentWeather != null && !_isLoading)
                  Column(
                    children: [
                      // Current main weather icon
                      Image.asset(
                        _getLargeWeatherIconPath(currentWeather!['weather'][0]['id']),
                        height: 180,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to network if local asset not found or for general error
                          return Image.network(
                            _getWeatherIconUrl(currentWeather!['weather'][0]['icon']),
                            height: 180,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(Icons.cloud, size: 180, color: Colors.white),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${currentWeather!['main']['temp'].round()}°C',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 80),
                      ),
                      Text(
                        currentWeather!['weather'][0]['description'].toString().toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Feels like: ${currentWeather!['main']['feels_like'].round()}°C',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        'Max: ${currentWeather!['main']['temp_max'].round()}°C, Min: ${currentWeather!['main']['temp_min'].round()}°C',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 40),

                      // ADDED HOUSE ICON HERE
                      Image.asset(
                        'assets/images/house_icon.png', // <--- Path to your house icon
                        height: 100, // Adjust size as needed to match picture
                        width: 100,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.house, size: 100, color: Colors.white); // Fallback
                        },
                      ),
                      const SizedBox(height: 40), // Spacing after the house icon

                    ],
                  )
                else if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 50.0),
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                else
                  Center(
                    child: Text(
                      'Search for a city to get weather info!',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Hourly forecast (only if data is available)
                if (forecast != null && forecast!['hourly'] != null && forecast!['hourly'].isNotEmpty) ...[
                  const Text('Hourly Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 15),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: (forecast!['hourly'] as List).take(12).length, // Show next 12 hours
                      itemBuilder: (context, index) {
                        final hourData = forecast!['hourly'][index];
                        final time = DateTime.fromMillisecondsSinceEpoch(hourData['dt'] * 1000);
                        final temp = hourData['temp'].round();
                        final iconCode = hourData['weather'][0]['icon'];

                        return Card(
                          margin: const EdgeInsets.only(right: 12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(DateFormat('h a').format(time), style: Theme.of(context).textTheme.bodyMedium),
                                _buildHourlyIcon(iconCode),
                                Text('$temp°C', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------------- PAGE 3: DETAILS (7-Day Forecast) -------------------------
class DetailsPage extends StatelessWidget {
  final Map<String, dynamic> forecast;

  const DetailsPage({super.key, required this.forecast});

  // Helper to determine the weather icon path for daily forecast (using network images)
  Widget _buildDailyIcon(String iconCode) {
    return Image.network(
      'https://openweathermap.org/img/wn/$iconCode.png',
      height: 50,
      width: 50,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(Icons.cloud, color: Colors.white, size: 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daily = forecast['daily'];

    // Determine gradient colors for DetailsPage (can be static or dynamic)
    Color startColor = const Color(0xFF8E2DE2); // Default purple
    Color endColor = const Color(0xFF4A00E0);   // Default dark purple

    // You could make this dynamic based on the *first* day's forecast here
    // For simplicity, keeping it static or inheriting a default.
    // E.g., if (daily.isNotEmpty && daily[0]['weather'][0]['main'].toLowerCase().contains('rain')) { ... }


    return Scaffold(
      appBar: AppBar(
        title: Text('7-Day Forecast', style: Theme.of(context).textTheme.headlineSmall),
        backgroundColor: Colors.transparent, // Match body gradient
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: daily.length, // Display all available daily forecasts
            itemBuilder: (context, index) {
              final day = daily[index];
              final date = DateTime.fromMillisecondsSinceEpoch(day['dt'] * 1000);
              final tempMin = day['temp']['min'].round();
              final tempMax = day['temp']['max'].round();
              final mainCondition = day['weather'][0]['main'];
              final iconCode = day['weather'][0]['icon'];

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    children: [
                      _buildDailyIcon(iconCode), // Icon for the day
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('EEEE, MMM d').format(date), // e.g., "Monday, Jul 22"
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              mainCondition,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${tempMax}°C / ${tempMin}°C',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
