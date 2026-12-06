// Sprite art tests: every catalog sprite and every boss
// renders at battle size in every animation state without
// error, locked silhouettes render, and the animation state
// API covers idle, attack, hurt, faint and victory.

import 'package:cobus_math_tutor/battle/bosses.dart';
import 'package:cobus_math_tutor/sprites/catalog.dart';
import 'package:cobus_math_tutor/sprites/sprite_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('animation states cover the full set', () {
    expect(
      SpriteAnimState.values,
      containsAll(<SpriteAnimState>[
        SpriteAnimState.idle,
        SpriteAnimState.attack,
        SpriteAnimState.hurt,
        SpriteAnimState.faint,
        SpriteAnimState.victory,
      ]),
    );
    expect(SpriteAnimState.values.length, 5);
  });

  testWidgets('every sprite renders in every state at battle size',
      (tester) async {
    for (final sprite in spriteCatalog) {
      for (final state in SpriteAnimState.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SpriteView(
                  sprite: sprite,
                  size: 120,
                  animated: true,
                  animState: state,
                  animToken: 1,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: '${sprite.id} in $state',
        );
      }
    }
  });

  testWidgets('every boss renders in every state at battle size',
      (tester) async {
    for (final boss in bossSprites) {
      for (final state in SpriteAnimState.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SpriteView(
                  sprite: boss,
                  size: 120,
                  animated: true,
                  animState: state,
                  animToken: 1,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: '${boss.id} in $state',
        );
      }
    }
  });

  testWidgets('locked silhouettes render for every sprite',
      (tester) async {
    for (final sprite in spriteCatalog) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SpriteView(sprite: sprite, size: 120, locked: true),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: sprite.id);
    }
  });

  testWidgets('one shot states settle without error', (tester) async {
    final sprite = spriteCatalog.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SpriteView(
              sprite: sprite,
              size: 120,
              animated: true,
              animState: SpriteAnimState.faint,
              animToken: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SpriteView(
              sprite: sprite,
              size: 120,
              animated: true,
              animState: SpriteAnimState.victory,
              animToken: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.takeException(), isNull);
  });
}
