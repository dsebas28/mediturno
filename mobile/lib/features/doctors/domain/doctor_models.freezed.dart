// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'doctor_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DoctorSummary {

 int get id; String get firstName; String get lastName; String? get photoUrl; int get consultationMinutes; List<SpecialtyRef> get specialties;
/// Create a copy of DoctorSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorSummaryCopyWith<DoctorSummary> get copyWith => _$DoctorSummaryCopyWithImpl<DoctorSummary>(this as DoctorSummary, _$identity);

  /// Serializes this DoctorSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.consultationMinutes, _this.consultationMinutes) || other.consultationMinutes == _this.consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _this.specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorSummary;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.photoUrl,_this.consultationMinutes,const DeepCollectionEquality().hash(_this.specialties));
}

@override
String toString() {
  final _this = this as DoctorSummary;
  return 'DoctorSummary(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, photoUrl: ${_this.photoUrl}, consultationMinutes: ${_this.consultationMinutes}, specialties: ${_this.specialties})';
}


}

/// @nodoc
abstract mixin class $DoctorSummaryCopyWith<$Res>  {
  factory $DoctorSummaryCopyWith(DoctorSummary value, $Res Function(DoctorSummary) _then) = _$DoctorSummaryCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties
});




}
/// @nodoc
class _$DoctorSummaryCopyWithImpl<$Res>
    implements $DoctorSummaryCopyWith<$Res> {
  _$DoctorSummaryCopyWithImpl(this._self, this._then);

  final DoctorSummary _self;
  final $Res Function(DoctorSummary) _then;

/// Create a copy of DoctorSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,}) {
  return _then(DoctorSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorSummary].
extension DoctorSummaryPatterns on DoctorSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorSummary() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorSummary value)  $default,){
final _that = this;
switch (_that) {
case _DoctorSummary():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorSummary() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorSummary() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)  $default,) {final _that = this;
switch (_that) {
case _DoctorSummary():
return $default(_that.id,_that.firstName,_that.lastName,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)?  $default,) {final _that = this;
switch (_that) {
case _DoctorSummary() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorSummary extends DoctorSummary {
  const _DoctorSummary({required this.id, required this.firstName, required this.lastName, this.photoUrl, this.consultationMinutes = 30,  List<SpecialtyRef> specialties = const []}): _specialties = specialties,super._();
  factory _DoctorSummary.fromJson(Map<String, dynamic> json) => _$DoctorSummaryFromJson(json);

@override final  int id;
@override final  String firstName;
@override final  String lastName;
@override final  String? photoUrl;
@override@JsonKey() final  int consultationMinutes;
 final  List<SpecialtyRef> _specialties;
@override@JsonKey() List<SpecialtyRef> get specialties {
  if (_specialties is EqualUnmodifiableListView) return _specialties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_specialties);
}


/// Create a copy of DoctorSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorSummaryCopyWith<_DoctorSummary> get copyWith => __$DoctorSummaryCopyWithImpl<_DoctorSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.consultationMinutes, consultationMinutes) || other.consultationMinutes == consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,photoUrl,consultationMinutes,const DeepCollectionEquality().hash(_specialties));
}

@override
String toString() {
    return 'DoctorSummary(id: $id, firstName: $firstName, lastName: $lastName, photoUrl: $photoUrl, consultationMinutes: $consultationMinutes, specialties: $specialties)';
}


}

/// @nodoc
abstract mixin class _$DoctorSummaryCopyWith<$Res> implements $DoctorSummaryCopyWith<$Res> {
  factory _$DoctorSummaryCopyWith(_DoctorSummary value, $Res Function(_DoctorSummary) _then) = __$DoctorSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties
});




}
/// @nodoc
class __$DoctorSummaryCopyWithImpl<$Res>
    implements _$DoctorSummaryCopyWith<$Res> {
  __$DoctorSummaryCopyWithImpl(this._self, this._then);

  final _DoctorSummary _self;
  final $Res Function(_DoctorSummary) _then;

/// Create a copy of DoctorSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,}) {
  return _then(_DoctorSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self._specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}


}


