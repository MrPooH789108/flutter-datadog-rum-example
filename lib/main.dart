import 'package:flutter/material.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_session_replay/datadog_session_replay.dart';


Future<void> main() async { 
    final configuration = DatadogConfiguration(
    clientToken: 'pube549195e885b7cff990f18e533a627b0',
    env: 'dev',
    site: DatadogSite.us1,
    nativeCrashReportEnabled: true,
    loggingConfiguration: DatadogLoggingConfiguration(),
    rumConfiguration: DatadogRumConfiguration(
      applicationId: '974abd6c-b942-4f69-affb-a15457443409',
    ) 
  )..enableSessionReplay(
      DatadogSessionReplayConfiguration(
          // Setup default text, image, and touch privacy
          textAndInputPrivacyLevel: TextAndInputPrivacyLevel.maskSensitiveInputs,
          touchPrivacyLevel: TouchPrivacyLevel.show,
          // Setup session replay sample rate.
          replaySampleRate: 100.0,
      ),
  );
  await DatadogSdk.runApp(configuration, TrackingConsent.granted, () async {
  DatadogSdk.instance.setUserInfo(
  id: "1234",
  name: "John Doe",
  email: "john@doe.com",
  );
  runApp(const MyApp());
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final captureKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    return SessionReplayCapture(
      key: captureKey,
      rum: DatadogSdk.instance.rum!,
      sessionReplay: DatadogSessionReplay.instance!,
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const MyHomePage(title: 'Flutter Demo Home Page'),
        navigatorObservers: [
            DatadogNavigationObserver(datadogSdk: DatadogSdk.instance),
            
        ],
      ),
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
  final captureKey = GlobalKey();
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
