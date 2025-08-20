import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:personal_dashboard/Task/todo.dart';
import 'package:personal_dashboard/Task/taskpage.dart';

import '../main.dart';

Account auth(){
  WidgetsFlutterBinding.ensureInitialized();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  Account account = Account(client);
  return account;
}
Client getClient(){
  WidgetsFlutterBinding.ensureInitialized();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("66bb63dc00366250c4e0");
  return client;
}
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Account account = auth();
  Client client = getClient();
  models.User? loggedInUser;
  logout() async {
    await account.deleteSession(sessionId: 'current');
    setState(() {
      loggedInUser = null;
    });
  }
  @override
  Widget build(BuildContext context) {
    return TaskManagerPage(client: client);
    // return Scaffold(
    //   body: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: <Widget>[
    //         // SizedBox(height: 40.0),
    //         Text("Task Manager"),
    //         // ElevatedButton(
    //         //   onPressed: () => {logout(),
    //         //     Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>MyApp(account: account)))
    //         //   },
    //         //   child: Text('Logout'),
    //         // ),
    //         TaskManagerPage(client: client)
    //         // ElevatedButton(
    //         //   onPressed:()=>{
    //         //     Navigator.push(context, MaterialPageRoute(builder: (context)=>TaskManagerPage(client: client)))
    //         //   },
    //         //   child: Text('TaskList'),
    //         // ),
    //       ]
    //   ),
    // );
  }


}
