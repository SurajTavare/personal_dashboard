import 'package:flutter/material.dart';
import 'package:personal_dashboard/page_visibility.dart';
import 'package:personal_dashboard/Task/taskpage.dart';
import 'package:personal_dashboard/page_visibility.dart';
import 'weather/home.dart';
import 'weather/merged_home.dart';
import 'movies/moviespage.dart';
import 'news/newspage.dart';
import 'package:provider/provider.dart';
import 'weather/model.dart'; // Import your WeatherModel file
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:personal_dashboard/Task/task_home.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:firebase_core/firebase_core.dart';
import 'firebase/firebase_options.dart';
import 'notes/notes.dart';


@pragma('vm:entry-point')
@pragma('vm:entry-point')
Client getClient() {
  WidgetsFlutterBinding.ensureInitialized();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  return client;
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();

  print("Handling a background message: ${message.messageId}");
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final fcmToken = await FirebaseMessaging.instance.getToken();
  if (kDebugMode) {
    print("******************${fcmToken}");
  }
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  Account account = Account(client);
  models.User? loggedInUser;


  try {
    loggedInUser = await account.get();
    late final Databases _databases;
    _databases = Databases(client);
    await _databases.createDocument(
      databaseId: '66bd87db001c81a6abea', // Replace with your database ID
      collectionId: '66be16e30005853bd453', // Replace with your collection ID
      documentId: ID.unique(),
      data: {
        'UserId': loggedInUser!.$id,
        'token': fcmToken, // Correct case-sensitive key
      },
    );
  } catch (e) {
    // If the user is not logged in, an exception will be thrown
    loggedInUser = null;
    if (kDebugMode) {
      print(e);
    }
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherModel()),
        // Add other providers here if needed
      ],
      child: MyApp(account: account, loggedInUser: loggedInUser),
    ),
  );
}

class MyApp extends StatelessWidget {
  final Account account;
  final models.User? loggedInUser;

  MyApp({required this.account, this.loggedInUser});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal DashBorad',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
      home: loggedInUser != null
          ? HomeScreen(
          loggedInUser: loggedInUser!) // If the user is logged in, show the Home page
          : LoginPage(
          account: account), // Otherwise, show the login/register page
    );
  }
}

Account auth() {
  WidgetsFlutterBinding.ensureInitialized();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  Account account = Account(client);
  return account;
}

class HomeScreen extends StatefulWidget {
  final models.User loggedInUser;

  HomeScreen({required this.loggedInUser});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  PageVisibility pageVisibility = PageVisibility(); // Track page visibility

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Account account = auth();
  Client client = getClient();
  models.User? loggedInUser;

  logout() async {
    await account.deleteSession(sessionId: 'current');
    setState(() {
      loggedInUser = null; // Set loggedInUser to null to trigger rebuild
    });
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) =>
          MyApp(account: account)), // Navigate back to the app
    );
  }


  // Function to show user info along with the page toggle switches
  void _showUserInfoDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('User Information',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.person, color: Colors.blue),
                      title: Text(widget.loggedInUser.name),
                      subtitle: Text('Username'),
                    ),
                    ListTile(
                      leading: Icon(Icons.email, color: Colors.green),
                      title: Text(widget.loggedInUser.email),
                      subtitle: Text('Email'),
                    ),
                    Divider(),
                    _buildToggleRow(
                        Icons.home, 'Home', pageVisibility.home, (value) {
                      setState(() {
                        pageVisibility.home = value;
                      });
                      pageVisibility.saveVisibility(); // Save the state
                    }),
                    _buildToggleRow(
                        Icons.cloud, 'Weather', pageVisibility.weather, (
                        value) {
                      setState(() {
                        pageVisibility.weather = value;
                      });
                      pageVisibility.saveVisibility(); // Save the state
                    }),
                    _buildToggleRow(
                        Icons.article, 'News', pageVisibility.news, (value) {
                      setState(() {
                        pageVisibility.news = value;
                      });
                      pageVisibility.saveVisibility(); // Save the state
                    }),
                    _buildToggleRow(
                        Icons.movie, 'Movies', pageVisibility.movies, (value) {
                      setState(() {
                        pageVisibility.movies = value;
                      });
                      pageVisibility.saveVisibility(); // Save the state
                    }),
                    _buildToggleRow(
                        Icons.note_add, 'Notes', pageVisibility.notes, (value) {
                      setState(() {
                        pageVisibility.notes = value;
                      });
                      pageVisibility.saveVisibility(); // Save the state
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      pageVisibility
                          .loadVisibility(); // Reload visibility states
                    }); // Close the dialog
                  },
                  child: Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }


