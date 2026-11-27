// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminDashboard {

 DashboardTotals get totals; int get appointmentsToday; Map<String, int> get appointmentsByStatus; List<MonthlyStat> get monthly; List<SpecialtyStat> get topSpecialties;
/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDashboardCopyWith<AdminDashboard> get copyWith => _$AdminDashboardCopyWithImpl<AdminDashboard>(this as AdminDashboard, _$identity);

  /// Serializes this AdminDashboard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminDashboard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboard&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.appointmentsToday, _this.appointmentsToday) || other.appointmentsToday == _this.appointmentsToday)&&const DeepCollectionEquality().equals(other.appointmentsByStatus, _this.appointmentsByStatus)&&const DeepCollectionEquality().equals(other.monthly, _this.monthly)&&const DeepCollectionEquality().equals(other.topSpecialties, _this.topSpecialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminDashboard;
  return Object.hash(runtimeType,_this.totals,_this.appointmentsToday,const DeepCollectionEquality().hash(_this.appointmentsByStatus),const DeepCollectionEquality().hash(_this.monthly),const DeepCollectionEquality().hash(_this.topSpecialties));
}

@override
String toString() {
  final _this = this as AdminDashboard;
  return 'AdminDashboard(totals: ${_this.totals}, appointmentsToday: ${_this.appointmentsToday}, appointmentsByStatus: ${_this.appointmentsByStatus}, monthly: ${_this.monthly}, topSpecialties: ${_this.topSpecialties})';
}


}

/// @nodoc
abstract mixin class $AdminDashboardCopyWith<$Res>  {
  factory $AdminDashboardCopyWith(AdminDashboard value, $Res Function(AdminDashboard) _then) = _$AdminDashboardCopyWithImpl;
@useResult
$Res call({
 DashboardTotals totals, int appointmentsToday, Map<String, int> appointmentsByStatus, List<MonthlyStat> monthly, List<SpecialtyStat> topSpecialties
});


$DashboardTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$AdminDashboardCopyWithImpl<$Res>
    implements $AdminDashboardCopyWith<$Res> {
  _$AdminDashboardCopyWithImpl(this._self, this._then);

  final AdminDashboard _self;
  final $Res Function(AdminDashboard) _then;

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totals = null,Object? appointmentsToday = null,Object? appointmentsByStatus = null,Object? monthly = null,Object? topSpecialties = null,}) {
  return _then(AdminDashboard(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as DashboardTotals,appointmentsToday: null == appointmentsToday ? _self.appointmentsToday : appointmentsToday // ignore: cast_nullable_to_non_nullable
as int,appointmentsByStatus: null == appointmentsByStatus ? _self.appointmentsByStatus : appointmentsByStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,monthly: null == monthly ? _self.monthly : monthly // ignore: cast_nullable_to_non_nullable
as List<MonthlyStat>,topSpecialties: null == topSpecialties ? _self.topSpecialties : topSpecialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyStat>,
  ));
}
/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTotalsCopyWith<$Res> get totals {
  
  return $DashboardTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminDashboard].
extension AdminDashboardPatterns on AdminDashboard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDashboard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDashboard value)  $default,){
final _that = this;
switch (_that) {
case _AdminDashboard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDashboard value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DashboardTotals totals,  int appointmentsToday,  Map<String, int> appointmentsByStatus,  List<MonthlyStat> monthly,  List<SpecialtyStat> topSpecialties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
return $default(_that.totals,_that.appointmentsToday,_that.appointmentsByStatus,_that.monthly,_that.topSpecialties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DashboardTotals totals,  int appointmentsToday,  Map<String, int> appointmentsByStatus,  List<MonthlyStat> monthly,  List<SpecialtyStat> topSpecialties)  $default,) {final _that = this;
switch (_that) {
case _AdminDashboard():
return $default(_that.totals,_that.appointmentsToday,_that.appointmentsByStatus,_that.monthly,_that.topSpecialties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DashboardTotals totals,  int appointmentsToday,  Map<String, int> appointmentsByStatus,  List<MonthlyStat> monthly,  List<SpecialtyStat> topSpecialties)?  $default,) {final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
return $default(_that.totals,_that.appointmentsToday,_that.appointmentsByStatus,_that.monthly,_that.topSpecialties);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDashboard implements AdminDashboard {
  const _AdminDashboard({required this.totals, required this.appointmentsToday,  Map<String, int> appointmentsByStatus = const {},  List<MonthlyStat> monthly = const [],  List<SpecialtyStat> topSpecialties = const []}): _appointmentsByStatus = appointmentsByStatus,_monthly = monthly,_topSpecialties = topSpecialties;
  factory _AdminDashboard.fromJson(Map<String, dynamic> json) => _$AdminDashboardFromJson(json);

@override final  DashboardTotals totals;
@override final  int appointmentsToday;
 final  Map<String, int> _appointmentsByStatus;
@override@JsonKey() Map<String, int> get appointmentsByStatus {
  if (_appointmentsByStatus is EqualUnmodifiableMapView) return _appointmentsByStatus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_appointmentsByStatus);
}

 final  List<MonthlyStat> _monthly;
@override@JsonKey() List<MonthlyStat> get monthly {
  if (_monthly is EqualUnmodifiableListView) return _monthly;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_monthly);
}

 final  List<SpecialtyStat> _topSpecialties;
@override@JsonKey() List<SpecialtyStat> get topSpecialties {
  if (_topSpecialties is EqualUnmodifiableListView) return _topSpecialties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topSpecialties);
}


/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDashboardCopyWith<_AdminDashboard> get copyWith => __$AdminDashboardCopyWithImpl<_AdminDashboard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDashboardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDashboard&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.appointmentsToday, appointmentsToday) || other.appointmentsToday == appointmentsToday)&&const DeepCollectionEquality().equals(other.appointmentsByStatus, _appointmentsByStatus)&&const DeepCollectionEquality().equals(other.monthly, _monthly)&&const DeepCollectionEquality().equals(other.topSpecialties, _topSpecialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totals,appointmentsToday,const DeepCollectionEquality().hash(_appointmentsByStatus),const DeepCollectionEquality().hash(_monthly),const DeepCollectionEquality().hash(_topSpecialties));
}

