import 'dart:math';

import 'package:classipod/core/models/playback_shuffle_mode.dart';
import 'package:classipod/core/services/playback/logical_queue.dart';
import 'package:flutter_test/flutter_test.dart';

/// A queue of six songs (0..5) with the first one playing.
LogicalQueue _queueOfSix() => LogicalQueue(random: Random(7))..reset(6);

List<int> _playOrder(LogicalQueue queue) {
  final order = <int>[queue.index];
  while (queue.next() != null) {
    queue.index = queue.next()!;
    order.add(queue.index);
  }
  return order;
}

void main() {
  group('play next and add to queue', () {
    test('play next puts the songs right after the current one', () {
      final queue = _queueOfSix();
      final first = queue.addExtra();
      final second = queue.addExtra();
      queue.queue([first], playNext: true);
      queue.queue([second], playNext: true);
      expect(queue.upcoming, [second, first, 1, 2, 3, 4, 5]);
    });

    test('add to queue puts the song at the end of the queue', () {
      final queue = _queueOfSix();
      final extra = queue.addExtra();
      queue.queue([extra], playNext: false);
      expect(queue.upcoming, [1, 2, 3, 4, 5, extra]);
      expect(_playOrder(queue), [0, 1, 2, 3, 4, 5, extra]);
    });

    test('add to queue keeps the order in which songs were added', () {
      final queue = _queueOfSix();
      final first = queue.addExtra();
      final second = queue.addExtra();
      final third = queue.addExtra();
      queue.queue([first], playNext: false);
      queue.queue([second, third], playNext: false);
      expect(queue.upcoming, [1, 2, 3, 4, 5, first, second, third]);
    });

    test('add to queue goes after play next and the rest of the queue', () {
      final queue = _queueOfSix();
      final next = queue.addExtra();
      final last = queue.addExtra();
      queue.queue([next], playNext: true);
      queue.queue([last], playNext: false);
      expect(queue.upcoming, [next, 1, 2, 3, 4, 5, last]);
    });

    test(
      'a song still to be played can be moved to the end or to the front',
      () {
        final queue = _queueOfSix();
        queue.queue([2], playNext: false);
        expect(queue.upcoming, [1, 3, 4, 5, 2]);
        queue.queue([2], playNext: true);
        expect(queue.upcoming, [2, 1, 3, 4, 5]);
        queue.queue([2], playNext: false);
        expect(queue.upcoming, [1, 3, 4, 5, 2]);
      },
    );

    for (final mode in [
      PlaybackShuffleMode.songs,
      PlaybackShuffleMode.albums,
    ]) {
      test('queued songs keep their place when the shuffle is $mode', () {
        final queue = _queueOfSix();
        final next = queue.addExtra();
        final last = queue.addExtra();
        queue.queue([next], playNext: true);
        queue.queue([last], playNext: false);

        queue.setShuffle(mode);
        for (var i = 0; i < 10; i++) {
          queue.setShuffle(mode, force: true);
          expect(queue.index, 0);
          expect(queue.upcoming.first, next);
          expect(queue.upcoming.last, last);
          expect(queue.upcoming.toSet(), {1, 2, 3, 4, 5, next, last});
        }

        queue.setShuffle(PlaybackShuffleMode.off);
        expect(queue.upcoming, [next, 1, 2, 3, 4, 5, last]);
      });
    }

    test('a fresh shuffle from the start forgets the queued songs', () {
      final queue = _queueOfSix();
      final next = queue.addExtra();
      final last = queue.addExtra();
      queue.queue([next], playNext: true);
      queue.queue([last], playNext: false);

      queue.setShuffle(
        PlaybackShuffleMode.songs,
        keepCurrent: false,
        force: true,
      );
      queue.index = queue.first!;
      expect(_playOrder(queue).toSet(), {0, 1, 2, 3, 4, 5, next, last});

      queue
        ..index = 0
        ..setShuffle(PlaybackShuffleMode.off);
      expect(queue.upcoming, [1, 2, 3, 4, 5, next, last]);
    });
  });
}
