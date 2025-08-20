import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class NewsPage extends StatefulWidget {
  @override
  _NewsPageState createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  List<dynamic> articles = [];
  String selectedCategory = ''; // Empty for Top Headlines

  // Define categories with their respective icons
  final List<Map<String, dynamic>> categories = [
    {'name': 'Top Headlines', 'icon': Icons.fiber_new},
    {'name': 'Business', 'icon': Icons.business},
    {'name': 'Sports', 'icon': Icons.sports},
    {'name': 'Health', 'icon': Icons.health_and_safety},
    {'name': 'Technology', 'icon': Icons.computer},
    {'name': 'Entertainment', 'icon': Icons.movie},
  ];

  @override
  void initState() {
    super.initState();
    fetchNews(); // Fetch top headlines for India on startup
  }

  // Fetch news with optional category
  Future<void> fetchNews([String category = '']) async {
    String url;

    // If no category or 'Top Headlines', fetch top headlines for India
    if (category.isEmpty || category == 'Top Headlines') {
      url = 'https://newsdata.io/api/1/latest?apikey=pub_44541ec3ecfa2cb7c54941668e8829c17a209&language=en&country=in';
    } else {
      url = 'https://newsdata.io/api/1/latest?apikey=pub_44541ec3ecfa2cb7c54941668e8829c17a209&language=en&country=in&category=$category';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      print(data);
      setState(() {
        articles = data['results'] ?? [];
      });
    } else {
      throw Exception('Failed to load news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xFF04152D),
      body: Column(
        children: [
          // Category Tiles
          Container(
            margin: EdgeInsets.symmetric(vertical: 10),
            padding: EdgeInsets.all(5),
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((category) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category['name'];
                      fetchNews(selectedCategory == 'Top Headlines' ? '' : selectedCategory.toLowerCase());
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedCategory == category['name'] ? Colors.teal : Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          category['icon'],
                          color: selectedCategory == category['name'] ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 8),
                        Text(
                          category['name'],
                          style: TextStyle(
                            color: selectedCategory == category['name'] ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // News Cards
          // News Cards
          Expanded(
            child: articles.isEmpty
                ? Center(child: CircularProgressIndicator())
                : Container(
              color: Colors.grey[100],
              child: ListView.builder(
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  print(article);
                  return NewsCard(
                      title: article['title'] ?? '',
                      description: article['description'] ?? '',
                      imageUrl: article['image_url'] ?? 'assets/images/news.jpg',
                      url: article['link'] ?? '',
                      sourceName: article['source_id'] ?? 'Unknown', // Source name
                      sourceIcon: article['source_icon'] // Replace with actual source icon as needed
                  );
                },
              ),
            ),
          ),

        ],
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String url;
  final String sourceName; // New parameter for source name
  final String sourceIcon; // New parameter for source icon

  NewsCard({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.url,
    required this.sourceName, // Include source name in constructor
    required this.sourceIcon, // Include source icon in constructor
  });

  Future<void> _launchURL() async {
    final Uri _url = Uri.parse(url);
    if (!await launchUrl(_url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $_url';
    }
  }

  // Helper method to truncate description to 15 words
  String _truncateDescription(String description) {
    List<String> words = description.split(' ');
    return words.length > 15 ? words.sublist(0, 15).join(' ') + '...' : description;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _launchURL,
      child: Card(
        margin: EdgeInsets.all(10),
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, // Align content to the top
          children: [
            // Text Container on the Left
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Source Name and Icon
                    Row(
                      children: [
                        Image.network(
                          sourceIcon,
                          fit: BoxFit.cover,
                          height: 10,
                        ),
                        SizedBox(width: 4), // Space between icon and text
                        Text(
                          sourceName,
                          style: TextStyle(
                            fontSize: 12, // Smaller font size for source name
                            color: Colors.grey[700], // Lighter color for source name
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4), // Space between source and title
                    // Title
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16, // Adjust font size as needed
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4), // Space between title and description
                    // Description
                    Text(
                      _truncateDescription(description),
                      style: TextStyle(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            // News Image on the Right
            Expanded(
              flex: 1,
              child: Container(
                alignment: Alignment.bottomCenter, // Align image to the bottom
                padding: EdgeInsets.only(top: 10), // Add padding to move the image down
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    topLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                    bottomLeft: Radius.circular(10),
                  ),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    height: 90,
                    width: 90, // Set width for the image
                    errorBuilder: (context, error, stackTrace) {
                      // If there's an error loading the image, show the fallback image
                      return Image.asset(
                        'assets/images/news.jpg', // Fallback if API image fails to load
                        fit: BoxFit.cover,
                        height: 100, // Match height with network image
                      );
                    },
                  )
                      : Container(
                    height: 100,
                    color: Colors.grey,
                    child: Center(child: Text('No Image')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



