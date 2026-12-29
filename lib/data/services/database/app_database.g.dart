// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VehiclesTable extends Vehicles
    with TableInfo<$VehiclesTable, VehicleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plateNumberMeta = const VerificationMeta(
    'plateNumber',
  );
  @override
  late final GeneratedColumn<String> plateNumber = GeneratedColumn<String>(
    'plate_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FuelType, String> fuelType =
      GeneratedColumn<String>(
        'fuel_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FuelType>($VehiclesTable.$converterfuelType);
  @override
  late final GeneratedColumnWithTypeConverter<FuelUnit, String> fuelUnit =
      GeneratedColumn<String>(
        'fuel_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FuelUnit>($VehiclesTable.$converterfuelUnit);
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<int> purchaseDate = GeneratedColumn<int>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseOdometerMeta = const VerificationMeta(
    'purchaseOdometer',
  );
  @override
  late final GeneratedColumn<int> purchaseOdometer = GeneratedColumn<int>(
    'purchase_odometer',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#4CAF50'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    plateNumber,
    brand,
    model,
    year,
    fuelType,
    fuelUnit,
    purchaseDate,
    purchaseOdometer,
    color,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plate_number')) {
      context.handle(
        _plateNumberMeta,
        plateNumber.isAcceptableOrUnknown(
          data['plate_number']!,
          _plateNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plateNumberMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('purchase_odometer')) {
      context.handle(
        _purchaseOdometerMeta,
        purchaseOdometer.isAcceptableOrUnknown(
          data['purchase_odometer']!,
          _purchaseOdometerMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      plateNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_number'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      fuelType: $VehiclesTable.$converterfuelType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fuel_type'],
        )!,
      ),
      fuelUnit: $VehiclesTable.$converterfuelUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fuel_unit'],
        )!,
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_date'],
      ),
      purchaseOdometer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_odometer'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FuelType, String, String> $converterfuelType =
      const FuelTypeConverter();
  static JsonTypeConverter2<FuelUnit, String, String> $converterfuelUnit =
      const FuelUnitConverter();
}

class VehicleRow extends DataClass implements Insertable<VehicleRow> {
  final String id;
  final String plateNumber;
  final String brand;
  final String model;
  final int year;
  final FuelType fuelType;
  final FuelUnit fuelUnit;

  /// Epoch day.
  final int? purchaseDate;

  /// Kilometres.
  final int? purchaseOdometer;

  /// `#RRGGBB`.
  final String color;
  const VehicleRow({
    required this.id,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.fuelType,
    required this.fuelUnit,
    this.purchaseDate,
    this.purchaseOdometer,
    required this.color,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plate_number'] = Variable<String>(plateNumber);
    map['brand'] = Variable<String>(brand);
    map['model'] = Variable<String>(model);
    map['year'] = Variable<int>(year);
    {
      map['fuel_type'] = Variable<String>(
        $VehiclesTable.$converterfuelType.toSql(fuelType),
      );
    }
    {
      map['fuel_unit'] = Variable<String>(
        $VehiclesTable.$converterfuelUnit.toSql(fuelUnit),
      );
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<int>(purchaseDate);
    }
    if (!nullToAbsent || purchaseOdometer != null) {
      map['purchase_odometer'] = Variable<int>(purchaseOdometer);
    }
    map['color'] = Variable<String>(color);
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      plateNumber: Value(plateNumber),
      brand: Value(brand),
      model: Value(model),
      year: Value(year),
      fuelType: Value(fuelType),
      fuelUnit: Value(fuelUnit),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchaseOdometer: purchaseOdometer == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseOdometer),
      color: Value(color),
    );
  }

  factory VehicleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleRow(
      id: serializer.fromJson<String>(json['id']),
      plateNumber: serializer.fromJson<String>(json['plate_number']),
      brand: serializer.fromJson<String>(json['brand']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int>(json['year']),
      fuelType: $VehiclesTable.$converterfuelType.fromJson(
        serializer.fromJson<String>(json['fuel_type']),
      ),
      fuelUnit: $VehiclesTable.$converterfuelUnit.fromJson(
        serializer.fromJson<String>(json['fuel_unit']),
      ),
      purchaseDate: serializer.fromJson<int?>(json['purchase_date']),
      purchaseOdometer: serializer.fromJson<int?>(json['purchase_odometer']),
      color: serializer.fromJson<String>(json['color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'plate_number': serializer.toJson<String>(plateNumber),
      'brand': serializer.toJson<String>(brand),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int>(year),
      'fuel_type': serializer.toJson<String>(
        $VehiclesTable.$converterfuelType.toJson(fuelType),
      ),
      'fuel_unit': serializer.toJson<String>(
        $VehiclesTable.$converterfuelUnit.toJson(fuelUnit),
      ),
      'purchase_date': serializer.toJson<int?>(purchaseDate),
      'purchase_odometer': serializer.toJson<int?>(purchaseOdometer),
      'color': serializer.toJson<String>(color),
    };
  }

  VehicleRow copyWith({
    String? id,
    String? plateNumber,
    String? brand,
    String? model,
    int? year,
    FuelType? fuelType,
    FuelUnit? fuelUnit,
    Value<int?> purchaseDate = const Value.absent(),
    Value<int?> purchaseOdometer = const Value.absent(),
    String? color,
  }) => VehicleRow(
    id: id ?? this.id,
    plateNumber: plateNumber ?? this.plateNumber,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    year: year ?? this.year,
    fuelType: fuelType ?? this.fuelType,
    fuelUnit: fuelUnit ?? this.fuelUnit,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    purchaseOdometer: purchaseOdometer.present
        ? purchaseOdometer.value
        : this.purchaseOdometer,
    color: color ?? this.color,
  );
  VehicleRow copyWithCompanion(VehiclesCompanion data) {
    return VehicleRow(
      id: data.id.present ? data.id.value : this.id,
      plateNumber: data.plateNumber.present
          ? data.plateNumber.value
          : this.plateNumber,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      fuelType: data.fuelType.present ? data.fuelType.value : this.fuelType,
      fuelUnit: data.fuelUnit.present ? data.fuelUnit.value : this.fuelUnit,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchaseOdometer: data.purchaseOdometer.present
          ? data.purchaseOdometer.value
          : this.purchaseOdometer,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRow(')
          ..write('id: $id, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('fuelType: $fuelType, ')
          ..write('fuelUnit: $fuelUnit, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseOdometer: $purchaseOdometer, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    plateNumber,
    brand,
    model,
    year,
    fuelType,
    fuelUnit,
    purchaseDate,
    purchaseOdometer,
    color,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleRow &&
          other.id == this.id &&
          other.plateNumber == this.plateNumber &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.year == this.year &&
          other.fuelType == this.fuelType &&
          other.fuelUnit == this.fuelUnit &&
          other.purchaseDate == this.purchaseDate &&
          other.purchaseOdometer == this.purchaseOdometer &&
          other.color == this.color);
}

class VehiclesCompanion extends UpdateCompanion<VehicleRow> {
  final Value<String> id;
  final Value<String> plateNumber;
  final Value<String> brand;
  final Value<String> model;
  final Value<int> year;
  final Value<FuelType> fuelType;
  final Value<FuelUnit> fuelUnit;
  final Value<int?> purchaseDate;
  final Value<int?> purchaseOdometer;
  final Value<String> color;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.fuelUnit = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchaseOdometer = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    required String id,
    required String plateNumber,
    required String brand,
    required String model,
    required int year,
    required FuelType fuelType,
    required FuelUnit fuelUnit,
    this.purchaseDate = const Value.absent(),
    this.purchaseOdometer = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       plateNumber = Value(plateNumber),
       brand = Value(brand),
       model = Value(model),
       year = Value(year),
       fuelType = Value(fuelType),
       fuelUnit = Value(fuelUnit);
  static Insertable<VehicleRow> custom({
    Expression<String>? id,
    Expression<String>? plateNumber,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<int>? year,
    Expression<String>? fuelType,
    Expression<String>? fuelUnit,
    Expression<int>? purchaseDate,
    Expression<int>? purchaseOdometer,
    Expression<String>? color,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plateNumber != null) 'plate_number': plateNumber,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (fuelType != null) 'fuel_type': fuelType,
      if (fuelUnit != null) 'fuel_unit': fuelUnit,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchaseOdometer != null) 'purchase_odometer': purchaseOdometer,
      if (color != null) 'color': color,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String>? id,
    Value<String>? plateNumber,
    Value<String>? brand,
    Value<String>? model,
    Value<int>? year,
    Value<FuelType>? fuelType,
    Value<FuelUnit>? fuelUnit,
    Value<int?>? purchaseDate,
    Value<int?>? purchaseOdometer,
    Value<String>? color,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      fuelType: fuelType ?? this.fuelType,
      fuelUnit: fuelUnit ?? this.fuelUnit,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchaseOdometer: purchaseOdometer ?? this.purchaseOdometer,
      color: color ?? this.color,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (plateNumber.present) {
      map['plate_number'] = Variable<String>(plateNumber.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (fuelType.present) {
      map['fuel_type'] = Variable<String>(
        $VehiclesTable.$converterfuelType.toSql(fuelType.value),
      );
    }
    if (fuelUnit.present) {
      map['fuel_unit'] = Variable<String>(
        $VehiclesTable.$converterfuelUnit.toSql(fuelUnit.value),
      );
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<int>(purchaseDate.value);
    }
    if (purchaseOdometer.present) {
      map['purchase_odometer'] = Variable<int>(purchaseOdometer.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('fuelType: $fuelType, ')
          ..write('fuelUnit: $fuelUnit, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseOdometer: $purchaseOdometer, ')
          ..write('color: $color, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleRefuelsTable extends VehicleRefuels
    with TableInfo<$VehicleRefuelsTable, VehicleRefuelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleRefuelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _litersMeta = const VerificationMeta('liters');
  @override
  late final GeneratedColumn<double> liters = GeneratedColumn<double>(
    'liters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<double> totalPrice = GeneratedColumn<double>(
    'total_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tankStatusMeta = const VerificationMeta(
    'tankStatus',
  );
  @override
  late final GeneratedColumn<int> tankStatus = GeneratedColumn<int>(
    'tank_status',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _odometerMeta = const VerificationMeta(
    'odometer',
  );
  @override
  late final GeneratedColumn<int> odometer = GeneratedColumn<int>(
    'odometer',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    date,
    unitPrice,
    liters,
    totalPrice,
    tankStatus,
    place,
    odometer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_refuels';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleRefuelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('liters')) {
      context.handle(
        _litersMeta,
        liters.isAcceptableOrUnknown(data['liters']!, _litersMeta),
      );
    } else if (isInserting) {
      context.missing(_litersMeta);
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPriceMeta);
    }
    if (data.containsKey('tank_status')) {
      context.handle(
        _tankStatusMeta,
        tankStatus.isAcceptableOrUnknown(data['tank_status']!, _tankStatusMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('odometer')) {
      context.handle(
        _odometerMeta,
        odometer.isAcceptableOrUnknown(data['odometer']!, _odometerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleRefuelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleRefuelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      liters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}liters'],
      )!,
      totalPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_price'],
      )!,
      tankStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tank_status'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      odometer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer'],
      ),
    );
  }

  @override
  $VehicleRefuelsTable createAlias(String alias) {
    return $VehicleRefuelsTable(attachedDatabase, alias);
  }
}

class VehicleRefuelRow extends DataClass
    implements Insertable<VehicleRefuelRow> {
  final String id;
  final String vehicleId;

  /// Epoch day.
  final int date;

  /// Euro per unit of fuel.
  final double unitPrice;
  final double liters;

  /// Euro, stored as entered (not computed by the database).
  final double totalPrice;

  /// Tank fill level after refuelling, 0..100 %.
  final int? tankStatus;
  final String? place;

  /// Kilometres.
  final int? odometer;
  const VehicleRefuelRow({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.unitPrice,
    required this.liters,
    required this.totalPrice,
    this.tankStatus,
    this.place,
    this.odometer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['date'] = Variable<int>(date);
    map['unit_price'] = Variable<double>(unitPrice);
    map['liters'] = Variable<double>(liters);
    map['total_price'] = Variable<double>(totalPrice);
    if (!nullToAbsent || tankStatus != null) {
      map['tank_status'] = Variable<int>(tankStatus);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || odometer != null) {
      map['odometer'] = Variable<int>(odometer);
    }
    return map;
  }

  VehicleRefuelsCompanion toCompanion(bool nullToAbsent) {
    return VehicleRefuelsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      date: Value(date),
      unitPrice: Value(unitPrice),
      liters: Value(liters),
      totalPrice: Value(totalPrice),
      tankStatus: tankStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(tankStatus),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      odometer: odometer == null && nullToAbsent
          ? const Value.absent()
          : Value(odometer),
    );
  }

  factory VehicleRefuelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleRefuelRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      date: serializer.fromJson<int>(json['date']),
      unitPrice: serializer.fromJson<double>(json['unit_price']),
      liters: serializer.fromJson<double>(json['liters']),
      totalPrice: serializer.fromJson<double>(json['total_price']),
      tankStatus: serializer.fromJson<int?>(json['tank_status']),
      place: serializer.fromJson<String?>(json['place']),
      odometer: serializer.fromJson<int?>(json['odometer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'date': serializer.toJson<int>(date),
      'unit_price': serializer.toJson<double>(unitPrice),
      'liters': serializer.toJson<double>(liters),
      'total_price': serializer.toJson<double>(totalPrice),
      'tank_status': serializer.toJson<int?>(tankStatus),
      'place': serializer.toJson<String?>(place),
      'odometer': serializer.toJson<int?>(odometer),
    };
  }

  VehicleRefuelRow copyWith({
    String? id,
    String? vehicleId,
    int? date,
    double? unitPrice,
    double? liters,
    double? totalPrice,
    Value<int?> tankStatus = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<int?> odometer = const Value.absent(),
  }) => VehicleRefuelRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    unitPrice: unitPrice ?? this.unitPrice,
    liters: liters ?? this.liters,
    totalPrice: totalPrice ?? this.totalPrice,
    tankStatus: tankStatus.present ? tankStatus.value : this.tankStatus,
    place: place.present ? place.value : this.place,
    odometer: odometer.present ? odometer.value : this.odometer,
  );
  VehicleRefuelRow copyWithCompanion(VehicleRefuelsCompanion data) {
    return VehicleRefuelRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      date: data.date.present ? data.date.value : this.date,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      liters: data.liters.present ? data.liters.value : this.liters,
      totalPrice: data.totalPrice.present
          ? data.totalPrice.value
          : this.totalPrice,
      tankStatus: data.tankStatus.present
          ? data.tankStatus.value
          : this.tankStatus,
      place: data.place.present ? data.place.value : this.place,
      odometer: data.odometer.present ? data.odometer.value : this.odometer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRefuelRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('liters: $liters, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('tankStatus: $tankStatus, ')
          ..write('place: $place, ')
          ..write('odometer: $odometer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    unitPrice,
    liters,
    totalPrice,
    tankStatus,
    place,
    odometer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleRefuelRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.date == this.date &&
          other.unitPrice == this.unitPrice &&
          other.liters == this.liters &&
          other.totalPrice == this.totalPrice &&
          other.tankStatus == this.tankStatus &&
          other.place == this.place &&
          other.odometer == this.odometer);
}

class VehicleRefuelsCompanion extends UpdateCompanion<VehicleRefuelRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<int> date;
  final Value<double> unitPrice;
  final Value<double> liters;
  final Value<double> totalPrice;
  final Value<int?> tankStatus;
  final Value<String?> place;
  final Value<int?> odometer;
  final Value<int> rowid;
  const VehicleRefuelsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.date = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.liters = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.tankStatus = const Value.absent(),
    this.place = const Value.absent(),
    this.odometer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleRefuelsCompanion.insert({
    required String id,
    required String vehicleId,
    required int date,
    required double unitPrice,
    required double liters,
    required double totalPrice,
    this.tankStatus = const Value.absent(),
    this.place = const Value.absent(),
    this.odometer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       date = Value(date),
       unitPrice = Value(unitPrice),
       liters = Value(liters),
       totalPrice = Value(totalPrice);
  static Insertable<VehicleRefuelRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<int>? date,
    Expression<double>? unitPrice,
    Expression<double>? liters,
    Expression<double>? totalPrice,
    Expression<int>? tankStatus,
    Expression<String>? place,
    Expression<int>? odometer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (date != null) 'date': date,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (liters != null) 'liters': liters,
      if (totalPrice != null) 'total_price': totalPrice,
      if (tankStatus != null) 'tank_status': tankStatus,
      if (place != null) 'place': place,
      if (odometer != null) 'odometer': odometer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleRefuelsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<int>? date,
    Value<double>? unitPrice,
    Value<double>? liters,
    Value<double>? totalPrice,
    Value<int?>? tankStatus,
    Value<String?>? place,
    Value<int?>? odometer,
    Value<int>? rowid,
  }) {
    return VehicleRefuelsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      unitPrice: unitPrice ?? this.unitPrice,
      liters: liters ?? this.liters,
      totalPrice: totalPrice ?? this.totalPrice,
      tankStatus: tankStatus ?? this.tankStatus,
      place: place ?? this.place,
      odometer: odometer ?? this.odometer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (liters.present) {
      map['liters'] = Variable<double>(liters.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<double>(totalPrice.value);
    }
    if (tankStatus.present) {
      map['tank_status'] = Variable<int>(tankStatus.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (odometer.present) {
      map['odometer'] = Variable<int>(odometer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRefuelsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('liters: $liters, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('tankStatus: $tankStatus, ')
          ..write('place: $place, ')
          ..write('odometer: $odometer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleServiceTypesTable extends VehicleServiceTypes
    with TableInfo<$VehicleServiceTypesTable, VehicleServiceTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleServiceTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, icon, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_service_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleServiceTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleServiceTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleServiceTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
    );
  }

  @override
  $VehicleServiceTypesTable createAlias(String alias) {
    return $VehicleServiceTypesTable(attachedDatabase, alias);
  }
}

class VehicleServiceTypeRow extends DataClass
    implements Insertable<VehicleServiceTypeRow> {
  final String id;

  /// Icon key, e.g. `mdi-car-wrench`.
  final String icon;
  final String label;
  const VehicleServiceTypeRow({
    required this.id,
    required this.icon,
    required this.label,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['icon'] = Variable<String>(icon);
    map['label'] = Variable<String>(label);
    return map;
  }

  VehicleServiceTypesCompanion toCompanion(bool nullToAbsent) {
    return VehicleServiceTypesCompanion(
      id: Value(id),
      icon: Value(icon),
      label: Value(label),
    );
  }

  factory VehicleServiceTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleServiceTypeRow(
      id: serializer.fromJson<String>(json['id']),
      icon: serializer.fromJson<String>(json['icon']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'icon': serializer.toJson<String>(icon),
      'label': serializer.toJson<String>(label),
    };
  }

  VehicleServiceTypeRow copyWith({String? id, String? icon, String? label}) =>
      VehicleServiceTypeRow(
        id: id ?? this.id,
        icon: icon ?? this.icon,
        label: label ?? this.label,
      );
  VehicleServiceTypeRow copyWithCompanion(VehicleServiceTypesCompanion data) {
    return VehicleServiceTypeRow(
      id: data.id.present ? data.id.value : this.id,
      icon: data.icon.present ? data.icon.value : this.icon,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServiceTypeRow(')
          ..write('id: $id, ')
          ..write('icon: $icon, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, icon, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleServiceTypeRow &&
          other.id == this.id &&
          other.icon == this.icon &&
          other.label == this.label);
}

class VehicleServiceTypesCompanion
    extends UpdateCompanion<VehicleServiceTypeRow> {
  final Value<String> id;
  final Value<String> icon;
  final Value<String> label;
  final Value<int> rowid;
  const VehicleServiceTypesCompanion({
    this.id = const Value.absent(),
    this.icon = const Value.absent(),
    this.label = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleServiceTypesCompanion.insert({
    required String id,
    required String icon,
    required String label,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       icon = Value(icon),
       label = Value(label);
  static Insertable<VehicleServiceTypeRow> custom({
    Expression<String>? id,
    Expression<String>? icon,
    Expression<String>? label,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (icon != null) 'icon': icon,
      if (label != null) 'label': label,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleServiceTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? icon,
    Value<String>? label,
    Value<int>? rowid,
  }) {
    return VehicleServiceTypesCompanion(
      id: id ?? this.id,
      icon: icon ?? this.icon,
      label: label ?? this.label,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServiceTypesCompanion(')
          ..write('id: $id, ')
          ..write('icon: $icon, ')
          ..write('label: $label, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleServicesTable extends VehicleServices
    with TableInfo<$VehicleServicesTable, VehicleServiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleServicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleServiceTypeIdMeta =
      const VerificationMeta('vehicleServiceTypeId');
  @override
  late final GeneratedColumn<String> vehicleServiceTypeId =
      GeneratedColumn<String>(
        'vehicle_service_type_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _odometerMeta = const VerificationMeta(
    'odometer',
  );
  @override
  late final GeneratedColumn<int> odometer = GeneratedColumn<int>(
    'odometer',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    vehicleServiceTypeId,
    date,
    amount,
    place,
    notes,
    odometer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_services';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleServiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('vehicle_service_type_id')) {
      context.handle(
        _vehicleServiceTypeIdMeta,
        vehicleServiceTypeId.isAcceptableOrUnknown(
          data['vehicle_service_type_id']!,
          _vehicleServiceTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vehicleServiceTypeIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('odometer')) {
      context.handle(
        _odometerMeta,
        odometer.isAcceptableOrUnknown(data['odometer']!, _odometerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleServiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleServiceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      vehicleServiceTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_service_type_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      odometer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer'],
      ),
    );
  }

  @override
  $VehicleServicesTable createAlias(String alias) {
    return $VehicleServicesTable(attachedDatabase, alias);
  }
}

class VehicleServiceRow extends DataClass
    implements Insertable<VehicleServiceRow> {
  final String id;
  final String vehicleId;
  final String vehicleServiceTypeId;

  /// Epoch day.
  final int date;

  /// Euro.
  final double amount;
  final String? place;
  final String? notes;

  /// Kilometres.
  final int? odometer;
  const VehicleServiceRow({
    required this.id,
    required this.vehicleId,
    required this.vehicleServiceTypeId,
    required this.date,
    required this.amount,
    this.place,
    this.notes,
    this.odometer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['vehicle_service_type_id'] = Variable<String>(vehicleServiceTypeId);
    map['date'] = Variable<int>(date);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || odometer != null) {
      map['odometer'] = Variable<int>(odometer);
    }
    return map;
  }

  VehicleServicesCompanion toCompanion(bool nullToAbsent) {
    return VehicleServicesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      vehicleServiceTypeId: Value(vehicleServiceTypeId),
      date: Value(date),
      amount: Value(amount),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      odometer: odometer == null && nullToAbsent
          ? const Value.absent()
          : Value(odometer),
    );
  }

  factory VehicleServiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleServiceRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      vehicleServiceTypeId: serializer.fromJson<String>(
        json['vehicle_service_type_id'],
      ),
      date: serializer.fromJson<int>(json['date']),
      amount: serializer.fromJson<double>(json['amount']),
      place: serializer.fromJson<String?>(json['place']),
      notes: serializer.fromJson<String?>(json['notes']),
      odometer: serializer.fromJson<int?>(json['odometer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'vehicle_service_type_id': serializer.toJson<String>(
        vehicleServiceTypeId,
      ),
      'date': serializer.toJson<int>(date),
      'amount': serializer.toJson<double>(amount),
      'place': serializer.toJson<String?>(place),
      'notes': serializer.toJson<String?>(notes),
      'odometer': serializer.toJson<int?>(odometer),
    };
  }

  VehicleServiceRow copyWith({
    String? id,
    String? vehicleId,
    String? vehicleServiceTypeId,
    int? date,
    double? amount,
    Value<String?> place = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> odometer = const Value.absent(),
  }) => VehicleServiceRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    place: place.present ? place.value : this.place,
    notes: notes.present ? notes.value : this.notes,
    odometer: odometer.present ? odometer.value : this.odometer,
  );
  VehicleServiceRow copyWithCompanion(VehicleServicesCompanion data) {
    return VehicleServiceRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      vehicleServiceTypeId: data.vehicleServiceTypeId.present
          ? data.vehicleServiceTypeId.value
          : this.vehicleServiceTypeId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      place: data.place.present ? data.place.value : this.place,
      notes: data.notes.present ? data.notes.value : this.notes,
      odometer: data.odometer.present ? data.odometer.value : this.odometer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServiceRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleServiceTypeId: $vehicleServiceTypeId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('place: $place, ')
          ..write('notes: $notes, ')
          ..write('odometer: $odometer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    vehicleServiceTypeId,
    date,
    amount,
    place,
    notes,
    odometer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleServiceRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.vehicleServiceTypeId == this.vehicleServiceTypeId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.place == this.place &&
          other.notes == this.notes &&
          other.odometer == this.odometer);
}

class VehicleServicesCompanion extends UpdateCompanion<VehicleServiceRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> vehicleServiceTypeId;
  final Value<int> date;
  final Value<double> amount;
  final Value<String?> place;
  final Value<String?> notes;
  final Value<int?> odometer;
  final Value<int> rowid;
  const VehicleServicesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.vehicleServiceTypeId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.place = const Value.absent(),
    this.notes = const Value.absent(),
    this.odometer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleServicesCompanion.insert({
    required String id,
    required String vehicleId,
    required String vehicleServiceTypeId,
    required int date,
    required double amount,
    this.place = const Value.absent(),
    this.notes = const Value.absent(),
    this.odometer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       vehicleServiceTypeId = Value(vehicleServiceTypeId),
       date = Value(date),
       amount = Value(amount);
  static Insertable<VehicleServiceRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? vehicleServiceTypeId,
    Expression<int>? date,
    Expression<double>? amount,
    Expression<String>? place,
    Expression<String>? notes,
    Expression<int>? odometer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (vehicleServiceTypeId != null)
        'vehicle_service_type_id': vehicleServiceTypeId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (place != null) 'place': place,
      if (notes != null) 'notes': notes,
      if (odometer != null) 'odometer': odometer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleServicesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? vehicleServiceTypeId,
    Value<int>? date,
    Value<double>? amount,
    Value<String?>? place,
    Value<String?>? notes,
    Value<int?>? odometer,
    Value<int>? rowid,
  }) {
    return VehicleServicesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      place: place ?? this.place,
      notes: notes ?? this.notes,
      odometer: odometer ?? this.odometer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (vehicleServiceTypeId.present) {
      map['vehicle_service_type_id'] = Variable<String>(
        vehicleServiceTypeId.value,
      );
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (odometer.present) {
      map['odometer'] = Variable<int>(odometer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServicesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleServiceTypeId: $vehicleServiceTypeId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('place: $place, ')
          ..write('notes: $notes, ')
          ..write('odometer: $odometer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleServiceRemindersTable extends VehicleServiceReminders
    with TableInfo<$VehicleServiceRemindersTable, VehicleServiceReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleServiceRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleServiceTypeIdMeta =
      const VerificationMeta('vehicleServiceTypeId');
  @override
  late final GeneratedColumn<String> vehicleServiceTypeId =
      GeneratedColumn<String>(
        'vehicle_service_type_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _everyMeta = const VerificationMeta('every');
  @override
  late final GeneratedColumn<int> every = GeneratedColumn<int>(
    'every',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalValueMeta = const VerificationMeta(
    'intervalValue',
  );
  @override
  late final GeneratedColumn<int> intervalValue = GeneratedColumn<int>(
    'interval_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IntervalUnit?, String>
  intervalUnit =
      GeneratedColumn<String>(
        'interval_unit',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<IntervalUnit?>(
        $VehicleServiceRemindersTable.$converterintervalUnitn,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    vehicleServiceTypeId,
    every,
    intervalValue,
    intervalUnit,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_service_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleServiceReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('vehicle_service_type_id')) {
      context.handle(
        _vehicleServiceTypeIdMeta,
        vehicleServiceTypeId.isAcceptableOrUnknown(
          data['vehicle_service_type_id']!,
          _vehicleServiceTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vehicleServiceTypeIdMeta);
    }
    if (data.containsKey('every')) {
      context.handle(
        _everyMeta,
        every.isAcceptableOrUnknown(data['every']!, _everyMeta),
      );
    }
    if (data.containsKey('interval_value')) {
      context.handle(
        _intervalValueMeta,
        intervalValue.isAcceptableOrUnknown(
          data['interval_value']!,
          _intervalValueMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleServiceReminderRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleServiceReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      vehicleServiceTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_service_type_id'],
      )!,
      every: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every'],
      ),
      intervalValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_value'],
      ),
      intervalUnit: $VehicleServiceRemindersTable.$converterintervalUnitn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}interval_unit'],
            ),
          ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VehicleServiceRemindersTable createAlias(String alias) {
    return $VehicleServiceRemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IntervalUnit, String, String>
  $converterintervalUnit = const IntervalUnitConverter();
  static JsonTypeConverter2<IntervalUnit?, String?, String?>
  $converterintervalUnitn = JsonTypeConverter2.asNullable(
    $converterintervalUnit,
  );
}

class VehicleServiceReminderRow extends DataClass
    implements Insertable<VehicleServiceReminderRow> {
  final String id;
  final String vehicleId;
  final String vehicleServiceTypeId;

  /// Reminder interval in kilometres; null for a time-only reminder.
  final int? every;

  /// How many [intervalUnit]s between two services.
  final int? intervalValue;

  /// `DAYS`, `MONTHS` or `YEARS`.
  final IntervalUnit? intervalUnit;

  /// Epoch day the reminder was created.
  final int createdAt;
  const VehicleServiceReminderRow({
    required this.id,
    required this.vehicleId,
    required this.vehicleServiceTypeId,
    this.every,
    this.intervalValue,
    this.intervalUnit,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['vehicle_service_type_id'] = Variable<String>(vehicleServiceTypeId);
    if (!nullToAbsent || every != null) {
      map['every'] = Variable<int>(every);
    }
    if (!nullToAbsent || intervalValue != null) {
      map['interval_value'] = Variable<int>(intervalValue);
    }
    if (!nullToAbsent || intervalUnit != null) {
      map['interval_unit'] = Variable<String>(
        $VehicleServiceRemindersTable.$converterintervalUnitn.toSql(
          intervalUnit,
        ),
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  VehicleServiceRemindersCompanion toCompanion(bool nullToAbsent) {
    return VehicleServiceRemindersCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      vehicleServiceTypeId: Value(vehicleServiceTypeId),
      every: every == null && nullToAbsent
          ? const Value.absent()
          : Value(every),
      intervalValue: intervalValue == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalValue),
      intervalUnit: intervalUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalUnit),
      createdAt: Value(createdAt),
    );
  }

  factory VehicleServiceReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleServiceReminderRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      vehicleServiceTypeId: serializer.fromJson<String>(
        json['vehicle_service_type_id'],
      ),
      every: serializer.fromJson<int?>(json['every']),
      intervalValue: serializer.fromJson<int?>(json['interval_value']),
      intervalUnit: $VehicleServiceRemindersTable.$converterintervalUnitn
          .fromJson(serializer.fromJson<String?>(json['interval_unit'])),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'vehicle_service_type_id': serializer.toJson<String>(
        vehicleServiceTypeId,
      ),
      'every': serializer.toJson<int?>(every),
      'interval_value': serializer.toJson<int?>(intervalValue),
      'interval_unit': serializer.toJson<String?>(
        $VehicleServiceRemindersTable.$converterintervalUnitn.toJson(
          intervalUnit,
        ),
      ),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  VehicleServiceReminderRow copyWith({
    String? id,
    String? vehicleId,
    String? vehicleServiceTypeId,
    Value<int?> every = const Value.absent(),
    Value<int?> intervalValue = const Value.absent(),
    Value<IntervalUnit?> intervalUnit = const Value.absent(),
    int? createdAt,
  }) => VehicleServiceReminderRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    every: every.present ? every.value : this.every,
    intervalValue: intervalValue.present
        ? intervalValue.value
        : this.intervalValue,
    intervalUnit: intervalUnit.present ? intervalUnit.value : this.intervalUnit,
    createdAt: createdAt ?? this.createdAt,
  );
  VehicleServiceReminderRow copyWithCompanion(
    VehicleServiceRemindersCompanion data,
  ) {
    return VehicleServiceReminderRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      vehicleServiceTypeId: data.vehicleServiceTypeId.present
          ? data.vehicleServiceTypeId.value
          : this.vehicleServiceTypeId,
      every: data.every.present ? data.every.value : this.every,
      intervalValue: data.intervalValue.present
          ? data.intervalValue.value
          : this.intervalValue,
      intervalUnit: data.intervalUnit.present
          ? data.intervalUnit.value
          : this.intervalUnit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServiceReminderRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleServiceTypeId: $vehicleServiceTypeId, ')
          ..write('every: $every, ')
          ..write('intervalValue: $intervalValue, ')
          ..write('intervalUnit: $intervalUnit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    vehicleServiceTypeId,
    every,
    intervalValue,
    intervalUnit,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleServiceReminderRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.vehicleServiceTypeId == this.vehicleServiceTypeId &&
          other.every == this.every &&
          other.intervalValue == this.intervalValue &&
          other.intervalUnit == this.intervalUnit &&
          other.createdAt == this.createdAt);
}

class VehicleServiceRemindersCompanion
    extends UpdateCompanion<VehicleServiceReminderRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> vehicleServiceTypeId;
  final Value<int?> every;
  final Value<int?> intervalValue;
  final Value<IntervalUnit?> intervalUnit;
  final Value<int> createdAt;
  final Value<int> rowid;
  const VehicleServiceRemindersCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.vehicleServiceTypeId = const Value.absent(),
    this.every = const Value.absent(),
    this.intervalValue = const Value.absent(),
    this.intervalUnit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleServiceRemindersCompanion.insert({
    required String id,
    required String vehicleId,
    required String vehicleServiceTypeId,
    this.every = const Value.absent(),
    this.intervalValue = const Value.absent(),
    this.intervalUnit = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       vehicleServiceTypeId = Value(vehicleServiceTypeId),
       createdAt = Value(createdAt);
  static Insertable<VehicleServiceReminderRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? vehicleServiceTypeId,
    Expression<int>? every,
    Expression<int>? intervalValue,
    Expression<String>? intervalUnit,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (vehicleServiceTypeId != null)
        'vehicle_service_type_id': vehicleServiceTypeId,
      if (every != null) 'every': every,
      if (intervalValue != null) 'interval_value': intervalValue,
      if (intervalUnit != null) 'interval_unit': intervalUnit,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleServiceRemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? vehicleServiceTypeId,
    Value<int?>? every,
    Value<int?>? intervalValue,
    Value<IntervalUnit?>? intervalUnit,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return VehicleServiceRemindersCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
      every: every ?? this.every,
      intervalValue: intervalValue ?? this.intervalValue,
      intervalUnit: intervalUnit ?? this.intervalUnit,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (vehicleServiceTypeId.present) {
      map['vehicle_service_type_id'] = Variable<String>(
        vehicleServiceTypeId.value,
      );
    }
    if (every.present) {
      map['every'] = Variable<int>(every.value);
    }
    if (intervalValue.present) {
      map['interval_value'] = Variable<int>(intervalValue.value);
    }
    if (intervalUnit.present) {
      map['interval_unit'] = Variable<String>(
        $VehicleServiceRemindersTable.$converterintervalUnitn.toSql(
          intervalUnit.value,
        ),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleServiceRemindersCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleServiceTypeId: $vehicleServiceTypeId, ')
          ..write('every: $every, ')
          ..write('intervalValue: $intervalValue, ')
          ..write('intervalUnit: $intervalUnit, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $VehicleRefuelsTable vehicleRefuels = $VehicleRefuelsTable(this);
  late final $VehicleServiceTypesTable vehicleServiceTypes =
      $VehicleServiceTypesTable(this);
  late final $VehicleServicesTable vehicleServices = $VehicleServicesTable(
    this,
  );
  late final $VehicleServiceRemindersTable vehicleServiceReminders =
      $VehicleServiceRemindersTable(this);
  late final Index indexVehiclesPlateNumber = Index(
    'index_vehicles_plate_number',
    'CREATE UNIQUE INDEX index_vehicles_plate_number ON vehicles (plate_number)',
  );
  late final VehicleDao vehicleDao = VehicleDao(this as AppDatabase);
  late final VehicleRefuelDao vehicleRefuelDao = VehicleRefuelDao(
    this as AppDatabase,
  );
  late final VehicleServiceTypeDao vehicleServiceTypeDao =
      VehicleServiceTypeDao(this as AppDatabase);
  late final VehicleServiceDao vehicleServiceDao = VehicleServiceDao(
    this as AppDatabase,
  );
  late final VehicleServiceReminderDao vehicleServiceReminderDao =
      VehicleServiceReminderDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    vehicleRefuels,
    vehicleServiceTypes,
    vehicleServices,
    vehicleServiceReminders,
    indexVehiclesPlateNumber,
  ];
}

typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  required String id,
  required String plateNumber,
  required String brand,
  required String model,
  required int year,
  required FuelType fuelType,
  required FuelUnit fuelUnit,
  Value<int?> purchaseDate,
  Value<int?> purchaseOdometer,
  Value<String> color,
  Value<int> rowid,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<String> id,
  Value<String> plateNumber,
  Value<String> brand,
  Value<String> model,
  Value<int> year,
  Value<FuelType> fuelType,
  Value<FuelUnit> fuelUnit,
  Value<int?> purchaseDate,
  Value<int?> purchaseOdometer,
  Value<String> color,
  Value<int> rowid,
});

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FuelType, FuelType, String> get fuelType =>
      $composableBuilder(
        column: $table.fuelType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FuelUnit, FuelUnit, String> get fuelUnit =>
      $composableBuilder(
        column: $table.fuelUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseOdometer => $composableBuilder(
    column: $table.purchaseOdometer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelUnit => $composableBuilder(
    column: $table.fuelUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseOdometer => $composableBuilder(
    column: $table.purchaseOdometer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuelType, String> get fuelType =>
      $composableBuilder(column: $table.fuelType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuelUnit, String> get fuelUnit =>
      $composableBuilder(column: $table.fuelUnit, builder: (column) => column);

  GeneratedColumn<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchaseOdometer => $composableBuilder(
    column: $table.purchaseOdometer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          VehicleRow,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (
            VehicleRow,
            BaseReferences<_$AppDatabase, $VehiclesTable, VehicleRow>,
          ),
          VehicleRow,
          PrefetchHooks Function()
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> plateNumber = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<FuelType> fuelType = const Value.absent(),
                Value<FuelUnit> fuelUnit = const Value.absent(),
                Value<int?> purchaseDate = const Value.absent(),
                Value<int?> purchaseOdometer = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                plateNumber: plateNumber,
                brand: brand,
                model: model,
                year: year,
                fuelType: fuelType,
                fuelUnit: fuelUnit,
                purchaseDate: purchaseDate,
                purchaseOdometer: purchaseOdometer,
                color: color,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String plateNumber,
                required String brand,
                required String model,
                required int year,
                required FuelType fuelType,
                required FuelUnit fuelUnit,
                Value<int?> purchaseDate = const Value.absent(),
                Value<int?> purchaseOdometer = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                plateNumber: plateNumber,
                brand: brand,
                model: model,
                year: year,
                fuelType: fuelType,
                fuelUnit: fuelUnit,
                purchaseDate: purchaseDate,
                purchaseOdometer: purchaseOdometer,
                color: color,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, VehicleRow>(table),
                  BaseReferences<_$AppDatabase, $VehiclesTable, VehicleRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      VehicleRow,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (VehicleRow, BaseReferences<_$AppDatabase, $VehiclesTable, VehicleRow>),
      VehicleRow,
      PrefetchHooks Function()
    >;
typedef $$VehicleRefuelsTableCreateCompanionBuilder =
    VehicleRefuelsCompanion Function({
      required String id,
      required String vehicleId,
      required int date,
      required double unitPrice,
      required double liters,
      required double totalPrice,
      Value<int?> tankStatus,
      Value<String?> place,
      Value<int?> odometer,
      Value<int> rowid,
    });
typedef $$VehicleRefuelsTableUpdateCompanionBuilder =
    VehicleRefuelsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<int> date,
      Value<double> unitPrice,
      Value<double> liters,
      Value<double> totalPrice,
      Value<int?> tankStatus,
      Value<String?> place,
      Value<int?> odometer,
      Value<int> rowid,
    });

class $$VehicleRefuelsTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleRefuelsTable> {
  $$VehicleRefuelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tankStatus => $composableBuilder(
    column: $table.tankStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleRefuelsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleRefuelsTable> {
  $$VehicleRefuelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tankStatus => $composableBuilder(
    column: $table.tankStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleRefuelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleRefuelsTable> {
  $$VehicleRefuelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<double> get liters =>
      $composableBuilder(column: $table.liters, builder: (column) => column);

  GeneratedColumn<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tankStatus => $composableBuilder(
    column: $table.tankStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<int> get odometer =>
      $composableBuilder(column: $table.odometer, builder: (column) => column);
}

class $$VehicleRefuelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleRefuelsTable,
          VehicleRefuelRow,
          $$VehicleRefuelsTableFilterComposer,
          $$VehicleRefuelsTableOrderingComposer,
          $$VehicleRefuelsTableAnnotationComposer,
          $$VehicleRefuelsTableCreateCompanionBuilder,
          $$VehicleRefuelsTableUpdateCompanionBuilder,
          (
            VehicleRefuelRow,
            BaseReferences<
              _$AppDatabase,
              $VehicleRefuelsTable,
              VehicleRefuelRow
            >,
          ),
          VehicleRefuelRow,
          PrefetchHooks Function()
        > {
  $$VehicleRefuelsTableTableManager(
    _$AppDatabase db,
    $VehicleRefuelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleRefuelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleRefuelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehicleRefuelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<double> liters = const Value.absent(),
                Value<double> totalPrice = const Value.absent(),
                Value<int?> tankStatus = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> odometer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleRefuelsCompanion(
                id: id,
                vehicleId: vehicleId,
                date: date,
                unitPrice: unitPrice,
                liters: liters,
                totalPrice: totalPrice,
                tankStatus: tankStatus,
                place: place,
                odometer: odometer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required int date,
                required double unitPrice,
                required double liters,
                required double totalPrice,
                Value<int?> tankStatus = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> odometer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleRefuelsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                date: date,
                unitPrice: unitPrice,
                liters: liters,
                totalPrice: totalPrice,
                tankStatus: tankStatus,
                place: place,
                odometer: odometer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleRefuelsTable, VehicleRefuelRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleRefuelsTable,
                    VehicleRefuelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleRefuelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleRefuelsTable,
      VehicleRefuelRow,
      $$VehicleRefuelsTableFilterComposer,
      $$VehicleRefuelsTableOrderingComposer,
      $$VehicleRefuelsTableAnnotationComposer,
      $$VehicleRefuelsTableCreateCompanionBuilder,
      $$VehicleRefuelsTableUpdateCompanionBuilder,
      (
        VehicleRefuelRow,
        BaseReferences<_$AppDatabase, $VehicleRefuelsTable, VehicleRefuelRow>,
      ),
      VehicleRefuelRow,
      PrefetchHooks Function()
    >;
typedef $$VehicleServiceTypesTableCreateCompanionBuilder =
    VehicleServiceTypesCompanion Function({
      required String id,
      required String icon,
      required String label,
      Value<int> rowid,
    });
typedef $$VehicleServiceTypesTableUpdateCompanionBuilder =
    VehicleServiceTypesCompanion Function({
      Value<String> id,
      Value<String> icon,
      Value<String> label,
      Value<int> rowid,
    });

class $$VehicleServiceTypesTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleServiceTypesTable> {
  $$VehicleServiceTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleServiceTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleServiceTypesTable> {
  $$VehicleServiceTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleServiceTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleServiceTypesTable> {
  $$VehicleServiceTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);
}

class $$VehicleServiceTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleServiceTypesTable,
          VehicleServiceTypeRow,
          $$VehicleServiceTypesTableFilterComposer,
          $$VehicleServiceTypesTableOrderingComposer,
          $$VehicleServiceTypesTableAnnotationComposer,
          $$VehicleServiceTypesTableCreateCompanionBuilder,
          $$VehicleServiceTypesTableUpdateCompanionBuilder,
          (
            VehicleServiceTypeRow,
            BaseReferences<
              _$AppDatabase,
              $VehicleServiceTypesTable,
              VehicleServiceTypeRow
            >,
          ),
          VehicleServiceTypeRow,
          PrefetchHooks Function()
        > {
  $$VehicleServiceTypesTableTableManager(
    _$AppDatabase db,
    $VehicleServiceTypesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleServiceTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleServiceTypesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VehicleServiceTypesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleServiceTypesCompanion(
                id: id,
                icon: icon,
                label: label,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String icon,
                required String label,
                Value<int> rowid = const Value.absent(),
              }) => VehicleServiceTypesCompanion.insert(
                id: id,
                icon: icon,
                label: label,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleServiceTypesTable, VehicleServiceTypeRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleServiceTypesTable,
                    VehicleServiceTypeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleServiceTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleServiceTypesTable,
      VehicleServiceTypeRow,
      $$VehicleServiceTypesTableFilterComposer,
      $$VehicleServiceTypesTableOrderingComposer,
      $$VehicleServiceTypesTableAnnotationComposer,
      $$VehicleServiceTypesTableCreateCompanionBuilder,
      $$VehicleServiceTypesTableUpdateCompanionBuilder,
      (
        VehicleServiceTypeRow,
        BaseReferences<
          _$AppDatabase,
          $VehicleServiceTypesTable,
          VehicleServiceTypeRow
        >,
      ),
      VehicleServiceTypeRow,
      PrefetchHooks Function()
    >;
typedef $$VehicleServicesTableCreateCompanionBuilder =
    VehicleServicesCompanion Function({
      required String id,
      required String vehicleId,
      required String vehicleServiceTypeId,
      required int date,
      required double amount,
      Value<String?> place,
      Value<String?> notes,
      Value<int?> odometer,
      Value<int> rowid,
    });
typedef $$VehicleServicesTableUpdateCompanionBuilder =
    VehicleServicesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> vehicleServiceTypeId,
      Value<int> date,
      Value<double> amount,
      Value<String?> place,
      Value<String?> notes,
      Value<int?> odometer,
      Value<int> rowid,
    });

class $$VehicleServicesTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleServicesTable> {
  $$VehicleServicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleServicesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleServicesTable> {
  $$VehicleServicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleServicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleServicesTable> {
  $$VehicleServicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get odometer =>
      $composableBuilder(column: $table.odometer, builder: (column) => column);
}

class $$VehicleServicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleServicesTable,
          VehicleServiceRow,
          $$VehicleServicesTableFilterComposer,
          $$VehicleServicesTableOrderingComposer,
          $$VehicleServicesTableAnnotationComposer,
          $$VehicleServicesTableCreateCompanionBuilder,
          $$VehicleServicesTableUpdateCompanionBuilder,
          (
            VehicleServiceRow,
            BaseReferences<
              _$AppDatabase,
              $VehicleServicesTable,
              VehicleServiceRow
            >,
          ),
          VehicleServiceRow,
          PrefetchHooks Function()
        > {
  $$VehicleServicesTableTableManager(
    _$AppDatabase db,
    $VehicleServicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleServicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleServicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehicleServicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> vehicleServiceTypeId = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> odometer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleServicesCompanion(
                id: id,
                vehicleId: vehicleId,
                vehicleServiceTypeId: vehicleServiceTypeId,
                date: date,
                amount: amount,
                place: place,
                notes: notes,
                odometer: odometer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String vehicleServiceTypeId,
                required int date,
                required double amount,
                Value<String?> place = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> odometer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleServicesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                vehicleServiceTypeId: vehicleServiceTypeId,
                date: date,
                amount: amount,
                place: place,
                notes: notes,
                odometer: odometer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleServicesTable, VehicleServiceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleServicesTable,
                    VehicleServiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleServicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleServicesTable,
      VehicleServiceRow,
      $$VehicleServicesTableFilterComposer,
      $$VehicleServicesTableOrderingComposer,
      $$VehicleServicesTableAnnotationComposer,
      $$VehicleServicesTableCreateCompanionBuilder,
      $$VehicleServicesTableUpdateCompanionBuilder,
      (
        VehicleServiceRow,
        BaseReferences<_$AppDatabase, $VehicleServicesTable, VehicleServiceRow>,
      ),
      VehicleServiceRow,
      PrefetchHooks Function()
    >;
typedef $$VehicleServiceRemindersTableCreateCompanionBuilder =
    VehicleServiceRemindersCompanion Function({
      required String id,
      required String vehicleId,
      required String vehicleServiceTypeId,
      Value<int?> every,
      Value<int?> intervalValue,
      Value<IntervalUnit?> intervalUnit,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$VehicleServiceRemindersTableUpdateCompanionBuilder =
    VehicleServiceRemindersCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> vehicleServiceTypeId,
      Value<int?> every,
      Value<int?> intervalValue,
      Value<IntervalUnit?> intervalUnit,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$VehicleServiceRemindersTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleServiceRemindersTable> {
  $$VehicleServiceRemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalValue => $composableBuilder(
    column: $table.intervalValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IntervalUnit?, IntervalUnit, String>
  get intervalUnit => $composableBuilder(
    column: $table.intervalUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleServiceRemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleServiceRemindersTable> {
  $$VehicleServiceRemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalValue => $composableBuilder(
    column: $table.intervalValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalUnit => $composableBuilder(
    column: $table.intervalUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleServiceRemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleServiceRemindersTable> {
  $$VehicleServiceRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get vehicleServiceTypeId => $composableBuilder(
    column: $table.vehicleServiceTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get every =>
      $composableBuilder(column: $table.every, builder: (column) => column);

  GeneratedColumn<int> get intervalValue => $composableBuilder(
    column: $table.intervalValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<IntervalUnit?, String> get intervalUnit =>
      $composableBuilder(
        column: $table.intervalUnit,
        builder: (column) => column,
      );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$VehicleServiceRemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleServiceRemindersTable,
          VehicleServiceReminderRow,
          $$VehicleServiceRemindersTableFilterComposer,
          $$VehicleServiceRemindersTableOrderingComposer,
          $$VehicleServiceRemindersTableAnnotationComposer,
          $$VehicleServiceRemindersTableCreateCompanionBuilder,
          $$VehicleServiceRemindersTableUpdateCompanionBuilder,
          (
            VehicleServiceReminderRow,
            BaseReferences<
              _$AppDatabase,
              $VehicleServiceRemindersTable,
              VehicleServiceReminderRow
            >,
          ),
          VehicleServiceReminderRow,
          PrefetchHooks Function()
        > {
  $$VehicleServiceRemindersTableTableManager(
    _$AppDatabase db,
    $VehicleServiceRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleServiceRemindersTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VehicleServiceRemindersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VehicleServiceRemindersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> vehicleServiceTypeId = const Value.absent(),
                Value<int?> every = const Value.absent(),
                Value<int?> intervalValue = const Value.absent(),
                Value<IntervalUnit?> intervalUnit = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleServiceRemindersCompanion(
                id: id,
                vehicleId: vehicleId,
                vehicleServiceTypeId: vehicleServiceTypeId,
                every: every,
                intervalValue: intervalValue,
                intervalUnit: intervalUnit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String vehicleServiceTypeId,
                Value<int?> every = const Value.absent(),
                Value<int?> intervalValue = const Value.absent(),
                Value<IntervalUnit?> intervalUnit = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => VehicleServiceRemindersCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                vehicleServiceTypeId: vehicleServiceTypeId,
                every: every,
                intervalValue: intervalValue,
                intervalUnit: intervalUnit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VehicleServiceRemindersTable,
                    VehicleServiceReminderRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleServiceRemindersTable,
                    VehicleServiceReminderRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleServiceRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleServiceRemindersTable,
      VehicleServiceReminderRow,
      $$VehicleServiceRemindersTableFilterComposer,
      $$VehicleServiceRemindersTableOrderingComposer,
      $$VehicleServiceRemindersTableAnnotationComposer,
      $$VehicleServiceRemindersTableCreateCompanionBuilder,
      $$VehicleServiceRemindersTableUpdateCompanionBuilder,
      (
        VehicleServiceReminderRow,
        BaseReferences<
          _$AppDatabase,
          $VehicleServiceRemindersTable,
          VehicleServiceReminderRow
        >,
      ),
      VehicleServiceReminderRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$VehicleRefuelsTableTableManager get vehicleRefuels =>
      $$VehicleRefuelsTableTableManager(_db, _db.vehicleRefuels);
  $$VehicleServiceTypesTableTableManager get vehicleServiceTypes =>
      $$VehicleServiceTypesTableTableManager(_db, _db.vehicleServiceTypes);
  $$VehicleServicesTableTableManager get vehicleServices =>
      $$VehicleServicesTableTableManager(_db, _db.vehicleServices);
  $$VehicleServiceRemindersTableTableManager get vehicleServiceReminders =>
      $$VehicleServiceRemindersTableTableManager(
        _db,
        _db.vehicleServiceReminders,
      );
}