/// @nodoc
mixin _$WeeklySlot {

 int get id; int get dayOfWeek; String get startTime; String get endTime; int get slotMinutes; String? get validFrom; String? get validTo;
/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklySlotCopyWith<WeeklySlot> get copyWith => _$WeeklySlotCopyWithImpl<WeeklySlot>(this as WeeklySlot, _$identity);

  /// Serializes this WeeklySlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeeklySlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklySlot&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.dayOfWeek, _this.dayOfWeek) || other.dayOfWeek == _this.dayOfWeek)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.slotMinutes, _this.slotMinutes) || other.slotMinutes == _this.slotMinutes)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom)&&(identical(other.validTo, _this.validTo) || other.validTo == _this.validTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeeklySlot;
  return Object.hash(runtimeType,_this.id,_this.dayOfWeek,_this.startTime,_this.endTime,_this.slotMinutes,_this.validFrom,_this.validTo);
}

@override
String toString() {
  final _this = this as WeeklySlot;
  return 'WeeklySlot(id: ${_this.id}, dayOfWeek: ${_this.dayOfWeek}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, slotMinutes: ${_this.slotMinutes}, validFrom: ${_this.validFrom}, validTo: ${_this.validTo})';
}


}

/// @nodoc
abstract mixin class $WeeklySlotCopyWith<$Res>  {
  factory $WeeklySlotCopyWith(WeeklySlot value, $Res Function(WeeklySlot) _then) = _$WeeklySlotCopyWithImpl;
@useResult
$Res call({
 int id, int dayOfWeek, String startTime, String endTime, int slotMinutes, String? validFrom, String? validTo
});




}
/// @nodoc
class _$WeeklySlotCopyWithImpl<$Res>
    implements $WeeklySlotCopyWith<$Res> {
  _$WeeklySlotCopyWithImpl(this._self, this._then);

  final WeeklySlot _self;
  final $Res Function(WeeklySlot) _then;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,Object? slotMinutes = null,Object? validFrom = freezed,Object? validTo = freezed,}) {
  return _then(WeeklySlot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,slotMinutes: null == slotMinutes ? _self.slotMinutes : slotMinutes // ignore: cast_nullable_to_non_nullable
as int,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as String?,validTo: freezed == validTo ? _self.validTo : validTo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeeklySlot].
extension WeeklySlotPatterns on WeeklySlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklySlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklySlot value)  $default,){
final _that = this;
switch (_that) {
case _WeeklySlot():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklySlot value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int dayOfWeek,  String startTime,  String endTime,  int slotMinutes,  String? validFrom,  String? validTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that.id,_that.dayOfWeek,_that.startTime,_that.endTime,_that.slotMinutes,_that.validFrom,_that.validTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int dayOfWeek,  String startTime,  String endTime,  int slotMinutes,  String? validFrom,  String? validTo)  $default,) {final _that = this;
switch (_that) {
case _WeeklySlot():
return $default(_that.id,_that.dayOfWeek,_that.startTime,_that.endTime,_that.slotMinutes,_that.validFrom,_that.validTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int dayOfWeek,  String startTime,  String endTime,  int slotMinutes,  String? validFrom,  String? validTo)?  $default,) {final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that.id,_that.dayOfWeek,_that.startTime,_that.endTime,_that.slotMinutes,_that.validFrom,_that.validTo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeeklySlot implements WeeklySlot {
  const _WeeklySlot({required this.id, required this.dayOfWeek, required this.startTime, required this.endTime, required this.slotMinutes, this.validFrom, this.validTo});
  factory _WeeklySlot.fromJson(Map<String, dynamic> json) => _$WeeklySlotFromJson(json);

@override final  int id;
@override final  int dayOfWeek;
@override final  String startTime;
@override final  String endTime;
@override final  int slotMinutes;
@override final  String? validFrom;
@override final  String? validTo;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklySlotCopyWith<_WeeklySlot> get copyWith => __$WeeklySlotCopyWithImpl<_WeeklySlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeeklySlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklySlot&&(identical(other.id, id) || other.id == id)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.slotMinutes, slotMinutes) || other.slotMinutes == slotMinutes)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.validTo, validTo) || other.validTo == validTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,dayOfWeek,startTime,endTime,slotMinutes,validFrom,validTo);
}

