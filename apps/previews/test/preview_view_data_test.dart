import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_previews/embedding/preview_view_data.dart';

void main() {
  test('view data normalizes and validates a JSON-shaped payload', () {
    final data = PreviewViewData.fromInitialData(<Object?, Object?>{
      'version': 1,
      'instanceId': 'button-one',
      'previewId': 'button',
      'style': 'lumen',
      'brightness': 'dark',
      'options': <Object?, Object?>{'label': 'Save'},
    });

    expect(data.configuration.previewId, 'button');
    expect(data.configuration.options['label'], 'Save');
  });

  test('view data rejects non-string map keys', () {
    expect(
      () => PreviewViewData.fromInitialData(<Object?, Object?>{
        'version': 1,
        'instanceId': 'button-one',
        'previewId': 'button',
        'style': 'lumen',
        'brightness': 'dark',
        'options': <Object?, Object?>{1: 'invalid'},
      }),
      throwsFormatException,
    );
  });
}
