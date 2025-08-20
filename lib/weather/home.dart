import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'model.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController _cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final weatherModel = Provider.of<WeatherModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Weather'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Current weather display
              Image.network(
                'http://openweathermap.org/img/wn/${weatherModel.weatherIcon}@2x.png',
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.cloud,
                    size: 100,
                    color: Colors.grey,
                  );
                },
                height: 100,
                width: 100,
              ),
              Text(
                weatherModel.city,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                weatherModel.weatherDescription,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              Text(
                '${weatherModel.temperature}°C',
                style: TextStyle(fontSize: 24, color: Colors.blueAccent),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    labelText: 'Enter city',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (city) async {
                    await weatherModel.getWeatherByCity(_cityController.text);
                  },
                ),
              ),
              SizedBox(height: 20),

              // Displaying daily forecasts
              ListView.builder(
                shrinkWrap: true, // Set to true to avoid infinite height
                physics: NeverScrollableScrollPhysics(), // Disable scrolling
                itemCount: weatherModel.dailyForecast.length,
                itemBuilder: (context, index) {
                  final forecast = weatherModel.dailyForecast[index];
                  return ListTile(
                    leading: Image.network('http://openweathermap.org/img/wn/${forecast['weathericon']}@2x.png'
                      ,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.cloud, size: 40); // Fallback icon
                      },
                    ),
                    title: Text('Date: ${forecast['dateTime']}'),
                    subtitle: Text('Temp: ${forecast['temp']}°C, ${forecast['weatherDescription']}'),

                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