@override
String toString() {
    return 'WeeklySlot(id: $id, dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime, slotMinutes: $slotMinutes, validFrom: $validFrom, validTo: $validTo)';
}


}

/// @nodoc
abstract mixin class _$WeeklySlotCopyWith<$Res> implements $WeeklySlotCopyWith<$Res> {
  factory _$WeeklySlotCopyWith(_WeeklySlot value, $Res Function(_WeeklySlot) _then) = __$WeeklySlotCopyWithImpl;
@override @useResult
$Res call({
 int id, int dayOfWeek, String startTime, String endTime, int slotMinutes, String? validFrom, String? validTo
});




}
/// @nodoc
class __$WeeklySlotCopyWithImpl<$Res>
    implements _$WeeklySlotCopyWith<$Res> {
  __$WeeklySlotCopyWithImpl(this._self, this._then);

  final _WeeklySlot _self;
  final $Res Function(_WeeklySlot) _then;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,Object? slotMinutes = null,Object? validFrom = freezed,Object? validTo = freezed,}) {
  return _then(_WeeklySlot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,slotMinutes: null == slotMinutes ? _self.slotMinutes : slotMinutes // ignore: cast_nullable_to_non_nullable
as int,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as String?,validTo: freezed == validTo ? _self.validTo : validTo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DoctorDetail {

 int get id; String get firstName; String get lastName; String get licenseNumber; String? get bio; String? get photoUrl; int get consultationMinutes; List<SpecialtyRef> get specialties; List<WeeklySlot> get weeklySchedule;
/// Create a copy of DoctorDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorDetailCopyWith<DoctorDetail> get copyWith => _$DoctorDetailCopyWithImpl<DoctorDetail>(this as DoctorDetail, _$identity);

  /// Serializes this DoctorDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.licenseNumber, _this.licenseNumber) || other.licenseNumber == _this.licenseNumber)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.consultationMinutes, _this.consultationMinutes) || other.consultationMinutes == _this.consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _this.specialties)&&const DeepCollectionEquality().equals(other.weeklySchedule, _this.weeklySchedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorDetail;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.licenseNumber,_this.bio,_this.photoUrl,_this.consultationMinutes,const DeepCollectionEquality().hash(_this.specialties),const DeepCollectionEquality().hash(_this.weeklySchedule));
}

@override
String toString() {
  final _this = this as DoctorDetail;
  return 'DoctorDetail(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, licenseNumber: ${_this.licenseNumber}, bio: ${_this.bio}, photoUrl: ${_this.photoUrl}, consultationMinutes: ${_this.consultationMinutes}, specialties: ${_this.specialties}, weeklySchedule: ${_this.weeklySchedule})';
}


}

/// @nodoc
abstract mixin class $DoctorDetailCopyWith<$Res>  {
  factory $DoctorDetailCopyWith(DoctorDetail value, $Res Function(DoctorDetail) _then) = _$DoctorDetailCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName, String licenseNumber, String? bio, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties, List<WeeklySlot> weeklySchedule
});




}
/// @nodoc
class _$DoctorDetailCopyWithImpl<$Res>
    implements $DoctorDetailCopyWith<$Res> {
  _$DoctorDetailCopyWithImpl(this._self, this._then);

  final DoctorDetail _self;
  final $Res Function(DoctorDetail) _then;

/// Create a copy of DoctorDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? bio = freezed,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,Object? weeklySchedule = null,}) {
  return _then(DoctorDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,weeklySchedule: null == weeklySchedule ? _self.weeklySchedule : weeklySchedule // ignore: cast_nullable_to_non_nullable
as List<WeeklySlot>,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorDetail].
extension DoctorDetailPatterns on DoctorDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorDetail() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorDetail value)  $default,){
final _that = this;
switch (_that) {
case _DoctorDetail():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorDetail value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorDetail() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties,  List<WeeklySlot> weeklySchedule)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorDetail() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.photoUrl,_that.consultationMinutes,_that.specialties,_that.weeklySchedule);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties,  List<WeeklySlot> weeklySchedule)  $default,) {final _that = this;
switch (_that) {
case _DoctorDetail():
return $default(_that.id,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.photoUrl,_that.consultationMinutes,_that.specialties,_that.weeklySchedule);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties,  List<WeeklySlot> weeklySchedule)?  $default,) {final _that = this;
switch (_that) {
case _DoctorDetail() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.photoUrl,_that.consultationMinutes,_that.specialties,_that.weeklySchedule);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorDetail extends DoctorDetail {
  const _DoctorDetail({required this.id, required this.firstName, required this.lastName, required this.licenseNumber, this.bio, this.photoUrl, this.consultationMinutes = 30,  List<SpecialtyRef> specialties = const [],  List<WeeklySlot> weeklySchedule = const []}): _specialties = specialties,_weeklySchedule = weeklySchedule,super._();
  factory _DoctorDetail.fromJson(Map<String, dynamic> json) => _$DoctorDetailFromJson(json);

@override final  int id;
@override final  String firstName;
@override final  String lastName;
@override final  String licenseNumber;
@override final  String? bio;
@override final  String? photoUrl;
@override@JsonKey() final  int consultationMinutes;
 final  List<SpecialtyRef> _specialties;
@override@JsonKey() List<SpecialtyRef> get specialties {
  if (_specialties is EqualUnmodifiableListView) return _specialties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_specialties);
}

 final  List<WeeklySlot> _weeklySchedule;
@override@JsonKey() List<WeeklySlot> get weeklySchedule {
  if (_weeklySchedule is EqualUnmodifiableListView) return _weeklySchedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weeklySchedule);
}


