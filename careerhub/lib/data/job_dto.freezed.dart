// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JobDto {
  String get id;
  String get companyId;
  String get title;
  String get description;
  String get company;
  String get location;
  DateTime get postedAt;
  String get employmentType;
  double get salaryMin;
  double get salaryMax;
  bool get isOpen;
  int get applicationCount;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $JobDtoCopyWith<JobDto> get copyWith =>
      _$JobDtoCopyWithImpl<JobDto>(this as JobDto, _$identity);

  /// Serializes this JobDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is JobDto &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.companyId, companyId) ||
                other.companyId == companyId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.company, company) || other.company == company) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.postedAt, postedAt) ||
                other.postedAt == postedAt) &&
            (identical(other.employmentType, employmentType) ||
                other.employmentType == employmentType) &&
            (identical(other.salaryMin, salaryMin) ||
                other.salaryMin == salaryMin) &&
            (identical(other.salaryMax, salaryMax) ||
                other.salaryMax == salaryMax) &&
            (identical(other.isOpen, isOpen) || other.isOpen == isOpen) &&
            (identical(other.applicationCount, applicationCount) ||
                other.applicationCount == applicationCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      companyId,
      title,
      description,
      company,
      location,
      postedAt,
      employmentType,
      salaryMin,
      salaryMax,
      isOpen,
      applicationCount);

  @override
  String toString() {
    return 'JobDto(id: $id, companyId: $companyId, title: $title, description: $description, company: $company, location: $location, postedAt: $postedAt, employmentType: $employmentType, salaryMin: $salaryMin, salaryMax: $salaryMax, isOpen: $isOpen, applicationCount: $applicationCount)';
  }
}

/// @nodoc
abstract mixin class $JobDtoCopyWith<$Res> {
  factory $JobDtoCopyWith(JobDto value, $Res Function(JobDto) _then) =
      _$JobDtoCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String companyId,
      String title,
      String description,
      String company,
      String location,
      DateTime postedAt,
      String employmentType,
      double salaryMin,
      double salaryMax,
      bool isOpen,
      int applicationCount});
}

/// @nodoc
class _$JobDtoCopyWithImpl<$Res> implements $JobDtoCopyWith<$Res> {
  _$JobDtoCopyWithImpl(this._self, this._then);

  final JobDto _self;
  final $Res Function(JobDto) _then;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? companyId = null,
    Object? title = null,
    Object? description = null,
    Object? company = null,
    Object? location = null,
    Object? postedAt = null,
    Object? employmentType = null,
    Object? salaryMin = null,
    Object? salaryMax = null,
    Object? isOpen = null,
    Object? applicationCount = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      companyId: null == companyId
          ? _self.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      company: null == company
          ? _self.company
          : company // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      postedAt: null == postedAt
          ? _self.postedAt
          : postedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      employmentType: null == employmentType
          ? _self.employmentType
          : employmentType // ignore: cast_nullable_to_non_nullable
              as String,
      salaryMin: null == salaryMin
          ? _self.salaryMin
          : salaryMin // ignore: cast_nullable_to_non_nullable
              as double,
      salaryMax: null == salaryMax
          ? _self.salaryMax
          : salaryMax // ignore: cast_nullable_to_non_nullable
              as double,
      isOpen: null == isOpen
          ? _self.isOpen
          : isOpen // ignore: cast_nullable_to_non_nullable
              as bool,
      applicationCount: null == applicationCount
          ? _self.applicationCount
          : applicationCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [JobDto].
extension JobDtoPatterns on JobDto {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_JobDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _JobDto() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_JobDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _JobDto():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_JobDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _JobDto() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String companyId,
            String title,
            String description,
            String company,
            String location,
            DateTime postedAt,
            String employmentType,
            double salaryMin,
            double salaryMax,
            bool isOpen,
            int applicationCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _JobDto() when $default != null:
        return $default(
            _that.id,
            _that.companyId,
            _that.title,
            _that.description,
            _that.company,
            _that.location,
            _that.postedAt,
            _that.employmentType,
            _that.salaryMin,
            _that.salaryMax,
            _that.isOpen,
            _that.applicationCount);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String companyId,
            String title,
            String description,
            String company,
            String location,
            DateTime postedAt,
            String employmentType,
            double salaryMin,
            double salaryMax,
            bool isOpen,
            int applicationCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _JobDto():
        return $default(
            _that.id,
            _that.companyId,
            _that.title,
            _that.description,
            _that.company,
            _that.location,
            _that.postedAt,
            _that.employmentType,
            _that.salaryMin,
            _that.salaryMax,
            _that.isOpen,
            _that.applicationCount);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String companyId,
            String title,
            String description,
            String company,
            String location,
            DateTime postedAt,
            String employmentType,
            double salaryMin,
            double salaryMax,
            bool isOpen,
            int applicationCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _JobDto() when $default != null:
        return $default(
            _that.id,
            _that.companyId,
            _that.title,
            _that.description,
            _that.company,
            _that.location,
            _that.postedAt,
            _that.employmentType,
            _that.salaryMin,
            _that.salaryMax,
            _that.isOpen,
            _that.applicationCount);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _JobDto implements JobDto {
  const _JobDto(
      {required this.id,
      required this.companyId,
      required this.title,
      required this.description,
      required this.company,
      required this.location,
      required this.postedAt,
      required this.employmentType,
      required this.salaryMin,
      required this.salaryMax,
      required this.isOpen,
      required this.applicationCount});
  factory _JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);

