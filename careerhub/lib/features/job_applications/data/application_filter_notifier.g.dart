// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_filter_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ApplicationFilterNotifier)
final applicationFilterProvider = ApplicationFilterNotifierProvider._();

final class ApplicationFilterNotifierProvider
    extends $NotifierProvider<ApplicationFilterNotifier, ApplicationStatus?> {
  ApplicationFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'applicationFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$applicationFilterNotifierHash();

  @$internal
  @override
  ApplicationFilterNotifier create() => ApplicationFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApplicationStatus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApplicationStatus?>(value),
    );
  }
}

String _$applicationFilterNotifierHash() =>
    r'10eac159fab4a58dd86aed7c2e35345e89707955';

abstract class _$ApplicationFilterNotifier
    extends $Notifier<ApplicationStatus?> {
  ApplicationStatus? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ApplicationStatus?, ApplicationStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ApplicationStatus?, ApplicationStatus?>,
              ApplicationStatus?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
