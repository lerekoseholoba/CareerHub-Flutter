// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_dao_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(applicationDao)
final applicationDaoProvider = ApplicationDaoProvider._();

final class ApplicationDaoProvider
    extends $FunctionalProvider<ApplicationDao, ApplicationDao, ApplicationDao>
    with $Provider<ApplicationDao> {
  ApplicationDaoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'applicationDaoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$applicationDaoHash();

  @$internal
  @override
  $ProviderElement<ApplicationDao> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApplicationDao create(Ref ref) {
    return applicationDao(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApplicationDao value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApplicationDao>(value),
    );
  }
}

String _$applicationDaoHash() => r'2402d3e58be5677143576525caa4e77408d98a43';