@override
String toString() {
    return 'AdminDashboard(totals: $totals, appointmentsToday: $appointmentsToday, appointmentsByStatus: $appointmentsByStatus, monthly: $monthly, topSpecialties: $topSpecialties)';
}


}

/// @nodoc
abstract mixin class _$AdminDashboardCopyWith<$Res> implements $AdminDashboardCopyWith<$Res> {
  factory _$AdminDashboardCopyWith(_AdminDashboard value, $Res Function(_AdminDashboard) _then) = __$AdminDashboardCopyWithImpl;
@override @useResult
$Res call({
 DashboardTotals totals, int appointmentsToday, Map<String, int> appointmentsByStatus, List<MonthlyStat> monthly, List<SpecialtyStat> topSpecialties
});


@override $DashboardTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$AdminDashboardCopyWithImpl<$Res>
    implements _$AdminDashboardCopyWith<$Res> {
  __$AdminDashboardCopyWithImpl(this._self, this._then);

  final _AdminDashboard _self;
  final $Res Function(_AdminDashboard) _then;

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totals = null,Object? appointmentsToday = null,Object? appointmentsByStatus = null,Object? monthly = null,Object? topSpecialties = null,}) {
  return _then(_AdminDashboard(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as DashboardTotals,appointmentsToday: null == appointmentsToday ? _self.appointmentsToday : appointmentsToday // ignore: cast_nullable_to_non_nullable
as int,appointmentsByStatus: null == appointmentsByStatus ? _self._appointmentsByStatus : appointmentsByStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,monthly: null == monthly ? _self._monthly : monthly // ignore: cast_nullable_to_non_nullable
as List<MonthlyStat>,topSpecialties: null == topSpecialties ? _self._topSpecialties : topSpecialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyStat>,
  ));
}

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTotalsCopyWith<$Res> get totals {
  
  return $DashboardTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// @nodoc
mixin _$DashboardTotals {

 int get patients; int get doctors; int get specialties; int get appointments;
/// Create a copy of DashboardTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardTotalsCopyWith<DashboardTotals> get copyWith => _$DashboardTotalsCopyWithImpl<DashboardTotals>(this as DashboardTotals, _$identity);

  /// Serializes this DashboardTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardTotals&&(identical(other.patients, _this.patients) || other.patients == _this.patients)&&(identical(other.doctors, _this.doctors) || other.doctors == _this.doctors)&&(identical(other.specialties, _this.specialties) || other.specialties == _this.specialties)&&(identical(other.appointments, _this.appointments) || other.appointments == _this.appointments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardTotals;
  return Object.hash(runtimeType,_this.patients,_this.doctors,_this.specialties,_this.appointments);
}

@override
String toString() {
  final _this = this as DashboardTotals;
  return 'DashboardTotals(patients: ${_this.patients}, doctors: ${_this.doctors}, specialties: ${_this.specialties}, appointments: ${_this.appointments})';
}


}

