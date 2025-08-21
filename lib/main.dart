import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => WeatherProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App with Provider',
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const WeatherScreen(),
    );
  }
}

class WeatherProvider extends ChangeNotifier {
  String cityName = "";
  double? temperature;
  String description = "";
  int? humidity;
  String iconCode = "";
  bool isLoading = false;
  String errorMessage = "";

  final String apiKey = "2df688aa2b07a6a427b3fb75e0ef56a2";

  Future<void> fetchWeather(String city) async {
    try {
      isLoading = true;
      errorMessage = "";
      notifyListeners();

      final url =
          "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        cityName = data['name'];
        temperature = data['main']['temp'].toDouble();
        description = data['weather'][0]['description'];
        humidity = data['main']['humidity'];
        iconCode = data['weather'][0]['icon'];
      } else {
        errorMessage = "City not found!";
      }
    } catch (e) {
      errorMessage = "Something went wrong!";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Weather App")),
      backgroundColor: Colors.pink[50],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: "Enter city name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  final city = _controller.text.trim();
                  if (city.isNotEmpty) {
                    weatherProvider.fetchWeather(city);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink, // زرار بمبي
                ),
                child: const Text("Search"),
              ),
              const SizedBox(height: 20),

              if (weatherProvider.isLoading)
                const CircularProgressIndicator(),

              if (weatherProvider.errorMessage.isNotEmpty)
                Text(
                  weatherProvider.errorMessage,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),

              if (!weatherProvider.isLoading &&
                  weatherProvider.errorMessage.isEmpty &&
                  weatherProvider.temperature != null)
                Card(
                  color: Colors.pink[100], 
                  elevation: 6,
                  margin: const EdgeInsets.all(10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          weatherProvider.cityName,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        Text(
                          "${weatherProvider.temperature?.toStringAsFixed(1)} °C",
                          style: const TextStyle(
                              fontSize: 20, color: Colors.white),
                        ),
                        Text(
                          weatherProvider.description,
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          "Humidity: ${weatherProvider.humidity}%",
                          style: const TextStyle(color: Colors.white),
                        ),
                        if (weatherProvider.iconCode.isNotEmpty)
                          Image.network(
                            "https://openweathermap.org/img/wn/${weatherProvider.iconCode}@2x.png",
                            height: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.error,
                                  color: Colors.red, size: 50);
                            },
                          ),
                      ],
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
