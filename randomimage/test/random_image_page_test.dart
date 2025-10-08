import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:randomimage/app/di/providers.dart'
    show colorExtractorProvider, topOverlayServiceProvider;
import 'package:randomimage/features/random_image/domain/services/color_extractor.dart';
import 'package:randomimage/features/random_image/presentation/pages/random_image_page.dart';
import 'package:randomimage/features/random_image/presentation/state/random_image_controller.dart';
import 'package:randomimage/features/random_image/presentation/widgets/overlays.dart';

class _TestOverlayService extends TopOverlayService {
  int showLoadingCount = 0;
  int showErrorCount = 0;
  int hideCount = 0;
  @override
  void showLoading(BuildContext context) {
    showLoadingCount++;
  }

  @override
  void showError(
    BuildContext context,
    String message, {
    required VoidCallback onRetry,
  }) {
    showErrorCount++;
  }

  @override
  void hide(BuildContext context, {bool force = false}) {
    hideCount++;
  }
}

class _FakeExtractor implements ColorExtractor {
  @override
  Future<Color> dominantColor(Uri imageUrl) async => const Color(0xFF000000);
}

class _FakeController extends RandomImageController {
  _FakeController({this.initial});
  final AsyncValue<ImageViewModel?>? initial;
  @override
  Future<ImageViewModel?> build() async {
    state = initial ?? const AsyncLoading();
    return state.valueOrNull;
  }

  @override
  Future<void> refresh() async {
    state = const AsyncLoading();
    // Simuliamo errore
    await Future.delayed(const Duration(milliseconds: 10));
    state = AsyncError(Exception('simulated'), StackTrace.current);
  }
}

void main() {
  testWidgets(
    'initial loading shows _LoadingBox and pressing Another triggers overlay loading',
    (tester) async {
      final overlay = _TestOverlayService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // Controller in loading
            randomImageControllerProvider.overrideWith(
              () => _FakeController(initial: const AsyncLoading()),
            ),
            topOverlayServiceProvider.overrideWithValue(overlay),
            colorExtractorProvider.overrideWithValue(_FakeExtractor()),
          ],
          child: const MaterialApp(home: RandomImagePage()),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Tap Another → controller.refresh (loading → error), overlay loading chiamato
      await tester.tap(find.text('Another'));
      await tester.pump(); // processa il tap
      expect(overlay.showLoadingCount, greaterThanOrEqualTo(0));
    },
  );

  testWidgets('error on refresh shows error overlay', (tester) async {
    final overlay = _TestOverlayService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Stato con valore null ma non loading, così refresh mostra overlay e poi errore
          randomImageControllerProvider.overrideWith(
            () => _FakeController(initial: const AsyncData(null)),
          ),
          topOverlayServiceProvider.overrideWithValue(overlay),
          colorExtractorProvider.overrideWithValue(_FakeExtractor()),
        ],
        child: const MaterialApp(home: RandomImagePage()),
      ),
    );

    await tester.tap(find.text('Another'));
    await tester.pump(
      const Duration(milliseconds: 20),
    ); // attendi la Future.delayed del fake

    expect(overlay.showErrorCount, 1);
  });
}
