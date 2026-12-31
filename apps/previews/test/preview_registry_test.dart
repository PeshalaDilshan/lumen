import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_previews/registry/preview_configuration.dart';
import 'package:lumen_previews/registry/preview_registry.dart';

void main() {
  test('registry returns stable allowlisted definitions', () {
    expect(PreviewRegistry.lookup('button').id, 'button');
    expect(
      PreviewRegistry.lookup('button'),
      same(PreviewRegistry.lookup('button')),
    );
    expect(PreviewRegistry.lookup('missing').id, 'unknown');
  });

  test('configuration rejects unknown styles and unsafe options', () {
    expect(
      () => PreviewConfiguration.fromJson({
        'version': 1,
        'instanceId': 'one',
        'previewId': 'button',
        'style': 'not-a-style',
        'brightness': 'dark',
        'options': <String, Object?>{},
      }),
      throwsFormatException,
    );
    expect(
      () => PreviewConfiguration.fromJson({
        'version': 1,
        'instanceId': 'one',
        'previewId': 'button',
        'style': 'lumen',
        'brightness': 'dark',
        'options': <String, Object?>{'callback': DateTime.now()},
      }),
      throwsFormatException,
    );
  });
}
