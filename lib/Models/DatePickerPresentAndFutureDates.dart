import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class FutureDatePicker extends StatefulWidget {
  final type;
  final DateTime initialDate;
  DateTime? preSelectedDate;
  final ValueChanged<DateTime>? onDateSelected; // optional callback

  FutureDatePicker({
    Key? key,
    required this.initialDate,
    this.preSelectedDate,
    this.onDateSelected,
    this.type,
  }) : super(key: key);

  @override
  State<FutureDatePicker> createState() => _FutureDatePickerState();
}


class _FutureDatePickerState extends State<FutureDatePicker> {
  late DateTime selectedDate;
  late DateTime displayedMonth;



  @override
  void initState() {
    super.initState();
    selectedDate = widget.preSelectedDate?? widget.initialDate;
    displayedMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  void _selectMonth() async {
    final selected = await showModalBottomSheet<int>(
      //isScrollControlled: true,
      context: context,
      builder: (_) => Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text("Select Month of ${widget.type}",
                      textScaler: TextScaler.linear(1.1),
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(onPressed: () {
                    Navigator.pop(context);
                  }, icon: Icon(Icons.close, color: Colors.white,)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                //physics: NeverScrollableScrollPhysics(),
                itemCount: 12,
                itemBuilder: (_, i) {
                  final monthName = DateFormat.MMMM().format(DateTime(0, i + 1));
                  return MaterialButton(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(monthName, style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[800]),),
                      ],
                    ),
                    onPressed: () => Navigator.pop(context, i + 1),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        displayedMonth = DateTime(displayedMonth.year, selected);
      });
    }
  }