/// Create a copy of DoctorDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorDetailCopyWith<_DoctorDetail> get copyWith => __$DoctorDetailCopyWithImpl<_DoctorDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.licenseNumber, licenseNumber) || other.licenseNumber == licenseNumber)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.consultationMinutes, consultationMinutes) || other.consultationMinutes == consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _specialties)&&const DeepCollectionEquality().equals(other.weeklySchedule, _weeklySchedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,licenseNumber,bio,photoUrl,consultationMinutes,const DeepCollectionEquality().hash(_specialties),const DeepCollectionEquality().hash(_weeklySchedule));
}

@override
String toString() {
    return 'DoctorDetail(id: $id, firstName: $firstName, lastName: $lastName, licenseNumber: $licenseNumber, bio: $bio, photoUrl: $photoUrl, consultationMinutes: $consultationMinutes, specialties: $specialties, weeklySchedule: $weeklySchedule)';
}


}

/// @nodoc
abstract mixin class _$DoctorDetailCopyWith<$Res> implements $DoctorDetailCopyWith<$Res> {
  factory _$DoctorDetailCopyWith(_DoctorDetail value, $Res Function(_DoctorDetail) _then) = __$DoctorDetailCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName, String licenseNumber, String? bio, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties, List<WeeklySlot> weeklySchedule
});




}
/// @nodoc
class __$DoctorDetailCopyWithImpl<$Res>
    implements _$DoctorDetailCopyWith<$Res> {
  __$DoctorDetailCopyWithImpl(this._self, this._then);

  final _DoctorDetail _self;
  final $Res Function(_DoctorDetail) _then;

/// Create a copy of DoctorDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? bio = freezed,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,Object? weeklySchedule = null,}) {
  return _then(_DoctorDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self._specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,weeklySchedule: null == weeklySchedule ? _self._weeklySchedule : weeklySchedule // ignore: cast_nullable_to_non_nullable
as List<WeeklySlot>,
  ));
}


}


