import 'package:appwrite/appwrite.dart';
import 'package:flutter/cupertino.dart';

class auth{
  // WidgetsFlutterBinding.ensureInitialized();
  // Client client = Client()
  //     .setEndpoint("https://cloud.appwrite.io/v1")
  //     .setProject("66bb63dc00366250c4e0");
  // Account account = Account(client);
  auth(){
    WidgetsFlutterBinding.ensureInitialized();
    Client client = Client()
        .setEndpoint("https://cloud.appwrite.io/v1")
        .setProject("66bb63dc00366250c4e0");
    Account account = Account(client);
  }
}
