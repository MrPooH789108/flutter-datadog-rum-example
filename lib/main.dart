import 'package:flutter/material.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_tracking_http_client/datadog_tracking_http_client.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

// Entry point ของแอป (ใช้ async เพราะต้อง init Datadog ก่อน runApp)
Future<void> main() async {

  // สร้าง configuration สำหรับ Datadog SDK
  final configuration = DatadogConfiguration(
    clientToken: '', // token จาก Datadog
    env: 'dev', // environment (dev / staging / prod)
    site: DatadogSite.us1, // Datadog region
    nativeCrashReportEnabled: true, // เปิด crash reporting (native)

    // config สำหรับ logging
    loggingConfiguration: DatadogLoggingConfiguration(),

    // domain ที่ถือว่าเป็น first-party (ใช้สำหรับ trace + RUM linking)
    firstPartyHosts: ['https://dog.ceo/'],

    service: 'flutter-app', // service name ที่จะไปแสดงใน Datadog

    // config สำหรับ Real User Monitoring (RUM)
    rumConfiguration: DatadogRumConfiguration(
      applicationId: '', // RUM Application ID
      traceSampleRate: 100.0 // % ของ request ที่จะเก็บ trace
    ) 
  )
  // enable automatic HTTP tracking (จับ request/response ให้อัตโนมัติ)
  ..enableHttpTracking();

  // เริ่มต้น Datadog SDK แล้วค่อย run app
  await DatadogSdk.runApp(configuration, TrackingConsent.granted, () async {

    // set user info เพื่อใช้ใน RUM (เช่นดู behavior per user)
    DatadogSdk.instance.setUserInfo(
      id: "1234",
      name: "John Doe",
      email: "john@doe.com",
    );

    // run Flutter app
    runApp(const MyApp());
  });
}

// Root widget ของแอป
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',

      // theme ของแอป
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      // หน้าแรกของแอป
      home: const MyHomePage(title: 'Flutter Demo Home Page'),

      // ใส่ observer เพื่อให้ Datadog track navigation (screen view)
      navigatorObservers: [
        DatadogNavigationObserver(datadogSdk: DatadogSdk.instance), 
      ],
    );
  }
}

// StatefulWidget สำหรับหน้า Home
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  int _counter = 0; // ตัวนับสำหรับ UI
  Timer? _timer;   // timer สำหรับยิง API ซ้ำ ๆ

  @override
  void initState() {
    super.initState();

    // เรียก API ครั้งแรกตอนเปิดแอป
    _callApi();

    // ตั้ง timer ให้เรียก API ทุก 5 วินาที
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _callApi()
    );
  }

  // ฟังก์ชันเรียก API
  Future<void> _callApi() async {
    try {
      // ยิง HTTP GET ไปที่ public API
      await http.get(Uri.parse('https://dog.ceo/api/breeds/image/random'));

      // Datadog จะ auto track request นี้ (เพราะ enableHttpTracking)
      print('API called at ${DateTime.now()}');

    } catch (e) {
      // กรณี error
      print('API call failed: $e');
    }
  }

  // เพิ่มค่าตัวนับ (trigger UI update)
  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  void dispose() {
    // ต้อง cancel timer ไม่งั้นจะ memory leak
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // UI หลักของหน้า
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[

            const Text('You have pushed the button this many times:'),

            // แสดงค่าตัวนับ
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),

      // ปุ่มเพิ่ม counter
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