// Helper function to build each toggle row with enhanced UI
  Widget _buildToggleRow(IconData icon, String title, bool value,
      ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: value ? Colors.blue : Colors.grey),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.green,
            inactiveThumbColor: Colors.red,
            inactiveTrackColor: Colors.red[200],
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    List<Widget> _pages = [];

    // Dynamically add pages based on visibility
    if (pageVisibility.home) _pages.add(Home());
    if (pageVisibility.weather) _pages.add(WeatherHome());
    if (pageVisibility.news) _pages.add(NewsPage());
    if (pageVisibility.movies) _pages.add(MoviesPage());
    if (pageVisibility.notes) _pages.add(NotesHomePage());

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            GestureDetector(
              onTap: _showUserInfoDialog,
              child: CircleAvatar(
                backgroundColor: Color(0xFFFFFFFF),
                child: Icon(Icons.person, color: Color(0xFFFF71C9CE)),
              ),
            ),
            SizedBox(width: 10),
            Text(
              widget.loggedInUser.name,
              style: TextStyle(
                fontSize: 23.0,
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                letterSpacing: 1.5,
                fontFamily: 'Poppins',
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () async {
                await logout();
              },
              tooltip: 'Logout',
            ),
          ],
        ),
        backgroundColor: Color(0xFFFFE3FDFD),
        elevation: 0,
      ),
      body: _pages.isNotEmpty ? _pages[_selectedIndex] : Center(
          child: Text('No pages selected.')),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        items: [
          if (pageVisibility.home)
            BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Task'),
          if (pageVisibility.weather)
            BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Weather'),
          if (pageVisibility.news)
            BottomNavigationBarItem(icon: Icon(Icons.article), label: 'News'),
          if (pageVisibility.movies)
            BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Movies'),
          if (pageVisibility.notes)
            BottomNavigationBarItem(icon: Icon(Icons.note_add), label: 'Notes'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Color(0xFFFF424874),
        unselectedItemColor: Color(0xFFFFA6B1E1),
        onTap: _onItemTapped,
      ),
    );
  }

}


class LoginPage extends StatefulWidget {
  final Account account;

  LoginPage({required this.account});

  @override
  LoginPageState createState() {
    return LoginPageState();
  }
}

class LoginPageState extends State<LoginPage> {
  models.User? loggedInUser;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  Client client = getClient();
  bool _isPasswordVisible = false; // This controls the visibility of the password

  Future<void> login(String email, String password) async {
    try {
      await widget.account.createEmailPasswordSession(
          email: email, password: password);
      final user = await widget.account.get();
      setState(() {
        loggedInUser = user;
      });
      Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => HomeScreen(loggedInUser: loggedInUser!)));
    } catch (e) {
      // Displaying error message if login fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password is incorrect or account does not exist'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> register(String email, String password, String name) async {
    await widget.account.create(
        userId: ID.unique(), email: email, password: password, name: name);
    await login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: SingleChildScrollView( // Wrap with SingleChildScrollView
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: 50.0),
            Center(
              child: Image.asset(
                'assets/images/login.jpg', height: 300, width: 300,),
            ),
            SizedBox(height: 20.0),
            Text(
              loggedInUser != null
                  ? 'Welcome, ${loggedInUser!.name}!'
                  : 'Sign In',
              style: TextStyle(
                fontSize: 32.0,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            SizedBox(height: 20.0),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email, color: Colors.blueGrey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
            SizedBox(height: 20.0),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock, color: Colors.blueGrey),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Icons.visibility : Icons
                        .visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              obscureText: !_isPasswordVisible, // Use the state to control visibility
            ),
            SizedBox(height: 20.0),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person, color: Colors.blueGrey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
            SizedBox(height: 30.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: () {
                    login(emailController.text, passwordController.text);
                  },
                  icon: Icon(Icons.login,
                    color: Color(0xFFFFC801),),
                  label: Text('Login', style: TextStyle(
                      color: Color(0xFFFFFFFF)
                  ),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2A444D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    padding: EdgeInsets.symmetric(
                        vertical: 15.0, horizontal: 30.0),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    register(emailController.text, passwordController.text,
                        nameController.text);
                  },
                  icon: Icon(Icons.app_registration, color: Color(0xFFFFC801),),
                  label: Text('Register', style: TextStyle(
                      color: Color(0xFFFFFFFF)
                  ),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2A454E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    padding: EdgeInsets.symmetric(
                        vertical: 15.0, horizontal: 30.0),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30.0),
            Center(
              child: Text(
                'By signing in, you agree to our terms and conditions.',
                style: TextStyle(color: Colors.blue[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
