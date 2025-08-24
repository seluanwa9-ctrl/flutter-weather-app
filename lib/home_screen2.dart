// ignore_for_file: deprecated_member_use, use_build_context_synchronously, unnecessary_brace_in_string_interps, duplicate_ignore, unused_field

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather Forecast App',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle:
              TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        cardTheme: CardTheme.of(context).copyWith(
          color: Colors.white.withOpacity(0.1),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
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
        iconTheme: const IconThemeData(color: Colors.white),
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
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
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
              Image.asset(
                'assets/images/cloud_rain.png', // Placeholder icon for welcome
                height: 150,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.cloud_queue, size: 150, color: Colors.white);
                },
              ),
              const SizedBox(height: 30),
              Text(
                'Weather\nForecasts',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MainAppScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  shadowColor: Colors.black.withOpacity(0.4),
                  elevation: 10,
                ),
                child: Text(
                  'Get Start',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.black87,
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

/// ---------------------- PAGE 2: MAIN APP SCREEN WITH BOTTOM NAV BAR -------------------------
class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  // Pages corresponding to the bottom navigation bar
  final List<Widget> _pages = [
    const WeatherHomePage(),
    const SearchPage(),
    const FeedbackPage(),
    const NotificationsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index); // Use jumpToPage for no animation between tabs
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.rate_review_outlined),
            label: 'Feedback',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            label: 'Notifications',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFFFCC00),
        unselectedItemColor: Colors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
      extendBody: true,
    );
  }
}

