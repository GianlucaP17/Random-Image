import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:randomimage/app/di/providers.dart';
import 'package:randomimage/core/errors/failure.dart';
import 'package:randomimage/core/result/result.dart';
import 'package:randomimage/features/random_image/domain/entities/image_url.dart';
import 'package:randomimage/features/random_image/domain/repositories/image_repository.dart';
import 'package:randomimage/features/random_image/domain/services/color_extractor.dart';
import 'package:randomimage/features/random_image/presentation/state/random_image_controller.dart';

class _FakeRepo implements ImageRepository {
  Result<ImageUrl> result;
  _FakeRepo(this.result);
  @override
  Future<Result<ImageUrl>> getRandomImage() async => result;
}

class _FakeExtractor implements ColorExtractor {
  final Color color;
  _FakeExtractor(this.color);
  @override
  Future<Color> dominantColor(Uri imageUrl) async => color;
}

void main() {
  test(
    'build → success produces ImageViewModel with extracted color',
    () async {
      final container = ProviderContainer(
        overrides: [
          imageRepositoryProvider.overrideWithValue(
            _FakeRepo(Result.ok(ImageUrl(Uri.parse('https://x/img.jpg')))),
          ),
          colorExtractorProvider.overrideWithValue(
            _FakeExtractor(const Color(0xFF00FF00)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final vm = await container.read(randomImageControllerProvider.future);
      expect(vm, isNotNull);
      expect(vm!.url.toString(), 'https://x/img.jpg');
      expect(vm.bgColor.value, 0xFF00FF00);
    },
  );

  test('build → error bubbles to AsyncError', () async {
    final container = ProviderContainer(
      overrides: [
        imageRepositoryProvider.overrideWithValue(
          _FakeRepo(Result.err(UnknownFailure(message: 'boom'))),
        ),
        colorExtractorProvider.overrideWithValue(
          _FakeExtractor(const Color(0xFFFFFFFF)),
        ),
      ],
    );
    addTearDown(container.dispose);

    // Initially provider is loading
    final initial = container.read(randomImageControllerProvider);
    expect(initial.isLoading, true);

    // The future completes with an error (controller throws in _load())
    await expectLater(
      container.read(randomImageControllerProvider.future),
      throwsA(isA<Exception>()),
    );

    // After completion, the provider holds AsyncError
    expect(container.read(randomImageControllerProvider).hasError, true);
  });

  test('refresh sets loading then success', () async {
    final repo = _FakeRepo(Result.ok(ImageUrl(Uri.parse('https://x/img.jpg'))));
    final container = ProviderContainer(
      overrides: [
        imageRepositoryProvider.overrideWithValue(repo),
        colorExtractorProvider.overrideWithValue(
          _FakeExtractor(const Color(0xFF123456)),
        ),
      ],
    );
    addTearDown(container.dispose);

    // prime state
    await container.read(randomImageControllerProvider.future);

    final notifier = container.read(randomImageControllerProvider.notifier);
    final states = <AsyncValue<ImageViewModel?>>[];
    final sub = container.listen(randomImageControllerProvider, (prev, next) {
      states.add(next);
    });
    addTearDown(sub.close);

    await notifier.refresh();

    expect(states.any((s) => s.isLoading), true);
    expect(container.read(randomImageControllerProvider).hasValue, true);
  });
}
