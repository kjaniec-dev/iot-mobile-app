import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:iot_mobile_app/src/env/EnvironmentVariables.dart';
import 'package:iot_mobile_app/src/view/components/constants.dart';
import 'package:iot_mobile_app/src/view/components/tabs/EventsTab.dart';
import 'package:iot_mobile_app/src/view/components/tabs/LastValueTab.dart';
import 'package:web_socket_channel/io.dart';

Future main() async {
  await dotenv.load();
  runApp(const IotMobileApp());
}

class IotMobileApp extends StatelessWidget {
  const IotMobileApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Mobile App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: primaryColor,
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: appBarColor,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: appBarColor,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
        ),
        cardTheme: const CardTheme(
          color: cardColor,
        ),
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          secondary: primaryColor,
          surface: cardColor,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(title: 'IoT Mobile App Monitor'),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final IOWebSocketChannel channel = IOWebSocketChannel.connect(
    Uri.parse(
      "${EnvironmentVariables.websocketProtocol}://${EnvironmentVariables.host}:${EnvironmentVariables.port}",
    ),
    pingInterval: const Duration(seconds: 20),
  );

  @override
  void dispose() {
    channel.sink.close();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("IoT Mobile App"),
        centerTitle: true,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          LastValueTab(stream: channel.stream),
          const EventsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: lastValuesIcon,
            label: "Last Values",
          ),
          NavigationDestination(
            icon: eventsIcon,
            label: "Events",
          ),
        ],
      ),
    );
  }
}
