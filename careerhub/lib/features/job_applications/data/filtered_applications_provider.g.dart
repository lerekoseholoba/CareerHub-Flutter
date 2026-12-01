// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filtered_applications_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(filteredApplications)
final filteredApplicationsProvider = FilteredApplicationsProvider._();

final class FilteredApplicationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Application>>,
          AsyncValue<List<Application>>,
          AsyncValue<List<Application>>
        >
    with $Provider<AsyncValue<List<Application>>> {
  FilteredApplicationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredApplicationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredApplicationsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Application>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Application>> create(Ref ref) {
    return filteredApplications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Application>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Application>>>(
        value,
      ),
    );
  }
}

String _$filteredApplicationsHash() =>
    r'dce2789f8df5d404d145ee9b6e7786ffdbd2a4b2';