/// @nodoc
mixin _$DoctorProfile {

 int get id; String get email; String get firstName; String get lastName; String get licenseNumber; String? get bio; String? get phone; String? get photoUrl; int get consultationMinutes; List<SpecialtyRef> get specialties;
/// Create a copy of DoctorProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorProfileCopyWith<DoctorProfile> get copyWith => _$DoctorProfileCopyWithImpl<DoctorProfile>(this as DoctorProfile, _$identity);

  /// Serializes this DoctorProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.licenseNumber, _this.licenseNumber) || other.licenseNumber == _this.licenseNumber)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.consultationMinutes, _this.consultationMinutes) || other.consultationMinutes == _this.consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _this.specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorProfile;
  return Object.hash(runtimeType,_this.id,_this.email,_this.firstName,_this.lastName,_this.licenseNumber,_this.bio,_this.phone,_this.photoUrl,_this.consultationMinutes,const DeepCollectionEquality().hash(_this.specialties));
}

@override
String toString() {
  final _this = this as DoctorProfile;
  return 'DoctorProfile(id: ${_this.id}, email: ${_this.email}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, licenseNumber: ${_this.licenseNumber}, bio: ${_this.bio}, phone: ${_this.phone}, photoUrl: ${_this.photoUrl}, consultationMinutes: ${_this.consultationMinutes}, specialties: ${_this.specialties})';
}


}

/// @nodoc
abstract mixin class $DoctorProfileCopyWith<$Res>  {
  factory $DoctorProfileCopyWith(DoctorProfile value, $Res Function(DoctorProfile) _then) = _$DoctorProfileCopyWithImpl;
@useResult
$Res call({
 int id, String email, String firstName, String lastName, String licenseNumber, String? bio, String? phone, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties
});




}
/// @nodoc
class _$DoctorProfileCopyWithImpl<$Res>
    implements $DoctorProfileCopyWith<$Res> {
  _$DoctorProfileCopyWithImpl(this._self, this._then);

  final DoctorProfile _self;
  final $Res Function(DoctorProfile) _then;

/// Create a copy of DoctorProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? bio = freezed,Object? phone = freezed,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,}) {
  return _then(DoctorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorProfile].
extension DoctorProfilePatterns on DoctorProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorProfile() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorProfile value)  $default,){
final _that = this;
switch (_that) {
case _DoctorProfile():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorProfile value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorProfile() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String email,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? phone,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorProfile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.phone,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String email,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? phone,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)  $default,) {final _that = this;
switch (_that) {
case _DoctorProfile():
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.phone,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String email,  String firstName,  String lastName,  String licenseNumber,  String? bio,  String? phone,  String? photoUrl,  int consultationMinutes,  List<SpecialtyRef> specialties)?  $default,) {final _that = this;
switch (_that) {
case _DoctorProfile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.bio,_that.phone,_that.photoUrl,_that.consultationMinutes,_that.specialties);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorProfile extends DoctorProfile {
  const _DoctorProfile({required this.id, required this.email, required this.firstName, required this.lastName, required this.licenseNumber, this.bio, this.phone, this.photoUrl, this.consultationMinutes = 30,  List<SpecialtyRef> specialties = const []}): _specialties = specialties,super._();
  factory _DoctorProfile.fromJson(Map<String, dynamic> json) => _$DoctorProfileFromJson(json);

@override final  int id;
@override final  String email;
@override final  String firstName;
@override final  String lastName;
@override final  String licenseNumber;
@override final  String? bio;
@override final  String? phone;
@override final  String? photoUrl;
@override@JsonKey() final  int consultationMinutes;
 final  List<SpecialtyRef> _specialties;
@override@JsonKey() List<SpecialtyRef> get specialties {
  if (_specialties is EqualUnmodifiableListView) return _specialties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_specialties);
}


/// Create a copy of DoctorProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorProfileCopyWith<_DoctorProfile> get copyWith => __$DoctorProfileCopyWithImpl<_DoctorProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.licenseNumber, licenseNumber) || other.licenseNumber == licenseNumber)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.consultationMinutes, consultationMinutes) || other.consultationMinutes == consultationMinutes)&&const DeepCollectionEquality().equals(other.specialties, _specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,firstName,lastName,licenseNumber,bio,phone,photoUrl,consultationMinutes,const DeepCollectionEquality().hash(_specialties));
}

