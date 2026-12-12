// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BoardsTable extends Boards with TableInfo<$BoardsTable, BoardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BoardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultLayoutRowsMeta = const VerificationMeta(
    'defaultLayoutRows',
  );
  @override
  late final GeneratedColumn<int> defaultLayoutRows = GeneratedColumn<int>(
    'default_layout_rows',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _defaultLayoutColsMeta = const VerificationMeta(
    'defaultLayoutCols',
  );
  @override
  late final GeneratedColumn<int> defaultLayoutCols = GeneratedColumn<int>(
    'default_layout_cols',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _showActivityBarMeta = const VerificationMeta(
    'showActivityBar',
  );
  @override
  late final GeneratedColumn<bool> showActivityBar = GeneratedColumn<bool>(
    'show_activity_bar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_activity_bar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showSidebarMeta = const VerificationMeta(
    'showSidebar',
  );
  @override
  late final GeneratedColumn<bool> showSidebar = GeneratedColumn<bool>(
    'show_sidebar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_sidebar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sidebarRowsMeta = const VerificationMeta(
    'sidebarRows',
  );
  @override
  late final GeneratedColumn<int> sidebarRows = GeneratedColumn<int>(
    'sidebar_rows',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _useTuMeta = const VerificationMeta('useTu');
  @override
  late final GeneratedColumn<bool> useTu = GeneratedColumn<bool>(
    'use_tu',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_tu" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _conjugationLongPressMeta =
      const VerificationMeta('conjugationLongPress');
  @override
  late final GeneratedColumn<bool> conjugationLongPress = GeneratedColumn<bool>(
    'conjugation_long_press',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("conjugation_long_press" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('OWNER'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    defaultLayoutRows,
    defaultLayoutCols,
    showActivityBar,
    showSidebar,
    sidebarRows,
    useTu,
    conjugationLongPress,
    role,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'boards';
  @override
  VerificationContext validateIntegrity(
    Insertable<BoardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('default_layout_rows')) {
      context.handle(
        _defaultLayoutRowsMeta,
        defaultLayoutRows.isAcceptableOrUnknown(
          data['default_layout_rows']!,
          _defaultLayoutRowsMeta,
        ),
      );
    }
    if (data.containsKey('default_layout_cols')) {
      context.handle(
        _defaultLayoutColsMeta,
        defaultLayoutCols.isAcceptableOrUnknown(
          data['default_layout_cols']!,
          _defaultLayoutColsMeta,
        ),
      );
    }
    if (data.containsKey('show_activity_bar')) {
      context.handle(
        _showActivityBarMeta,
        showActivityBar.isAcceptableOrUnknown(
          data['show_activity_bar']!,
          _showActivityBarMeta,
        ),
      );
    }
    if (data.containsKey('show_sidebar')) {
      context.handle(
        _showSidebarMeta,
        showSidebar.isAcceptableOrUnknown(
          data['show_sidebar']!,
          _showSidebarMeta,
        ),
      );
    }
    if (data.containsKey('sidebar_rows')) {
      context.handle(
        _sidebarRowsMeta,
        sidebarRows.isAcceptableOrUnknown(
          data['sidebar_rows']!,
          _sidebarRowsMeta,
        ),
      );
    }
    if (data.containsKey('use_tu')) {
      context.handle(
        _useTuMeta,
        useTu.isAcceptableOrUnknown(data['use_tu']!, _useTuMeta),
      );
    }
    if (data.containsKey('conjugation_long_press')) {
      context.handle(
        _conjugationLongPressMeta,
        conjugationLongPress.isAcceptableOrUnknown(
          data['conjugation_long_press']!,
          _conjugationLongPressMeta,
        ),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BoardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BoardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      defaultLayoutRows: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_layout_rows'],
      )!,
      defaultLayoutCols: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_layout_cols'],
      )!,
      showActivityBar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_activity_bar'],
      )!,
      showSidebar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_sidebar'],
      )!,
      sidebarRows: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sidebar_rows'],
      )!,
      useTu: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_tu'],
      )!,
      conjugationLongPress: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}conjugation_long_press'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BoardsTable createAlias(String alias) {
    return $BoardsTable(attachedDatabase, alias);
  }
}

class BoardRow extends DataClass implements Insertable<BoardRow> {
  final String id;
  final String title;
  final int defaultLayoutRows;
  final int defaultLayoutCols;
  final bool showActivityBar;
  final bool showSidebar;
  final int sidebarRows;

  /// Conjugação: "tu" em vez de "você"
  final bool useTu;

  /// Conjugação: toque longo abre o popup (o curto fala o verbo)
  final bool conjugationLongPress;

