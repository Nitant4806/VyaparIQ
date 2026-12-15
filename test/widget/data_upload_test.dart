import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/data/models/import_model.dart';
import 'package:vyapariq/presentation/admin/screens/data_upload_screen.dart';
import 'package:vyapariq/presentation/providers/admin_providers.dart';

class FakeDataUploadNotifier extends StateNotifier<AsyncValue<DataUploadState>>
    implements DataUploadStateNotifier {
  FakeDataUploadNotifier(super.initialState);

  @override
  void setPreview(final ImportPreviewModel? preview) {}

  @override
  dynamic noSuchMethod(final Invocation invocation) => null;
}

void main() {
  group('DataUploadScreen', () {
    testWidgets('shows file selection step initially', (final WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          dataUploadProvider.overrideWith(
            (final ref) => FakeDataUploadNotifier(AsyncValue.data(DataUploadState())),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DataUploadScreen(businessId: 'biz-1'),
          ),
        ),
      );

      expect(find.text('Upload Data'), findsOneWidget);
      expect(find.text('Select Data File'), findsOneWidget);
      expect(find.text('Drag & drop or click to select file'), findsOneWidget);
      expect(find.text('Select File'), findsOneWidget);
    });
  });
}
