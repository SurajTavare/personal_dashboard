import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'animation.dart';

class Movie {
  final String title;
  final String posterUrl;
  final String genre; // Stores one genre name
  final double popularity;
  final String date;

  Movie({
    required this.title,
    required this.posterUrl,
    required this.genre,
    required this.popularity,
    required this.date,
  });

  factory Movie.fromJson(Map<String, dynamic> json, List<dynamic> genres) {
    String posterPath = (json['poster_path'] != null && json['poster_path'] != '')
        ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
        : 'assets/images/movies.jpg';

    String genreName = (json['genre_ids'] != null && (json['genre_ids'] as List).isNotEmpty)
        ? genres.firstWhere((genre) => genre['id'] == json['genre_ids'][0], orElse: () => {'name': 'Unknown'})['name']
        : 'Unknown';

    return Movie(
      title: json['title'] ?? 'Unknown Title',
      posterUrl: posterPath,
      genre: genreName,
      popularity: json['popularity']?.toDouble() ?? 1.0,
        date: json['release_date'] ?? '2222-02-02'
    );
  }
}

class MoviesPage extends StatefulWidget {
  @override
  _MoviesPageState createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  List<Movie> movies = [];
  List<dynamic> genres = [];
  String selectedGenre = ''; // Start with empty; will set after fetching genres
  String selectedLanguage = 'ta';
  bool isLoading = true;

  final String apiKey = '006567bda39f041b599a440a9493c3ec'; // Replace with your TMDB API key

  @override
  void initState() {
    super.initState();
    fetchGenres();
  }