  /// Papel da conta logada: OWNER | EDITOR | VIEWER (definido pelo servidor)
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BoardRow({
    required this.id,
    required this.title,
    required this.defaultLayoutRows,
    required this.defaultLayoutCols,
    required this.showActivityBar,
    required this.showSidebar,
    required this.sidebarRows,
    required this.useTu,
    required this.conjugationLongPress,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['default_layout_rows'] = Variable<int>(defaultLayoutRows);
    map['default_layout_cols'] = Variable<int>(defaultLayoutCols);
    map['show_activity_bar'] = Variable<bool>(showActivityBar);
    map['show_sidebar'] = Variable<bool>(showSidebar);
    map['sidebar_rows'] = Variable<int>(sidebarRows);
    map['use_tu'] = Variable<bool>(useTu);
    map['conjugation_long_press'] = Variable<bool>(conjugationLongPress);
    map['role'] = Variable<String>(role);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BoardsCompanion toCompanion(bool nullToAbsent) {
    return BoardsCompanion(
      id: Value(id),
      title: Value(title),
      defaultLayoutRows: Value(defaultLayoutRows),
      defaultLayoutCols: Value(defaultLayoutCols),
      showActivityBar: Value(showActivityBar),
      showSidebar: Value(showSidebar),
      sidebarRows: Value(sidebarRows),
      useTu: Value(useTu),
      conjugationLongPress: Value(conjugationLongPress),
      role: Value(role),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BoardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BoardRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      defaultLayoutRows: serializer.fromJson<int>(json['defaultLayoutRows']),
      defaultLayoutCols: serializer.fromJson<int>(json['defaultLayoutCols']),
      showActivityBar: serializer.fromJson<bool>(json['showActivityBar']),
      showSidebar: serializer.fromJson<bool>(json['showSidebar']),
      sidebarRows: serializer.fromJson<int>(json['sidebarRows']),
      useTu: serializer.fromJson<bool>(json['useTu']),
      conjugationLongPress: serializer.fromJson<bool>(
        json['conjugationLongPress'],
      ),
      role: serializer.fromJson<String>(json['role']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'defaultLayoutRows': serializer.toJson<int>(defaultLayoutRows),
      'defaultLayoutCols': serializer.toJson<int>(defaultLayoutCols),
      'showActivityBar': serializer.toJson<bool>(showActivityBar),
      'showSidebar': serializer.toJson<bool>(showSidebar),
      'sidebarRows': serializer.toJson<int>(sidebarRows),
      'useTu': serializer.toJson<bool>(useTu),
      'conjugationLongPress': serializer.toJson<bool>(conjugationLongPress),
      'role': serializer.toJson<String>(role),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BoardRow copyWith({
    String? id,
    String? title,
    int? defaultLayoutRows,
    int? defaultLayoutCols,
    bool? showActivityBar,
    bool? showSidebar,
    int? sidebarRows,
    bool? useTu,
    bool? conjugationLongPress,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BoardRow(
    id: id ?? this.id,
    title: title ?? this.title,
    defaultLayoutRows: defaultLayoutRows ?? this.defaultLayoutRows,
    defaultLayoutCols: defaultLayoutCols ?? this.defaultLayoutCols,
    showActivityBar: showActivityBar ?? this.showActivityBar,
    showSidebar: showSidebar ?? this.showSidebar,
    sidebarRows: sidebarRows ?? this.sidebarRows,
    useTu: useTu ?? this.useTu,
    conjugationLongPress: conjugationLongPress ?? this.conjugationLongPress,
    role: role ?? this.role,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BoardRow copyWithCompanion(BoardsCompanion data) {
    return BoardRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      defaultLayoutRows: data.defaultLayoutRows.present
          ? data.defaultLayoutRows.value
          : this.defaultLayoutRows,
      defaultLayoutCols: data.defaultLayoutCols.present
          ? data.defaultLayoutCols.value
          : this.defaultLayoutCols,
      showActivityBar: data.showActivityBar.present
          ? data.showActivityBar.value
          : this.showActivityBar,
      showSidebar: data.showSidebar.present
          ? data.showSidebar.value
          : this.showSidebar,
      sidebarRows: data.sidebarRows.present
          ? data.sidebarRows.value
          : this.sidebarRows,
      useTu: data.useTu.present ? data.useTu.value : this.useTu,
      conjugationLongPress: data.conjugationLongPress.present
          ? data.conjugationLongPress.value
          : this.conjugationLongPress,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BoardRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('defaultLayoutRows: $defaultLayoutRows, ')
          ..write('defaultLayoutCols: $defaultLayoutCols, ')
          ..write('showActivityBar: $showActivityBar, ')
          ..write('showSidebar: $showSidebar, ')
          ..write('sidebarRows: $sidebarRows, ')
          ..write('useTu: $useTu, ')
          ..write('conjugationLongPress: $conjugationLongPress, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    defaultLayoutRows,
    defaultLayoutCols,
    showActivityBar,
    showSidebar,
    sidebarRows,
    useTu,
    conjugationLongPress,
    role,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BoardRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.defaultLayoutRows == this.defaultLayoutRows &&
          other.defaultLayoutCols == this.defaultLayoutCols &&
          other.showActivityBar == this.showActivityBar &&
          other.showSidebar == this.showSidebar &&
          other.sidebarRows == this.sidebarRows &&
          other.useTu == this.useTu &&
          other.conjugationLongPress == this.conjugationLongPress &&
          other.role == this.role &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BoardsCompanion extends UpdateCompanion<BoardRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> defaultLayoutRows;
  final Value<int> defaultLayoutCols;
  final Value<bool> showActivityBar;
  final Value<bool> showSidebar;
  final Value<int> sidebarRows;
  final Value<bool> useTu;
  final Value<bool> conjugationLongPress;
  final Value<String> role;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BoardsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.defaultLayoutRows = const Value.absent(),
    this.defaultLayoutCols = const Value.absent(),
    this.showActivityBar = const Value.absent(),
    this.showSidebar = const Value.absent(),
    this.sidebarRows = const Value.absent(),
    this.useTu = const Value.absent(),
    this.conjugationLongPress = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BoardsCompanion.insert({
    required String id,
    required String title,
    this.defaultLayoutRows = const Value.absent(),
    this.defaultLayoutCols = const Value.absent(),
    this.showActivityBar = const Value.absent(),
    this.showSidebar = const Value.absent(),
    this.sidebarRows = const Value.absent(),
    this.useTu = const Value.absent(),
    this.conjugationLongPress = const Value.absent(),
    this.role = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BoardRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? defaultLayoutRows,
    Expression<int>? defaultLayoutCols,
    Expression<bool>? showActivityBar,
    Expression<bool>? showSidebar,
    Expression<int>? sidebarRows,
    Expression<bool>? useTu,
    Expression<bool>? conjugationLongPress,
    Expression<String>? role,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (defaultLayoutRows != null) 'default_layout_rows': defaultLayoutRows,
      if (defaultLayoutCols != null) 'default_layout_cols': defaultLayoutCols,
      if (showActivityBar != null) 'show_activity_bar': showActivityBar,
      if (showSidebar != null) 'show_sidebar': showSidebar,
      if (sidebarRows != null) 'sidebar_rows': sidebarRows,
      if (useTu != null) 'use_tu': useTu,
      if (conjugationLongPress != null)
        'conjugation_long_press': conjugationLongPress,
      if (role != null) 'role': role,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BoardsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? defaultLayoutRows,
    Value<int>? defaultLayoutCols,
    Value<bool>? showActivityBar,
    Value<bool>? showSidebar,
    Value<int>? sidebarRows,
    Value<bool>? useTu,
    Value<bool>? conjugationLongPress,
    Value<String>? role,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BoardsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      defaultLayoutRows: defaultLayoutRows ?? this.defaultLayoutRows,
      defaultLayoutCols: defaultLayoutCols ?? this.defaultLayoutCols,
      showActivityBar: showActivityBar ?? this.showActivityBar,
      showSidebar: showSidebar ?? this.showSidebar,
      sidebarRows: sidebarRows ?? this.sidebarRows,
      useTu: useTu ?? this.useTu,
      conjugationLongPress: conjugationLongPress ?? this.conjugationLongPress,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (defaultLayoutRows.present) {
      map['default_layout_rows'] = Variable<int>(defaultLayoutRows.value);
    }
    if (defaultLayoutCols.present) {
      map['default_layout_cols'] = Variable<int>(defaultLayoutCols.value);
    }
    if (showActivityBar.present) {
      map['show_activity_bar'] = Variable<bool>(showActivityBar.value);
    }
    if (showSidebar.present) {
      map['show_sidebar'] = Variable<bool>(showSidebar.value);
    }
    if (sidebarRows.present) {
      map['sidebar_rows'] = Variable<int>(sidebarRows.value);
    }
    if (useTu.present) {
      map['use_tu'] = Variable<bool>(useTu.value);
    }
    if (conjugationLongPress.present) {
      map['conjugation_long_press'] = Variable<bool>(
        conjugationLongPress.value,
      );
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BoardsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('defaultLayoutRows: $defaultLayoutRows, ')
          ..write('defaultLayoutCols: $defaultLayoutCols, ')
          ..write('showActivityBar: $showActivityBar, ')
          ..write('showSidebar: $showSidebar, ')
          ..write('sidebarRows: $sidebarRows, ')
          ..write('useTu: $useTu, ')
          ..write('conjugationLongPress: $conjugationLongPress, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagesTable extends Pages with TableInfo<$PagesTable, PageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boardIdMeta = const VerificationMeta(
    'boardId',
  );
  @override
  late final GeneratedColumn<String> boardId = GeneratedColumn<String>(
    'board_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES boards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bgColorMeta = const VerificationMeta(
    'bgColor',
  );
  @override
  late final GeneratedColumn<int> bgColor = GeneratedColumn<int>(
    'bg_color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFFFFFFF),
  );
  static const VerificationMeta _coverImageRefMeta = const VerificationMeta(
    'coverImageRef',
  );
  @override
  late final GeneratedColumn<String> coverImageRef = GeneratedColumn<String>(
    'cover_image_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _layoutRowsMeta = const VerificationMeta(
    'layoutRows',
  );
  @override
  late final GeneratedColumn<int> layoutRows = GeneratedColumn<int>(
    'layout_rows',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _layoutColsMeta = const VerificationMeta(
    'layoutCols',
  );
  @override
  late final GeneratedColumn<int> layoutCols = GeneratedColumn<int>(
    'layout_cols',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    boardId,
    title,
    sortOrder,
    bgColor,
    coverImageRef,
    layoutRows,
    layoutCols,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('board_id')) {
      context.handle(
        _boardIdMeta,
        boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boardIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('bg_color')) {
      context.handle(
        _bgColorMeta,
        bgColor.isAcceptableOrUnknown(data['bg_color']!, _bgColorMeta),
      );
    }
    if (data.containsKey('cover_image_ref')) {
      context.handle(
        _coverImageRefMeta,
        coverImageRef.isAcceptableOrUnknown(
          data['cover_image_ref']!,
          _coverImageRefMeta,
        ),
      );
    }
    if (data.containsKey('layout_rows')) {
      context.handle(
        _layoutRowsMeta,
        layoutRows.isAcceptableOrUnknown(data['layout_rows']!, _layoutRowsMeta),
      );
    }
    if (data.containsKey('layout_cols')) {
      context.handle(
        _layoutColsMeta,
        layoutCols.isAcceptableOrUnknown(data['layout_cols']!, _layoutColsMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      boardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}board_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      bgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bg_color'],
      )!,
      coverImageRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_ref'],
      ),
      layoutRows: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layout_rows'],
      ),
      layoutCols: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layout_cols'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PagesTable createAlias(String alias) {
    return $PagesTable(attachedDatabase, alias);
  }
}

class PageRow extends DataClass implements Insertable<PageRow> {
  final String id;
  final String boardId;
  final String title;
  final int sortOrder;
  final int bgColor;
  final String? coverImageRef;
  final int? layoutRows;
  final int? layoutCols;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PageRow({
    required this.id,
    required this.boardId,
    required this.title,
    required this.sortOrder,
    required this.bgColor,
    this.coverImageRef,
    this.layoutRows,
    this.layoutCols,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['board_id'] = Variable<String>(boardId);
    map['title'] = Variable<String>(title);
    map['sort_order'] = Variable<int>(sortOrder);
    map['bg_color'] = Variable<int>(bgColor);
    if (!nullToAbsent || coverImageRef != null) {
      map['cover_image_ref'] = Variable<String>(coverImageRef);
    }
    if (!nullToAbsent || layoutRows != null) {
      map['layout_rows'] = Variable<int>(layoutRows);
    }
    if (!nullToAbsent || layoutCols != null) {
      map['layout_cols'] = Variable<int>(layoutCols);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PagesCompanion toCompanion(bool nullToAbsent) {
    return PagesCompanion(
      id: Value(id),
      boardId: Value(boardId),
      title: Value(title),
      sortOrder: Value(sortOrder),
      bgColor: Value(bgColor),
      coverImageRef: coverImageRef == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImageRef),
      layoutRows: layoutRows == null && nullToAbsent
          ? const Value.absent()
          : Value(layoutRows),
      layoutCols: layoutCols == null && nullToAbsent
          ? const Value.absent()
          : Value(layoutCols),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageRow(
      id: serializer.fromJson<String>(json['id']),
      boardId: serializer.fromJson<String>(json['boardId']),
      title: serializer.fromJson<String>(json['title']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      bgColor: serializer.fromJson<int>(json['bgColor']),
      coverImageRef: serializer.fromJson<String?>(json['coverImageRef']),
      layoutRows: serializer.fromJson<int?>(json['layoutRows']),
      layoutCols: serializer.fromJson<int?>(json['layoutCols']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boardId': serializer.toJson<String>(boardId),
      'title': serializer.toJson<String>(title),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'bgColor': serializer.toJson<int>(bgColor),
      'coverImageRef': serializer.toJson<String?>(coverImageRef),
      'layoutRows': serializer.toJson<int?>(layoutRows),
      'layoutCols': serializer.toJson<int?>(layoutCols),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PageRow copyWith({
    String? id,
    String? boardId,
    String? title,
    int? sortOrder,
    int? bgColor,
    Value<String?> coverImageRef = const Value.absent(),
    Value<int?> layoutRows = const Value.absent(),
    Value<int?> layoutCols = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PageRow(
    id: id ?? this.id,
    boardId: boardId ?? this.boardId,
    title: title ?? this.title,
    sortOrder: sortOrder ?? this.sortOrder,
    bgColor: bgColor ?? this.bgColor,
    coverImageRef: coverImageRef.present
        ? coverImageRef.value
        : this.coverImageRef,
    layoutRows: layoutRows.present ? layoutRows.value : this.layoutRows,
    layoutCols: layoutCols.present ? layoutCols.value : this.layoutCols,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PageRow copyWithCompanion(PagesCompanion data) {
    return PageRow(
      id: data.id.present ? data.id.value : this.id,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      title: data.title.present ? data.title.value : this.title,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      bgColor: data.bgColor.present ? data.bgColor.value : this.bgColor,
      coverImageRef: data.coverImageRef.present
          ? data.coverImageRef.value
          : this.coverImageRef,
      layoutRows: data.layoutRows.present
          ? data.layoutRows.value
          : this.layoutRows,
      layoutCols: data.layoutCols.present
          ? data.layoutCols.value
          : this.layoutCols,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageRow(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('bgColor: $bgColor, ')
          ..write('coverImageRef: $coverImageRef, ')
          ..write('layoutRows: $layoutRows, ')
          ..write('layoutCols: $layoutCols, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    boardId,
    title,
    sortOrder,
    bgColor,
    coverImageRef,
    layoutRows,
    layoutCols,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageRow &&
          other.id == this.id &&
          other.boardId == this.boardId &&
          other.title == this.title &&
          other.sortOrder == this.sortOrder &&
          other.bgColor == this.bgColor &&
          other.coverImageRef == this.coverImageRef &&
          other.layoutRows == this.layoutRows &&
          other.layoutCols == this.layoutCols &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PagesCompanion extends UpdateCompanion<PageRow> {
  final Value<String> id;
  final Value<String> boardId;
  final Value<String> title;
  final Value<int> sortOrder;
  final Value<int> bgColor;
  final Value<String?> coverImageRef;
  final Value<int?> layoutRows;
  final Value<int?> layoutCols;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PagesCompanion({
    this.id = const Value.absent(),
    this.boardId = const Value.absent(),
    this.title = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.coverImageRef = const Value.absent(),
    this.layoutRows = const Value.absent(),
    this.layoutCols = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagesCompanion.insert({
    required String id,
    required String boardId,
    required String title,
    required int sortOrder,
    this.bgColor = const Value.absent(),
    this.coverImageRef = const Value.absent(),
    this.layoutRows = const Value.absent(),
    this.layoutCols = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       boardId = Value(boardId),
       title = Value(title),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PageRow> custom({
    Expression<String>? id,
    Expression<String>? boardId,
    Expression<String>? title,
    Expression<int>? sortOrder,
    Expression<int>? bgColor,
    Expression<String>? coverImageRef,
    Expression<int>? layoutRows,
    Expression<int>? layoutCols,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boardId != null) 'board_id': boardId,
      if (title != null) 'title': title,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (bgColor != null) 'bg_color': bgColor,
      if (coverImageRef != null) 'cover_image_ref': coverImageRef,
      if (layoutRows != null) 'layout_rows': layoutRows,
      if (layoutCols != null) 'layout_cols': layoutCols,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagesCompanion copyWith({
    Value<String>? id,
    Value<String>? boardId,
    Value<String>? title,
    Value<int>? sortOrder,
    Value<int>? bgColor,
    Value<String?>? coverImageRef,
    Value<int?>? layoutRows,
    Value<int?>? layoutCols,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PagesCompanion(
      id: id ?? this.id,
      boardId: boardId ?? this.boardId,
      title: title ?? this.title,
      sortOrder: sortOrder ?? this.sortOrder,
      bgColor: bgColor ?? this.bgColor,
      coverImageRef: coverImageRef ?? this.coverImageRef,
      layoutRows: layoutRows ?? this.layoutRows,
      layoutCols: layoutCols ?? this.layoutCols,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<String>(boardId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (bgColor.present) {
      map['bg_color'] = Variable<int>(bgColor.value);
    }
    if (coverImageRef.present) {
      map['cover_image_ref'] = Variable<String>(coverImageRef.value);
    }
    if (layoutRows.present) {
      map['layout_rows'] = Variable<int>(layoutRows.value);
    }
    if (layoutCols.present) {
      map['layout_cols'] = Variable<int>(layoutCols.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagesCompanion(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('bgColor: $bgColor, ')
          ..write('coverImageRef: $coverImageRef, ')
          ..write('layoutRows: $layoutRows, ')
          ..write('layoutCols: $layoutCols, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ButtonsTable extends Buttons with TableInfo<$ButtonsTable, ButtonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ButtonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageIdMeta = const VerificationMeta('pageId');
  @override
  late final GeneratedColumn<String> pageId = GeneratedColumn<String>(
    'page_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pages (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _subPageIndexMeta = const VerificationMeta(
    'subPageIndex',
  );
  @override
  late final GeneratedColumn<int> subPageIndex = GeneratedColumn<int>(
    'sub_page_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _gridRowMeta = const VerificationMeta(
    'gridRow',
  );
  @override
  late final GeneratedColumn<int> gridRow = GeneratedColumn<int>(
    'grid_row',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridColMeta = const VerificationMeta(
    'gridCol',
  );
  @override
  late final GeneratedColumn<int> gridCol = GeneratedColumn<int>(
    'grid_col',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textDisplayMeta = const VerificationMeta(
    'textDisplay',
  );
  @override
  late final GeneratedColumn<String> textDisplay = GeneratedColumn<String>(
    'text_display',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textTtsMeta = const VerificationMeta(
    'textTts',
  );
  @override
  late final GeneratedColumn<String> textTts = GeneratedColumn<String>(
    'text_tts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageRefMeta = const VerificationMeta(
    'imageRef',
  );
  @override
  late final GeneratedColumn<String> imageRef = GeneratedColumn<String>(
    'image_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bgColorMeta = const VerificationMeta(
    'bgColor',
  );
  @override
  late final GeneratedColumn<int> bgColor = GeneratedColumn<int>(
    'bg_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _borderColorMeta = const VerificationMeta(
    'borderColor',
  );
  @override
  late final GeneratedColumn<int> borderColor = GeneratedColumn<int>(
    'border_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionVocalizeMeta = const VerificationMeta(
    'actionVocalize',
  );
  @override
  late final GeneratedColumn<bool> actionVocalize = GeneratedColumn<bool>(
    'action_vocalize',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("action_vocalize" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _actionNavigateToPageIdMeta =
      const VerificationMeta('actionNavigateToPageId');
  @override
  late final GeneratedColumn<String> actionNavigateToPageId =
      GeneratedColumn<String>(
        'action_navigate_to_page_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _conjugateVerbMeta = const VerificationMeta(
    'conjugateVerb',
  );
  @override
  late final GeneratedColumn<bool> conjugateVerb = GeneratedColumn<bool>(
    'conjugate_verb',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("conjugate_verb" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pageId,
    subPageIndex,
    gridRow,
    gridCol,
    textDisplay,
    textTts,
    imageRef,
    bgColor,
    borderColor,
    actionVocalize,
    actionNavigateToPageId,
    conjugateVerb,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'buttons';
  @override
  VerificationContext validateIntegrity(
    Insertable<ButtonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('page_id')) {
      context.handle(
        _pageIdMeta,
        pageId.isAcceptableOrUnknown(data['page_id']!, _pageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIdMeta);
    }
    if (data.containsKey('sub_page_index')) {
      context.handle(
        _subPageIndexMeta,
        subPageIndex.isAcceptableOrUnknown(
          data['sub_page_index']!,
          _subPageIndexMeta,
        ),
      );
    }
    if (data.containsKey('grid_row')) {
      context.handle(
        _gridRowMeta,
        gridRow.isAcceptableOrUnknown(data['grid_row']!, _gridRowMeta),
      );
    } else if (isInserting) {
      context.missing(_gridRowMeta);
    }
    if (data.containsKey('grid_col')) {
      context.handle(
        _gridColMeta,
        gridCol.isAcceptableOrUnknown(data['grid_col']!, _gridColMeta),
      );
    } else if (isInserting) {
      context.missing(_gridColMeta);
    }
    if (data.containsKey('text_display')) {
      context.handle(
        _textDisplayMeta,
        textDisplay.isAcceptableOrUnknown(
          data['text_display']!,
          _textDisplayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textDisplayMeta);
    }
    if (data.containsKey('text_tts')) {
      context.handle(
        _textTtsMeta,
        textTts.isAcceptableOrUnknown(data['text_tts']!, _textTtsMeta),
      );
    }
    if (data.containsKey('image_ref')) {
      context.handle(
        _imageRefMeta,
        imageRef.isAcceptableOrUnknown(data['image_ref']!, _imageRefMeta),
      );
    }
    if (data.containsKey('bg_color')) {
      context.handle(
        _bgColorMeta,
        bgColor.isAcceptableOrUnknown(data['bg_color']!, _bgColorMeta),
      );
    }
    if (data.containsKey('border_color')) {
      context.handle(
        _borderColorMeta,
        borderColor.isAcceptableOrUnknown(
          data['border_color']!,
          _borderColorMeta,
        ),
      );
    }
    if (data.containsKey('action_vocalize')) {
      context.handle(
        _actionVocalizeMeta,
        actionVocalize.isAcceptableOrUnknown(
          data['action_vocalize']!,
          _actionVocalizeMeta,
        ),
      );
    }
    if (data.containsKey('action_navigate_to_page_id')) {
      context.handle(
        _actionNavigateToPageIdMeta,
        actionNavigateToPageId.isAcceptableOrUnknown(
          data['action_navigate_to_page_id']!,
          _actionNavigateToPageIdMeta,
        ),
      );
    }
    if (data.containsKey('conjugate_verb')) {
      context.handle(
        _conjugateVerbMeta,
        conjugateVerb.isAcceptableOrUnknown(
          data['conjugate_verb']!,
          _conjugateVerbMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ButtonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ButtonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_id'],
      )!,
      subPageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sub_page_index'],
      )!,
      gridRow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_row'],
      )!,
      gridCol: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_col'],
      )!,
      textDisplay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_display'],
      )!,
      textTts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_tts'],
      ),
      imageRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_ref'],
      ),
      bgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bg_color'],
      ),
      borderColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}border_color'],
      ),
      actionVocalize: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}action_vocalize'],
      )!,
      actionNavigateToPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_navigate_to_page_id'],
      ),
      conjugateVerb: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}conjugate_verb'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ButtonsTable createAlias(String alias) {
    return $ButtonsTable(attachedDatabase, alias);
  }
}

class ButtonRow extends DataClass implements Insertable<ButtonRow> {
  final String id;
  final String pageId;
  final int subPageIndex;
  final int gridRow;
  final int gridCol;
  final String textDisplay;
  final String? textTts;
  final String? imageRef;
  final int? bgColor;
  final int? borderColor;
  final bool actionVocalize;
  final String? actionNavigateToPageId;

  /// Tocar abre o popup com o verbo conjugado
  final bool conjugateVerb;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ButtonRow({
    required this.id,
    required this.pageId,
    required this.subPageIndex,
    required this.gridRow,
    required this.gridCol,
    required this.textDisplay,
    this.textTts,
    this.imageRef,
    this.bgColor,
    this.borderColor,
    required this.actionVocalize,
    this.actionNavigateToPageId,
    required this.conjugateVerb,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['page_id'] = Variable<String>(pageId);
    map['sub_page_index'] = Variable<int>(subPageIndex);
    map['grid_row'] = Variable<int>(gridRow);
    map['grid_col'] = Variable<int>(gridCol);
    map['text_display'] = Variable<String>(textDisplay);
    if (!nullToAbsent || textTts != null) {
      map['text_tts'] = Variable<String>(textTts);
    }
    if (!nullToAbsent || imageRef != null) {
      map['image_ref'] = Variable<String>(imageRef);
    }
    if (!nullToAbsent || bgColor != null) {
      map['bg_color'] = Variable<int>(bgColor);
    }
    if (!nullToAbsent || borderColor != null) {
      map['border_color'] = Variable<int>(borderColor);
    }
    map['action_vocalize'] = Variable<bool>(actionVocalize);
    if (!nullToAbsent || actionNavigateToPageId != null) {
      map['action_navigate_to_page_id'] = Variable<String>(
        actionNavigateToPageId,
      );
    }
    map['conjugate_verb'] = Variable<bool>(conjugateVerb);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ButtonsCompanion toCompanion(bool nullToAbsent) {
    return ButtonsCompanion(
      id: Value(id),
      pageId: Value(pageId),
      subPageIndex: Value(subPageIndex),
      gridRow: Value(gridRow),
      gridCol: Value(gridCol),
      textDisplay: Value(textDisplay),
      textTts: textTts == null && nullToAbsent
          ? const Value.absent()
          : Value(textTts),
      imageRef: imageRef == null && nullToAbsent
          ? const Value.absent()
          : Value(imageRef),
      bgColor: bgColor == null && nullToAbsent
          ? const Value.absent()
          : Value(bgColor),
      borderColor: borderColor == null && nullToAbsent
          ? const Value.absent()
          : Value(borderColor),
      actionVocalize: Value(actionVocalize),
      actionNavigateToPageId: actionNavigateToPageId == null && nullToAbsent
          ? const Value.absent()
          : Value(actionNavigateToPageId),
      conjugateVerb: Value(conjugateVerb),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ButtonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ButtonRow(
      id: serializer.fromJson<String>(json['id']),
      pageId: serializer.fromJson<String>(json['pageId']),
      subPageIndex: serializer.fromJson<int>(json['subPageIndex']),
      gridRow: serializer.fromJson<int>(json['gridRow']),
      gridCol: serializer.fromJson<int>(json['gridCol']),
      textDisplay: serializer.fromJson<String>(json['textDisplay']),
      textTts: serializer.fromJson<String?>(json['textTts']),
      imageRef: serializer.fromJson<String?>(json['imageRef']),
      bgColor: serializer.fromJson<int?>(json['bgColor']),
      borderColor: serializer.fromJson<int?>(json['borderColor']),
      actionVocalize: serializer.fromJson<bool>(json['actionVocalize']),
      actionNavigateToPageId: serializer.fromJson<String?>(
        json['actionNavigateToPageId'],
      ),
      conjugateVerb: serializer.fromJson<bool>(json['conjugateVerb']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pageId': serializer.toJson<String>(pageId),
      'subPageIndex': serializer.toJson<int>(subPageIndex),
      'gridRow': serializer.toJson<int>(gridRow),
      'gridCol': serializer.toJson<int>(gridCol),
      'textDisplay': serializer.toJson<String>(textDisplay),
      'textTts': serializer.toJson<String?>(textTts),
      'imageRef': serializer.toJson<String?>(imageRef),
      'bgColor': serializer.toJson<int?>(bgColor),
      'borderColor': serializer.toJson<int?>(borderColor),
      'actionVocalize': serializer.toJson<bool>(actionVocalize),
      'actionNavigateToPageId': serializer.toJson<String?>(
        actionNavigateToPageId,
      ),
      'conjugateVerb': serializer.toJson<bool>(conjugateVerb),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ButtonRow copyWith({
    String? id,
    String? pageId,
    int? subPageIndex,
    int? gridRow,
    int? gridCol,
    String? textDisplay,
    Value<String?> textTts = const Value.absent(),
    Value<String?> imageRef = const Value.absent(),
    Value<int?> bgColor = const Value.absent(),
    Value<int?> borderColor = const Value.absent(),
    bool? actionVocalize,
    Value<String?> actionNavigateToPageId = const Value.absent(),
    bool? conjugateVerb,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ButtonRow(
    id: id ?? this.id,
    pageId: pageId ?? this.pageId,
    subPageIndex: subPageIndex ?? this.subPageIndex,
    gridRow: gridRow ?? this.gridRow,
    gridCol: gridCol ?? this.gridCol,
    textDisplay: textDisplay ?? this.textDisplay,
    textTts: textTts.present ? textTts.value : this.textTts,
    imageRef: imageRef.present ? imageRef.value : this.imageRef,
    bgColor: bgColor.present ? bgColor.value : this.bgColor,
    borderColor: borderColor.present ? borderColor.value : this.borderColor,
    actionVocalize: actionVocalize ?? this.actionVocalize,
    actionNavigateToPageId: actionNavigateToPageId.present
        ? actionNavigateToPageId.value
        : this.actionNavigateToPageId,
    conjugateVerb: conjugateVerb ?? this.conjugateVerb,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ButtonRow copyWithCompanion(ButtonsCompanion data) {
    return ButtonRow(
      id: data.id.present ? data.id.value : this.id,
      pageId: data.pageId.present ? data.pageId.value : this.pageId,
      subPageIndex: data.subPageIndex.present
          ? data.subPageIndex.value
          : this.subPageIndex,
      gridRow: data.gridRow.present ? data.gridRow.value : this.gridRow,
      gridCol: data.gridCol.present ? data.gridCol.value : this.gridCol,
      textDisplay: data.textDisplay.present
          ? data.textDisplay.value
          : this.textDisplay,
      textTts: data.textTts.present ? data.textTts.value : this.textTts,
      imageRef: data.imageRef.present ? data.imageRef.value : this.imageRef,
      bgColor: data.bgColor.present ? data.bgColor.value : this.bgColor,
      borderColor: data.borderColor.present
          ? data.borderColor.value
          : this.borderColor,
      actionVocalize: data.actionVocalize.present
          ? data.actionVocalize.value
          : this.actionVocalize,
      actionNavigateToPageId: data.actionNavigateToPageId.present
          ? data.actionNavigateToPageId.value
          : this.actionNavigateToPageId,
      conjugateVerb: data.conjugateVerb.present
          ? data.conjugateVerb.value
          : this.conjugateVerb,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ButtonRow(')
          ..write('id: $id, ')
          ..write('pageId: $pageId, ')
          ..write('subPageIndex: $subPageIndex, ')
          ..write('gridRow: $gridRow, ')
          ..write('gridCol: $gridCol, ')
          ..write('textDisplay: $textDisplay, ')
          ..write('textTts: $textTts, ')
          ..write('imageRef: $imageRef, ')
          ..write('bgColor: $bgColor, ')
          ..write('borderColor: $borderColor, ')
          ..write('actionVocalize: $actionVocalize, ')
          ..write('actionNavigateToPageId: $actionNavigateToPageId, ')
          ..write('conjugateVerb: $conjugateVerb, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pageId,
    subPageIndex,
    gridRow,
    gridCol,
    textDisplay,
    textTts,
    imageRef,
    bgColor,
    borderColor,
    actionVocalize,
    actionNavigateToPageId,
    conjugateVerb,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ButtonRow &&
          other.id == this.id &&
          other.pageId == this.pageId &&
          other.subPageIndex == this.subPageIndex &&
          other.gridRow == this.gridRow &&
          other.gridCol == this.gridCol &&
          other.textDisplay == this.textDisplay &&
          other.textTts == this.textTts &&
          other.imageRef == this.imageRef &&
          other.bgColor == this.bgColor &&
          other.borderColor == this.borderColor &&
          other.actionVocalize == this.actionVocalize &&
          other.actionNavigateToPageId == this.actionNavigateToPageId &&
          other.conjugateVerb == this.conjugateVerb &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ButtonsCompanion extends UpdateCompanion<ButtonRow> {
  final Value<String> id;
  final Value<String> pageId;
  final Value<int> subPageIndex;
  final Value<int> gridRow;
  final Value<int> gridCol;
  final Value<String> textDisplay;
  final Value<String?> textTts;
  final Value<String?> imageRef;
  final Value<int?> bgColor;
  final Value<int?> borderColor;
  final Value<bool> actionVocalize;
  final Value<String?> actionNavigateToPageId;
  final Value<bool> conjugateVerb;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ButtonsCompanion({
    this.id = const Value.absent(),
    this.pageId = const Value.absent(),
    this.subPageIndex = const Value.absent(),
    this.gridRow = const Value.absent(),
    this.gridCol = const Value.absent(),
    this.textDisplay = const Value.absent(),
    this.textTts = const Value.absent(),
    this.imageRef = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.borderColor = const Value.absent(),
    this.actionVocalize = const Value.absent(),
    this.actionNavigateToPageId = const Value.absent(),
    this.conjugateVerb = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ButtonsCompanion.insert({
    required String id,
    required String pageId,
    this.subPageIndex = const Value.absent(),
    required int gridRow,
    required int gridCol,
    required String textDisplay,
    this.textTts = const Value.absent(),
    this.imageRef = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.borderColor = const Value.absent(),
    this.actionVocalize = const Value.absent(),
    this.actionNavigateToPageId = const Value.absent(),
    this.conjugateVerb = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pageId = Value(pageId),
       gridRow = Value(gridRow),
       gridCol = Value(gridCol),
       textDisplay = Value(textDisplay),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ButtonRow> custom({
    Expression<String>? id,
    Expression<String>? pageId,
    Expression<int>? subPageIndex,
    Expression<int>? gridRow,
    Expression<int>? gridCol,
    Expression<String>? textDisplay,
    Expression<String>? textTts,
    Expression<String>? imageRef,
    Expression<int>? bgColor,
    Expression<int>? borderColor,
    Expression<bool>? actionVocalize,
    Expression<String>? actionNavigateToPageId,
    Expression<bool>? conjugateVerb,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pageId != null) 'page_id': pageId,
      if (subPageIndex != null) 'sub_page_index': subPageIndex,
      if (gridRow != null) 'grid_row': gridRow,
      if (gridCol != null) 'grid_col': gridCol,
      if (textDisplay != null) 'text_display': textDisplay,
      if (textTts != null) 'text_tts': textTts,
      if (imageRef != null) 'image_ref': imageRef,
      if (bgColor != null) 'bg_color': bgColor,
      if (borderColor != null) 'border_color': borderColor,
      if (actionVocalize != null) 'action_vocalize': actionVocalize,
      if (actionNavigateToPageId != null)
        'action_navigate_to_page_id': actionNavigateToPageId,
      if (conjugateVerb != null) 'conjugate_verb': conjugateVerb,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ButtonsCompanion copyWith({
    Value<String>? id,
    Value<String>? pageId,
    Value<int>? subPageIndex,
    Value<int>? gridRow,
    Value<int>? gridCol,
    Value<String>? textDisplay,
    Value<String?>? textTts,
    Value<String?>? imageRef,
    Value<int?>? bgColor,
    Value<int?>? borderColor,
    Value<bool>? actionVocalize,
    Value<String?>? actionNavigateToPageId,
    Value<bool>? conjugateVerb,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ButtonsCompanion(
      id: id ?? this.id,
      pageId: pageId ?? this.pageId,
      subPageIndex: subPageIndex ?? this.subPageIndex,
      gridRow: gridRow ?? this.gridRow,
      gridCol: gridCol ?? this.gridCol,
      textDisplay: textDisplay ?? this.textDisplay,
      textTts: textTts ?? this.textTts,
      imageRef: imageRef ?? this.imageRef,
      bgColor: bgColor ?? this.bgColor,
      borderColor: borderColor ?? this.borderColor,
      actionVocalize: actionVocalize ?? this.actionVocalize,
      actionNavigateToPageId:
          actionNavigateToPageId ?? this.actionNavigateToPageId,
      conjugateVerb: conjugateVerb ?? this.conjugateVerb,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pageId.present) {
      map['page_id'] = Variable<String>(pageId.value);
    }
    if (subPageIndex.present) {
      map['sub_page_index'] = Variable<int>(subPageIndex.value);
    }
    if (gridRow.present) {
      map['grid_row'] = Variable<int>(gridRow.value);
    }
    if (gridCol.present) {
      map['grid_col'] = Variable<int>(gridCol.value);
    }
    if (textDisplay.present) {
      map['text_display'] = Variable<String>(textDisplay.value);
    }
    if (textTts.present) {
      map['text_tts'] = Variable<String>(textTts.value);
    }
    if (imageRef.present) {
      map['image_ref'] = Variable<String>(imageRef.value);
    }
    if (bgColor.present) {
      map['bg_color'] = Variable<int>(bgColor.value);
    }
    if (borderColor.present) {
      map['border_color'] = Variable<int>(borderColor.value);
    }
    if (actionVocalize.present) {
      map['action_vocalize'] = Variable<bool>(actionVocalize.value);
    }
    if (actionNavigateToPageId.present) {
      map['action_navigate_to_page_id'] = Variable<String>(
        actionNavigateToPageId.value,
      );
    }
    if (conjugateVerb.present) {
      map['conjugate_verb'] = Variable<bool>(conjugateVerb.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ButtonsCompanion(')
          ..write('id: $id, ')
          ..write('pageId: $pageId, ')
          ..write('subPageIndex: $subPageIndex, ')
          ..write('gridRow: $gridRow, ')
          ..write('gridCol: $gridCol, ')
          ..write('textDisplay: $textDisplay, ')
          ..write('textTts: $textTts, ')
          ..write('imageRef: $imageRef, ')
          ..write('bgColor: $bgColor, ')
          ..write('borderColor: $borderColor, ')
          ..write('actionVocalize: $actionVocalize, ')
          ..write('actionNavigateToPageId: $actionNavigateToPageId, ')
          ..write('conjugateVerb: $conjugateVerb, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SidebarButtonsTable extends SidebarButtons
    with TableInfo<$SidebarButtonsTable, SidebarButtonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SidebarButtonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boardIdMeta = const VerificationMeta(
    'boardId',
  );
  @override
  late final GeneratedColumn<String> boardId = GeneratedColumn<String>(
    'board_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES boards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textDisplayMeta = const VerificationMeta(
    'textDisplay',
  );
  @override
  late final GeneratedColumn<String> textDisplay = GeneratedColumn<String>(
    'text_display',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textTtsMeta = const VerificationMeta(
    'textTts',
  );
  @override
  late final GeneratedColumn<String> textTts = GeneratedColumn<String>(
    'text_tts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageRefMeta = const VerificationMeta(
    'imageRef',
  );
  @override
  late final GeneratedColumn<String> imageRef = GeneratedColumn<String>(
    'image_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bgColorMeta = const VerificationMeta(
    'bgColor',
  );
  @override
  late final GeneratedColumn<int> bgColor = GeneratedColumn<int>(
    'bg_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _borderColorMeta = const VerificationMeta(
    'borderColor',
  );
  @override
  late final GeneratedColumn<int> borderColor = GeneratedColumn<int>(
    'border_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionVocalizeMeta = const VerificationMeta(
    'actionVocalize',
  );
  @override
  late final GeneratedColumn<bool> actionVocalize = GeneratedColumn<bool>(
    'action_vocalize',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("action_vocalize" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _actionNavigateToPageIdMeta =
      const VerificationMeta('actionNavigateToPageId');
  @override
  late final GeneratedColumn<String> actionNavigateToPageId =
      GeneratedColumn<String>(
        'action_navigate_to_page_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    boardId,
    sortOrder,
    textDisplay,
    textTts,
    imageRef,
    bgColor,
    borderColor,
    actionVocalize,
    actionNavigateToPageId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sidebar_buttons';
  @override
  VerificationContext validateIntegrity(
    Insertable<SidebarButtonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('board_id')) {
      context.handle(
        _boardIdMeta,
        boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boardIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('text_display')) {
      context.handle(
        _textDisplayMeta,
        textDisplay.isAcceptableOrUnknown(
          data['text_display']!,
          _textDisplayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textDisplayMeta);
    }
    if (data.containsKey('text_tts')) {
      context.handle(
        _textTtsMeta,
        textTts.isAcceptableOrUnknown(data['text_tts']!, _textTtsMeta),
      );
    }
    if (data.containsKey('image_ref')) {
      context.handle(
        _imageRefMeta,
        imageRef.isAcceptableOrUnknown(data['image_ref']!, _imageRefMeta),
      );
    }
    if (data.containsKey('bg_color')) {
      context.handle(
        _bgColorMeta,
        bgColor.isAcceptableOrUnknown(data['bg_color']!, _bgColorMeta),
      );
    }
    if (data.containsKey('border_color')) {
      context.handle(
        _borderColorMeta,
        borderColor.isAcceptableOrUnknown(
          data['border_color']!,
          _borderColorMeta,
        ),
      );
    }
    if (data.containsKey('action_vocalize')) {
      context.handle(
        _actionVocalizeMeta,
        actionVocalize.isAcceptableOrUnknown(
          data['action_vocalize']!,
          _actionVocalizeMeta,
        ),
      );
    }
    if (data.containsKey('action_navigate_to_page_id')) {
      context.handle(
        _actionNavigateToPageIdMeta,
        actionNavigateToPageId.isAcceptableOrUnknown(
          data['action_navigate_to_page_id']!,
          _actionNavigateToPageIdMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SidebarButtonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SidebarButtonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      boardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}board_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      textDisplay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_display'],
      )!,
      textTts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_tts'],
      ),
      imageRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_ref'],
      ),
      bgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bg_color'],
      ),
      borderColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}border_color'],
      ),
      actionVocalize: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}action_vocalize'],
      )!,
      actionNavigateToPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_navigate_to_page_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SidebarButtonsTable createAlias(String alias) {
    return $SidebarButtonsTable(attachedDatabase, alias);
  }
}

class SidebarButtonRow extends DataClass
    implements Insertable<SidebarButtonRow> {
  final String id;
  final String boardId;
  final int sortOrder;
  final String textDisplay;
  final String? textTts;
  final String? imageRef;
  final int? bgColor;
  final int? borderColor;
  final bool actionVocalize;
  final String? actionNavigateToPageId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SidebarButtonRow({
    required this.id,
    required this.boardId,
    required this.sortOrder,
    required this.textDisplay,
    this.textTts,
    this.imageRef,
    this.bgColor,
    this.borderColor,
    required this.actionVocalize,
    this.actionNavigateToPageId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['board_id'] = Variable<String>(boardId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['text_display'] = Variable<String>(textDisplay);
    if (!nullToAbsent || textTts != null) {
      map['text_tts'] = Variable<String>(textTts);
    }
    if (!nullToAbsent || imageRef != null) {
      map['image_ref'] = Variable<String>(imageRef);
    }
    if (!nullToAbsent || bgColor != null) {
      map['bg_color'] = Variable<int>(bgColor);
    }
    if (!nullToAbsent || borderColor != null) {
      map['border_color'] = Variable<int>(borderColor);
    }
    map['action_vocalize'] = Variable<bool>(actionVocalize);
    if (!nullToAbsent || actionNavigateToPageId != null) {
      map['action_navigate_to_page_id'] = Variable<String>(
        actionNavigateToPageId,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SidebarButtonsCompanion toCompanion(bool nullToAbsent) {
    return SidebarButtonsCompanion(
      id: Value(id),
      boardId: Value(boardId),
      sortOrder: Value(sortOrder),
      textDisplay: Value(textDisplay),
      textTts: textTts == null && nullToAbsent
          ? const Value.absent()
          : Value(textTts),
      imageRef: imageRef == null && nullToAbsent
          ? const Value.absent()
          : Value(imageRef),
      bgColor: bgColor == null && nullToAbsent
          ? const Value.absent()
          : Value(bgColor),
      borderColor: borderColor == null && nullToAbsent
          ? const Value.absent()
          : Value(borderColor),
      actionVocalize: Value(actionVocalize),
      actionNavigateToPageId: actionNavigateToPageId == null && nullToAbsent
          ? const Value.absent()
          : Value(actionNavigateToPageId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SidebarButtonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SidebarButtonRow(
      id: serializer.fromJson<String>(json['id']),
      boardId: serializer.fromJson<String>(json['boardId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      textDisplay: serializer.fromJson<String>(json['textDisplay']),
      textTts: serializer.fromJson<String?>(json['textTts']),
      imageRef: serializer.fromJson<String?>(json['imageRef']),
      bgColor: serializer.fromJson<int?>(json['bgColor']),
      borderColor: serializer.fromJson<int?>(json['borderColor']),
      actionVocalize: serializer.fromJson<bool>(json['actionVocalize']),
      actionNavigateToPageId: serializer.fromJson<String?>(
        json['actionNavigateToPageId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boardId': serializer.toJson<String>(boardId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'textDisplay': serializer.toJson<String>(textDisplay),
      'textTts': serializer.toJson<String?>(textTts),
      'imageRef': serializer.toJson<String?>(imageRef),
      'bgColor': serializer.toJson<int?>(bgColor),
      'borderColor': serializer.toJson<int?>(borderColor),
      'actionVocalize': serializer.toJson<bool>(actionVocalize),
      'actionNavigateToPageId': serializer.toJson<String?>(
        actionNavigateToPageId,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SidebarButtonRow copyWith({
    String? id,
    String? boardId,
    int? sortOrder,
    String? textDisplay,
    Value<String?> textTts = const Value.absent(),
    Value<String?> imageRef = const Value.absent(),
    Value<int?> bgColor = const Value.absent(),
    Value<int?> borderColor = const Value.absent(),
    bool? actionVocalize,
    Value<String?> actionNavigateToPageId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SidebarButtonRow(
    id: id ?? this.id,
    boardId: boardId ?? this.boardId,
    sortOrder: sortOrder ?? this.sortOrder,
    textDisplay: textDisplay ?? this.textDisplay,
    textTts: textTts.present ? textTts.value : this.textTts,
    imageRef: imageRef.present ? imageRef.value : this.imageRef,
    bgColor: bgColor.present ? bgColor.value : this.bgColor,
    borderColor: borderColor.present ? borderColor.value : this.borderColor,
    actionVocalize: actionVocalize ?? this.actionVocalize,
    actionNavigateToPageId: actionNavigateToPageId.present
        ? actionNavigateToPageId.value
        : this.actionNavigateToPageId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SidebarButtonRow copyWithCompanion(SidebarButtonsCompanion data) {
    return SidebarButtonRow(
      id: data.id.present ? data.id.value : this.id,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      textDisplay: data.textDisplay.present
          ? data.textDisplay.value
          : this.textDisplay,
      textTts: data.textTts.present ? data.textTts.value : this.textTts,
      imageRef: data.imageRef.present ? data.imageRef.value : this.imageRef,
      bgColor: data.bgColor.present ? data.bgColor.value : this.bgColor,
      borderColor: data.borderColor.present
          ? data.borderColor.value
          : this.borderColor,
      actionVocalize: data.actionVocalize.present
          ? data.actionVocalize.value
          : this.actionVocalize,
      actionNavigateToPageId: data.actionNavigateToPageId.present
          ? data.actionNavigateToPageId.value
          : this.actionNavigateToPageId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SidebarButtonRow(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('textDisplay: $textDisplay, ')
          ..write('textTts: $textTts, ')
          ..write('imageRef: $imageRef, ')
          ..write('bgColor: $bgColor, ')
          ..write('borderColor: $borderColor, ')
          ..write('actionVocalize: $actionVocalize, ')
          ..write('actionNavigateToPageId: $actionNavigateToPageId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    boardId,
    sortOrder,
    textDisplay,
    textTts,
    imageRef,
    bgColor,
    borderColor,
    actionVocalize,
    actionNavigateToPageId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SidebarButtonRow &&
          other.id == this.id &&
          other.boardId == this.boardId &&
          other.sortOrder == this.sortOrder &&
          other.textDisplay == this.textDisplay &&
          other.textTts == this.textTts &&
          other.imageRef == this.imageRef &&
          other.bgColor == this.bgColor &&
          other.borderColor == this.borderColor &&
          other.actionVocalize == this.actionVocalize &&
          other.actionNavigateToPageId == this.actionNavigateToPageId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SidebarButtonsCompanion extends UpdateCompanion<SidebarButtonRow> {
  final Value<String> id;
  final Value<String> boardId;
  final Value<int> sortOrder;
  final Value<String> textDisplay;
  final Value<String?> textTts;
  final Value<String?> imageRef;
  final Value<int?> bgColor;
  final Value<int?> borderColor;
  final Value<bool> actionVocalize;
  final Value<String?> actionNavigateToPageId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SidebarButtonsCompanion({
    this.id = const Value.absent(),
    this.boardId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.textDisplay = const Value.absent(),
    this.textTts = const Value.absent(),
    this.imageRef = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.borderColor = const Value.absent(),
    this.actionVocalize = const Value.absent(),
    this.actionNavigateToPageId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SidebarButtonsCompanion.insert({
    required String id,
    required String boardId,
    required int sortOrder,
    required String textDisplay,
    this.textTts = const Value.absent(),
    this.imageRef = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.borderColor = const Value.absent(),
    this.actionVocalize = const Value.absent(),
    this.actionNavigateToPageId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       boardId = Value(boardId),
       sortOrder = Value(sortOrder),
       textDisplay = Value(textDisplay),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SidebarButtonRow> custom({
    Expression<String>? id,
    Expression<String>? boardId,
    Expression<int>? sortOrder,
    Expression<String>? textDisplay,
    Expression<String>? textTts,
    Expression<String>? imageRef,
    Expression<int>? bgColor,
    Expression<int>? borderColor,
    Expression<bool>? actionVocalize,
    Expression<String>? actionNavigateToPageId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boardId != null) 'board_id': boardId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (textDisplay != null) 'text_display': textDisplay,
      if (textTts != null) 'text_tts': textTts,
      if (imageRef != null) 'image_ref': imageRef,
      if (bgColor != null) 'bg_color': bgColor,
      if (borderColor != null) 'border_color': borderColor,
      if (actionVocalize != null) 'action_vocalize': actionVocalize,
      if (actionNavigateToPageId != null)
        'action_navigate_to_page_id': actionNavigateToPageId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SidebarButtonsCompanion copyWith({
    Value<String>? id,
    Value<String>? boardId,
    Value<int>? sortOrder,
    Value<String>? textDisplay,
    Value<String?>? textTts,
    Value<String?>? imageRef,
    Value<int?>? bgColor,
    Value<int?>? borderColor,
    Value<bool>? actionVocalize,
    Value<String?>? actionNavigateToPageId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SidebarButtonsCompanion(
      id: id ?? this.id,
      boardId: boardId ?? this.boardId,
      sortOrder: sortOrder ?? this.sortOrder,
      textDisplay: textDisplay ?? this.textDisplay,
      textTts: textTts ?? this.textTts,
      imageRef: imageRef ?? this.imageRef,
      bgColor: bgColor ?? this.bgColor,
      borderColor: borderColor ?? this.borderColor,
      actionVocalize: actionVocalize ?? this.actionVocalize,
      actionNavigateToPageId:
          actionNavigateToPageId ?? this.actionNavigateToPageId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<String>(boardId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (textDisplay.present) {
      map['text_display'] = Variable<String>(textDisplay.value);
    }
    if (textTts.present) {
      map['text_tts'] = Variable<String>(textTts.value);
    }
    if (imageRef.present) {
      map['image_ref'] = Variable<String>(imageRef.value);
    }
    if (bgColor.present) {
      map['bg_color'] = Variable<int>(bgColor.value);
    }
    if (borderColor.present) {
      map['border_color'] = Variable<int>(borderColor.value);
    }
    if (actionVocalize.present) {
      map['action_vocalize'] = Variable<bool>(actionVocalize.value);
    }
    if (actionNavigateToPageId.present) {
      map['action_navigate_to_page_id'] = Variable<String>(
        actionNavigateToPageId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SidebarButtonsCompanion(')
          ..write('id: $id, ')
          ..write('boardId: $boardId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('textDisplay: $textDisplay, ')
          ..write('textTts: $textTts, ')
          ..write('imageRef: $imageRef, ')
          ..write('bgColor: $bgColor, ')
          ..write('borderColor: $borderColor, ')
          ..write('actionVocalize: $actionVocalize, ')
          ..write('actionNavigateToPageId: $actionNavigateToPageId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PictogramsTable extends Pictograms
    with TableInfo<$PictogramsTable, PictogramRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PictogramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetPathMeta = const VerificationMeta(
    'assetPath',
  );
  @override
  late final GeneratedColumn<String> assetPath = GeneratedColumn<String>(
    'asset_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _synonymsMeta = const VerificationMeta(
    'synonyms',
  );
  @override
  late final GeneratedColumn<String> synonyms = GeneratedColumn<String>(
    'synonyms',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    label,
    category,
    assetPath,
    synonyms,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pictograms';
  @override
  VerificationContext validateIntegrity(
    Insertable<PictogramRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('asset_path')) {
      context.handle(
        _assetPathMeta,
        assetPath.isAcceptableOrUnknown(data['asset_path']!, _assetPathMeta),
      );
    } else if (isInserting) {
      context.missing(_assetPathMeta);
    }
    if (data.containsKey('synonyms')) {
      context.handle(
        _synonymsMeta,
        synonyms.isAcceptableOrUnknown(data['synonyms']!, _synonymsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PictogramRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PictogramRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      assetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_path'],
      )!,
      synonyms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synonyms'],
      ),
    );
  }

  @override
  $PictogramsTable createAlias(String alias) {
    return $PictogramsTable(attachedDatabase, alias);
  }
}

class PictogramRow extends DataClass implements Insertable<PictogramRow> {
  final String id;
  final String slug;
  final String label;
  final String category;
  final String assetPath;
  final String? synonyms;
  const PictogramRow({
    required this.id,
    required this.slug,
    required this.label,
    required this.category,
    required this.assetPath,
    this.synonyms,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['label'] = Variable<String>(label);
    map['category'] = Variable<String>(category);
    map['asset_path'] = Variable<String>(assetPath);
    if (!nullToAbsent || synonyms != null) {
      map['synonyms'] = Variable<String>(synonyms);
    }
    return map;
  }

  PictogramsCompanion toCompanion(bool nullToAbsent) {
    return PictogramsCompanion(
      id: Value(id),
      slug: Value(slug),
      label: Value(label),
      category: Value(category),
      assetPath: Value(assetPath),
      synonyms: synonyms == null && nullToAbsent
          ? const Value.absent()
          : Value(synonyms),
    );
  }

  factory PictogramRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PictogramRow(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      label: serializer.fromJson<String>(json['label']),
      category: serializer.fromJson<String>(json['category']),
      assetPath: serializer.fromJson<String>(json['assetPath']),
      synonyms: serializer.fromJson<String?>(json['synonyms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'label': serializer.toJson<String>(label),
      'category': serializer.toJson<String>(category),
      'assetPath': serializer.toJson<String>(assetPath),
      'synonyms': serializer.toJson<String?>(synonyms),
    };
  }

  PictogramRow copyWith({
    String? id,
    String? slug,
    String? label,
    String? category,
    String? assetPath,
    Value<String?> synonyms = const Value.absent(),
  }) => PictogramRow(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    label: label ?? this.label,
    category: category ?? this.category,
    assetPath: assetPath ?? this.assetPath,
    synonyms: synonyms.present ? synonyms.value : this.synonyms,
  );
  PictogramRow copyWithCompanion(PictogramsCompanion data) {
    return PictogramRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      label: data.label.present ? data.label.value : this.label,
      category: data.category.present ? data.category.value : this.category,
      assetPath: data.assetPath.present ? data.assetPath.value : this.assetPath,
      synonyms: data.synonyms.present ? data.synonyms.value : this.synonyms,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PictogramRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('assetPath: $assetPath, ')
          ..write('synonyms: $synonyms')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, slug, label, category, assetPath, synonyms);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PictogramRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.label == this.label &&
          other.category == this.category &&
          other.assetPath == this.assetPath &&
          other.synonyms == this.synonyms);
}

class PictogramsCompanion extends UpdateCompanion<PictogramRow> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> label;
  final Value<String> category;
  final Value<String> assetPath;
  final Value<String?> synonyms;
  final Value<int> rowid;
  const PictogramsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.label = const Value.absent(),
    this.category = const Value.absent(),
    this.assetPath = const Value.absent(),
    this.synonyms = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PictogramsCompanion.insert({
    required String id,
    required String slug,
    required String label,
    required String category,
    required String assetPath,
    this.synonyms = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       label = Value(label),
       category = Value(category),
       assetPath = Value(assetPath);
  static Insertable<PictogramRow> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? label,
    Expression<String>? category,
    Expression<String>? assetPath,
    Expression<String>? synonyms,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (label != null) 'label': label,
      if (category != null) 'category': category,
      if (assetPath != null) 'asset_path': assetPath,
      if (synonyms != null) 'synonyms': synonyms,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PictogramsCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? label,
    Value<String>? category,
    Value<String>? assetPath,
    Value<String?>? synonyms,
    Value<int>? rowid,
  }) {
    return PictogramsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      label: label ?? this.label,
      category: category ?? this.category,
      assetPath: assetPath ?? this.assetPath,
      synonyms: synonyms ?? this.synonyms,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (assetPath.present) {
      map['asset_path'] = Variable<String>(assetPath.value);
    }
    if (synonyms.present) {
      map['synonyms'] = Variable<String>(synonyms.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PictogramsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('assetPath: $assetPath, ')
          ..write('synonyms: $synonyms, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boardIdMeta = const VerificationMeta(
    'boardId',
  );
  @override
  late final GeneratedColumn<String> boardId = GeneratedColumn<String>(
    'board_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entity,
    entityId,
    op,
    boardId,
    seq,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('board_id')) {
      context.handle(
        _boardIdMeta,
        boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boardIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, entityId};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      boardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}board_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  /// board | page | button | sidebarButton
  final String entity;
  final String entityId;

  /// upsert | delete
  final String op;

  /// Prancha do registro — necessária para exclusões (a linha já não existe)
  final String boardId;

  /// Contador crescente a cada enfileiramento. O sync só remove da fila a
  /// entrada que enviou: se o registro for editado durante o envio, o seq
  /// muda e a nova edição continua na fila. (DateTime no Drift tem precisão
  /// de segundos, insuficiente para isso.)
  final int seq;
  final DateTime queuedAt;
  const OutboxRow({
    required this.entity,
    required this.entityId,
    required this.op,
    required this.boardId,
    required this.seq,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['board_id'] = Variable<String>(boardId);
    map['seq'] = Variable<int>(seq);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      entity: Value(entity),
      entityId: Value(entityId),
      op: Value(op),
      boardId: Value(boardId),
      seq: Value(seq),
      queuedAt: Value(queuedAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      boardId: serializer.fromJson<String>(json['boardId']),
      seq: serializer.fromJson<int>(json['seq']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'boardId': serializer.toJson<String>(boardId),
      'seq': serializer.toJson<int>(seq),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  OutboxRow copyWith({
    String? entity,
    String? entityId,
    String? op,
    String? boardId,
    int? seq,
    DateTime? queuedAt,
  }) => OutboxRow(
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    boardId: boardId ?? this.boardId,
    seq: seq ?? this.seq,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      seq: data.seq.present ? data.seq.value : this.seq,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('boardId: $boardId, ')
          ..write('seq: $seq, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, entityId, op, boardId, seq, queuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.boardId == this.boardId &&
          other.seq == this.seq &&
          other.queuedAt == this.queuedAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> boardId;
  final Value<int> seq;
  final Value<DateTime> queuedAt;
  final Value<int> rowid;
  const OutboxCompanion({
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.boardId = const Value.absent(),
    this.seq = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String entity,
    required String entityId,
    required String op,
    required String boardId,
    required int seq,
    required DateTime queuedAt,
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       entityId = Value(entityId),
       op = Value(op),
       boardId = Value(boardId),
       seq = Value(seq),
       queuedAt = Value(queuedAt);
  static Insertable<OutboxRow> custom({
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? boardId,
    Expression<int>? seq,
    Expression<DateTime>? queuedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (boardId != null) 'board_id': boardId,
      if (seq != null) 'seq': seq,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? boardId,
    Value<int>? seq,
    Value<DateTime>? queuedAt,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      boardId: boardId ?? this.boardId,
      seq: seq ?? this.seq,
      queuedAt: queuedAt ?? this.queuedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<String>(boardId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('boardId: $boardId, ')
          ..write('seq: $seq, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTable extends SyncMeta
    with TableInfo<$SyncMetaTable, SyncMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncMetaTable createAlias(String alias) {
    return $SyncMetaTable(attachedDatabase, alias);
  }
}

class SyncMetaRow extends DataClass implements Insertable<SyncMetaRow> {
  final String key;
  final String value;
  const SyncMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncMetaCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaCompanion(key: Value(key), value: Value(value));
  }

  factory SyncMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncMetaRow copyWith({String? key, String? value}) =>
      SyncMetaRow(key: key ?? this.key, value: value ?? this.value);
  SyncMetaRow copyWithCompanion(SyncMetaCompanion data) {
    return SyncMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncMetaCompanion extends UpdateCompanion<SyncMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncMetaRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BoardsTable boards = $BoardsTable(this);
  late final $PagesTable pages = $PagesTable(this);
  late final $ButtonsTable buttons = $ButtonsTable(this);
  late final $SidebarButtonsTable sidebarButtons = $SidebarButtonsTable(this);
  late final $PictogramsTable pictograms = $PictogramsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncMetaTable syncMeta = $SyncMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    boards,
    pages,
    buttons,
    sidebarButtons,
    pictograms,
    outbox,
    syncMeta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'boards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('buttons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'boards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sidebar_buttons', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BoardsTableCreateCompanionBuilder =
    BoardsCompanion Function({
      required String id,
      required String title,
      Value<int> defaultLayoutRows,
      Value<int> defaultLayoutCols,
      Value<bool> showActivityBar,
      Value<bool> showSidebar,
      Value<int> sidebarRows,
      Value<bool> useTu,
      Value<bool> conjugationLongPress,
      Value<String> role,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$BoardsTableUpdateCompanionBuilder =
    BoardsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> defaultLayoutRows,
      Value<int> defaultLayoutCols,
      Value<bool> showActivityBar,
      Value<bool> showSidebar,
      Value<int> sidebarRows,
      Value<bool> useTu,
      Value<bool> conjugationLongPress,
      Value<String> role,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$BoardsTableReferences
    extends BaseReferences<_$AppDatabase, $BoardsTable, BoardRow> {
  $$BoardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PagesTable, List<PageRow>> _pagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pages,
    aliasName: $_aliasNameGenerator(db.boards.id, db.pages.boardId),
  );

  $$PagesTableProcessedTableManager get pagesRefs {
    final manager = $$PagesTableTableManager(
      $_db,
      $_db.pages,
    ).filter((f) => f.boardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SidebarButtonsTable, List<SidebarButtonRow>>
  _sidebarButtonsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sidebarButtons,
    aliasName: $_aliasNameGenerator(db.boards.id, db.sidebarButtons.boardId),
  );

  $$SidebarButtonsTableProcessedTableManager get sidebarButtonsRefs {
    final manager = $$SidebarButtonsTableTableManager(
      $_db,
      $_db.sidebarButtons,
    ).filter((f) => f.boardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sidebarButtonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BoardsTableFilterComposer
    extends Composer<_$AppDatabase, $BoardsTable> {
  $$BoardsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultLayoutRows => $composableBuilder(
    column: $table.defaultLayoutRows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultLayoutCols => $composableBuilder(
    column: $table.defaultLayoutCols,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showActivityBar => $composableBuilder(
    column: $table.showActivityBar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showSidebar => $composableBuilder(
    column: $table.showSidebar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sidebarRows => $composableBuilder(
    column: $table.sidebarRows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get useTu => $composableBuilder(
    column: $table.useTu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get conjugationLongPress => $composableBuilder(
    column: $table.conjugationLongPress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pagesRefs(
    Expression<bool> Function($$PagesTableFilterComposer f) f,
  ) {
    final $$PagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableFilterComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sidebarButtonsRefs(
    Expression<bool> Function($$SidebarButtonsTableFilterComposer f) f,
  ) {
    final $$SidebarButtonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sidebarButtons,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SidebarButtonsTableFilterComposer(
            $db: $db,
            $table: $db.sidebarButtons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BoardsTableOrderingComposer
    extends Composer<_$AppDatabase, $BoardsTable> {
  $$BoardsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultLayoutRows => $composableBuilder(
    column: $table.defaultLayoutRows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultLayoutCols => $composableBuilder(
    column: $table.defaultLayoutCols,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showActivityBar => $composableBuilder(
    column: $table.showActivityBar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showSidebar => $composableBuilder(
    column: $table.showSidebar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sidebarRows => $composableBuilder(
    column: $table.sidebarRows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get useTu => $composableBuilder(
    column: $table.useTu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get conjugationLongPress => $composableBuilder(
    column: $table.conjugationLongPress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BoardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BoardsTable> {
  $$BoardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get defaultLayoutRows => $composableBuilder(
    column: $table.defaultLayoutRows,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultLayoutCols => $composableBuilder(
    column: $table.defaultLayoutCols,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showActivityBar => $composableBuilder(
    column: $table.showActivityBar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showSidebar => $composableBuilder(
    column: $table.showSidebar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sidebarRows => $composableBuilder(
    column: $table.sidebarRows,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get useTu =>
      $composableBuilder(column: $table.useTu, builder: (column) => column);

  GeneratedColumn<bool> get conjugationLongPress => $composableBuilder(
    column: $table.conjugationLongPress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> pagesRefs<T extends Object>(
    Expression<T> Function($$PagesTableAnnotationComposer a) f,
  ) {
    final $$PagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableAnnotationComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sidebarButtonsRefs<T extends Object>(
    Expression<T> Function($$SidebarButtonsTableAnnotationComposer a) f,
  ) {
    final $$SidebarButtonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sidebarButtons,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SidebarButtonsTableAnnotationComposer(
            $db: $db,
            $table: $db.sidebarButtons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BoardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BoardsTable,
          BoardRow,
          $$BoardsTableFilterComposer,
          $$BoardsTableOrderingComposer,
          $$BoardsTableAnnotationComposer,
          $$BoardsTableCreateCompanionBuilder,
          $$BoardsTableUpdateCompanionBuilder,
          (BoardRow, $$BoardsTableReferences),
          BoardRow,
          PrefetchHooks Function({bool pagesRefs, bool sidebarButtonsRefs})
        > {
  $$BoardsTableTableManager(_$AppDatabase db, $BoardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BoardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BoardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BoardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> defaultLayoutRows = const Value.absent(),
                Value<int> defaultLayoutCols = const Value.absent(),
                Value<bool> showActivityBar = const Value.absent(),
                Value<bool> showSidebar = const Value.absent(),
                Value<int> sidebarRows = const Value.absent(),
                Value<bool> useTu = const Value.absent(),
                Value<bool> conjugationLongPress = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BoardsCompanion(
                id: id,
                title: title,
                defaultLayoutRows: defaultLayoutRows,
                defaultLayoutCols: defaultLayoutCols,
                showActivityBar: showActivityBar,
                showSidebar: showSidebar,
                sidebarRows: sidebarRows,
                useTu: useTu,
                conjugationLongPress: conjugationLongPress,
                role: role,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<int> defaultLayoutRows = const Value.absent(),
                Value<int> defaultLayoutCols = const Value.absent(),
                Value<bool> showActivityBar = const Value.absent(),
                Value<bool> showSidebar = const Value.absent(),
                Value<int> sidebarRows = const Value.absent(),
                Value<bool> useTu = const Value.absent(),
                Value<bool> conjugationLongPress = const Value.absent(),
                Value<String> role = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BoardsCompanion.insert(
                id: id,
                title: title,
                defaultLayoutRows: defaultLayoutRows,
                defaultLayoutCols: defaultLayoutCols,
                showActivityBar: showActivityBar,
                showSidebar: showSidebar,
                sidebarRows: sidebarRows,
                useTu: useTu,
                conjugationLongPress: conjugationLongPress,
                role: role,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BoardsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({pagesRefs = false, sidebarButtonsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pagesRefs) db.pages,
                    if (sidebarButtonsRefs) db.sidebarButtons,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pagesRefs)
                        await $_getPrefetchedData<
                          BoardRow,
                          $BoardsTable,
                          PageRow
                        >(
                          currentTable: table,
                          referencedTable: $$BoardsTableReferences
                              ._pagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BoardsTableReferences(db, table, p0).pagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.boardId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (sidebarButtonsRefs)
                        await $_getPrefetchedData<
                          BoardRow,
                          $BoardsTable,
                          SidebarButtonRow
                        >(
                          currentTable: table,
                          referencedTable: $$BoardsTableReferences
                              ._sidebarButtonsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BoardsTableReferences(
                                db,
                                table,
                                p0,
                              ).sidebarButtonsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.boardId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BoardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BoardsTable,
      BoardRow,
      $$BoardsTableFilterComposer,
      $$BoardsTableOrderingComposer,
      $$BoardsTableAnnotationComposer,
      $$BoardsTableCreateCompanionBuilder,
      $$BoardsTableUpdateCompanionBuilder,
      (BoardRow, $$BoardsTableReferences),
      BoardRow,
      PrefetchHooks Function({bool pagesRefs, bool sidebarButtonsRefs})
    >;
typedef $$PagesTableCreateCompanionBuilder =
    PagesCompanion Function({
      required String id,
      required String boardId,
      required String title,
      required int sortOrder,
      Value<int> bgColor,
      Value<String?> coverImageRef,
      Value<int?> layoutRows,
      Value<int?> layoutCols,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PagesTableUpdateCompanionBuilder =
    PagesCompanion Function({
      Value<String> id,
      Value<String> boardId,
      Value<String> title,
      Value<int> sortOrder,
      Value<int> bgColor,
      Value<String?> coverImageRef,
      Value<int?> layoutRows,
      Value<int?> layoutCols,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PagesTableReferences
    extends BaseReferences<_$AppDatabase, $PagesTable, PageRow> {
  $$PagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BoardsTable _boardIdTable(_$AppDatabase db) => db.boards.createAlias(
    $_aliasNameGenerator(db.pages.boardId, db.boards.id),
  );

  $$BoardsTableProcessedTableManager get boardId {
    final $_column = $_itemColumn<String>('board_id')!;

    final manager = $$BoardsTableTableManager(
      $_db,
      $_db.boards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ButtonsTable, List<ButtonRow>> _buttonsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.buttons,
    aliasName: $_aliasNameGenerator(db.pages.id, db.buttons.pageId),
  );

  $$ButtonsTableProcessedTableManager get buttonsRefs {
    final manager = $$ButtonsTableTableManager(
      $_db,
      $_db.buttons,
    ).filter((f) => f.pageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_buttonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PagesTableFilterComposer extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get layoutRows => $composableBuilder(
    column: $table.layoutRows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get layoutCols => $composableBuilder(
    column: $table.layoutCols,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BoardsTableFilterComposer get boardId {
    final $$BoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableFilterComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> buttonsRefs(
    Expression<bool> Function($$ButtonsTableFilterComposer f) f,
  ) {
    final $$ButtonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buttons,
      getReferencedColumn: (t) => t.pageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ButtonsTableFilterComposer(
            $db: $db,
            $table: $db.buttons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get layoutRows => $composableBuilder(
    column: $table.layoutRows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get layoutCols => $composableBuilder(
    column: $table.layoutCols,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BoardsTableOrderingComposer get boardId {
    final $$BoardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableOrderingComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagesTable> {
  $$PagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get bgColor =>
      $composableBuilder(column: $table.bgColor, builder: (column) => column);

  GeneratedColumn<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => column,
  );

  GeneratedColumn<int> get layoutRows => $composableBuilder(
    column: $table.layoutRows,
    builder: (column) => column,
  );

  GeneratedColumn<int> get layoutCols => $composableBuilder(
    column: $table.layoutCols,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BoardsTableAnnotationComposer get boardId {
    final $$BoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> buttonsRefs<T extends Object>(
    Expression<T> Function($$ButtonsTableAnnotationComposer a) f,
  ) {
    final $$ButtonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buttons,
      getReferencedColumn: (t) => t.pageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ButtonsTableAnnotationComposer(
            $db: $db,
            $table: $db.buttons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagesTable,
          PageRow,
          $$PagesTableFilterComposer,
          $$PagesTableOrderingComposer,
          $$PagesTableAnnotationComposer,
          $$PagesTableCreateCompanionBuilder,
          $$PagesTableUpdateCompanionBuilder,
          (PageRow, $$PagesTableReferences),
          PageRow,
          PrefetchHooks Function({bool boardId, bool buttonsRefs})
        > {
  $$PagesTableTableManager(_$AppDatabase db, $PagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> boardId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> bgColor = const Value.absent(),
                Value<String?> coverImageRef = const Value.absent(),
                Value<int?> layoutRows = const Value.absent(),
                Value<int?> layoutCols = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion(
                id: id,
                boardId: boardId,
                title: title,
                sortOrder: sortOrder,
                bgColor: bgColor,
                coverImageRef: coverImageRef,
                layoutRows: layoutRows,
                layoutCols: layoutCols,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String boardId,
                required String title,
                required int sortOrder,
                Value<int> bgColor = const Value.absent(),
                Value<String?> coverImageRef = const Value.absent(),
                Value<int?> layoutRows = const Value.absent(),
                Value<int?> layoutCols = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion.insert(
                id: id,
                boardId: boardId,
                title: title,
                sortOrder: sortOrder,
                bgColor: bgColor,
                coverImageRef: coverImageRef,
                layoutRows: layoutRows,
                layoutCols: layoutCols,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PagesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({boardId = false, buttonsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (buttonsRefs) db.buttons],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (boardId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.boardId,
                                referencedTable: $$PagesTableReferences
                                    ._boardIdTable(db),
                                referencedColumn: $$PagesTableReferences
                                    ._boardIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (buttonsRefs)
                    await $_getPrefetchedData<PageRow, $PagesTable, ButtonRow>(
                      currentTable: table,
                      referencedTable: $$PagesTableReferences._buttonsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PagesTableReferences(db, table, p0).buttonsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.pageId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagesTable,
      PageRow,
      $$PagesTableFilterComposer,
      $$PagesTableOrderingComposer,
      $$PagesTableAnnotationComposer,
      $$PagesTableCreateCompanionBuilder,
      $$PagesTableUpdateCompanionBuilder,
      (PageRow, $$PagesTableReferences),
      PageRow,
      PrefetchHooks Function({bool boardId, bool buttonsRefs})
    >;
typedef $$ButtonsTableCreateCompanionBuilder =
    ButtonsCompanion Function({
      required String id,
      required String pageId,
      Value<int> subPageIndex,
      required int gridRow,
      required int gridCol,
      required String textDisplay,
      Value<String?> textTts,
      Value<String?> imageRef,
      Value<int?> bgColor,
      Value<int?> borderColor,
      Value<bool> actionVocalize,
      Value<String?> actionNavigateToPageId,
      Value<bool> conjugateVerb,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ButtonsTableUpdateCompanionBuilder =
    ButtonsCompanion Function({
      Value<String> id,
      Value<String> pageId,
      Value<int> subPageIndex,
      Value<int> gridRow,
      Value<int> gridCol,
      Value<String> textDisplay,
      Value<String?> textTts,
      Value<String?> imageRef,
      Value<int?> bgColor,
      Value<int?> borderColor,
      Value<bool> actionVocalize,
      Value<String?> actionNavigateToPageId,
      Value<bool> conjugateVerb,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ButtonsTableReferences
    extends BaseReferences<_$AppDatabase, $ButtonsTable, ButtonRow> {
  $$ButtonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PagesTable _pageIdTable(_$AppDatabase db) => db.pages.createAlias(
    $_aliasNameGenerator(db.buttons.pageId, db.pages.id),
  );

  $$PagesTableProcessedTableManager get pageId {
    final $_column = $_itemColumn<String>('page_id')!;

    final manager = $$PagesTableTableManager(
      $_db,
      $_db.pages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ButtonsTableFilterComposer
    extends Composer<_$AppDatabase, $ButtonsTable> {
  $$ButtonsTableFilterComposer({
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

  ColumnFilters<int> get subPageIndex => $composableBuilder(
    column: $table.subPageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridRow => $composableBuilder(
    column: $table.gridRow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridCol => $composableBuilder(
    column: $table.gridCol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTts => $composableBuilder(
    column: $table.textTts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageRef => $composableBuilder(
    column: $table.imageRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get conjugateVerb => $composableBuilder(
    column: $table.conjugateVerb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PagesTableFilterComposer get pageId {
    final $$PagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pageId,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableFilterComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ButtonsTableOrderingComposer
    extends Composer<_$AppDatabase, $ButtonsTable> {
  $$ButtonsTableOrderingComposer({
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

  ColumnOrderings<int> get subPageIndex => $composableBuilder(
    column: $table.subPageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridRow => $composableBuilder(
    column: $table.gridRow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridCol => $composableBuilder(
    column: $table.gridCol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTts => $composableBuilder(
    column: $table.textTts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageRef => $composableBuilder(
    column: $table.imageRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get conjugateVerb => $composableBuilder(
    column: $table.conjugateVerb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PagesTableOrderingComposer get pageId {
    final $$PagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pageId,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableOrderingComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ButtonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ButtonsTable> {
  $$ButtonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get subPageIndex => $composableBuilder(
    column: $table.subPageIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gridRow =>
      $composableBuilder(column: $table.gridRow, builder: (column) => column);

  GeneratedColumn<int> get gridCol =>
      $composableBuilder(column: $table.gridCol, builder: (column) => column);

  GeneratedColumn<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTts =>
      $composableBuilder(column: $table.textTts, builder: (column) => column);

  GeneratedColumn<String> get imageRef =>
      $composableBuilder(column: $table.imageRef, builder: (column) => column);

  GeneratedColumn<int> get bgColor =>
      $composableBuilder(column: $table.bgColor, builder: (column) => column);

  GeneratedColumn<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get conjugateVerb => $composableBuilder(
    column: $table.conjugateVerb,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PagesTableAnnotationComposer get pageId {
    final $$PagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pageId,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableAnnotationComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ButtonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ButtonsTable,
          ButtonRow,
          $$ButtonsTableFilterComposer,
          $$ButtonsTableOrderingComposer,
          $$ButtonsTableAnnotationComposer,
          $$ButtonsTableCreateCompanionBuilder,
          $$ButtonsTableUpdateCompanionBuilder,
          (ButtonRow, $$ButtonsTableReferences),
          ButtonRow,
          PrefetchHooks Function({bool pageId})
        > {
  $$ButtonsTableTableManager(_$AppDatabase db, $ButtonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ButtonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ButtonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ButtonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pageId = const Value.absent(),
                Value<int> subPageIndex = const Value.absent(),
                Value<int> gridRow = const Value.absent(),
                Value<int> gridCol = const Value.absent(),
                Value<String> textDisplay = const Value.absent(),
                Value<String?> textTts = const Value.absent(),
                Value<String?> imageRef = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> borderColor = const Value.absent(),
                Value<bool> actionVocalize = const Value.absent(),
                Value<String?> actionNavigateToPageId = const Value.absent(),
                Value<bool> conjugateVerb = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ButtonsCompanion(
                id: id,
                pageId: pageId,
                subPageIndex: subPageIndex,
                gridRow: gridRow,
                gridCol: gridCol,
                textDisplay: textDisplay,
                textTts: textTts,
                imageRef: imageRef,
                bgColor: bgColor,
                borderColor: borderColor,
                actionVocalize: actionVocalize,
                actionNavigateToPageId: actionNavigateToPageId,
                conjugateVerb: conjugateVerb,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pageId,
                Value<int> subPageIndex = const Value.absent(),
                required int gridRow,
                required int gridCol,
                required String textDisplay,
                Value<String?> textTts = const Value.absent(),
                Value<String?> imageRef = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> borderColor = const Value.absent(),
                Value<bool> actionVocalize = const Value.absent(),
                Value<String?> actionNavigateToPageId = const Value.absent(),
                Value<bool> conjugateVerb = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ButtonsCompanion.insert(
                id: id,
                pageId: pageId,
                subPageIndex: subPageIndex,
                gridRow: gridRow,
                gridCol: gridCol,
                textDisplay: textDisplay,
                textTts: textTts,
                imageRef: imageRef,
                bgColor: bgColor,
                borderColor: borderColor,
                actionVocalize: actionVocalize,
                actionNavigateToPageId: actionNavigateToPageId,
                conjugateVerb: conjugateVerb,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ButtonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.pageId,
                                referencedTable: $$ButtonsTableReferences
                                    ._pageIdTable(db),
                                referencedColumn: $$ButtonsTableReferences
                                    ._pageIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ButtonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ButtonsTable,
      ButtonRow,
      $$ButtonsTableFilterComposer,
      $$ButtonsTableOrderingComposer,
      $$ButtonsTableAnnotationComposer,
      $$ButtonsTableCreateCompanionBuilder,
      $$ButtonsTableUpdateCompanionBuilder,
      (ButtonRow, $$ButtonsTableReferences),
      ButtonRow,
      PrefetchHooks Function({bool pageId})
    >;
typedef $$SidebarButtonsTableCreateCompanionBuilder =
    SidebarButtonsCompanion Function({
      required String id,
      required String boardId,
      required int sortOrder,
      required String textDisplay,
      Value<String?> textTts,
      Value<String?> imageRef,
      Value<int?> bgColor,
      Value<int?> borderColor,
      Value<bool> actionVocalize,
      Value<String?> actionNavigateToPageId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SidebarButtonsTableUpdateCompanionBuilder =
    SidebarButtonsCompanion Function({
      Value<String> id,
      Value<String> boardId,
      Value<int> sortOrder,
      Value<String> textDisplay,
      Value<String?> textTts,
      Value<String?> imageRef,
      Value<int?> bgColor,
      Value<int?> borderColor,
      Value<bool> actionVocalize,
      Value<String?> actionNavigateToPageId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SidebarButtonsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SidebarButtonsTable, SidebarButtonRow> {
  $$SidebarButtonsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BoardsTable _boardIdTable(_$AppDatabase db) => db.boards.createAlias(
    $_aliasNameGenerator(db.sidebarButtons.boardId, db.boards.id),
  );

  $$BoardsTableProcessedTableManager get boardId {
    final $_column = $_itemColumn<String>('board_id')!;

    final manager = $$BoardsTableTableManager(
      $_db,
      $_db.boards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SidebarButtonsTableFilterComposer
    extends Composer<_$AppDatabase, $SidebarButtonsTable> {
  $$SidebarButtonsTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTts => $composableBuilder(
    column: $table.textTts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageRef => $composableBuilder(
    column: $table.imageRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BoardsTableFilterComposer get boardId {
    final $$BoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableFilterComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SidebarButtonsTableOrderingComposer
    extends Composer<_$AppDatabase, $SidebarButtonsTable> {
  $$SidebarButtonsTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTts => $composableBuilder(
    column: $table.textTts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageRef => $composableBuilder(
    column: $table.imageRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BoardsTableOrderingComposer get boardId {
    final $$BoardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableOrderingComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SidebarButtonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SidebarButtonsTable> {
  $$SidebarButtonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get textDisplay => $composableBuilder(
    column: $table.textDisplay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTts =>
      $composableBuilder(column: $table.textTts, builder: (column) => column);

  GeneratedColumn<String> get imageRef =>
      $composableBuilder(column: $table.imageRef, builder: (column) => column);

  GeneratedColumn<int> get bgColor =>
      $composableBuilder(column: $table.bgColor, builder: (column) => column);

  GeneratedColumn<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get actionVocalize => $composableBuilder(
    column: $table.actionVocalize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionNavigateToPageId => $composableBuilder(
    column: $table.actionNavigateToPageId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BoardsTableAnnotationComposer get boardId {
    final $$BoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.boards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.boards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SidebarButtonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SidebarButtonsTable,
          SidebarButtonRow,
          $$SidebarButtonsTableFilterComposer,
          $$SidebarButtonsTableOrderingComposer,
          $$SidebarButtonsTableAnnotationComposer,
          $$SidebarButtonsTableCreateCompanionBuilder,
          $$SidebarButtonsTableUpdateCompanionBuilder,
          (SidebarButtonRow, $$SidebarButtonsTableReferences),
          SidebarButtonRow,
          PrefetchHooks Function({bool boardId})
        > {
  $$SidebarButtonsTableTableManager(
    _$AppDatabase db,
    $SidebarButtonsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SidebarButtonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SidebarButtonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SidebarButtonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> boardId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> textDisplay = const Value.absent(),
                Value<String?> textTts = const Value.absent(),
                Value<String?> imageRef = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> borderColor = const Value.absent(),
                Value<bool> actionVocalize = const Value.absent(),
                Value<String?> actionNavigateToPageId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SidebarButtonsCompanion(
                id: id,
                boardId: boardId,
                sortOrder: sortOrder,
                textDisplay: textDisplay,
                textTts: textTts,
                imageRef: imageRef,
                bgColor: bgColor,
                borderColor: borderColor,
                actionVocalize: actionVocalize,
                actionNavigateToPageId: actionNavigateToPageId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String boardId,
                required int sortOrder,
                required String textDisplay,
                Value<String?> textTts = const Value.absent(),
                Value<String?> imageRef = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> borderColor = const Value.absent(),
                Value<bool> actionVocalize = const Value.absent(),
                Value<String?> actionNavigateToPageId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SidebarButtonsCompanion.insert(
                id: id,
                boardId: boardId,
                sortOrder: sortOrder,
                textDisplay: textDisplay,
                textTts: textTts,
                imageRef: imageRef,
                bgColor: bgColor,
                borderColor: borderColor,
                actionVocalize: actionVocalize,
                actionNavigateToPageId: actionNavigateToPageId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SidebarButtonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({boardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (boardId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.boardId,
                                referencedTable: $$SidebarButtonsTableReferences
                                    ._boardIdTable(db),
                                referencedColumn:
                                    $$SidebarButtonsTableReferences
                                        ._boardIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SidebarButtonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SidebarButtonsTable,
      SidebarButtonRow,
      $$SidebarButtonsTableFilterComposer,
      $$SidebarButtonsTableOrderingComposer,
      $$SidebarButtonsTableAnnotationComposer,
      $$SidebarButtonsTableCreateCompanionBuilder,
      $$SidebarButtonsTableUpdateCompanionBuilder,
      (SidebarButtonRow, $$SidebarButtonsTableReferences),
      SidebarButtonRow,
      PrefetchHooks Function({bool boardId})
    >;
typedef $$PictogramsTableCreateCompanionBuilder =
    PictogramsCompanion Function({
      required String id,
      required String slug,
      required String label,
      required String category,
      required String assetPath,
      Value<String?> synonyms,
      Value<int> rowid,
    });
typedef $$PictogramsTableUpdateCompanionBuilder =
    PictogramsCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> label,
      Value<String> category,
      Value<String> assetPath,
      Value<String?> synonyms,
      Value<int> rowid,
    });

class $$PictogramsTableFilterComposer
    extends Composer<_$AppDatabase, $PictogramsTable> {
  $$PictogramsTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetPath => $composableBuilder(
    column: $table.assetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PictogramsTableOrderingComposer
    extends Composer<_$AppDatabase, $PictogramsTable> {
  $$PictogramsTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetPath => $composableBuilder(
    column: $table.assetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PictogramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PictogramsTable> {
  $$PictogramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get assetPath =>
      $composableBuilder(column: $table.assetPath, builder: (column) => column);

  GeneratedColumn<String> get synonyms =>
      $composableBuilder(column: $table.synonyms, builder: (column) => column);
}

class $$PictogramsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PictogramsTable,
          PictogramRow,
          $$PictogramsTableFilterComposer,
          $$PictogramsTableOrderingComposer,
          $$PictogramsTableAnnotationComposer,
          $$PictogramsTableCreateCompanionBuilder,
          $$PictogramsTableUpdateCompanionBuilder,
          (
            PictogramRow,
            BaseReferences<_$AppDatabase, $PictogramsTable, PictogramRow>,
          ),
          PictogramRow,
          PrefetchHooks Function()
        > {
  $$PictogramsTableTableManager(_$AppDatabase db, $PictogramsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PictogramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PictogramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PictogramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> assetPath = const Value.absent(),
                Value<String?> synonyms = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PictogramsCompanion(
                id: id,
                slug: slug,
                label: label,
                category: category,
                assetPath: assetPath,
                synonyms: synonyms,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String label,
                required String category,
                required String assetPath,
                Value<String?> synonyms = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PictogramsCompanion.insert(
                id: id,
                slug: slug,
                label: label,
                category: category,
                assetPath: assetPath,
                synonyms: synonyms,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PictogramsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PictogramsTable,
      PictogramRow,
      $$PictogramsTableFilterComposer,
      $$PictogramsTableOrderingComposer,
      $$PictogramsTableAnnotationComposer,
      $$PictogramsTableCreateCompanionBuilder,
      $$PictogramsTableUpdateCompanionBuilder,
      (
        PictogramRow,
        BaseReferences<_$AppDatabase, $PictogramsTable, PictogramRow>,
      ),
      PictogramRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      required String entity,
      required String entityId,
      required String op,
      required String boardId,
      required int seq,
      required DateTime queuedAt,
      Value<int> rowid,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<String> entity,
      Value<String> entityId,
      Value<String> op,
      Value<String> boardId,
      Value<int> seq,
      Value<DateTime> queuedAt,
      Value<int> rowid,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boardId => $composableBuilder(
    column: $table.boardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boardId => $composableBuilder(
    column: $table.boardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get boardId =>
      $composableBuilder(column: $table.boardId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> boardId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion(
                entity: entity,
                entityId: entityId,
                op: op,
                boardId: boardId,
                seq: seq,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required String entityId,
                required String op,
                required String boardId,
                required int seq,
                required DateTime queuedAt,
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion.insert(
                entity: entity,
                entityId: entityId,
                op: op,
                boardId: boardId,
                seq: seq,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncMetaTableCreateCompanionBuilder =
    SyncMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SyncMetaTableUpdateCompanionBuilder =
    SyncMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SyncMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetaTable,
          SyncMetaRow,
          $$SyncMetaTableFilterComposer,
          $$SyncMetaTableOrderingComposer,
          $$SyncMetaTableAnnotationComposer,
          $$SyncMetaTableCreateCompanionBuilder,
          $$SyncMetaTableUpdateCompanionBuilder,
          (
            SyncMetaRow,
            BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaRow>,
          ),
          SyncMetaRow,
          PrefetchHooks Function()
        > {
  $$SyncMetaTableTableManager(_$AppDatabase db, $SyncMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SyncMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetaTable,
      SyncMetaRow,
      $$SyncMetaTableFilterComposer,
      $$SyncMetaTableOrderingComposer,
      $$SyncMetaTableAnnotationComposer,
      $$SyncMetaTableCreateCompanionBuilder,
      $$SyncMetaTableUpdateCompanionBuilder,
      (SyncMetaRow, BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaRow>),
      SyncMetaRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BoardsTableTableManager get boards =>
      $$BoardsTableTableManager(_db, _db.boards);
  $$PagesTableTableManager get pages =>
      $$PagesTableTableManager(_db, _db.pages);
  $$ButtonsTableTableManager get buttons =>
      $$ButtonsTableTableManager(_db, _db.buttons);
  $$SidebarButtonsTableTableManager get sidebarButtons =>
      $$SidebarButtonsTableTableManager(_db, _db.sidebarButtons);
  $$PictogramsTableTableManager get pictograms =>
      $$PictogramsTableTableManager(_db, _db.pictograms);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncMetaTableTableManager get syncMeta =>
      $$SyncMetaTableTableManager(_db, _db.syncMeta);
}
