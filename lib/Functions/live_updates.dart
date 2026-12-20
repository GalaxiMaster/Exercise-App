import 'package:flutter/foundation.dart';
import 'package:live_updates/live_updates.dart';

Future<void> startWorkout({required DateTime startTime}) async {
  if (!await LiveUpdates.requestPermission()) return;
debugPrint('LiveUpdates diagnose: ${await LiveUpdates.diagnose()}');
debugPrint('Can post promoted: ${await LiveUpdates.canPostPromotedNotifications()}');

  await LiveUpdates.startOrUpdate(
    'workout-${startTime.toString()}',
    LiveUpdateContent(
      title: 'Workout',
      body: 'In progress',
      timer: LiveUpdateTimer.stopwatch(startTime),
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

Future<void> endWorkout({required DateTime startTime}) async {
  final update = await LiveUpdates.find('workout-${startTime.toString()}');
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