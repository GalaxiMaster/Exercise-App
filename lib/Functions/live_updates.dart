import 'package:live_updates/live_updates.dart';

Future<void> startWorkout() async {
  if (!await LiveUpdates.requestPermission()) return;

  await LiveUpdates.startOrUpdate(
    'workout',
    LiveUpdateContent(
      title: 'Workout',
      body: 'In progress',
      timer: LiveUpdateTimer.stopwatch(DateTime.now()),
      // route: '/workout' // todo add ontap location (init code in main)
      // actions: [
      //   LiveUpdateAction(
      //     id: 'discard',
      //     title: 'Discard',
      //     requiresUnlock: true,
      //   ),
      // ]
    ),
  );
}

Future<void> endWorkout() async {
  final update = await LiveUpdates.find('workout');
  await update?.end(dismissAfter: Duration.zero);
}



// Future<void> showOrder() async {
//   debugPrint('hit');
//   if (!await LiveUpdates.requestPermission()) return;

//   await LiveUpdates.startOrUpdate(
//     'order-1234',
//     const LiveUpdateContent(
//       title: 'Order #1234',
//       body: 'Preparing',
//       progress: 0.2,
//       android: AndroidLiveUpdateOptions(shortCriticalText: '10 min'), // capsule text
//     ),
//   );
// }

// Future<void> finishOrder() async {
//   final update = await LiveUpdates.find('order-1234');
//   update?.update(LiveUpdateContent(
//       title: 'Order #1234',
//       body: 'Preparing',
//       progress: 0.2,
//       android: AndroidLiveUpdateOptions(shortCriticalText: '10 min'), // capsule text
//     ),
//   );
//   await update?.end(dismissAfter: const Duration(minutes: 5));
// }