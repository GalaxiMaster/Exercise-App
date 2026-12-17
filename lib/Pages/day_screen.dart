import 'package:exercise_app/Pages/Add_Workout/add_workout.dart';
import 'package:exercise_app/Pages/Day_Screen_Individual/day_screen_individual.dart';
import 'package:exercise_app/Providers/exercise_information_provider.dart';
import 'package:exercise_app/Providers/providers.dart';
import 'package:exercise_app/models/workout_stats.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class DayScreen extends ConsumerStatefulWidget {
  final DateTime date;
  final List<String> dayKeys;
  final Function? reload;
  const DayScreen({super.key, required this.date, required this.dayKeys, this.reload});
  @override
  // ignore: library_private_types_in_public_api
  _DayScreenState createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  late DateTime date;
  @override
  void initState() {
    super.initState();
    date = widget.date;
  }
  Map<String, Map<String, dynamic>> parseDayKeys(Map<String, dynamic> workoutData, List<String> dayKeys) {
    Map<String, Map<String, dynamic>> data = {};
    for (String key in dayKeys){
      if (!workoutData.containsKey(key)) continue;

      data[key] = Map<String, dynamic>.from(workoutData[key] as Map);
    }

    return data;
  }

  @override
  build(BuildContext context) {
    final workoutProvider = ref.watch(workoutDataProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Workouts for ${date.day}/${date.month}/${date.year}'),
      ),
      body: workoutProvider.when(
        data: (data){
          Map<String, Map<String, dynamic>> dayData = parseDayKeys(data, widget.dayKeys);
          return Column(
            children: [
              Flexible(
                child: ListView.builder(
                  itemCount: dayData.keys.length,
                  itemBuilder: (context, index){
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => IndividualDayScreen(dayKey: dayData.keys.toList()[index]))
                        );
                      },
                      child: dayBox(dayData.entries.toList()[index])
                    );
                  }
                ),
              )
            ],
          );
        }, 
        error: (error, stack) => Text('An error occured fetching the data: $error'), 
        loading: () => CircularProgressIndicator()
      )
    );
  }
  Widget dayBox(MapEntry<String, Map<String, dynamic>> day){
    Map exercises = ref.watch(exercisesProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7.5),
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 173, 173, 173).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 10),
                  child: Text(
                    DateFormat('EEEE, MMM d, yyyy').format(DateTime.parse(day.value['stats']['startTime'])),
                    style: const TextStyle(
                      fontSize: 18
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 40,
                  width: 40,
                  child: PopupMenuButton<String>(
                    onSelected: (value) async{
                      switch(value){
                        case 'Edit':
                          debugPrint('edit');
                          final result = await Navigator.push(
                            context, 
                            MaterialPageRoute(
                              builder: (context) => AddWorkout(initialData: WorkoutDetails.fromJson(day.value), editing: true),
                            ),
                          );
                          if (result != null && day.value != result) { // Could add validation here
                            String newDayKey = result['stats']['startTime'].split(' ')[0];
                            if (newDayKey != day.key.split(' ')[0]){
                              ref.read(workoutDataProvider.notifier).deleteDay(day.key);
                            }
                            ref.read(workoutDataProvider.notifier).updateValue(newDayKey, result);
                          }
                        case 'Share':
                          debugPrint('share');
                          // share day
                        case 'Delete':
                          debugPrint('delete');
                          ref.read(workoutDataProvider.notifier).deleteDay(day.key);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        const PopupMenuItem(value: 'Edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'Share', child: Text('Share')),                        
                        const PopupMenuItem(value: 'Delete', child: Text('Delete')),
                      ];
                    },
                    elevation: 2, // Adjust the shadow depth here (default is 8.0)
                    icon: const Icon(Icons.more_vert),
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text(
                  '${(day.value['stats']?['startTime']?.split(' ') as List?)?.elementAtOrNull(1) ?? '--'} - ${(day.value['stats']?['endTime']?.split(' ') as List?)?.elementAtOrNull(1) ?? '--'}',              style: const TextStyle(
                  fontSize: 15
                ),
              ),
            ),
            WorkoutStats(workout: day.value),
            if (day.value['stats']?['notes']?['Workout'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('Notes :${day.value['stats']?['notes']?['Workout']}'),
              ),
            const Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 10, top: 5),
                  child: Text('Exercises: '),
                ),
                Spacer(),
                Padding(
                  padding: EdgeInsets.only(right: 10, top: 5),
                  child: Text('Best set: '),
                ),
              ],
            ),
            for (int i = 0; i < (day.value['sets']?.length ?? 0); i++)
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2.5)
                      .subtract(const EdgeInsets.only(right: 15)),
                    child: Text(
                      exercises[day.value['sets'].keys.toList()[i]]?.name ?? day.value['sets'].keys.toList()[i],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2.5),
                  child: Text(
                    getBestSet(
                      day.value['sets'][day.value['sets'].keys.toList()[i]],
                      exercises[day.value['sets'].keys.toList()[i]]?.type ?? 'Weighted',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  String getBestSet(List exercise, String type){
    List bestSet = [];
    for (var set in exercise){
      double weight = double.parse(set['weight'].toString());
      double reps = double.parse(set['reps'].toString());
      if (bestSet.isEmpty){
        bestSet = [weight, reps];
      }else if (weight > bestSet[0] ||  weight >= bestSet[0] && reps > bestSet[1]){
        bestSet = [weight, reps];
      }
    }    
    return type == 'Bodyweight' ? (int.tryParse(bestSet[1].toString()) ?? bestSet[1]).toStringAsFixed(0) : '${bestSet[0]}kg x ${bestSet[1]}';
  }
}

class WorkoutStats extends StatelessWidget {
  final Map workout;
  const WorkoutStats({
    super.key,
    required this.workout,
  });

  List workoutData(){
    double volume = 0;
    final stats = workout['stats'];

    DateTime? start = DateTime.tryParse(stats?['startTime'] ?? '');
    DateTime? end = DateTime.tryParse(stats?['endTime'] ?? '');

    Duration difference = (start != null && end != null) 
        ? end.difference(start) 
        : Duration.zero;
    
    String time = '${difference.inHours != 0 ? '${difference.inHours}h' : ''} ${difference.inMinutes.remainder(60)}m';
    int prs = 0;
    for (var exercise in workout['sets'].keys){
      for (var set in workout['sets'][exercise]){
        if (set['PR'] == 'yes'){
          prs++;
        }
        volume += double.parse(set['weight'].toString()).abs() * double.parse(set['reps'].toString()).abs();
      }
    }
    String sVolume = '';
    debugPrint(volume.toString());
    if (volume % 1 == 0) {
      sVolume = volume.toStringAsFixed(0);
    } else {
      sVolume = volume.toStringAsFixed(2);
    }
    return [sVolume, time, prs];
  }

  @override
  Widget build(BuildContext context) {
    List data = workoutData();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(data[1].toString()),
          ),
          const Icon(Icons.access_time),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('${data[0]}kg'),
          ),
          const Icon(Icons.fitness_center),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: data[2] == 1 ? const Text('1 PR') : Text('${data[2]} PRs') ,
          ),
          const Icon(Icons.emoji_events),
        ]
      ),
    );
  }
}