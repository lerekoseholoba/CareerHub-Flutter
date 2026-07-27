// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds which job filter chip is currently selected ("All", "FullTime",
/// "PartTime", etc.), backed by SharedPreferences so the choice survives
/// an app restart.

@ProviderFor(FilterNotifier)
final filterProvider = FilterNotifierProvider._();

/// Holds which job filter chip is currently selected ("All", "FullTime",
/// "PartTime", etc.), backed by SharedPreferences so the choice survives
/// an app restart.
final class FilterNotifierProvider
    extends $NotifierProvider<FilterNotifier, String> {
  /// Holds which job filter chip is currently selected ("All", "FullTime",
  /// "PartTime", etc.), backed by SharedPreferences so the choice survives
  /// an app restart.
  FilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filterNotifierHash();

  @$internal
  @override
  FilterNotifier create() => FilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$filterNotifierHash() => r'10ea3572bbcf7f64721f1ca26c342e90b2db2dbb';

/// Holds which job filter chip is currently selected ("All", "FullTime",
/// "PartTime", etc.), backed by SharedPreferences so the choice survives
/// an app restart.

abstract class _$FilterNotifier extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
