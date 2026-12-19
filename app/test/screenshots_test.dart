import 'package:flutter_test/flutter_test.dart';

import '../tool/screenshots/campaign.dart';
import '../tool/screenshots/demo.dart';

void main() {
  Campaign parse(List<String> arguments) => Campaign(Campaign.parser.parse(arguments));

  test('Every scene can still be prepared from the current question bank', () {
    final Demo demo = Demo();
    for (final Scene scene in Scene.values) {
      expect(() => demo.page(scene), returnsNormally, reason: scene.id);
    }
    expect(demo.answers, hasLength(demo.questions.length));
    for (int i = 0; i < demo.questions.length; i++) {
      expect(demo.questions[i].verify(demo.answers[i].object), demo.answers[i].isCorrect, reason: 'Question ${i + 1}');
    }
  });

  test('Every screenshot has a unique source and poster for each theme and device', () {
    final Campaign campaign = parse([]);
    expect(campaign.shots, hasLength(Device.values.length * Scene.values.length * 2));
    expect(campaign.shots.map((shot) => shot.source).toSet(), hasLength(campaign.shots.length));
    expect(campaign.shots.map((shot) => shot.poster).toSet(), hasLength(campaign.shots.length));
    expect(campaign.play, isTrue);
    expect(campaign.capture, isTrue);
    expect(campaign.compose, isTrue);
  });

  test('Recomposition reuses the same source as a filtered capture', () {
    const selection = ['--format', 'iphone', '--theme', 'dark', '--scene', '02-figure'];
    final Campaign capture = parse([...selection, '--capture-only']);
    final Campaign compose = parse([...selection, '--compose-only']);
    expect(capture.shots.single.source, 'sources/iphone/dark/02-figure.png');
    expect(compose.shots.single, capture.shots.single);
    expect(compose.shots.single.poster, 'store/iphone/dark/02-figure.png');
    expect(capture.compose, isFalse);
    expect(compose.capture, isFalse);
    expect(compose.play, isFalse);
  });

  test('A banner needs no device and unsupported selections fail explicitly', () {
    final Campaign play = parse(['--format', 'play']);
    expect(play.shots, isEmpty);
    expect(play.play, isTrue);
    for (final arguments in [
      ['--format', 'play', '--capture-only'],
      ['--format', 'play', '--theme', 'light'],
      ['--scene', 'missing'],
      ['--capture-only', '--compose-only'],
      ['--theme', 'dark', 'extra'],
    ]) {
      expect(() => parse(arguments), throwsFormatException);
    }
  });
}