/// ---------------------- PAGE 3: WEATHER HOME PAGE -------------------------
class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  Map<String, dynamic>? weatherData;
  bool _isLoading = false;
  String _currentCity = "Addis Ababa";
  final TextEditingController _cityController = TextEditingController();

  static const String apiKey = '9516543878a647e592e174619242705';

  @override
  void initState() {
    super.initState();
    _loadAndFetchWeather();
  }

  Future<void> _loadAndFetchWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_searched_city');
    if (lastCity != null && lastCity.isNotEmpty) {
      _currentCity = lastCity;
      fetchWeather(lastCity);
    } else {
      fetchWeather(_currentCity);
    }
  }

  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_searched_city', city);
  }

  String _getLargeWeatherIconPath(int conditionCode, bool isDay) {
    String baseName;
    if (conditionCode == 1000) {
      baseName = isDay ? 'sun' : 'moon';
    } else if (conditionCode == 1003 || conditionCode == 1006 || conditionCode == 1009) {
      baseName = isDay ? 'sun_cloud' : 'moon_cloud';
    } else if (conditionCode >= 1063 && conditionCode <= 1198) {
      baseName = 'rain';
    } else if (conditionCode >= 1210 && conditionCode <= 1225) {
      baseName = 'snow';
    } else if (conditionCode >= 1273) {
      baseName = 'thunderstorm';
    } else {
      baseName = 'sun_cloud_rain';
    }
    return 'assets/images/$baseName.png';
  }

  Future<void> fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      weatherData = null;
    });

    try {
      final url = "https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$city&days=7";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          weatherData = data;
          _currentCity = data['location']['name'];
        });
        _saveLastCity(city);
      } else {
        throw Exception('City not found or failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}')),
      );
      setState(() {
        weatherData = null;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Function to show the App Grid options
  void _showAppGridOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardTheme.color, // Use theme's card color
          title: Text(
            'App Options',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.white70),
                title: Text('Settings', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsPage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.map_outlined, color: Colors.white70),
                title: Text('Weather Map', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WeatherMapPage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.white70),
                title: Text('About App', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AboutAppPage()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Color startColor = const Color(0xFF8E2DE2);
    Color endColor = const Color(0xFF4A00E0);

    if (weatherData != null) {
      final String conditionText = weatherData!['current']['condition']['text'].toLowerCase();
      if (conditionText.contains('rain') || conditionText.contains('drizzle') || conditionText.contains('thunder')) {
        startColor = const Color(0xFF283593);
        endColor = const Color(0xFF1A237E);
      } else if (conditionText.contains('sunny') || conditionText.contains('clear')) {
        startColor = const Color(0xFFFF8C00);
        endColor = const Color(0xFFFF7043);
      } else if (conditionText.contains('cloudy') || conditionText.contains('overcast')) {
        startColor = const Color(0xFF42A5F5);
        endColor = const Color(0xFF2196F3);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentCity, style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.apps_outlined, size: 28), // The 4-dot icon
          onPressed: () {
            _showAppGridOptions(context); // Show the app grid options
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 28),
            onPressed: () {
              fetchWeather(_currentCity);
            },
          ),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (weatherData != null && !_isLoading)
                  Column(
                    children: [
                      Image.asset(
                        _getLargeWeatherIconPath(
                          weatherData!['current']['condition']['code'],
                          weatherData!['current']['is_day'] == 1,
                        ),
                        height: 180,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            'https:${weatherData!['current']['condition']['icon']}',
                            height: 180,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.cloud, size: 180, color: Colors.white),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${weatherData!['current']['temp_c'].round()}°C',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 80),
                      ),
                      Text(
                        weatherData!['current']['condition']['text'].toString().toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Feels like: ${weatherData!['current']['feelslike_c'].round()}°C',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        'Max: ${weatherData!['forecast']['forecastday'][0]['day']['maxtemp_c'].round()}°C, Min: ${weatherData!['forecast']['forecastday'][0]['day']['mintemp_c'].round()}°C',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 40),
                      // Hourly Forecast Section
                      const Text('Hourly Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: weatherData!['forecast']['forecastday'][0]['hour'].length,
                          itemBuilder: (context, index) {
                            final hourData = weatherData!['forecast']['forecastday'][0]['hour'][index];
                            final time = DateTime.fromMillisecondsSinceEpoch(hourData['time_epoch'] * 1000);
                            final temp = hourData['temp_c'].round();
                            final iconUrl = 'https:${hourData['condition']['icon']}';

                            return Card(
                              margin: const EdgeInsets.only(right: 12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(DateFormat('h a').format(time), style: Theme.of(context).textTheme.bodyMedium),
                                    Image.network(iconUrl,
                                        height: 40, width: 40, fit: BoxFit.contain, errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.cloud, color: Colors.white, size: 40)),
                                    Text('$temp°C', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                      // 7-Day Forecast Button
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DetailsPage(weatherData: weatherData!)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          '7-Day Forecast',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                        ),
                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------------- PAGE 4: SEARCH PAGE (BOTTOM NAV) -------------------------
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _cityController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  static const String apiKey = '9516543878a647e592e174619242705';

  Future<void> _searchCity(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final url = "https://api.weatherapi.com/v1/search.json?key=$apiKey&q=$query";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _searchResults = data;
        });
      } else {
        throw Exception('Failed to search for city: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}')),
      );
      setState(() {
        _searchResults = [];
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search for City', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _cityController,
                onChanged: (value) => _searchCity(value),
                decoration: InputDecoration(
                  labelText: 'Search City',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const CircularProgressIndicator()
              else if (_searchResults.isEmpty && _cityController.text.isNotEmpty)
                const Text('No results found.')
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final city = _searchResults[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(city['name']),
                          subtitle: Text(city['country']),
                          onTap: () {
                            // When a city is tapped, we can navigate back to the WeatherHomePage
                            // and update the weather for the selected city.
                            // This requires accessing the state of WeatherHomePage.
                            // For a simple solution, we'll pop and potentially pass data back.
                            Navigator.pop(context, city['name']);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------------------- PAGE 5: DETAILS (7-Day Forecast) -------------------------
class DetailsPage extends StatelessWidget {
  final Map<String, dynamic> weatherData;

  const DetailsPage({super.key, required this.weatherData});

  @override
  Widget build(BuildContext context) {
    final daily = weatherData['forecast']['forecastday'];

    Color startColor = const Color(0xFF8E2DE2);
    Color endColor = const Color(0xFF4A00E0);

    return Scaffold(
      appBar: AppBar(
        title: Text('7-Day Forecast', style: Theme.of(context).textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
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
            itemCount: daily.length,
            itemBuilder: (context, index) {
              final day = daily[index];
              final date = DateTime.fromMillisecondsSinceEpoch(day['date_epoch'] * 1000);
              final tempMin = day['day']['mintemp_c'].round();
              final tempMax = day['day']['maxtemp_c'].round();
              final mainCondition = day['day']['condition']['text'];
              final iconUrl = 'https:${day['day']['condition']['icon']}';

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    children: [
                      Image.network(
                        iconUrl,
                        height: 50,
                        width: 50,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.cloud, color: Colors.white, size: 50),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('EEEE, MMM d').format(date),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              mainCondition,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(color: Colors.white70),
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

/// ---------------------- PAGE 6: FEEDBACK PAGE (BOTTOM NAV) -------------------------
class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Your feedback can help everyone see more accurate weather forecast.',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Text(
                'How is the weather today?',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildFeedbackButton(context, '☀️', 'Sunny'),
                  _buildFeedbackButton(context, '☁️', 'Cloudy'),
                  _buildFeedbackButton(context, '🌧️', 'Rainy'),
                  _buildFeedbackButton(context, '❄️', 'Snowy'),
                ],
              ),
              const SizedBox(height: 40),
              TextField(
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Share your detailed feedback...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // TODO: Implement feedback submission logic
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Feedback Submitted! Thank you.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Submit Feedback',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackButton(BuildContext context, String emoji, String label) {
    return ElevatedButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You selected: $label')),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        padding: const EdgeInsets.all(15),
        shape: const CircleBorder(),
      ),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 30),
      ),
    );
  }
}

/// ---------------------- PAGE 7: NOTIFICATIONS PAGE (BOTTOM NAV) -------------------------
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> notifications = [
      {'title': 'Weather Alert', 'body': 'Heavy rain expected in the afternoon. Stay safe!', 'time': '1h ago'},
      {'title': 'Daily Forecast Ready', 'body': 'Your morning forecast is here. It will be partly cloudy today.', 'time': '3h ago'},
      {'title': 'New Feature!', 'body': 'Check out the new 7-day forecast page for detailed info.', 'time': '1 day ago'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final notification = notifications[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.notifications_active, color: Color(0xFFFFCC00)),
                title: Text(notification['title']!, style: Theme.of(context).textTheme.titleLarge),
                subtitle: Text(notification['body']!, style: Theme.of(context).textTheme.bodyMedium),
                trailing: Text(notification['time']!, style: Theme.of(context).textTheme.bodySmall),
                onTap: () {
                  // You can add navigation or an action here
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

/// ---------------------- PAGE 8: SETTINGS PAGE -------------------------
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isCelsius = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Temperature Unit',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Row(
                      children: [
                        Text('°C', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _isCelsius ? const Color(0xFFFFCC00) : Colors.white,
                        )),
                        Switch(
                          value: !_isCelsius,
                          onChanged: (value) {
                            setState(() {
                              _isCelsius = !value;
                            });
                          },
                          activeColor: const Color(0xFFFFCC00),
                        ),
                        Text('°F', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: !_isCelsius ? const Color(0xFFFFCC00) : Colors.white,
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                title: Text('Location', style: Theme.of(context).textTheme.titleLarge),
                subtitle: Text('Manage your default location', style: Theme.of(context).textTheme.bodyMedium),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Location management feature coming soon!')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------- PAGE 9: WEATHER MAP PAGE -------------------------
class WeatherMapPage extends StatelessWidget {
  const WeatherMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Map'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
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
              const Icon(Icons.map, size: 100, color: Colors.white70),
              const SizedBox(height: 20),
              Text(
                'Interactive Weather Map',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'This feature provides a detailed, interactive map with real-time radar showing precipitation, cloud cover, and wind patterns for your chosen area. Zoom in and out to explore global weather phenomena.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Loading map data...')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  'View Map',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.black87,
                    fontSize: 18,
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

/// ---------------------- PAGE 10: ABOUT APP PAGE -------------------------
class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About App'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2),
              Color(0xFF4A00E0),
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
              const Icon(Icons.info_outline, size: 100, color: Colors.white70),
              const SizedBox(height: 20),
              Text(
                'Weather Forecasts',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Version: 1.0.0',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'This app provides accurate and up-to-date weather forecasts using data from a reliable weather API. We aim to offer a simple, clean, and intuitive user experience to help you plan your day with confidence.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Text(
                'Powered by WeatherAPI.com',
                style: Theme.of(context).textTheme.labelLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}