  void _selectYear() async {
    final currentYear = DateTime.now().year;
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (_) => Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text("Select Year of ${widget.type}",
                      textScaler: TextScaler.linear(1.1),
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(onPressed: () {
                    Navigator.pop(context);
                  }, icon: Icon(Icons.close, color: Colors.white,)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                //physics: NeverScrollableScrollPhysics(),
                itemCount: 15,
                itemBuilder: (_, i) {
                  final year = currentYear + i;
                  return MaterialButton(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(year.toString(), style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[800]),),
                      ],
                    ),
                    onPressed: () => Navigator.pop(context, year),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        displayedMonth = DateTime(selected, displayedMonth.month);
      });
    }
  }

  List<Widget> _buildWeekdayLabels() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days.map((d) => Expanded(
      child: Container(
          width: 100,
          decoration: BoxDecoration(
              color: Colors.blueGrey[100]!,
              border: Border.all(width: 0.5, color: Colors.grey[500]!),
            borderRadius: (d == "Mon") ? BorderRadius.only(topLeft: Radius.circular(12)) :
            (d == "Sun") ? BorderRadius.only(topRight: Radius.circular(12)) : BorderRadius.zero,
          ),
          child: Center(child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(d, style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
      ))),
    )).toList();
  }

  List<Widget> _buildDayGrid() {
    final firstDayOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final startWeekday = firstDayOfMonth.weekday;
    final daysInMonth = DateUtils.getDaysInMonth(displayedMonth.year, displayedMonth.month);

    List<Widget> rows = [];
    List<Widget> currentRow = [];

    int dayCounter = 1;
    for (int i = 1; i < startWeekday; i++) {
      currentRow.add(
          Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                    border: Border.all(
                        width: 1, color: Colors.grey[200]!
                    )
                ),
              )
          )
      );
    }

    while (dayCounter <= daysInMonth) {
      if (currentRow.length == 7) {
        rows.add(Row(children: currentRow));
        currentRow = [];
      }

      final date = DateTime(displayedMonth.year, displayedMonth.month, dayCounter);
      currentRow.add(
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (date.isBefore(widget.initialDate)) {
                // showDialogBoxWithMessage("${widget.type} Date should be in future.");
              }
              else {
                setState(() {
                  selectedDate = date;
                });
                widget.onDateSelected?.call(date); // still supports callback
                Navigator.pop(context, date); // ✅ returns the selected date
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: selectedDate == date ? Colors.blueAccent : Colors.transparent,
                border: Border.all(width: 0.5, color: Colors.grey.shade300),
                borderRadius: getBorderRadius(
                  date.day,       // current day number
                  daysInMonth,
                  DateTime(date.year, date.month, date.day).weekday, // weekday of that day
                ),
              ),
              height: 40,
              alignment: Alignment.center,
              child: Text(
                dayCounter.toString(),
                style: TextStyle(
                  color: selectedDate == date ? Colors.white :
                  (date.isBefore(widget.initialDate))
                      ? Colors.grey[300]
                  : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
      dayCounter++;
    }

    while (currentRow.length < 7) {
      currentRow.add(Expanded(child: Container(color: Colors.pink,)));
    }
    rows.add(Row(children: currentRow));

    return rows;
  }

  void _goToPreviousMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthYearText = DateFormat('MMMM yyyy').format(displayedMonth);
    return Container(
      //height: MediaQuery.of(context).size.height - 200,
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text("Select ${widget.type} Date",
                      textScaler: TextScaler.linear(1.1),
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(onPressed: () {
                    Navigator.pop(context);
                  }, icon: Icon(Icons.close, color: Colors.white,)),
                ],
              ),
            ),
            SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(width: 1, color: Colors.grey[300]!)
                      ),
                      child: const Icon(Icons.chevron_left)),
                  onPressed: _goToPreviousMonth,
                ),
                Row(
                  children: [
                    MaterialButton(
                      color: Colors.grey[100],
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: BorderSide(width: 1, color: Colors.grey[300]!)
                      ),
                      onPressed: () async {
                        _selectMonth();
                      },
                      child: Text(
                        DateFormat("MMMM").format(displayedMonth),
                        style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(width: 5,),
                    MaterialButton(
                      elevation: 0,
                      color: Colors.grey[100],
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: BorderSide(width: 1, color: Colors.grey[300]!)
                      ),
                      onPressed: () async {
                        _selectYear();
                      },
                      child: Text(
                        DateFormat("yyyy").format(displayedMonth),
                        style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(width: 1, color: Colors.grey[300]!)
                      ),
                      child: const Icon(Icons.chevron_right)),
                  onPressed: _goToNextMonth,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(width: 1, color: Colors.grey[900]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                        children: _buildWeekdayLabels()),
                    const SizedBox(height: 20),
                    ..._buildDayGrid(),
                  ],
                ),
              ),
            ),
        
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  BorderRadius getBorderRadius(int index, int totalDays, int weekday) {
    bool isFirstColumn = weekday == DateTime.monday;
    bool isLastColumn = weekday == DateTime.sunday;
    bool isLastRow = index > totalDays - 8; // roughly last row

    return BorderRadius.only(
      bottomLeft: isFirstColumn && index > totalDays - 8
          ? const Radius.circular(12)
          : Radius.zero,
      bottomRight: isLastColumn && index == totalDays
          ? const Radius.circular(12)
          : Radius.zero,
    );
  }


  showDialogBoxWithMessage(message) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: Container(
                  height: 250,
                  width:
                  MediaQuery.of(context).size.width -
                      40,
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            alignment: Alignment.topRight,
                            child: IconButton(
                                icon: SizedBox(
                                  height: 30,
                                  child: Lottie.asset(
                                    'images/cross.json',
                                    repeat: true,
                                    reverse: true,
                                    animate: true,
                                  ),
                                ),
                                onPressed: (){
                                  Navigator.pop(context);
                                }),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Note',
                                  textScaler: const TextScaler.linear(1.8),
                                  style: TextStyle(
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'quicksand'),
                                ),
                                Padding(
                                  padding: const EdgeInsets
                                      .only(

                                    left: 20,
                                    right: 20,

                                  ),
                                  child:  Text(message,
                                    textScaler: const TextScaler.linear(1),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.quicksand(
                                      textStyle: TextStyle(
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                ),
                                MaterialButton(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 3,
                                  padding: EdgeInsets.zero,
                                  onPressed: ()  {
                                    Navigator.pop(context);
                                  },

                                  child: Ink(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10)
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.grey[900],
                                      ),
                                      width: MediaQuery.of(context).size.width, height: 45.0,
                                      alignment: Alignment.center,
                                      child: Text(
                                          "OK",
                                          textScaler: TextScaler.linear(1.1),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.quicksand(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          )
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]
                    ),
                  ),
                ),
              );
            });
      },
    );
  }

}
