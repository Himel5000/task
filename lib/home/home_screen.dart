import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzData;
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> alarms = [];
  String locationText = "Loading location...";

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotification();
    _loadSavedLocation();
    _loadSavedAlarms();
  }

  Future<void> _initNotification() async {
    print('🔄 Initializing notifications...');
    tzData.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Dhaka')); // Set your local timezone

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await flutterLocalNotificationsPlugin.initialize(initSettings);
    print('✅ Notifications initialized.');

    // Request notification permission for Android 13+
    final status = await Permission.notification.status;
    if (!status.isGranted) {
      print('⏳ Requesting notification permission...');
      await Permission.notification.request();
      print('🎉 Notification permission requested.');
    } else {
      print('🔔 Notification permission already granted.');
    }

    // Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'alarm_channel',
      'Alarm Notifications',
      description: 'Channel for alarm notifications',
      importance: Importance.max,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    print('🔔 Notification channel created.');
  }

  Future<void> _loadSavedLocation() async {
    print('🔄 Loading saved location...');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? address = prefs.getString('address');
    double? lat = prefs.getDouble('latitude');
    double? lng = prefs.getDouble('longitude');

    setState(() {
      if (address != null && address.isNotEmpty) {
        locationText = address;
      } else if (lat != null && lng != null) {
        locationText = 'Lat: $lat, Lng: $lng';
      } else {
        locationText = 'Location not found';
      }
    });
    print('📍 Location loaded: $locationText');
  }

  Future<void> _loadSavedAlarms() async {
    print('🔄 Loading saved alarms...');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? alarmData = prefs.getString('alarms');
    if (alarmData != null) {
      List<dynamic> jsonData = json.decode(alarmData);
      setState(() {
        alarms = List<Map<String, String>>.from(jsonData);
      });
      print('⏰ Loaded ${alarms.length} alarms.');
    } else {
      print('⏰ No saved alarms found.');
    }
  }

  Future<void> _saveAlarms() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('alarms', json.encode(alarms));
    print('💾 Alarms saved (${alarms.length} total).');
  }

  Future<void> _pickAlarm() async {
    print('⌚ Showing time picker...');
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      DateTime alarmDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      // If time is already passed today, schedule for tomorrow
      if (alarmDateTime.isBefore(now)) {
        alarmDateTime = alarmDateTime.add(Duration(days: 1));
      }

      final formattedTime = DateFormat.jm().format(alarmDateTime);
      final formattedDate = DateFormat('EEE dd MMM yyyy').format(alarmDateTime);

      final newAlarm = {
        "time": formattedTime,
        "date": formattedDate,
        "hour": pickedTime.hour.toString(),
        "minute": pickedTime.minute.toString(),
      };

      setState(() {
        alarms.add(newAlarm);
      });

      print('⏰ Alarm picked for $formattedTime on $formattedDate');
      await _saveAlarms();
      await _scheduleNotification(alarmDateTime, formattedTime);
    } else {
      print('❌ Alarm pick cancelled');
    }
  }

  Future<void> _scheduleNotification(DateTime time, String label) async {
    final tz.TZDateTime scheduledTime = tz.TZDateTime.from(time, tz.local);

    print('🔔 Scheduling notification at: $scheduledTime');

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        scheduledTime.hashCode,
        '⏰ Alarm',
        'Alarm set for $label',
        scheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'alarm_channel',
            'Alarm Notifications',
            channelDescription: 'Alarm notifications for sunset app',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
      print('✅ Notification scheduled successfully.');
    } catch (e) {
      print('❌ Error scheduling notification: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected Location',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_pin, color: Colors.white),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      locationText,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _pickAlarm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  padding: EdgeInsets.symmetric(vertical: 14),
                  minimumSize: Size(double.infinity, 0),
                ),
                child: Text('Add Alarm', style: TextStyle(color: Colors.white)),
              ),
              SizedBox(height: 24),
              Text(
                'Alarms',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: alarms.length,
                  itemBuilder: (context, index) {
                    final alarm = alarms[index];
                    return AlarmTile(
                      time: alarm['time']!,
                      date: alarm['date']!,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlarmTile extends StatefulWidget {
  final String time;
  final String date;

  const AlarmTile({required this.time, required this.date});

  @override
  _AlarmTileState createState() => _AlarmTileState();
}

class _AlarmTileState extends State<AlarmTile> {
  bool isSwitched = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.time,
              style: TextStyle(color: Colors.white, fontSize: 22)),
          Row(
            children: [
              Text(widget.date, style: TextStyle(color: Colors.white70)),
              SizedBox(width: 10),
              Switch(
                value: isSwitched,
                onChanged: (val) => setState(() => isSwitched = val),
                activeColor: Colors.purpleAccent,
              ),
            ],
          )
        ],
      ),
    );
  }
}