@override
String toString() {
    return 'DoctorProfile(id: $id, email: $email, firstName: $firstName, lastName: $lastName, licenseNumber: $licenseNumber, bio: $bio, phone: $phone, photoUrl: $photoUrl, consultationMinutes: $consultationMinutes, specialties: $specialties)';
}


}

/// @nodoc
abstract mixin class _$DoctorProfileCopyWith<$Res> implements $DoctorProfileCopyWith<$Res> {
  factory _$DoctorProfileCopyWith(_DoctorProfile value, $Res Function(_DoctorProfile) _then) = __$DoctorProfileCopyWithImpl;
@override @useResult
$Res call({
 int id, String email, String firstName, String lastName, String licenseNumber, String? bio, String? phone, String? photoUrl, int consultationMinutes, List<SpecialtyRef> specialties
});




}
/// @nodoc
class __$DoctorProfileCopyWithImpl<$Res>
    implements _$DoctorProfileCopyWith<$Res> {
  __$DoctorProfileCopyWithImpl(this._self, this._then);

  final _DoctorProfile _self;
  final $Res Function(_DoctorProfile) _then;

/// Create a copy of DoctorProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? bio = freezed,Object? phone = freezed,Object? photoUrl = freezed,Object? consultationMinutes = null,Object? specialties = null,}) {
  return _then(_DoctorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self._specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}


}


/// @nodoc
mixin _$AvailabilityException {

 int get id; String get date; String? get startTime; String? get endTime; AvailabilityType get type; int? get slotMinutes; String? get reason; bool get wholeDay;
/// Create a copy of AvailabilityException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailabilityExceptionCopyWith<AvailabilityException> get copyWith => _$AvailabilityExceptionCopyWithImpl<AvailabilityException>(this as AvailabilityException, _$identity);

  /// Serializes this AvailabilityException to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AvailabilityException;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AvailabilityException&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.slotMinutes, _this.slotMinutes) || other.slotMinutes == _this.slotMinutes)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.wholeDay, _this.wholeDay) || other.wholeDay == _this.wholeDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AvailabilityException;
  return Object.hash(runtimeType,_this.id,_this.date,_this.startTime,_this.endTime,_this.type,_this.slotMinutes,_this.reason,_this.wholeDay);
}

@override
String toString() {
  final _this = this as AvailabilityException;
  return 'AvailabilityException(id: ${_this.id}, date: ${_this.date}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, type: ${_this.type}, slotMinutes: ${_this.slotMinutes}, reason: ${_this.reason}, wholeDay: ${_this.wholeDay})';
}


}

