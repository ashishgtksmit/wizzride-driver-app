import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:wizzridedriverapp/WizzShare_Home_Pages/Home_Page_Main.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {

  final PageController _pageController = PageController(initialPage: 0);
  late DateTime _selectedDate;


  List<DateTime?> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);

    List<DateTime?> days = [];
    int leadingEmptyDays = (firstDay.weekday - DateTime.monday) % 7;

    for (int i = 0; i < leadingEmptyDays; i++) {
      days.add(null);
    }

    for (int i = 0; i < lastDay.day; i++) {
      days.add(DateTime(month.year, month.month, i + 1));
    }

    while (days.length % 7 != 0) {
      days.add(null);
    }

    return days;
  }

  @override
  void dispose() {
    //SharedData.apiResult = ValueNotifier(null);
    super.dispose();
  }

  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    fetchDriverLeaveDetails();
  }

  bool loading = false;

  fetchDriverLeaveDetails() async {
    setState(() {
      loading = true;
    });
    // SERVER API URL
    var url = Uri.parse('https://www.wizzride.com/app/api/getSrcDestPickDrop.php');

    // Store all data with Param Name.
    var data = {
      "page" : "getallleavefordriver",
      "driverId" : globals.userProfile?["phone"],
    };
    print('Json SEDING DATA - getallleavefordriver  $data');
    // Starting Web API Call.
    var response = await http.post(url, body: json.encode(data));
    // Getting Server response into variable.
    var message = jsonDecode(response.body);
    print('CHECK getallleavefordriverRESPONSE : ${message}');
  }


  Widget _buildMonthWidget(DateTime month) {
    final days = _getDaysInMonth(month);
    final formatter = DateFormat('MMMM yyyy');
    // Map data = {'date': 1,};
    // datesList.add(data);


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
              border: Border.all(
                width: 1, color: Colors.black,
              )
          ),
          width: MediaQuery.of(context).size.width,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Text(
              formatter.format(month),
              style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
        //SizedBox(height: 0),
        Container(
          decoration: BoxDecoration(
              border: Border.all(
                width: 1, color: Colors.grey,
              )
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
            ),
            itemBuilder: (_, index) {
              final DateTime? date = days[index];
              if (date == null)
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(0),
                    border: Border.all(width: 0.5, color: Colors.grey.shade300),
                  ),
                ); // Blank cell

              bool isToday = _isSameDate(date, DateTime.now());
              bool isSelected = _isSameDate(date, _selectedDate);
              bool isInPast = _isInPast(date, DateTime.now());



              return GestureDetector(
                onTap: () {
                  if ( _isSameDate(date, DateTime.now()) || date.isAfter(DateTime.now())) {
                    setState(() {
                      _selectedDate = date;
                    });
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.purple[500] : Colors.white,
                    borderRadius: BorderRadius.circular(0),
                    border: Border.all(width: 0.5, color: Colors.grey.shade300),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${date.day}',
                    style: GoogleFonts.montserrat(
                      color: (isSelected && isToday) ? Colors.yellow[200] : (isToday) ? Colors.yellow[900] : (isSelected) ? Colors.white : (isInPast) ? Colors.grey[400]: Colors.black87,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 20),
      ],
    );

  }

  bool _isSameDate(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  bool _isInPast(DateTime d1, DateTime d2) {
    if (d1.isBefore(d2)) {
      return true;
    }
    else {
      return false;
    }
  }

  List datesList = [];

  @override
  Widget build(BuildContext context) {
    DateTime firstMonth = DateTime(DateTime.now().year, DateTime.now().month);
    List<DateTime> months = List.generate(12, (i) => DateTime(firstMonth.year, firstMonth.month + i));


    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // SizedBox(height: 50,),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Calendar",
                            overflow: TextOverflow.ellipsis,
                            textScaler: TextScaler.linear(1.5),
                            style: GoogleFonts.quicksand(
                              color: Colors.grey[900],
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(onPressed: () {
                    Navigator.pop(context);
                  }, icon: Icon(Icons.close, color: Colors.grey[900],)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 5, right: 5, top: 10, bottom: 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Mon",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Tue",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Wed",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Thu",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Fri",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Sat",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: (MediaQuery.of(context).size.width - 40) / 7,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                            child: Center(
                              child: Text("Sun",
                                textScaler: TextScaler.linear(1),
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey[900]
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      thickness: 1,
                      height: 1,
                    ),
                    Expanded(
                      child: ListView.builder(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          shrinkWrap: true,
                          itemCount: months.length,
                          itemBuilder: (_, index) {

                            return _buildMonthWidget(months[index]);
                          }
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
