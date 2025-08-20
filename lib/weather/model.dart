import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class WeatherModel with ChangeNotifier {
  String _city = 'Loading...';
  String _weatherDescription = '';
  double _temperature = 0.0;
  String _weatherIcon = '01d'; // Default icon

  List<dynamic> _dailyForecast = [];

  String get city => _city;
  String get weatherDescription => _weatherDescription;
  double get temperature => _temperature;
  String get weatherIcon => _weatherIcon;
  List<dynamic> get dailyForecast => _dailyForecast;

  WeatherModel() {
    getCurrentWeather(); // Fetch current weather on initialization
  }

  Future<void> getCurrentWeather() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final lat = position.latitude;
      final lon = position.longitude;

      // Fetch the current weather
      final response = await http.get(Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=61f94152002b01b4892b8247cc6b8d66&units=metric'));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        _city = jsonData['name'] ?? 'Unknown Location';
        _weatherDescription = jsonData['weather'][0]['description'] ?? 'No description';
        _temperature = (jsonData['main']['temp'] ?? 0.0).toDouble();
        _weatherIcon = jsonData['weather'][0]['icon'] ?? '01d';

        // Fetch the 7-day forecast
        await getSevenDayForecast(lat, lon);
      } else {
        print('Error: ${response.body}');
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      print("Error fetching weather data: $e");
    }
    notifyListeners();
  }

  Future<void> getWeatherByCity(String city) async {
    try {
      final response = await http.get(Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=61f94152002b01b4892b8247cc6b8d66&units=metric'));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        _city = jsonData['name'] ?? 'Unknown City';
        _weatherDescription = jsonData['weather'][0]['description'] ?? 'No description';
        _temperature = (jsonData['main']['temp'] ?? 0.0).toDouble();
        _weatherIcon = jsonData['weather'][0]['icon'] ?? '01d';

        final lat = jsonData['coord']['lat'];
        final lon = jsonData['coord']['lon'];

        // Fetch the 7-day forecast
        await getSevenDayForecast(lat, lon);
      } else {
        print('Error: ${response.body}');
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      print("Error fetching weather data: $e");
    }
    notifyListeners();
  }

  // Method to fetch the 7-day forecast
  Future<void> getSevenDayForecast(double lat, double lon) async {
    try {
      final response = await http.get(Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=61f94152002b01b4892b8247cc6b8d66&units=metric'));

      if (response.statusCode == 200) {
        DateTime today = DateTime.now();
        final jsonData = jsonDecode(response.body);
        final List<dynamic> forecastList = jsonData['list'];

        // Clear previous forecasts
        _dailyForecast.clear();

        for (var forecast in forecastList) {
          final dateTime1 = DateTime.parse(forecast['dt_txt']);
          // if (dateTime1.isBefore(today)) {
          //   print("Skipping past date: .................");       remove yesterday
          //   final dateTime1= DateTime.now();
          //   print(dateTime1);
          //   // Skip any forecast that is in the past
          // }

          final dateTime = DateFormat('yyyy-MM-dd').format(dateTime1);


          // Check if the date already exists in the forecast list
          bool dateExists = _dailyForecast.any((element) => element['dateTime'] == dateTime);

          if (dateExists) {
            print("The forecast for $dateTime is already in the list.");
          } else {
            final temp = forecast['main']['temp'];
            final weatherDescription = forecast['weather'][0]['description'];
            final weathericon = forecast['weather'][0]['icon'] ?? '10d';
            _dailyForecast.add({
              'dateTime': dateTime,
              'temp': temp,
              'weatherDescription': weatherDescription,
              'weathericon': weathericon,
            });
            print('Date/Time: $dateTime, Temp: $temp°C, Weather: $weatherDescription, icon: $weathericon');
          }
        }

      } else {
        print('Error: ${response.body}');
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      print("Error fetching 7-day forecast: $e");
    }
    notifyListeners();
  }
}
