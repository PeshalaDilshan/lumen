import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_previews/registry/preview_configuration.dart';

void main() {
  test('configuration parses the versioned theme and options', () {
    final configuration = PreviewConfiguration.fromJson({
      'version': 1,
      'instanceId': 'home-button',
      'previewId': 'button',
      'style': 'aurora',
      'brightness': 'dark',
      'options': <String, Object?>{'label': 'Run'},
    });

    expect(configuration.instanceId, 'home-button');
    expect(configuration.style.name, 'aurora');
    expect(configuration.brightness.name, 'dark');
    expect(configuration.options['label'], 'Run');
  });

  test('configuration rejects missing fields and unsupported versions', () {
    expect(() => PreviewConfiguration.fromJson({}), throwsFormatException);
    expect(
      () => PreviewConfiguration.fromJson({
        'version': 2,
        'instanceId': 'one',
        'previewId': 'button',
        'style': 'lumen',
        'brightness': 'dark',
        'options': <String, Object?>{},
      }),
      throwsFormatException,
    );
  });

  test('configuration rejects non-finite numbers in JSON-safe options', () {
    expect(
      () => PreviewConfiguration.fromJson({
        'version': 1,
        'instanceId': 'home-button',
        'previewId': 'button',
        'style': 'lumen',
        'brightness': 'light',
        'options': <String, Object?>{'opacity': double.nan},
      }),
      throwsFormatException,
    );
  });
}
