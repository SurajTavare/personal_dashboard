// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'model.dart';
//
// class WeatherHome extends StatefulWidget {
//   @override
//   _WeatherHomeState createState() => _WeatherHomeState();
// }
//
// class _WeatherHomeState extends State<WeatherHome> {
//   final TextEditingController _cityController = TextEditingController();
//   bool _hasSearched = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<WeatherModel>(context, listen: false).getCurrentWeather();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final weatherModel = Provider.of<WeatherModel>(context);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Row(
//           children: [
//             Container(
//               width: 60, // Set your desired width for the image
//               height: 60, // Set your desired height for the image
//               child: Image.asset(
//                 'assets/icons/weather_icon.png', // Replace with your image URL
//                 fit: BoxFit.cover,
//               ),
//             ),
//             SizedBox(width: 10), // Space between image and text
//             Text(
//               'Weather', // Your desired text
//               style: TextStyle(fontSize: 25), // Adjust text size as needed
//             ),
//           ],
//         ),
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: <Widget>[
//               // Current weather display
//               // Current weather display
//               // Current weather display
//               Container(
//                 height: 100,
//                 width: 100,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: Colors.blueAccent, width: 2), // Border color and width
//                 ),
//                 child: ClipOval(
//                   child: Image.network(
//                     'http://openweathermap.org/img/wn/${weatherModel.weatherIcon}@2x.png',
//                     errorBuilder: (context, error, stackTrace) {
//                       return Icon(Icons.cloud, size: 80, color: Colors.grey);
//                     },
//                     fit: BoxFit.cover, // Ensure the image covers the circle
//                   ),
//                 ),
//               ),
//
//
//               Text(
//                 weatherModel.city,
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               Text(
//                 weatherModel.weatherDescription,
//                 style: TextStyle(fontSize: 18, color: Colors.grey),
//               ),
//               Text(
//                 '${weatherModel.temperature}°C',
//                 style: TextStyle(fontSize: 24, color: Colors.blueAccent),
//               ),
//               SizedBox(height: 20),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: TextField(
//                   controller: _cityController,
//                   decoration: InputDecoration(
//                     labelText: 'Enter city',
//                     border: OutlineInputBorder(),
//                     suffixIcon: Icon(Icons.search),
//                   ),
//                   onSubmitted: (city) async {
//                     await weatherModel.getWeatherByCity(_cityController.text);
//                     setState(() {
//                       _hasSearched = true;
//                     });
//                   },
//                 ),
//               ),
//               SizedBox(height: 20),
//               if (_hasSearched)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                   child: Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: <Widget>[
//                         GestureDetector(
//                           onTap: () async {
//                             await Provider.of<WeatherModel>(context, listen: false).getCurrentWeather();
//                             setState(() {
//                               _hasSearched = false; // Hide the icon on return
//                             });
//                             _cityController.clear(); // Optional: Clear the input field
//                           },
//                           child: Row(
//                             children: [
//                               Icon(Icons.arrow_back, color: Colors.black),
//                               SizedBox(width: 10),
//                               Text('Return'),
//                             ],
//                           ),
//                         ),
//                       ],
//                   ),
//                 ),
//
//               // Displaying daily forecasts
//               // Displaying daily forecasts
//               if (weatherModel.dailyForecast.isNotEmpty)
//               // Displaying daily forecasts
//                 if (weatherModel.dailyForecast.isNotEmpty)
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: NeverScrollableScrollPhysics(),
//                     itemCount: weatherModel.dailyForecast.length,
//                     itemBuilder: (context, index) {
//                       final forecast = weatherModel.dailyForecast[index];
//                       return Card(
//                         margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16.0),
//                           child: Row(
//                             children: [
//                               // Weather icon
//                               Image.network(
//                                 'http://openweathermap.org/img/wn/${forecast['weathericon']}@2x.png',
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return Icon(Icons.cloud, size: 40);
//                                 },
//                               ),
//                               SizedBox(width: 16), // Spacing between icon and text
//                               // Weather details
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Date: ${forecast['dateTime']}',
//                                       style: TextStyle(fontWeight: FontWeight.bold),
//                                     ),
//                                     SizedBox(height: 4),
//                                     Text(
//                                       'Temp: ${forecast['temp']}°C',
//                                     ),
//                                     Text(
//                                       '${forecast['weatherDescription']}',
//                                       style: TextStyle(color: Colors.grey),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//
//
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'model.dart';

class WeatherHome extends StatefulWidget {
  @override
  _WeatherHomeState createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final TextEditingController _cityController = TextEditingController();
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherModel>(context, listen: false).getCurrentWeather();
    });
  }

  // Function to get background decoration based on the weather condition
  BoxDecoration _getBackgroundDecoration(String weatherCondition) {
    switch (weatherCondition.toLowerCase()) {
      case 'clear sky':
      case 'broken clouds':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      case 'light rain':
      case 'rain':
      case 'drizzle':
      case 'light rain':
      case 'moderate rain':
    case 'heavy intensity rain':
    case 'very heavy rain':
    case 'extreme rain':
    case 'freezing rain':
    case 'light intensity shower rain':
    case 'shower rain':
      case 'heavy intensity shower rain':
      case 'ragged shower rain':
        case 'light intensity drizzle':
    case 'drizzle':
      case  'heavy intensity drizzle':
    case 'light intensity drizzle rain':
    case 'drizzle rain':
    case 'heavy intensity drizzle rain':
    case 'shower rain and drizzle':
    case 'heavy shower rain and drizzle':
    case 'shower drizzle':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue,Colors.blueGrey, Colors.grey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      case 'snow':
      case  'light snow':
      case  'snow':
      case  'heavy snow':
      case  'sleet':
      case  'light shower sleet':
      case  'shower sleet':
      case  'light rain and snow':
      case  'rain and snow':
      case  'light shower snow':
      case  'shower snow':
      case 'heavy shower snow':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blueGrey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      case 'clouds':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey, Colors.blueGrey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      case 'thunderstorm':
        case 'thunderstorm with light rain':
    case 'thunderstorm with rain':
    case 'thunderstorm with heavy rain':
    case 'light thunderstorm':
    case 'thunderstorm':
    case 'heavy thunderstorm':
    case 'ragged thunderstorm':
    case 'thunderstorm with light drizzle':
    case 'thunderstorm with drizzle':
    case 'thunderstorm with heavy drizzle':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.black26,Colors.white12],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      case 'mist':
      case 'fog':
      case 'overcast clouds':
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent,Colors.white, Colors.grey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
      default: // Sunny or default background
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent,Colors.white,Colors.orangeAccent,],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final weatherModel = Provider.of<WeatherModel>(context);

    // Get the background decoration based on the current weather condition
    final backgroundDecoration = _getBackgroundDecoration(weatherModel.weatherDescription);

    return Scaffold(
      // appBar: AppBar(
      //   title: Row(
      //     children: [
      //       Container(
      //         width: 60,
      //         height: 60,
      //         child: Image.asset(
      //           'assets/icons/weather_icon.png', // Replace with your image URL
      //           fit: BoxFit.cover,
      //         ),
      //       ),
      //       SizedBox(width: 10),
      //       Text(
      //         'Weather',
      //         style: TextStyle(fontSize: 25,
      //         fontWeight:FontWeight.bold),
      //       ),
      //     ],
      //   ),
      // ),
      body: Container(
        decoration: backgroundDecoration, // Apply the background decoration
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Current weather display
                Container(
                  margin: EdgeInsets.only(left: 0,top: 10.0,bottom: 0,right: 0),
                  padding: EdgeInsets.all(10.0),
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'http://openweathermap.org/img/wn/${weatherModel.weatherIcon}@2x.png',
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.cloud, size: 80, color: Colors.grey);
                      },
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                Text(
                  weatherModel.city,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  weatherModel.weatherDescription,
                  style: TextStyle(fontSize: 20, color: Colors.black,fontWeight: FontWeight.w500),
                ),
                Text(
                  '${weatherModel.temperature}°C',
                  style: TextStyle(fontSize: 24, color: Colors.white,fontWeight: FontWeight.bold),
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
                      setState(() {
                        _hasSearched = true;
                      });
                    },
                  ),
                ),
                SizedBox(height: 20),
                if (_hasSearched)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        GestureDetector(
                          onTap: () async {
                            await Provider.of<WeatherModel>(context, listen: false).getCurrentWeather();
                            setState(() {
                              _hasSearched = false;
                            });
                            _cityController.clear();
                          },
                          child: Row(
                            children: [
                              Icon(Icons.arrow_back, color: Colors.black),
                              SizedBox(width: 10),
                              Text('Return'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Displaying daily forecasts
                if (weatherModel.dailyForecast.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: weatherModel.dailyForecast.length,
                    itemBuilder: (context, index) {
                      final forecast = weatherModel.dailyForecast[index];
                      return Card(
                        color: Colors.white12,
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Weather icon
                              Image.network(
                                'http://openweathermap.org/img/wn/${forecast['weathericon']}@2x.png',
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(Icons.cloud, size: 40);
                                },
                              ),
                              SizedBox(width: 16),
                              // Weather details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Date: ${forecast['dateTime']}',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Temp: ${forecast['temp']}°C',
                                    ),
                                    Text(
                                      '${forecast['weatherDescription']}',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
