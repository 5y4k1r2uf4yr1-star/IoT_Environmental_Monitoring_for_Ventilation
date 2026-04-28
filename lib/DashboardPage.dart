import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'AcademicIntegrityPage.dart';
import 'Frontpage.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String gasData = "0";
  String tempData = "0.0";
  String humData = "0.0";
  String proxData = "0";

  bool switchLed = false;
  bool switchVent = false;

  List<FlSpot> temperatureSpots = [];
  List<FlSpot> humiditySpots = [];
  int chartTimeCounter = 0;
  List<String> eventLogList = [];

  final FlutterTts flutterTts = FlutterTts();

  final Color sanctumBoneWhite = const Color(0xFFD0C8B0);
  final Color sanctumBloodRed = const Color(0xFF5A0000);
  final Color sanctumTarnishedGold = const Color(0xFF8B6508);
  final Color abyssalBlack = const Color(0xFF030303);

  @override
  void initState() {
    super.initState();
    _initVoiceAI();

    DatabaseReference ref = FirebaseDatabase.instance.ref('sanctum');
    ref.onValue.listen((DatabaseEvent event) {
      if (event.snapshot.value != null) {
        Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          gasData = data['gas'].toString();
          tempData = data['temperature'].toString();
          humData = data['humidity'].toString();
          proxData = data['proximity'].toString();

          if (data['control'] != null) {
            switchLed = data['control']['led'] ?? false;
            switchVent = data['control']['vent'] ?? false;
          }

          temperatureSpots.add(FlSpot(chartTimeCounter.toDouble(), (data['temperature'] ?? 0.0).toDouble()));
          humiditySpots.add(FlSpot(chartTimeCounter.toDouble(), (data['humidity'] ?? 0.0).toDouble()));
          chartTimeCounter++;

          if (temperatureSpots.length > 30) temperatureSpots.removeAt(0);
          if (humiditySpots.length > 30) humiditySpots.removeAt(0);

          if (data['events'] != null) {
            Map<dynamic, dynamic> eventsData = data['events'];
            List<String> tempList = [];
            eventsData.forEach((key, value) {
              tempList.add(value.toString());
            });
            List<String> newLogList = tempList.reversed.toList();

            // THE AI LOGIC
            if (eventLogList.isNotEmpty && newLogList.isNotEmpty) {
              if (newLogList[0] != eventLogList[0] && newLogList[0].contains('CRITICAL')) {
                flutterTts.speak("Warning. Miasma threshold exceeded. Emergency protocols engaged.");
              }
              if (newLogList[0] != eventLogList[0] && newLogList[0].contains('Cleared')) {
                flutterTts.speak("Chamber cleared. Returning to normal operations.");
              }
            }

            eventLogList = newLogList;
          }
        });
      }
    });
  }

  Future<void> _initVoiceAI() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(0.7);
    await flutterTts.setSpeechRate(1.5);
    await flutterTts.setVolume(1.0);
  }

  // --- TOGGLE SWITCH ---
  Widget _buildCyberSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color activeColor,
    required IconData activeIcon,
    required IconData inactiveIcon,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: value ? activeColor.withOpacity(0.1) : Colors.grey[900],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
              color: value ? activeColor : Colors.grey[800]!,
              width: value ? 2 : 1
          ),
          boxShadow: value ? [
            BoxShadow(color: activeColor.withOpacity(0.3), blurRadius: 15, spreadRadius: 1)
          ] : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(value ? activeIcon : inactiveIcon, color: value ? activeColor : Colors.grey, size: 30),
                const SizedBox(width: 15),
                Text(title, style: TextStyle(
                  color: value ? Colors.white : Colors.grey[400],
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                )),
              ],
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: 55,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.black,
                border: Border.all(color: value ? activeColor : Colors.grey[700]!),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: value ? activeColor : Colors.grey[600],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- SENSOR CAPSULE ---
  Widget _buildSensorCapsule(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: sanctumBloodRed, width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.black,
            child: Icon(icon, size: 35, color: sanctumBloodRed),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: sanctumTarnishedGold, fontWeight: FontWeight.bold, fontSize: 18)),
                Text(value, style: TextStyle(color: sanctumBoneWhite, fontSize: 16)),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- CORE DIAGNOSTICS THREAT PANEL ---
  Widget _buildSystemStatusPanel() {
    double currentGas = double.tryParse(gasData) ?? 0;
    double currentTemp = double.tryParse(tempData) ?? 0.0;

    String statusText = "CHAMBER SECURE";
    Color statusColor = Colors.greenAccent[400]!;
    IconData statusIcon = Icons.verified_user;

    if (currentGas > 1000 || currentTemp > 45) {
      statusText = "CRITICAL BREACH";
      statusColor = Colors.redAccent;
      statusIcon = Icons.dangerous;
    } else if (currentGas > 400 || currentTemp > 35) {
      statusText = "ELEVATED THREAT";
      statusColor = sanctumTarnishedGold;
      statusIcon = Icons.warning;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor, width: 2),
        boxShadow: [
          BoxShadow(color: statusColor.withOpacity(0.2), blurRadius: 20, spreadRadius: 2)
        ],
      ),
      child: Column(
        children: [
          Text('CORE DIAGNOSTICS', style: TextStyle(color: Colors.grey[500], fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(statusIcon, color: statusColor, size: 40),
              const SizedBox(width: 15),
              Text(statusText, style: TextStyle(color: statusColor, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ],
          ),
        ],
      ),
    );
  }

  // --- CHART WIDGET ---
  Widget _buildLineChart(String title, List<FlSpot> spots, Color lineColor, double maxY) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(color: sanctumTarnishedGold, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: 1.5,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey[800]!)),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: lineColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: lineColor.withOpacity(0.2)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        drawer: Drawer(
          backgroundColor: abyssalBlack,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                    color: sanctumBloodRed,
                    border: Border(bottom: BorderSide(color: sanctumTarnishedGold, width: 2))
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.shield, size: 50, color: sanctumTarnishedGold),
                    const SizedBox(height: 10),
                    const Text('Sanctum Overseer', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
                  ],
                ),
              ),
              ListTile(
                leading: Icon(Icons.menu_book, color: sanctumTarnishedGold),
                title: Text('Academic Covenant', style: TextStyle(color: sanctumBoneWhite, fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AcademicIntegrityPage()));
                },
              ),
              Divider(color: Colors.grey[800]),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text('Seal Gateway (Log Out)', style: TextStyle(color: Colors.redAccent, fontSize: 16)),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const Frontpage()));
                },
              ),
            ],
          ),
        ),

        appBar: AppBar(
          toolbarHeight: 90,
          title: const Text('The Chamber', style: TextStyle(fontFamily: 'Georgia', fontSize: 24, fontWeight: FontWeight.bold)),
          backgroundColor: sanctumBloodRed,
          foregroundColor: sanctumBoneWhite,
          bottom: TabBar(
            indicatorColor: sanctumTarnishedGold,
            indicatorWeight: 4,
            labelColor: sanctumBoneWhite,
            unselectedLabelColor: Colors.black54,
            tabs: const [
              Tab(icon: Icon(Icons.dashboard), text: 'Sensors'),
              Tab(icon: Icon(Icons.list_alt), text: 'Events'),
              Tab(icon: Icon(Icons.show_chart), text: 'Charts'),
            ],
          ),
        ),
        backgroundColor: abyssalBlack,

        body: TabBarView(
          children: [

            // --- TAB 1: SENSORS & CONTROLS ---
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  _buildCyberSwitch(
                    title: 'MANUAL LED POWER',
                    value: switchLed,
                    activeColor: Colors.redAccent,
                    activeIcon: Icons.lightbulb,
                    inactiveIcon: Icons.lightbulb_outline,
                    onChanged: (bool newValue) {
                      setState(() => switchLed = newValue);
                      FirebaseDatabase.instance.ref('sanctum/control/led').set(newValue);
                    },
                  ),

                  _buildCyberSwitch(
                    title: 'VENT OVERRIDE',
                    value: switchVent,
                    activeColor: sanctumTarnishedGold,
                    activeIcon: Icons.cyclone,
                    inactiveIcon: Icons.mode_fan_off,
                    onChanged: (bool newValue) {
                      setState(() => switchVent = newValue);
                      FirebaseDatabase.instance.ref('sanctum/control/vent').set(newValue);
                    },
                  ),

                  const SizedBox(height: 15),

                  _buildSensorCapsule(Icons.lens_blur, 'Miasma (Gas) Level', '$gasData ppm'),
                  _buildSensorCapsule(Icons.thermostat, 'Chamber Climate', '$tempData °C  |  $humData %'),
                  _buildSensorCapsule(Icons.radar, 'Proximity Radar', '$proxData cm'),

                  const SizedBox(height: 10),

                  // THE DIAGNOSTICS PANEL
                  _buildSystemStatusPanel(),

                  const SizedBox(height: 40),
                ],
              ),
            ),

            // --- TAB 2: EVENTS ---
            Container(
              margin: const EdgeInsets.all(10),
              child: ListView.builder(
                itemCount: eventLogList.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: Colors.grey[850],
                    child: ListTile(
                      leading: Icon(
                        eventLogList[index].contains('CRITICAL') ? Icons.warning : Icons.label_important,
                        color: eventLogList[index].contains('CRITICAL') ? Colors.red : Colors.grey,
                      ),
                      title: Text(
                          eventLogList[index],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)
                      ),
                    ),
                  );
                },
              ),
            ),

            // --- TAB 3: CHARTS ---
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildLineChart('Chamber Temperature (°C)', temperatureSpots, sanctumBloodRed, 50),
                  _buildLineChart('Chamber Humidity (%)', humiditySpots, sanctumTarnishedGold, 100),
                  const SizedBox(height: 30),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}