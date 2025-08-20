import 'package:flutter/cupertino.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:personal_dashboard/Task/task_home.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:firebase_core/firebase_core.dart';
import '../firebase/firebase_options.dart';


@pragma('vm:entry-point')
Client getClient(){
  WidgetsFlutterBinding.ensureInitialized();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  return client;
}

// class TaskApp extends StatelessWidget {
//   final Account account;
//   final models.User? loggedInUser;
//
//   TaskApp({required this.account, this.loggedInUser});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: loggedInUser != null
//           ? Home() // If the user is logged in, show the Home page
//           : LoginPage(account: account), // Otherwise, show the login/register page
//     );
//   }
// }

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

  Future<void> login(String email, String password) async {
    await widget.account.createEmailPasswordSession(email: email, password: password);
    final user = await widget.account.get();
    setState(() {
      loggedInUser = user;
    });
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Home()));
  }

  Future<void> register(String email, String password, String name) async {
    await widget.account.create(
        userId: ID.unique(), email: email, password: password, name: name);
    await login(email, password);
    try{
      late final Databases _databases;
      _databases = Databases(client);
      final fcmToken = await FirebaseMessaging.instance.getToken();
      await _databases.createDocument(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66be16e30005853bd453', // Replace with your collection ID
        documentId: ID.unique(),
        data: {
          'UserId': loggedInUser!.$id,
          'token':fcmToken,// Correct case-sensitive key
        },
      );
    }
    catch(e){
      if (kDebugMode) {
        print(e);
      }
    }

  }


  // Future<void> logout() async {
  //   await widget.account.deleteSession(sessionId: 'current');
  //   setState(() {
  //     loggedInUser = null;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: 16.0),
          SizedBox(height: 16.0),
          Text(loggedInUser != null
              ? 'Logged in as ${loggedInUser!.name}'
              : 'Not logged in'),
          SizedBox(height: 16.0),
          TextField(
            controller: emailController,
            decoration: InputDecoration(labelText: 'Email'),
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: passwordController,
            decoration: InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: 'Name'),
          ),
          SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              ElevatedButton(
                onPressed: () {
                  login(emailController.text, passwordController.text);
                },
                child: Text('Login'),
              ),
              SizedBox(width: 16.0),
              ElevatedButton(
                onPressed: () {
                  register(emailController.text, passwordController.text,
                      nameController.text);
                },
                child: Text('Register'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