  // Fetch available genres from TMDB
  Future<void> fetchGenres() async {
    final response = await http.get(
      Uri.parse('https://api.themoviedb.org/3/genre/movie/list?api_key=$apiKey&language=en-US'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      setState(() {
        genres = jsonResponse['genres'];
        if (genres.isNotEmpty) {
          selectedGenre = genres[0]['id'].toString(); // Set default to first genre
        }
        fetchMovies(); // Fetch movies after genres are loaded
      });
    } else {
      throw Exception('Failed to load genres');
    }
  }

  // Fetch movies based on selected genre and language
  Future<void> fetchMovies() async {
    final String apiUrl =
        'https://api.themoviedb.org/3/discover/movie?api_key=$apiKey&with_genres=$selectedGenre&with_original_language=$selectedLanguage&sort_by=release_date.desc';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        print(jsonResponse);
        final List<dynamic> results = jsonResponse['results'];

        setState(() {
          movies = results.map((json) => Movie.fromJson(json, genres)).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load movies');
      }
    } catch (e) {
      print('Error fetching movies: $e');
      setState(() {
        isLoading = false; // Stop loading even on error
      });
    }
  }

  // Map genre names to emoji icons
  String getGenreEmoji(String genre) {
    Map<String, String> genreEmojis = {
      'Action': '🔥',
      'Adventure': '🗺️',
      'Animation': '🎨',
      'Comedy': '😂',
      'Crime': '🚔',
      'Documentary': '🎥',
      'Drama': '🎭',
      'Family': '👨‍👩‍👧‍👦',
      'Fantasy': '🦄',
      'History': '📜',
      'Horror': '👻',
      'Music': '🎶',
      'Mystery': '🔍',
      'Romance': '❤️',
      'Science Fiction': '👽',
      'TV Movie': '📺',
      'Thriller': '😱',
      'War': '⚔️',
      'Western': '🏜️',
      'Unknown': '❓'
    };

    return genreEmojis[genre] ?? '🎬';
  }

  // Card flip logic
  Widget buildMovieCard(Movie movie) {
    ValueNotifier<bool> isFlipped = ValueNotifier<bool>(false);

    // Calculate the popularity percentage (assuming the max popularity is 100)
    double popularityPercentage = ((movie.popularity+10) / 100).clamp(0, 1); // Ensure it stays between 0 and 1

    return GestureDetector(
      onTap: () {
        isFlipped.value = !isFlipped.value; // Toggle flip state
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: isFlipped,
        builder: (context, isFlipped, child) {
          return AnimatedSwitcher(
            duration: Duration(milliseconds: 800),
            child: isFlipped
                ? Card(
              color: Color(0xFF04152D),
              key: ValueKey<bool>(true),
              margin: EdgeInsets.all(8.0),
              elevation: 8.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          movie.title,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 4,
                        ),
                        SizedBox(height: 10), // Space between title and release date
                        Text(
                          ' ${movie.date}',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20),
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Text(
                              getGenreEmoji(movie.genre),
                              style: TextStyle(fontSize: 30),
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                movie.genre,
                                style: TextStyle(
                                    color: Colors.yellow, fontSize: 20),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Popularity: ${movie.popularity.toStringAsFixed(2)}',
                          style: TextStyle(color: Colors.green, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
                : Card(
                color  : Color(0xFF04152D),
              key: ValueKey<bool>(false),
              margin: EdgeInsets.all(8.0),
              elevation: 8.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        movie.posterUrl,
                        fit: BoxFit.cover,
                        height: 180,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/movies.jpg',
                            fit: BoxFit.cover,
                            height: 180,
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            SizedBox(height: 4), // Space between title and release date
                            Text(
                              ' ${movie.date}', // Add this line
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Circular progress indicator for popularity
                  Positioned(
                    top: 140, // Adjust the position as needed
                    left: 100, // Adjust the position as needed
                    child: AnimatedPopularityIndicator(
                      popularity: popularityPercentage,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF04152D),


      body: SingleChildScrollView(
        child: Column(
          // margin: EdgeInsets.symmetric(vertical: 10),
          children: [
            // Margin(margin:EdgeInsets.symmetric(vertical: 10)),
            // Row for dropdowns
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Dropdown for selecting genre
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blueAccent), // Border color
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                        color: Colors.white,
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedGenre,
                        items: genres.map((genre) {
                          return DropdownMenuItem<String>(
                            value: genre['id'].toString(),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0), // Increase padding
                              child: Text(
                                genre['name'],
                                style: TextStyle(color: Colors.black87), // Text color
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedGenre = value!; // Set selected genre
                            isLoading = true; // Set loading state
                            fetchMovies(); // Fetch movies in the selected genre
                          });
                        },
                        hint: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text('Select Genre', style: TextStyle(color: Colors.grey)),
                        ),
                        underline: SizedBox(), // Remove underline
                      ),
                    ),
                  ),
                  SizedBox(width: 16), // Add spacing between dropdowns
                  // Dropdown for selecting language
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blueAccent), // Border color
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                        color: Colors.white,
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedLanguage,
                        items: [
                          DropdownMenuItem(value: 'hi', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('Hindi', style: TextStyle(color: Colors.black87)),
                          )),
                          DropdownMenuItem(value: 'te', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('Telugu', style: TextStyle(color: Colors.black87)),
                          )),

                          DropdownMenuItem(value: 'ta', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('Tamil', style: TextStyle(color: Colors.black87)),
                          )),

                          DropdownMenuItem(value: 'ml', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('Malayalam', style: TextStyle(color: Colors.black87)),
                          )),
                          DropdownMenuItem(value: 'en', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('English', style: TextStyle(color: Colors.black87)),
                          )),

                          DropdownMenuItem(value: 'es', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('Spanish', style: TextStyle(color: Colors.black87)),
                          )),
                          DropdownMenuItem(value: 'fr', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('French', style: TextStyle(color: Colors.black87)),
                          )),
                          DropdownMenuItem(value: 'de', child: Padding(
                            padding: const EdgeInsets.all(12.0), // Increase padding
                            child: Text('German', style: TextStyle(color: Colors.black87)),
                          )),
                          // Add more languages as needed
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedLanguage = value!; // Set selected language
                            isLoading = true; // Set loading state
                            fetchMovies(); // Fetch movies in the selected language
                          });
                        },
                        hint: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text('Select Language', style: TextStyle(color: Colors.grey)),
                        ),
                        underline: SizedBox(), // Remove underline
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Loading indicator
            if (isLoading)
              Center(child: CircularProgressIndicator())
            else
            // List of movies
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.6,
                  mainAxisSpacing: 8.0,
                  crossAxisSpacing: 8.0,
                ),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  return buildMovieCard(movies[index]);
                },
              ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: MoviesPage(),
  ));
}
