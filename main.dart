
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تاريخ تموين العملاء',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ClientRefill {
  String name;
  double quantity;
  DateTime date;
  ClientRefill({required this.name, required this.quantity, required this.date});
}

List<ClientRefill> allRefills = [
  ClientRefill(name: 'أحمد علي', quantity: 25.0, date: DateTime(2025, 9, 15)),
  ClientRefill(name: 'محمد سالم', quantity: 20.0, date: DateTime(2025, 10, 5)),
];

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    initializeNotifications();
  }

  void initializeNotifications() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    await notificationsPlugin.initialize(settings);
  }

  void scheduleNotification(String name, double quantity, DateTime nextDate) async {
    var androidDetails = AndroidNotificationDetails('refill_channel', 'Refill Notifications', importance: Importance.high, priority: Priority.high);
    var details = NotificationDetails(android: androidDetails);
    await notificationsPlugin.zonedSchedule(
      nextDate.millisecondsSinceEpoch ~/ 1000,
      'تموين قادم',
      'العميل $name يحتاج $quantity لتر',
      nextDate.toLocal(),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  void generatePDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(children: [
            pw.Text('مؤسسة مقبل مبارك وإخوانه كبار المستهلكين للغاز', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Icon(pw.IconData(0xe0f4, fontFamily: 'MaterialIcons'), size: 50),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              context: context,
              data: <List<String>>[
                <String>['اسم العميل', 'الكمية', 'التاريخ'],
                ...allRefills.map((r) => [r.name, r.quantity.toString(), DateFormat('yyyy-MM-dd').format(r.date)])
              ],
            ),
          ]);
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تاريخ تموين العملاء')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          ElevatedButton(onPressed: generatePDF, child: Text('تصدير PDF')),
          SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: allRefills.length,
              itemBuilder: (context, index) {
                final r = allRefills[index];
                return ListTile(
                  leading: Icon(Icons.local_gas_station),
                  title: Text('${r.name} - ${r.quantity} لتر'),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(r.date)),
                );
              },
            ),
          )
        ]),
      ),
    );
  }
}
