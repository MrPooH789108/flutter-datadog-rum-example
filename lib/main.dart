import 'package:flutter/material.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_session_replay/datadog_session_replay.dart';
import 'package:datadog_tracking_http_client/datadog_tracking_http_client.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

// Entry point ของแอป
Future<void> main() async { 

  // สร้าง configuration หลักของ Datadog
  final configuration = DatadogConfiguration(
    clientToken: '', // Datadog client token
    env: 'dev', // environment
    site: DatadogSite.us1, // region ของ Datadog
    nativeCrashReportEnabled: true, // เปิด crash report

    // Logging configuration
    loggingConfiguration: DatadogLoggingConfiguration(),

    // domain ที่ถือเป็น first-party (ใช้สำหรับ trace linking)
    firstPartyHosts: ['https://dog.ceo/'],

    service: 'flutter-app', // service name

    // RUM configuration
    rumConfiguration: DatadogRumConfiguration(
      applicationId: '', // RUM App ID
      traceSampleRate: 100.0 // เก็บ trace 100%
    ) 
  )

  // เปิด auto HTTP tracking (จับ request/response อัตโนมัติ)
  ..enableHttpTracking()

  // เปิด Session Replay (record screen + interaction)
  ..enableSessionReplay(
    DatadogSessionReplayConfiguration(

      // Privacy ของ text / input
      textAndInputPrivacyLevel: TextAndInputPrivacyLevel.maskSensitiveInputs,

      // Privacy ของ touch (ให้เห็นตำแหน่ง tap)
      touchPrivacyLevel: TouchPrivacyLevel.show,

      // sampling rate ของ session replay
      replaySampleRate: 100.0,
    ),
  );

  // เริ่ม Datadog SDK ก่อน run app
  await DatadogSdk.runApp(configuration, TrackingConsent.granted, () async {

    // set user info สำหรับ RUM
    DatadogSdk.instance.setUserInfo(
      id: "1234",
      name: "John Doe",
      email: "john@doe.com",
    );

    // run Flutter app
    runApp(const MyApp());
  });
}

// Root widget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  // key สำหรับ Session Replay capture
  final captureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {

    // ครอบทั้ง app ด้วย SessionReplayCapture
    // เพื่อให้ Datadog record UI + interaction
    return SessionReplayCapture(
      key: captureKey,

      // RUM instance (ใช้ส่ง event)
      rum: DatadogSdk.instance.rum!,

      // Session Replay instance
      sessionReplay: DatadogSessionReplay.instance!,

      child: MaterialApp(
        title: 'Flutter Demo',

        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),

        home: const MyHomePage(title: 'Flutter Demo Home Page'),

        // ใช้ track navigation (screen view)
        navigatorObservers: [
          DatadogNavigationObserver(datadogSdk: DatadogSdk.instance),
        ],
      ),
    ); 
  }
}

// หน้า Home
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  int _counter = 0; // counter UI
  Timer? _timer;   // timer ยิง API

  @override
  void initState() {
    super.initState();

    // เรียก API ครั้งแรก
    _callApi();

    // ตั้งให้ยิง API ทุก 5 วินาที
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _callApi()
    );
  }

  // ฟังก์ชันเรียก API
  Future<void> _callApi() async {
    try {
      await http.get(Uri.parse('https://dog.ceo/api/breeds/image/random'));

      // HTTP request นี้จะถูก Datadog auto track
      // และ link กับ RUM + Session Replay
      print('API called at ${DateTime.now()}');

    } catch (e) {
      print('API call failed: $e');
    }
  }

  // เพิ่ม counter
  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  void dispose() {
    // cancel timer ป้องกัน memory leak
    _timer?.cancel();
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