/// @nodoc
abstract mixin class $AvailabilityExceptionCopyWith<$Res>  {
  factory $AvailabilityExceptionCopyWith(AvailabilityException value, $Res Function(AvailabilityException) _then) = _$AvailabilityExceptionCopyWithImpl;
@useResult
$Res call({
 int id, String date, String? startTime, String? endTime, AvailabilityType type, int? slotMinutes, String? reason, bool wholeDay
});




}
/// @nodoc
class _$AvailabilityExceptionCopyWithImpl<$Res>
    implements $AvailabilityExceptionCopyWith<$Res> {
  _$AvailabilityExceptionCopyWithImpl(this._self, this._then);

  final AvailabilityException _self;
  final $Res Function(AvailabilityException) _then;

/// Create a copy of AvailabilityException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? date = null,Object? startTime = freezed,Object? endTime = freezed,Object? type = null,Object? slotMinutes = freezed,Object? reason = freezed,Object? wholeDay = null,}) {
  return _then(AvailabilityException(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AvailabilityType,slotMinutes: freezed == slotMinutes ? _self.slotMinutes : slotMinutes // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,wholeDay: null == wholeDay ? _self.wholeDay : wholeDay // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AvailabilityException].
extension AvailabilityExceptionPatterns on AvailabilityException {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AvailabilityException value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AvailabilityException() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AvailabilityException value)  $default,){
final _that = this;
switch (_that) {
case _AvailabilityException():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AvailabilityException value)?  $default,){
final _that = this;
switch (_that) {
case _AvailabilityException() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String date,  String? startTime,  String? endTime,  AvailabilityType type,  int? slotMinutes,  String? reason,  bool wholeDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AvailabilityException() when $default != null:
return $default(_that.id,_that.date,_that.startTime,_that.endTime,_that.type,_that.slotMinutes,_that.reason,_that.wholeDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String date,  String? startTime,  String? endTime,  AvailabilityType type,  int? slotMinutes,  String? reason,  bool wholeDay)  $default,) {final _that = this;
switch (_that) {
case _AvailabilityException():
return $default(_that.id,_that.date,_that.startTime,_that.endTime,_that.type,_that.slotMinutes,_that.reason,_that.wholeDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String date,  String? startTime,  String? endTime,  AvailabilityType type,  int? slotMinutes,  String? reason,  bool wholeDay)?  $default,) {final _that = this;
switch (_that) {
case _AvailabilityException() when $default != null:
return $default(_that.id,_that.date,_that.startTime,_that.endTime,_that.type,_that.slotMinutes,_that.reason,_that.wholeDay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AvailabilityException implements AvailabilityException {
  const _AvailabilityException({required this.id, required this.date, this.startTime, this.endTime, required this.type, this.slotMinutes, this.reason, this.wholeDay = false});
  factory _AvailabilityException.fromJson(Map<String, dynamic> json) => _$AvailabilityExceptionFromJson(json);

@override final  int id;
@override final  String date;
@override final  String? startTime;
@override final  String? endTime;
@override final  AvailabilityType type;
@override final  int? slotMinutes;
@override final  String? reason;
@override@JsonKey() final  bool wholeDay;

/// Create a copy of AvailabilityException
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailabilityExceptionCopyWith<_AvailabilityException> get copyWith => __$AvailabilityExceptionCopyWithImpl<_AvailabilityException>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AvailabilityExceptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AvailabilityException&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.type, type) || other.type == type)&&(identical(other.slotMinutes, slotMinutes) || other.slotMinutes == slotMinutes)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.wholeDay, wholeDay) || other.wholeDay == wholeDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,date,startTime,endTime,type,slotMinutes,reason,wholeDay);
}

@override
String toString() {
    return 'AvailabilityException(id: $id, date: $date, startTime: $startTime, endTime: $endTime, type: $type, slotMinutes: $slotMinutes, reason: $reason, wholeDay: $wholeDay)';
}


}

/// @nodoc
abstract mixin class _$AvailabilityExceptionCopyWith<$Res> implements $AvailabilityExceptionCopyWith<$Res> {
  factory _$AvailabilityExceptionCopyWith(_AvailabilityException value, $Res Function(_AvailabilityException) _then) = __$AvailabilityExceptionCopyWithImpl;
@override @useResult
$Res call({
 int id, String date, String? startTime, String? endTime, AvailabilityType type, int? slotMinutes, String? reason, bool wholeDay
});




}
/// @nodoc
class __$AvailabilityExceptionCopyWithImpl<$Res>
    implements _$AvailabilityExceptionCopyWith<$Res> {
  __$AvailabilityExceptionCopyWithImpl(this._self, this._then);

  final _AvailabilityException _self;
  final $Res Function(_AvailabilityException) _then;

/// Create a copy of AvailabilityException
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? date = null,Object? startTime = freezed,Object? endTime = freezed,Object? type = null,Object? slotMinutes = freezed,Object? reason = freezed,Object? wholeDay = null,}) {
  return _then(_AvailabilityException(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AvailabilityType,slotMinutes: freezed == slotMinutes ? _self.slotMinutes : slotMinutes // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,wholeDay: null == wholeDay ? _self.wholeDay : wholeDay // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