/// @nodoc
abstract mixin class $DashboardTotalsCopyWith<$Res>  {
  factory $DashboardTotalsCopyWith(DashboardTotals value, $Res Function(DashboardTotals) _then) = _$DashboardTotalsCopyWithImpl;
@useResult
$Res call({
 int patients, int doctors, int specialties, int appointments
});




}
/// @nodoc
class _$DashboardTotalsCopyWithImpl<$Res>
    implements $DashboardTotalsCopyWith<$Res> {
  _$DashboardTotalsCopyWithImpl(this._self, this._then);

  final DashboardTotals _self;
  final $Res Function(DashboardTotals) _then;

/// Create a copy of DashboardTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patients = null,Object? doctors = null,Object? specialties = null,Object? appointments = null,}) {
  return _then(DashboardTotals(
patients: null == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as int,doctors: null == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as int,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardTotals].
extension DashboardTotalsPatterns on DashboardTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardTotals value)  $default,){
final _that = this;
switch (_that) {
case _DashboardTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardTotals value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int patients,  int doctors,  int specialties,  int appointments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardTotals() when $default != null:
return $default(_that.patients,_that.doctors,_that.specialties,_that.appointments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int patients,  int doctors,  int specialties,  int appointments)  $default,) {final _that = this;
switch (_that) {
case _DashboardTotals():
return $default(_that.patients,_that.doctors,_that.specialties,_that.appointments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int patients,  int doctors,  int specialties,  int appointments)?  $default,) {final _that = this;
switch (_that) {
case _DashboardTotals() when $default != null:
return $default(_that.patients,_that.doctors,_that.specialties,_that.appointments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardTotals implements DashboardTotals {
  const _DashboardTotals({required this.patients, required this.doctors, required this.specialties, required this.appointments});
  factory _DashboardTotals.fromJson(Map<String, dynamic> json) => _$DashboardTotalsFromJson(json);

@override final  int patients;
@override final  int doctors;
@override final  int specialties;
@override final  int appointments;

/// Create a copy of DashboardTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardTotalsCopyWith<_DashboardTotals> get copyWith => __$DashboardTotalsCopyWithImpl<_DashboardTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardTotals&&(identical(other.patients, patients) || other.patients == patients)&&(identical(other.doctors, doctors) || other.doctors == doctors)&&(identical(other.specialties, specialties) || other.specialties == specialties)&&(identical(other.appointments, appointments) || other.appointments == appointments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patients,doctors,specialties,appointments);
}

@override
String toString() {
    return 'DashboardTotals(patients: $patients, doctors: $doctors, specialties: $specialties, appointments: $appointments)';
}


}

/// @nodoc
abstract mixin class _$DashboardTotalsCopyWith<$Res> implements $DashboardTotalsCopyWith<$Res> {
  factory _$DashboardTotalsCopyWith(_DashboardTotals value, $Res Function(_DashboardTotals) _then) = __$DashboardTotalsCopyWithImpl;
@override @useResult
$Res call({
 int patients, int doctors, int specialties, int appointments
});




}
/// @nodoc
class __$DashboardTotalsCopyWithImpl<$Res>
    implements _$DashboardTotalsCopyWith<$Res> {
  __$DashboardTotalsCopyWithImpl(this._self, this._then);

  final _DashboardTotals _self;
  final $Res Function(_DashboardTotals) _then;

/// Create a copy of DashboardTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patients = null,Object? doctors = null,Object? specialties = null,Object? appointments = null,}) {
  return _then(_DashboardTotals(
patients: null == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as int,doctors: null == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as int,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as int,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MonthlyStat {

 String get month; String get label; int get total; int get completed; int get cancelled;
/// Create a copy of MonthlyStat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyStatCopyWith<MonthlyStat> get copyWith => _$MonthlyStatCopyWithImpl<MonthlyStat>(this as MonthlyStat, _$identity);

  /// Serializes this MonthlyStat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MonthlyStat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyStat&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.cancelled, _this.cancelled) || other.cancelled == _this.cancelled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyStat;
  return Object.hash(runtimeType,_this.month,_this.label,_this.total,_this.completed,_this.cancelled);
}

@override
String toString() {
  final _this = this as MonthlyStat;
  return 'MonthlyStat(month: ${_this.month}, label: ${_this.label}, total: ${_this.total}, completed: ${_this.completed}, cancelled: ${_this.cancelled})';
}


}

/// @nodoc
abstract mixin class $MonthlyStatCopyWith<$Res>  {
  factory $MonthlyStatCopyWith(MonthlyStat value, $Res Function(MonthlyStat) _then) = _$MonthlyStatCopyWithImpl;
@useResult
$Res call({
 String month, String label, int total, int completed, int cancelled
});




}
/// @nodoc
class _$MonthlyStatCopyWithImpl<$Res>
    implements $MonthlyStatCopyWith<$Res> {
  _$MonthlyStatCopyWithImpl(this._self, this._then);

  final MonthlyStat _self;
  final $Res Function(MonthlyStat) _then;

/// Create a copy of MonthlyStat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? label = null,Object? total = null,Object? completed = null,Object? cancelled = null,}) {
  return _then(MonthlyStat(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyStat].
extension MonthlyStatPatterns on MonthlyStat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyStat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyStat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyStat value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyStat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyStat value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyStat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String month,  String label,  int total,  int completed,  int cancelled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyStat() when $default != null:
return $default(_that.month,_that.label,_that.total,_that.completed,_that.cancelled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String month,  String label,  int total,  int completed,  int cancelled)  $default,) {final _that = this;
switch (_that) {
case _MonthlyStat():
return $default(_that.month,_that.label,_that.total,_that.completed,_that.cancelled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String month,  String label,  int total,  int completed,  int cancelled)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyStat() when $default != null:
return $default(_that.month,_that.label,_that.total,_that.completed,_that.cancelled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MonthlyStat implements MonthlyStat {
  const _MonthlyStat({required this.month, required this.label, required this.total, required this.completed, required this.cancelled});
  factory _MonthlyStat.fromJson(Map<String, dynamic> json) => _$MonthlyStatFromJson(json);

@override final  String month;
@override final  String label;
@override final  int total;
@override final  int completed;
@override final  int cancelled;

/// Create a copy of MonthlyStat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyStatCopyWith<_MonthlyStat> get copyWith => __$MonthlyStatCopyWithImpl<_MonthlyStat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MonthlyStatToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyStat&&(identical(other.month, month) || other.month == month)&&(identical(other.label, label) || other.label == label)&&(identical(other.total, total) || other.total == total)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,month,label,total,completed,cancelled);
}

@override
String toString() {
    return 'MonthlyStat(month: $month, label: $label, total: $total, completed: $completed, cancelled: $cancelled)';
}


}

/// @nodoc
abstract mixin class _$MonthlyStatCopyWith<$Res> implements $MonthlyStatCopyWith<$Res> {
  factory _$MonthlyStatCopyWith(_MonthlyStat value, $Res Function(_MonthlyStat) _then) = __$MonthlyStatCopyWithImpl;
@override @useResult
$Res call({
 String month, String label, int total, int completed, int cancelled
});




}
/// @nodoc
class __$MonthlyStatCopyWithImpl<$Res>
    implements _$MonthlyStatCopyWith<$Res> {
  __$MonthlyStatCopyWithImpl(this._self, this._then);

  final _MonthlyStat _self;
  final $Res Function(_MonthlyStat) _then;

/// Create a copy of MonthlyStat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? label = null,Object? total = null,Object? completed = null,Object? cancelled = null,}) {
  return _then(_MonthlyStat(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SpecialtyStat {

 String get name; int get appointments;
/// Create a copy of SpecialtyStat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpecialtyStatCopyWith<SpecialtyStat> get copyWith => _$SpecialtyStatCopyWithImpl<SpecialtyStat>(this as SpecialtyStat, _$identity);

  /// Serializes this SpecialtyStat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpecialtyStat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpecialtyStat&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.appointments, _this.appointments) || other.appointments == _this.appointments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpecialtyStat;
  return Object.hash(runtimeType,_this.name,_this.appointments);
}

@override
String toString() {
  final _this = this as SpecialtyStat;
  return 'SpecialtyStat(name: ${_this.name}, appointments: ${_this.appointments})';
}


}

/// @nodoc
abstract mixin class $SpecialtyStatCopyWith<$Res>  {
  factory $SpecialtyStatCopyWith(SpecialtyStat value, $Res Function(SpecialtyStat) _then) = _$SpecialtyStatCopyWithImpl;
@useResult
$Res call({
 String name, int appointments
});




}
/// @nodoc
class _$SpecialtyStatCopyWithImpl<$Res>
    implements $SpecialtyStatCopyWith<$Res> {
  _$SpecialtyStatCopyWithImpl(this._self, this._then);

  final SpecialtyStat _self;
  final $Res Function(SpecialtyStat) _then;

/// Create a copy of SpecialtyStat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? appointments = null,}) {
  return _then(SpecialtyStat(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SpecialtyStat].
extension SpecialtyStatPatterns on SpecialtyStat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpecialtyStat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpecialtyStat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpecialtyStat value)  $default,){
final _that = this;
switch (_that) {
case _SpecialtyStat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpecialtyStat value)?  $default,){
final _that = this;
switch (_that) {
case _SpecialtyStat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int appointments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpecialtyStat() when $default != null:
return $default(_that.name,_that.appointments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int appointments)  $default,) {final _that = this;
switch (_that) {
case _SpecialtyStat():
return $default(_that.name,_that.appointments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int appointments)?  $default,) {final _that = this;
switch (_that) {
case _SpecialtyStat() when $default != null:
return $default(_that.name,_that.appointments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpecialtyStat implements SpecialtyStat {
  const _SpecialtyStat({required this.name, required this.appointments});
  factory _SpecialtyStat.fromJson(Map<String, dynamic> json) => _$SpecialtyStatFromJson(json);

@override final  String name;
@override final  int appointments;

/// Create a copy of SpecialtyStat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpecialtyStatCopyWith<_SpecialtyStat> get copyWith => __$SpecialtyStatCopyWithImpl<_SpecialtyStat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpecialtyStatToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpecialtyStat&&(identical(other.name, name) || other.name == name)&&(identical(other.appointments, appointments) || other.appointments == appointments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,appointments);
}

@override
String toString() {
    return 'SpecialtyStat(name: $name, appointments: $appointments)';
}


}

/// @nodoc
abstract mixin class _$SpecialtyStatCopyWith<$Res> implements $SpecialtyStatCopyWith<$Res> {
  factory _$SpecialtyStatCopyWith(_SpecialtyStat value, $Res Function(_SpecialtyStat) _then) = __$SpecialtyStatCopyWithImpl;
@override @useResult
$Res call({
 String name, int appointments
});




}
/// @nodoc
class __$SpecialtyStatCopyWithImpl<$Res>
    implements _$SpecialtyStatCopyWith<$Res> {
  __$SpecialtyStatCopyWithImpl(this._self, this._then);

  final _SpecialtyStat _self;
  final $Res Function(_SpecialtyStat) _then;

/// Create a copy of SpecialtyStat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? appointments = null,}) {
  return _then(_SpecialtyStat(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AdminUser {

 int get id; String get email; String? get displayName; List<String> get roles; bool get enabled; bool get temporarilyLocked; DateTime? get lastLoginAt; DateTime? get createdAt;
/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminUserCopyWith<AdminUser> get copyWith => _$AdminUserCopyWithImpl<AdminUser>(this as AdminUser, _$identity);

  /// Serializes this AdminUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&const DeepCollectionEquality().equals(other.roles, _this.roles)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.temporarilyLocked, _this.temporarilyLocked) || other.temporarilyLocked == _this.temporarilyLocked)&&(identical(other.lastLoginAt, _this.lastLoginAt) || other.lastLoginAt == _this.lastLoginAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminUser;
  return Object.hash(runtimeType,_this.id,_this.email,_this.displayName,const DeepCollectionEquality().hash(_this.roles),_this.enabled,_this.temporarilyLocked,_this.lastLoginAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as AdminUser;
  return 'AdminUser(id: ${_this.id}, email: ${_this.email}, displayName: ${_this.displayName}, roles: ${_this.roles}, enabled: ${_this.enabled}, temporarilyLocked: ${_this.temporarilyLocked}, lastLoginAt: ${_this.lastLoginAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AdminUserCopyWith<$Res>  {
  factory $AdminUserCopyWith(AdminUser value, $Res Function(AdminUser) _then) = _$AdminUserCopyWithImpl;
@useResult
$Res call({
 int id, String email, String? displayName, List<String> roles, bool enabled, bool temporarilyLocked, DateTime? lastLoginAt, DateTime? createdAt
});




}
/// @nodoc
class _$AdminUserCopyWithImpl<$Res>
    implements $AdminUserCopyWith<$Res> {
  _$AdminUserCopyWithImpl(this._self, this._then);

  final AdminUser _self;
  final $Res Function(AdminUser) _then;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? displayName = freezed,Object? roles = null,Object? enabled = null,Object? temporarilyLocked = null,Object? lastLoginAt = freezed,Object? createdAt = freezed,}) {
  return _then(AdminUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,roles: null == roles ? _self.roles : roles // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,temporarilyLocked: null == temporarilyLocked ? _self.temporarilyLocked : temporarilyLocked // ignore: cast_nullable_to_non_nullable
as bool,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminUser].
extension AdminUserPatterns on AdminUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminUser value)  $default,){
final _that = this;
switch (_that) {
case _AdminUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminUser value)?  $default,){
final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String email,  String? displayName,  List<String> roles,  bool enabled,  bool temporarilyLocked,  DateTime? lastLoginAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that.id,_that.email,_that.displayName,_that.roles,_that.enabled,_that.temporarilyLocked,_that.lastLoginAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String email,  String? displayName,  List<String> roles,  bool enabled,  bool temporarilyLocked,  DateTime? lastLoginAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _AdminUser():
return $default(_that.id,_that.email,_that.displayName,_that.roles,_that.enabled,_that.temporarilyLocked,_that.lastLoginAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String email,  String? displayName,  List<String> roles,  bool enabled,  bool temporarilyLocked,  DateTime? lastLoginAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that.id,_that.email,_that.displayName,_that.roles,_that.enabled,_that.temporarilyLocked,_that.lastLoginAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminUser extends AdminUser {
  const _AdminUser({required this.id, required this.email, this.displayName,  List<String> roles = const [], required this.enabled, required this.temporarilyLocked, this.lastLoginAt, this.createdAt}): _roles = roles,super._();
  factory _AdminUser.fromJson(Map<String, dynamic> json) => _$AdminUserFromJson(json);

@override final  int id;
@override final  String email;
@override final  String? displayName;
 final  List<String> _roles;
@override@JsonKey() List<String> get roles {
  if (_roles is EqualUnmodifiableListView) return _roles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roles);
}

@override final  bool enabled;
@override final  bool temporarilyLocked;
@override final  DateTime? lastLoginAt;
@override final  DateTime? createdAt;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminUserCopyWith<_AdminUser> get copyWith => __$AdminUserCopyWithImpl<_AdminUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminUser&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other.roles, _roles)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.temporarilyLocked, temporarilyLocked) || other.temporarilyLocked == temporarilyLocked)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,displayName,const DeepCollectionEquality().hash(_roles),enabled,temporarilyLocked,lastLoginAt,createdAt);
}

@override
String toString() {
    return 'AdminUser(id: $id, email: $email, displayName: $displayName, roles: $roles, enabled: $enabled, temporarilyLocked: $temporarilyLocked, lastLoginAt: $lastLoginAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AdminUserCopyWith<$Res> implements $AdminUserCopyWith<$Res> {
  factory _$AdminUserCopyWith(_AdminUser value, $Res Function(_AdminUser) _then) = __$AdminUserCopyWithImpl;
@override @useResult
$Res call({
 int id, String email, String? displayName, List<String> roles, bool enabled, bool temporarilyLocked, DateTime? lastLoginAt, DateTime? createdAt
});




}
/// @nodoc
class __$AdminUserCopyWithImpl<$Res>
    implements _$AdminUserCopyWith<$Res> {
  __$AdminUserCopyWithImpl(this._self, this._then);

  final _AdminUser _self;
  final $Res Function(_AdminUser) _then;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? displayName = freezed,Object? roles = null,Object? enabled = null,Object? temporarilyLocked = null,Object? lastLoginAt = freezed,Object? createdAt = freezed,}) {
  return _then(_AdminUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,roles: null == roles ? _self._roles : roles // ignore: cast_nullable_to_non_nullable
as List<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,temporarilyLocked: null == temporarilyLocked ? _self.temporarilyLocked : temporarilyLocked // ignore: cast_nullable_to_non_nullable
as bool,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AdminDoctor {

 int get id; int get userId; String get email; String get firstName; String get lastName; String get licenseNumber; String? get phone; String? get bio; int get consultationMinutes; bool get active; List<SpecialtyRef> get specialties;
/// Create a copy of AdminDoctor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDoctorCopyWith<AdminDoctor> get copyWith => _$AdminDoctorCopyWithImpl<AdminDoctor>(this as AdminDoctor, _$identity);

  /// Serializes this AdminDoctor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminDoctor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDoctor&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.licenseNumber, _this.licenseNumber) || other.licenseNumber == _this.licenseNumber)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.consultationMinutes, _this.consultationMinutes) || other.consultationMinutes == _this.consultationMinutes)&&(identical(other.active, _this.active) || other.active == _this.active)&&const DeepCollectionEquality().equals(other.specialties, _this.specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminDoctor;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.email,_this.firstName,_this.lastName,_this.licenseNumber,_this.phone,_this.bio,_this.consultationMinutes,_this.active,const DeepCollectionEquality().hash(_this.specialties));
}

@override
String toString() {
  final _this = this as AdminDoctor;
  return 'AdminDoctor(id: ${_this.id}, userId: ${_this.userId}, email: ${_this.email}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, licenseNumber: ${_this.licenseNumber}, phone: ${_this.phone}, bio: ${_this.bio}, consultationMinutes: ${_this.consultationMinutes}, active: ${_this.active}, specialties: ${_this.specialties})';
}


}

/// @nodoc
abstract mixin class $AdminDoctorCopyWith<$Res>  {
  factory $AdminDoctorCopyWith(AdminDoctor value, $Res Function(AdminDoctor) _then) = _$AdminDoctorCopyWithImpl;
@useResult
$Res call({
 int id, int userId, String email, String firstName, String lastName, String licenseNumber, String? phone, String? bio, int consultationMinutes, bool active, List<SpecialtyRef> specialties
});




}
/// @nodoc
class _$AdminDoctorCopyWithImpl<$Res>
    implements $AdminDoctorCopyWith<$Res> {
  _$AdminDoctorCopyWithImpl(this._self, this._then);

  final AdminDoctor _self;
  final $Res Function(AdminDoctor) _then;

/// Create a copy of AdminDoctor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? phone = freezed,Object? bio = freezed,Object? consultationMinutes = null,Object? active = null,Object? specialties = null,}) {
  return _then(AdminDoctor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,specialties: null == specialties ? _self.specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminDoctor].
extension AdminDoctorPatterns on AdminDoctor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDoctor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDoctor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDoctor value)  $default,){
final _that = this;
switch (_that) {
case _AdminDoctor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDoctor value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDoctor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int userId,  String email,  String firstName,  String lastName,  String licenseNumber,  String? phone,  String? bio,  int consultationMinutes,  bool active,  List<SpecialtyRef> specialties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDoctor() when $default != null:
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.phone,_that.bio,_that.consultationMinutes,_that.active,_that.specialties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int userId,  String email,  String firstName,  String lastName,  String licenseNumber,  String? phone,  String? bio,  int consultationMinutes,  bool active,  List<SpecialtyRef> specialties)  $default,) {final _that = this;
switch (_that) {
case _AdminDoctor():
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.phone,_that.bio,_that.consultationMinutes,_that.active,_that.specialties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int userId,  String email,  String firstName,  String lastName,  String licenseNumber,  String? phone,  String? bio,  int consultationMinutes,  bool active,  List<SpecialtyRef> specialties)?  $default,) {final _that = this;
switch (_that) {
case _AdminDoctor() when $default != null:
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.licenseNumber,_that.phone,_that.bio,_that.consultationMinutes,_that.active,_that.specialties);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDoctor extends AdminDoctor {
  const _AdminDoctor({required this.id, required this.userId, required this.email, required this.firstName, required this.lastName, required this.licenseNumber, this.phone, this.bio, this.consultationMinutes = 30, required this.active,  List<SpecialtyRef> specialties = const []}): _specialties = specialties,super._();
  factory _AdminDoctor.fromJson(Map<String, dynamic> json) => _$AdminDoctorFromJson(json);

@override final  int id;
@override final  int userId;
@override final  String email;
@override final  String firstName;
@override final  String lastName;
@override final  String licenseNumber;
@override final  String? phone;
@override final  String? bio;
@override@JsonKey() final  int consultationMinutes;
@override final  bool active;
 final  List<SpecialtyRef> _specialties;
@override@JsonKey() List<SpecialtyRef> get specialties {
  if (_specialties is EqualUnmodifiableListView) return _specialties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_specialties);
}


/// Create a copy of AdminDoctor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDoctorCopyWith<_AdminDoctor> get copyWith => __$AdminDoctorCopyWithImpl<_AdminDoctor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDoctorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDoctor&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.licenseNumber, licenseNumber) || other.licenseNumber == licenseNumber)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.consultationMinutes, consultationMinutes) || other.consultationMinutes == consultationMinutes)&&(identical(other.active, active) || other.active == active)&&const DeepCollectionEquality().equals(other.specialties, _specialties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,email,firstName,lastName,licenseNumber,phone,bio,consultationMinutes,active,const DeepCollectionEquality().hash(_specialties));
}

@override
String toString() {
    return 'AdminDoctor(id: $id, userId: $userId, email: $email, firstName: $firstName, lastName: $lastName, licenseNumber: $licenseNumber, phone: $phone, bio: $bio, consultationMinutes: $consultationMinutes, active: $active, specialties: $specialties)';
}


}

/// @nodoc
abstract mixin class _$AdminDoctorCopyWith<$Res> implements $AdminDoctorCopyWith<$Res> {
  factory _$AdminDoctorCopyWith(_AdminDoctor value, $Res Function(_AdminDoctor) _then) = __$AdminDoctorCopyWithImpl;
@override @useResult
$Res call({
 int id, int userId, String email, String firstName, String lastName, String licenseNumber, String? phone, String? bio, int consultationMinutes, bool active, List<SpecialtyRef> specialties
});




}
/// @nodoc
class __$AdminDoctorCopyWithImpl<$Res>
    implements _$AdminDoctorCopyWith<$Res> {
  __$AdminDoctorCopyWithImpl(this._self, this._then);

  final _AdminDoctor _self;
  final $Res Function(_AdminDoctor) _then;

/// Create a copy of AdminDoctor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? licenseNumber = null,Object? phone = freezed,Object? bio = freezed,Object? consultationMinutes = null,Object? active = null,Object? specialties = null,}) {
  return _then(_AdminDoctor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,licenseNumber: null == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,consultationMinutes: null == consultationMinutes ? _self.consultationMinutes : consultationMinutes // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,specialties: null == specialties ? _self._specialties : specialties // ignore: cast_nullable_to_non_nullable
as List<SpecialtyRef>,
  ));
}


}


/// @nodoc
mixin _$AdminPatient {

 int get id; int get userId; String get email; String get firstName; String get lastName; DocumentType get documentType; String get documentNumber; String? get birthDate; String? get phone; Gender? get gender; String? get eps; bool get enabled;
/// Create a copy of AdminPatient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminPatientCopyWith<AdminPatient> get copyWith => _$AdminPatientCopyWithImpl<AdminPatient>(this as AdminPatient, _$identity);

  /// Serializes this AdminPatient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminPatient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminPatient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.documentType, _this.documentType) || other.documentType == _this.documentType)&&(identical(other.documentNumber, _this.documentNumber) || other.documentNumber == _this.documentNumber)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.eps, _this.eps) || other.eps == _this.eps)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminPatient;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.email,_this.firstName,_this.lastName,_this.documentType,_this.documentNumber,_this.birthDate,_this.phone,_this.gender,_this.eps,_this.enabled);
}

@override
String toString() {
  final _this = this as AdminPatient;
  return 'AdminPatient(id: ${_this.id}, userId: ${_this.userId}, email: ${_this.email}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, documentType: ${_this.documentType}, documentNumber: ${_this.documentNumber}, birthDate: ${_this.birthDate}, phone: ${_this.phone}, gender: ${_this.gender}, eps: ${_this.eps}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $AdminPatientCopyWith<$Res>  {
  factory $AdminPatientCopyWith(AdminPatient value, $Res Function(AdminPatient) _then) = _$AdminPatientCopyWithImpl;
@useResult
$Res call({
 int id, int userId, String email, String firstName, String lastName, DocumentType documentType, String documentNumber, String? birthDate, String? phone, Gender? gender, String? eps, bool enabled
});




}
/// @nodoc
class _$AdminPatientCopyWithImpl<$Res>
    implements $AdminPatientCopyWith<$Res> {
  _$AdminPatientCopyWithImpl(this._self, this._then);

  final AdminPatient _self;
  final $Res Function(AdminPatient) _then;

/// Create a copy of AdminPatient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? documentType = null,Object? documentNumber = null,Object? birthDate = freezed,Object? phone = freezed,Object? gender = freezed,Object? eps = freezed,Object? enabled = null,}) {
  return _then(AdminPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: null == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType,documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminPatient].
extension AdminPatientPatterns on AdminPatient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminPatient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminPatient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminPatient value)  $default,){
final _that = this;
switch (_that) {
case _AdminPatient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminPatient value)?  $default,){
final _that = this;
switch (_that) {
case _AdminPatient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int userId,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminPatient() when $default != null:
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int userId,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _AdminPatient():
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int userId,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _AdminPatient() when $default != null:
return $default(_that.id,_that.userId,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminPatient extends AdminPatient {
  const _AdminPatient({required this.id, required this.userId, required this.email, required this.firstName, required this.lastName, required this.documentType, required this.documentNumber, this.birthDate, this.phone, this.gender, this.eps, required this.enabled}): super._();
  factory _AdminPatient.fromJson(Map<String, dynamic> json) => _$AdminPatientFromJson(json);

@override final  int id;
@override final  int userId;
@override final  String email;
@override final  String firstName;
@override final  String lastName;
@override final  DocumentType documentType;
@override final  String documentNumber;
@override final  String? birthDate;
@override final  String? phone;
@override final  Gender? gender;
@override final  String? eps;
@override final  bool enabled;

/// Create a copy of AdminPatient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminPatientCopyWith<_AdminPatient> get copyWith => __$AdminPatientCopyWithImpl<_AdminPatient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminPatientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminPatient&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.documentType, documentType) || other.documentType == documentType)&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.eps, eps) || other.eps == eps)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,email,firstName,lastName,documentType,documentNumber,birthDate,phone,gender,eps,enabled);
}

@override
String toString() {
    return 'AdminPatient(id: $id, userId: $userId, email: $email, firstName: $firstName, lastName: $lastName, documentType: $documentType, documentNumber: $documentNumber, birthDate: $birthDate, phone: $phone, gender: $gender, eps: $eps, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$AdminPatientCopyWith<$Res> implements $AdminPatientCopyWith<$Res> {
  factory _$AdminPatientCopyWith(_AdminPatient value, $Res Function(_AdminPatient) _then) = __$AdminPatientCopyWithImpl;
@override @useResult
$Res call({
 int id, int userId, String email, String firstName, String lastName, DocumentType documentType, String documentNumber, String? birthDate, String? phone, Gender? gender, String? eps, bool enabled
});




}
/// @nodoc
class __$AdminPatientCopyWithImpl<$Res>
    implements _$AdminPatientCopyWith<$Res> {
  __$AdminPatientCopyWithImpl(this._self, this._then);

  final _AdminPatient _self;
  final $Res Function(_AdminPatient) _then;

/// Create a copy of AdminPatient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? documentType = null,Object? documentNumber = null,Object? birthDate = freezed,Object? phone = freezed,Object? gender = freezed,Object? eps = freezed,Object? enabled = null,}) {
  return _then(_AdminPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: null == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType,documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AdminSpecialty {

 int get id; String get name; String? get description; String? get icon; bool get active; int get doctorCount;
/// Create a copy of AdminSpecialty
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSpecialtyCopyWith<AdminSpecialty> get copyWith => _$AdminSpecialtyCopyWithImpl<AdminSpecialty>(this as AdminSpecialty, _$identity);

  /// Serializes this AdminSpecialty to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminSpecialty;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSpecialty&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.doctorCount, _this.doctorCount) || other.doctorCount == _this.doctorCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminSpecialty;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.icon,_this.active,_this.doctorCount);
}

@override
String toString() {
  final _this = this as AdminSpecialty;
  return 'AdminSpecialty(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, icon: ${_this.icon}, active: ${_this.active}, doctorCount: ${_this.doctorCount})';
}


}

/// @nodoc
abstract mixin class $AdminSpecialtyCopyWith<$Res>  {
  factory $AdminSpecialtyCopyWith(AdminSpecialty value, $Res Function(AdminSpecialty) _then) = _$AdminSpecialtyCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? description, String? icon, bool active, int doctorCount
});




}
/// @nodoc
class _$AdminSpecialtyCopyWithImpl<$Res>
    implements $AdminSpecialtyCopyWith<$Res> {
  _$AdminSpecialtyCopyWithImpl(this._self, this._then);

  final AdminSpecialty _self;
  final $Res Function(AdminSpecialty) _then;

/// Create a copy of AdminSpecialty
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? icon = freezed,Object? active = null,Object? doctorCount = null,}) {
  return _then(AdminSpecialty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,doctorCount: null == doctorCount ? _self.doctorCount : doctorCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminSpecialty].
extension AdminSpecialtyPatterns on AdminSpecialty {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminSpecialty value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminSpecialty() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminSpecialty value)  $default,){
final _that = this;
switch (_that) {
case _AdminSpecialty():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminSpecialty value)?  $default,){
final _that = this;
switch (_that) {
case _AdminSpecialty() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  String? icon,  bool active,  int doctorCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminSpecialty() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.active,_that.doctorCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  String? icon,  bool active,  int doctorCount)  $default,) {final _that = this;
switch (_that) {
case _AdminSpecialty():
return $default(_that.id,_that.name,_that.description,_that.icon,_that.active,_that.doctorCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? description,  String? icon,  bool active,  int doctorCount)?  $default,) {final _that = this;
switch (_that) {
case _AdminSpecialty() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.active,_that.doctorCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminSpecialty implements AdminSpecialty {
  const _AdminSpecialty({required this.id, required this.name, this.description, this.icon, required this.active, this.doctorCount = 0});
  factory _AdminSpecialty.fromJson(Map<String, dynamic> json) => _$AdminSpecialtyFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? description;
@override final  String? icon;
@override final  bool active;
@override@JsonKey() final  int doctorCount;

/// Create a copy of AdminSpecialty
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminSpecialtyCopyWith<_AdminSpecialty> get copyWith => __$AdminSpecialtyCopyWithImpl<_AdminSpecialty>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminSpecialtyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminSpecialty&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.active, active) || other.active == active)&&(identical(other.doctorCount, doctorCount) || other.doctorCount == doctorCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,icon,active,doctorCount);
}

@override
String toString() {
    return 'AdminSpecialty(id: $id, name: $name, description: $description, icon: $icon, active: $active, doctorCount: $doctorCount)';
}


}

/// @nodoc
abstract mixin class _$AdminSpecialtyCopyWith<$Res> implements $AdminSpecialtyCopyWith<$Res> {
  factory _$AdminSpecialtyCopyWith(_AdminSpecialty value, $Res Function(_AdminSpecialty) _then) = __$AdminSpecialtyCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? description, String? icon, bool active, int doctorCount
});




}
/// @nodoc
class __$AdminSpecialtyCopyWithImpl<$Res>
    implements _$AdminSpecialtyCopyWith<$Res> {
  __$AdminSpecialtyCopyWithImpl(this._self, this._then);

  final _AdminSpecialty _self;
  final $Res Function(_AdminSpecialty) _then;

/// Create a copy of AdminSpecialty
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? icon = freezed,Object? active = null,Object? doctorCount = null,}) {
  return _then(_AdminSpecialty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,doctorCount: null == doctorCount ? _self.doctorCount : doctorCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
