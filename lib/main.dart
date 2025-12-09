import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WeatherApp(),
  ));
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  // 1. Controller for the search bar
  final TextEditingController _controller = TextEditingController();

  // 2. Variables to store API data
  String _cityName = "Search for a location";
  String _country = "";
  String _temperature = "";
  String _conditionText = "";
  String _iconUrl = "";
  String _windSpeed = "";
  String _localTime = "";

  // 3. Loading state
  bool _isLoading = false;
  String _errorMessage = "";

  // 4. Function to fetch weather
  Future<void> _getWeather(String location) async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    // Replace 'YOUR_API_KEY' with your actual key from WeatherAPI.com
    const String apiKey = '89555e745d9840749c070131250812';
    final String url =
        'https://api.weatherapi.com/v1/current.json?key=$apiKey&q=$location&aqi=no';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          _cityName = data['location']['name'];
          _country = data['location']['country'];
          _localTime = data['location']['localtime']; // API gives local time directly
          _temperature = "${data['current']['temp_c']}°C";
          _conditionText = data['current']['condition']['text'];
          _iconUrl = "https:${data['current']['condition']['icon']}";
          _windSpeed = "${data['current']['wind_kph']} km/h";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Location not found. Please try again.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Network error. Check your connection.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        title: const Text("Global Weather & Time"),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
      ),
      // 1. Wrap the body in SingleChildScrollView
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // SEARCH BAR
              TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter country or city',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.blueGrey[800],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: () {
                      FocusScope.of(context).unfocus(); // Hides keyboard on press
                      if (_controller.text.isNotEmpty) {
                        _getWeather(_controller.text);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // LOADING & ERROR HANDLING
              if (_isLoading)
                const CircularProgressIndicator(color: Colors.white),
              if (_errorMessage.isNotEmpty)
                Text(_errorMessage, style: const TextStyle(color: Colors.redAccent, fontSize: 16)),

              // WEATHER DATA DISPLAY
              // 2. We Removed 'Expanded' here so it can scroll freely
              if (!_isLoading && _cityName != "Search for a location")
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20), // Add some spacing since we removed Expanded
                    if (_iconUrl.isNotEmpty) Image.network(_iconUrl, scale: 0.8),
                    Text(
                      _cityName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _country,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _temperature,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _conditionText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // EXTRA DETAILS CARD
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey[800],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildInfoColumn(Icons.access_time, "Local Time", _localTime.split(' ')[1]),
                          _buildInfoColumn(Icons.air, "Wind Speed", _windSpeed),
                        ],
                      ),
                    ),
                    // Add bottom spacing so it doesn't touch the bottom edge
                    const SizedBox(height: 50),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
  // Helper widget to display columns of info
  Widget _buildInfoColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}