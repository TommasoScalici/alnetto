import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_icons/simple_icons.dart';

void main() {
  group('AppCategoryIcons', () {
    test('resolves standard icon keys to expected Material 3 icons', () {
      expect(AppCategoryIcons.resolve('home'), Icons.home_rounded);
      expect(AppCategoryIcons.resolve('subscriptions'), Icons.subscriptions_rounded);
      expect(AppCategoryIcons.resolve('directions_car'), Icons.directions_car_rounded);
      expect(AppCategoryIcons.resolve('bolt'), Icons.bolt_rounded);
      expect(AppCategoryIcons.resolve('account_balance'), Icons.account_balance_rounded);
      expect(AppCategoryIcons.resolve('fitness_center'), Icons.fitness_center_rounded);
      expect(AppCategoryIcons.resolve('health_and_safety'), Icons.health_and_safety_rounded);
      expect(AppCategoryIcons.resolve('apartment'), Icons.apartment_rounded);
      expect(AppCategoryIcons.resolve('smartphone'), Icons.smartphone_rounded);
      expect(AppCategoryIcons.resolve('tv'), Icons.tv_rounded);
      expect(AppCategoryIcons.resolve('shopping_bag'), Icons.shopping_bag_rounded);
      expect(AppCategoryIcons.resolve('restaurant'), Icons.restaurant_rounded);
      expect(AppCategoryIcons.resolve('play_circle'), Icons.play_circle_outline_rounded);
      expect(AppCategoryIcons.resolve('star'), Icons.star_rounded);
      expect(AppCategoryIcons.resolve('water_drop'), Icons.water_drop_rounded);
      expect(AppCategoryIcons.resolve('solar_power'), Icons.solar_power_rounded);
      expect(AppCategoryIcons.resolve('router'), Icons.router_rounded);
      expect(AppCategoryIcons.resolve('category'), Icons.category_rounded);
    });

    test('resolves brand icon keys to expected FontAwesome glyphs', () {
      expect(AppCategoryIcons.resolve('spotify'), FontAwesomeIcons.spotify.data);
      expect(AppCategoryIcons.resolve('brand_spotify'), FontAwesomeIcons.spotify.data);
      expect(AppCategoryIcons.resolve('amazon'), FontAwesomeIcons.amazon.data);
      expect(AppCategoryIcons.resolve('apple'), FontAwesomeIcons.apple.data);
      expect(AppCategoryIcons.resolve('google'), FontAwesomeIcons.google.data);
      expect(AppCategoryIcons.resolve('paypal'), FontAwesomeIcons.paypal.data);
      expect(AppCategoryIcons.resolve('playstation'), FontAwesomeIcons.playstation.data);
      expect(AppCategoryIcons.resolve('xbox'), FontAwesomeIcons.xbox.data);
      expect(AppCategoryIcons.resolve('steam'), FontAwesomeIcons.steam.data);
      expect(AppCategoryIcons.resolve('youtube'), FontAwesomeIcons.youtube.data);
      expect(AppCategoryIcons.resolve('github'), FontAwesomeIcons.github.data);
      expect(AppCategoryIcons.resolve('strava'), FontAwesomeIcons.strava.data);
      expect(AppCategoryIcons.resolve('app_store'), FontAwesomeIcons.appStore.data);
      expect(AppCategoryIcons.resolve('google_play'), FontAwesomeIcons.googlePlay.data);
    });

    test('resolves SimpleIcons brand keys and separates category vs expense catalogs', () {
      expect(AppCategoryIcons.resolve('netflix'), SimpleIcons.netflix);
      expect(AppCategoryIcons.resolve('dazn'), SimpleIcons.dazn);
      expect(AppCategoryIcons.resolve('klarna'), SimpleIcons.klarna);
      expect(AppCategoryIcons.resolve('vodafone'), SimpleIcons.vodafone);
      expect(AppCategoryIcons.resolve('anthropic'), SimpleIcons.anthropic);
      expect(AppCategoryIcons.resolve('figma'), SimpleIcons.figma);
      expect(AppCategoryIcons.resolve('one_password'), SimpleIcons.n1password);

      expect(
        AppCategoryIcons.categoryBrandKeys,
        everyElement(isIn(AppCategoryIcons.expenseBrandKeys)),
      );
      expect(AppCategoryIcons.categoryBrandKeys, containsAll(['amazon', 'paypal', 'klarna']));
      expect(
        AppCategoryIcons.categoryBrandKeys,
        isNot(anyElement(isIn(['spotify', 'netflix', 'twitch', 'discord', 'strava']))),
      );
    });

    test('resolves semantic domain fallbacks for unmapped brand/category keywords', () {
      expect(AppCategoryIcons.resolve('disney_plus'), Icons.tv_rounded);
      expect(AppCategoryIcons.resolve('telepass'), Icons.directions_car_rounded);
      expect(AppCategoryIcons.resolve('enel_energia'), Icons.bolt_rounded);
      expect(AppCategoryIcons.resolve('iliad_mobile'), Icons.smartphone_rounded);
      expect(AppCategoryIcons.resolve('fibra_casa'), Icons.wifi_rounded);
      expect(AppCategoryIcons.resolve('mutuo_intesasanpaolo'), Icons.account_balance_rounded);
      expect(AppCategoryIcons.resolve('palestra_fitness'), Icons.fitness_center_rounded);
    });

    test('isBrand correctly classifies brand vs generic icons', () {
      expect(AppCategoryIcons.isBrand('spotify'), isTrue);
      expect(AppCategoryIcons.isBrand('brand_amazon'), isTrue);
      expect(AppCategoryIcons.isBrand('home'), isFalse);
      expect(AppCategoryIcons.isBrand('bolt'), isFalse);
      expect(AppCategoryIcons.isBrand(null), isFalse);
    });

    test('resolves synonyms and Italian aliases safely', () {
      expect(AppCategoryIcons.resolve('casa'), Icons.home_rounded);
      expect(AppCategoryIcons.resolve('abbonamenti'), Icons.subscriptions_rounded);
      expect(AppCategoryIcons.resolve('auto'), Icons.directions_car_rounded);
      expect(AppCategoryIcons.resolve('trasporti'), Icons.directions_car_rounded);
      expect(AppCategoryIcons.resolve('car'), Icons.directions_car_rounded);
      expect(AppCategoryIcons.resolve('utenze'), Icons.bolt_rounded);
      expect(AppCategoryIcons.resolve('mutuo'), Icons.account_balance_rounded);
      expect(AppCategoryIcons.resolve('banca'), Icons.account_balance_rounded);
      expect(AppCategoryIcons.resolve('finanziamenti'), Icons.account_balance_rounded);
      expect(AppCategoryIcons.resolve('condominio'), Icons.apartment_rounded);
      expect(AppCategoryIcons.resolve('assicurazione'), Icons.health_and_safety_rounded);
      expect(AppCategoryIcons.resolve('telefonia'), Icons.smartphone_rounded);
      expect(AppCategoryIcons.resolve('palestra'), Icons.fitness_center_rounded);
      expect(AppCategoryIcons.resolve('salute'), Icons.health_and_safety_rounded);
      expect(AppCategoryIcons.resolve('spesa'), Icons.shopping_bag_rounded);
      expect(AppCategoryIcons.resolve('cart'), Icons.shopping_bag_rounded);
      expect(AppCategoryIcons.resolve('ristorante'), Icons.restaurant_rounded);
      expect(AppCategoryIcons.resolve('food'), Icons.restaurant_rounded);
    });

    test('handles case differences and leading/trailing whitespace', () {
      expect(AppCategoryIcons.resolve('  HOME  '), Icons.home_rounded);
      expect(AppCategoryIcons.resolve('Subscriptions'), Icons.subscriptions_rounded);
      expect(AppCategoryIcons.resolve('\tbolt\n'), Icons.bolt_rounded);
    });

    test('falls back safely to defaultIcon on null, empty, or unmapped keys', () {
      expect(AppCategoryIcons.resolve(null), AppCategoryIcons.defaultIcon);
      expect(AppCategoryIcons.resolve(''), AppCategoryIcons.defaultIcon);
      expect(AppCategoryIcons.resolve('   '), AppCategoryIcons.defaultIcon);
      expect(AppCategoryIcons.resolve('unknown_custom_key'), AppCategoryIcons.defaultIcon);
    });

    test('isSupported reports correct recognition status', () {
      expect(AppCategoryIcons.isSupported('home'), isTrue);
      expect(AppCategoryIcons.isSupported('HOME'), isTrue);
      expect(AppCategoryIcons.isSupported('unknown'), isFalse);
      expect(AppCategoryIcons.isSupported(null), isFalse);
    });

    test('resolves previously shadowed keys (shield, cinema, musica) and gamepad distinctly', () {
      expect(AppCategoryIcons.resolve('shield'), Icons.shield_rounded);
      expect(AppCategoryIcons.resolve('shield'), isNot(Icons.health_and_safety_rounded));
      expect(AppCategoryIcons.resolve('cinema'), Icons.movie_rounded);
      expect(AppCategoryIcons.resolve('cinema'), isNot(Icons.tv_rounded));
      expect(AppCategoryIcons.resolve('musica'), Icons.music_note_rounded);
      expect(AppCategoryIcons.resolve('musica'), isNot(Icons.play_circle_outline_rounded));
      expect(AppCategoryIcons.resolve('gamepad'), Icons.sports_esports_rounded);
    });

    test('canonicalKey maps canonical keys, legacy aliases, and unknowns into supportedKeys', () {
      expect(AppCategoryIcons.canonicalKey('car'), 'directions_car');
      expect(AppCategoryIcons.canonicalKey('gamepad'), 'sports_esports');
      expect(AppCategoryIcons.canonicalKey('netflix'), 'netflix');
      expect(AppCategoryIcons.canonicalKey('bolletta'), 'bolt');
      expect(AppCategoryIcons.canonicalKey('brand_spotify'), 'spotify');
      expect(AppCategoryIcons.canonicalKey('instagram'), 'instagram');
      expect(AppCategoryIcons.canonicalKey('shield'), 'shield');
      expect(AppCategoryIcons.canonicalKey('cinema'), 'movie');
      expect(AppCategoryIcons.canonicalKey('musica'), 'music_note');
      expect(AppCategoryIcons.canonicalKey(null), AppCategoryIcons.defaultKey);
      expect(AppCategoryIcons.canonicalKey(''), AppCategoryIcons.defaultKey);
      expect(AppCategoryIcons.canonicalKey('unknown_custom_key'), AppCategoryIcons.defaultKey);

      for (final key in AppCategoryIcons.supportedKeys) {
        expect(AppCategoryIcons.canonicalKey(key), key);
        if (key != AppCategoryIcons.defaultKey) {
          expect(
            AppCategoryIcons.resolve(key),
            isNot(AppCategoryIcons.defaultIcon),
            reason: 'Canonical icon key "$key" must resolve to a dedicated icon',
          );
        }
      }
    });
  });

  group('AppCategoryColors', () {
    test('resolves all canonical tonal colors under Light mode', () {
      const brightness = Brightness.light;
      const expectedKeys = ['emerald', 'indigo', 'amber', 'cyan', 'blue', 'rose', 'purple', 'teal'];

      for (final key in expectedKeys) {
        final pair = AppCategoryColors.resolve(key, brightness: brightness);
        expect(pair.foreground, isNotNull);
        expect(pair.container, isNotNull);
        expect(pair.foreground, isNot(equals(pair.container)));
      }
    });

    test('resolves all canonical tonal colors under Dark mode', () {
      const brightness = Brightness.dark;
      const expectedKeys = ['emerald', 'indigo', 'amber', 'cyan', 'blue', 'rose', 'purple', 'teal'];

      for (final key in expectedKeys) {
        final pair = AppCategoryColors.resolve(key, brightness: brightness);
        expect(pair.foreground, isNotNull);
        expect(pair.container, isNotNull);
        expect(pair.foreground, isNot(equals(pair.container)));
      }
    });

    test('resolves color aliases (green, orange, red, primary)', () {
      const brightness = Brightness.light;
      expect(
        AppCategoryColors.resolve('green', brightness: brightness),
        equals(AppCategoryColors.resolve('emerald', brightness: brightness)),
      );
      expect(
        AppCategoryColors.resolve('orange', brightness: brightness),
        equals(AppCategoryColors.resolve('amber', brightness: brightness)),
      );
      expect(
        AppCategoryColors.resolve('red', brightness: brightness),
        equals(AppCategoryColors.resolve('rose', brightness: brightness)),
      );
      expect(
        AppCategoryColors.resolve('pink', brightness: brightness),
        equals(AppCategoryColors.resolve('rose', brightness: brightness)),
      );
      expect(
        AppCategoryColors.resolve('primary', brightness: brightness),
        equals(AppCategoryColors.resolve('blue', brightness: brightness)),
      );
      expect(
        AppCategoryColors.resolve('sky', brightness: brightness),
        equals(AppCategoryColors.resolve('cyan', brightness: brightness)),
      );
    });

    test('canonicalKey normalizes aliases and unknown keys into supportedKeys', () {
      expect(AppCategoryColors.canonicalKey('green'), 'emerald');
      expect(AppCategoryColors.canonicalKey('orange'), 'amber');
      expect(AppCategoryColors.canonicalKey('red'), 'rose');
      expect(AppCategoryColors.canonicalKey('pink'), 'rose');
      expect(AppCategoryColors.canonicalKey('sky'), 'cyan');
      expect(AppCategoryColors.canonicalKey('primary'), 'blue');
      expect(AppCategoryColors.canonicalKey(null), AppCategoryColors.defaultKey);
      expect(AppCategoryColors.canonicalKey('unknown'), AppCategoryColors.defaultKey);

      for (final key in AppCategoryColors.supportedKeys) {
        expect(AppCategoryColors.canonicalKey(key), key);
      }
    });

    test('falls back safely to secondary neutral tone for unmapped or null keys', () {
      final pairNull = AppCategoryColors.resolve(null, brightness: Brightness.light);
      final pairUnknown = AppCategoryColors.resolve('unknown', brightness: Brightness.light);

      expect(pairNull, equals(pairUnknown));
      expect(pairNull.foreground, isNotNull);
      expect(pairNull.container, isNotNull);
    });

    test('resolves directly from AppSemanticColors extension', () {
      const semantic = AppSemanticColors.light;
      final pair = AppCategoryColors.fromSemanticColors(semantic, 'emerald');

      expect(pair.foreground, semantic.category(CategoryColorTone.emerald).foreground);
      expect(pair.container, semantic.category(CategoryColorTone.emerald).container);
    });

    test('toneFor maps canonical keys and aliases exhaustively', () {
      expect(AppCategoryColors.toneFor('emerald'), CategoryColorTone.emerald);
      expect(AppCategoryColors.toneFor('sky'), CategoryColorTone.cyan);
      expect(AppCategoryColors.toneFor('red'), CategoryColorTone.rose);
      expect(AppCategoryColors.toneFor('unknown'), CategoryColorTone.slate);
    });

    test('CategoryColorPair implements value equality, hashCode, toString, and toRecord', () {
      const pair1 = CategoryColorPair(foreground: Colors.green, container: Colors.lightGreen);
      const pair2 = CategoryColorPair(foreground: Colors.green, container: Colors.lightGreen);
      const pair3 = CategoryColorPair(foreground: Colors.red, container: Colors.pink);

      expect(pair1, equals(pair2));
      expect(pair1.hashCode, equals(pair2.hashCode));
      expect(pair1, isNot(equals(pair3)));
      expect(pair1.toString(), contains('CategoryColorPair'));

      final (:foreground, :container) = pair1.toRecord();
      expect(foreground, Colors.green);
      expect(container, Colors.lightGreen);
    });
  });

  group('AppCategoryVisuals & BuildContext extensions', () {
    test('resolves complete CategoryVisual statically', () {
      final visual = AppCategoryVisuals.resolve(
        iconKey: 'home',
        colorKey: 'emerald',
        brightness: Brightness.light,
      );

      expect(visual.icon, Icons.home_rounded);
      expect(visual.colors, AppCategoryColors.resolve('emerald', brightness: Brightness.light));
      expect(visual.toString(), contains('CategoryVisual'));
    });

    test('automatically enforces official brand colors for brand icons', () {
      final spotifyLight = AppCategoryVisuals.resolve(
        iconKey: 'spotify',
        colorKey: 'rose',
        brightness: Brightness.light,
      );
      expect(
        spotifyLight.colors,
        equals(AppBrandColors.resolveForIcon('spotify', brightness: Brightness.light)),
      );
      expect(
        spotifyLight.colors,
        isNot(equals(AppCategoryColors.resolve('rose', brightness: Brightness.light))),
      );

      final appleDark = AppCategoryVisuals.resolve(
        iconKey: 'apple',
        colorKey: 'blue',
        brightness: Brightness.dark,
      );
      expect(
        appleDark.colors,
        equals(AppBrandColors.resolveForIcon('apple', brightness: Brightness.dark)),
      );
    });

    testWidgets('resolves CategoryVisual via BuildContext and extensions', (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final visual = capturedContext.categoryVisual(iconKey: 'home', colorKey: 'emerald');
      final colors = capturedContext.categoryColors('emerald');
      final icon = capturedContext.categoryIcon('home');

      expect(visual.icon, Icons.home_rounded);
      expect(
        visual.colors.foreground,
        AppSemanticColors.light.category(CategoryColorTone.emerald).foreground,
      );
      expect(
        visual.colors.container,
        AppSemanticColors.light.category(CategoryColorTone.emerald).container,
      );
      expect(colors, visual.colors);
      expect(icon, visual.icon);
    });
  });
}