  @override
  final String id;
  @override
  final String companyId;
  @override
  final String title;
  @override
  final String description;
  @override
  final String company;
  @override
  final String location;
  @override
  final DateTime postedAt;
  @override
  final String employmentType;
  @override
  final double salaryMin;
  @override
  final double salaryMax;
  @override
  final bool isOpen;
  @override
  final int applicationCount;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$JobDtoCopyWith<_JobDto> get copyWith =>
      __$JobDtoCopyWithImpl<_JobDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$JobDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _JobDto &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.companyId, companyId) ||
                other.companyId == companyId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.company, company) || other.company == company) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.postedAt, postedAt) ||
                other.postedAt == postedAt) &&
            (identical(other.employmentType, employmentType) ||
                other.employmentType == employmentType) &&
            (identical(other.salaryMin, salaryMin) ||
                other.salaryMin == salaryMin) &&
            (identical(other.salaryMax, salaryMax) ||
                other.salaryMax == salaryMax) &&
            (identical(other.isOpen, isOpen) || other.isOpen == isOpen) &&
            (identical(other.applicationCount, applicationCount) ||
                other.applicationCount == applicationCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      companyId,
      title,
      description,
      company,
      location,
      postedAt,
      employmentType,
      salaryMin,
      salaryMax,
      isOpen,
      applicationCount);

  @override
  String toString() {
    return 'JobDto(id: $id, companyId: $companyId, title: $title, description: $description, company: $company, location: $location, postedAt: $postedAt, employmentType: $employmentType, salaryMin: $salaryMin, salaryMax: $salaryMax, isOpen: $isOpen, applicationCount: $applicationCount)';
  }
}

/// @nodoc
abstract mixin class _$JobDtoCopyWith<$Res> implements $JobDtoCopyWith<$Res> {
  factory _$JobDtoCopyWith(_JobDto value, $Res Function(_JobDto) _then) =
      __$JobDtoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String companyId,
      String title,
      String description,
      String company,
      String location,
      DateTime postedAt,
      String employmentType,
      double salaryMin,
      double salaryMax,
      bool isOpen,
      int applicationCount});
}

/// @nodoc
class __$JobDtoCopyWithImpl<$Res> implements _$JobDtoCopyWith<$Res> {
  __$JobDtoCopyWithImpl(this._self, this._then);

  final _JobDto _self;
  final $Res Function(_JobDto) _then;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? companyId = null,
    Object? title = null,
    Object? description = null,
    Object? company = null,
    Object? location = null,
    Object? postedAt = null,
    Object? employmentType = null,
    Object? salaryMin = null,
    Object? salaryMax = null,
    Object? isOpen = null,
    Object? applicationCount = null,
  }) {
    return _then(_JobDto(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      companyId: null == companyId
          ? _self.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      company: null == company
          ? _self.company
          : company // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      postedAt: null == postedAt
          ? _self.postedAt
          : postedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      employmentType: null == employmentType
          ? _self.employmentType
          : employmentType // ignore: cast_nullable_to_non_nullable
              as String,
      salaryMin: null == salaryMin
          ? _self.salaryMin
          : salaryMin // ignore: cast_nullable_to_non_nullable
              as double,
      salaryMax: null == salaryMax
          ? _self.salaryMax
          : salaryMax // ignore: cast_nullable_to_non_nullable
              as double,
      isOpen: null == isOpen
          ? _self.isOpen
          : isOpen // ignore: cast_nullable_to_non_nullable
              as bool,
      applicationCount: null == applicationCount
          ? _self.applicationCount
          : applicationCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
