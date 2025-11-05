import 'package:flutter/material.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_tracking_http_client/datadog_tracking_http_client.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

//void main() {
Future<void> main() async {
    final configuration = DatadogConfiguration(
    clientToken: 'pube549195e885b7cff990f18e533a627b0',
    env: 'dev',
    site: DatadogSite.us1,
    nativeCrashReportEnabled: true,
    loggingConfiguration: DatadogLoggingConfiguration(),
    firstPartyHosts: ['https://dog.ceo/'],
    service: 'flutter-app',
    rumConfiguration: DatadogRumConfiguration(
      applicationId: '974abd6c-b942-4f69-affb-a15457443409',
      traceSampleRate: 100.0
    ) 
  )..enableHttpTracking();
    await DatadogSdk.runApp(configuration, TrackingConsent.granted, () async {
    DatadogSdk.instance.setUserInfo(
      id: "1234",
      name: "John Doe",
      email: "john@doe.com",
    );
  runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
      navigatorObservers: [
            DatadogNavigationObserver(datadogSdk: DatadogSdk.instance), 
        ],
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _callApi(); // เรียกครั้งแรกตอนเปิดแอป
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _callApi());
  }

  Future<void> _callApi() async {
    try {
      await http.get(Uri.parse('https://dog.ceo/api/breeds/image/random'));
      // ไม่เก็บหรือประมวลผล response
      print('API called at ${DateTime.now()}');
    } catch (e) {
      print('API call failed: $e');
    }
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // ยกเลิก timer เมื่อ widget ถูกทิ้ง
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
