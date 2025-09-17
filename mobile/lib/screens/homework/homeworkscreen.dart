import 'package:flutter/material.dart';
import '../../data/homework_data.dart';
import '../../models/homework.dart';
import '../../utils/constants/colors.dart';
import '../commponte/swipeup.dart';  // Import SwipeUpMenu

class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  late List<Homework> _homeworks;

  @override
  void initState() {
    super.initState();
    // Create a mutable copy of dummyHomeworks.
    _homeworks = List.from(dummyHomeworks);
  }

  List<Homework> _filterHomeworksForThisWeek(List<Homework> homeworks) {
    final now = DateTime.now();
    // Assuming the week starts on Monday.
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return homeworks.where((h) =>
         (h.dueDate.isAtSameMomentAs(startOfWeek) || h.dueDate.isAfter(startOfWeek)) &&
         h.dueDate.isBefore(endOfWeek)
    ).toList();
  }

  void _showSwipeUpMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const SwipeUpMenu(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekHomeworks = _filterHomeworksForThisWeek(_homeworks);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'This Week\'s Homework',
          style: TextStyle(color: Colors.white), // AppBar text set to white
        ),
        backgroundColor: TColors.primary,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSwipeUpMenu(context),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: weekHomeworks.isEmpty
            ? Center(
                child: Text(
                  'No homework this week',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            : ListView.builder(
                itemCount: weekHomeworks.length,
                itemBuilder: (context, index) {
                  final homework = weekHomeworks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Checkbox(
                        value: homework.isChecked,
                        onChanged: (value) {
                          setState(() {
                            homework.isChecked = value!;
                          });
                        },
                        activeColor: Theme.of(context).primaryColor,
                      ),
                      title: Text(
                        homework.title,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      subtitle: Text(
                        '${homework.subject} / Due: ${homework.dueDateString}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}