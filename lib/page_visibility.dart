import 'package:shared_preferences/shared_preferences.dart';

class PageVisibility {
  bool home = true;
  bool weather = true;
  bool news = true;
  bool movies = true;
  bool notes = true;

  PageVisibility() {
    _loadPageVisibility();
  }

  Future<void> _loadPageVisibility() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    home = prefs.getBool('home') ?? true;
    weather = prefs.getBool('weather') ?? true;
    news = prefs.getBool('news') ?? true;
    movies = prefs.getBool('movies') ?? true;
    notes = prefs.getBool('notes') ?? true;
  }

  Future<void> saveVisibility() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('home', home);
    prefs.setBool('weather', weather);
    prefs.setBool('news', news);
    prefs.setBool('movies', movies);
    prefs.setBool('notes', notes);
  }

  void loadVisibility() async {

    final prefs = await SharedPreferences.getInstance();
    home = prefs.getBool('home') ?? true;
    weather = prefs.getBool('weather') ?? true;
    news = prefs.getBool('news') ?? true;
    movies = prefs.getBool('movies') ?? true;
    notes = prefs.getBool('notes') ?? true;
  }
}

