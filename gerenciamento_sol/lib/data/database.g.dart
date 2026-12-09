// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _corMeta = const VerificationMeta('cor');
  @override
  late final GeneratedColumn<int> cor = GeneratedColumn<int>(
    'cor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, cor, ordem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('cor')) {
      context.handle(
        _corMeta,
        cor.isAcceptableOrUnknown(data['cor']!, _corMeta),
      );
    } else if (isInserting) {
      context.missing(_corMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      cor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cor'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final String nome;

  /// Cor ARGB.
  final int cor;
  final int ordem;
  const Categoria({
    required this.id,
    required this.nome,
    required this.cor,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['cor'] = Variable<int>(cor);
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nome: Value(nome),
      cor: Value(cor),
      ordem: Value(ordem),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      cor: serializer.fromJson<int>(json['cor']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'cor': serializer.toJson<int>(cor),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  Categoria copyWith({int? id, String? nome, int? cor, int? ordem}) =>
      Categoria(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        cor: cor ?? this.cor,
        ordem: ordem ?? this.ordem,
      );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      cor: data.cor.present ? data.cor.value : this.cor,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('cor: $cor, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, cor, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.cor == this.cor &&
          other.ordem == this.ordem);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nome;
  final Value<int> cor;
  final Value<int> ordem;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.cor = const Value.absent(),
    this.ordem = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required int cor,
    this.ordem = const Value.absent(),
  }) : nome = Value(nome),
       cor = Value(cor);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<int>? cor,
    Expression<int>? ordem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (cor != null) 'cor': cor,
      if (ordem != null) 'ordem': ordem,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<int>? cor,
    Value<int>? ordem,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      cor: cor ?? this.cor,
      ordem: ordem ?? this.ordem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (cor.present) {
      map['cor'] = Variable<int>(cor.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('cor: $cor, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }
}

class $ProdutosTable extends Produtos with TableInfo<$ProdutosTable, Produto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProdutosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeNormalizadoMeta = const VerificationMeta(
    'nomeNormalizado',
  );
  @override
  late final GeneratedColumn<String> nomeNormalizado = GeneratedColumn<String>(
    'nome_normalizado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _categoriaManualMeta = const VerificationMeta(
    'categoriaManual',
  );
  @override
  late final GeneratedColumn<bool> categoriaManual = GeneratedColumn<bool>(
    'categoria_manual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("categoria_manual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    nomeNormalizado,
    categoriaId,
    categoriaManual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produtos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Produto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('nome_normalizado')) {
      context.handle(
        _nomeNormalizadoMeta,
        nomeNormalizado.isAcceptableOrUnknown(
          data['nome_normalizado']!,
          _nomeNormalizadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nomeNormalizadoMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('categoria_manual')) {
      context.handle(
        _categoriaManualMeta,
        categoriaManual.isAcceptableOrUnknown(
          data['categoria_manual']!,
          _categoriaManualMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      nomeNormalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome_normalizado'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      )!,
      categoriaManual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}categoria_manual'],
      )!,
    );
  }

  @override
  $ProdutosTable createAlias(String alias) {
    return $ProdutosTable(attachedDatabase, alias);
  }
}

class Produto extends DataClass implements Insertable<Produto> {
  final int id;
  final String nome;

  /// Minúsculas, sem acento e espaços simples: identifica o mesmo produto entre pedidos.
  final String nomeNormalizado;
  final int categoriaId;

  /// A mãe escolheu a categoria: a automática nunca sobrescreve.
  final bool categoriaManual;
  const Produto({
    required this.id,
    required this.nome,
    required this.nomeNormalizado,
    required this.categoriaId,
    required this.categoriaManual,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['nome_normalizado'] = Variable<String>(nomeNormalizado);
    map['categoria_id'] = Variable<int>(categoriaId);
    map['categoria_manual'] = Variable<bool>(categoriaManual);
    return map;
  }

  ProdutosCompanion toCompanion(bool nullToAbsent) {
    return ProdutosCompanion(
      id: Value(id),
      nome: Value(nome),
      nomeNormalizado: Value(nomeNormalizado),
      categoriaId: Value(categoriaId),
      categoriaManual: Value(categoriaManual),
    );
  }

  factory Produto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produto(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      nomeNormalizado: serializer.fromJson<String>(json['nomeNormalizado']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      categoriaManual: serializer.fromJson<bool>(json['categoriaManual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'nomeNormalizado': serializer.toJson<String>(nomeNormalizado),
      'categoriaId': serializer.toJson<int>(categoriaId),
      'categoriaManual': serializer.toJson<bool>(categoriaManual),
    };
  }

  Produto copyWith({
    int? id,
    String? nome,
    String? nomeNormalizado,
    int? categoriaId,
    bool? categoriaManual,
  }) => Produto(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    nomeNormalizado: nomeNormalizado ?? this.nomeNormalizado,
    categoriaId: categoriaId ?? this.categoriaId,
    categoriaManual: categoriaManual ?? this.categoriaManual,
  );
  Produto copyWithCompanion(ProdutosCompanion data) {
    return Produto(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      nomeNormalizado: data.nomeNormalizado.present
          ? data.nomeNormalizado.value
          : this.nomeNormalizado,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      categoriaManual: data.categoriaManual.present
          ? data.categoriaManual.value
          : this.categoriaManual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produto(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('nomeNormalizado: $nomeNormalizado, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('categoriaManual: $categoriaManual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nome, nomeNormalizado, categoriaId, categoriaManual);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produto &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.nomeNormalizado == this.nomeNormalizado &&
          other.categoriaId == this.categoriaId &&
          other.categoriaManual == this.categoriaManual);
}

class ProdutosCompanion extends UpdateCompanion<Produto> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> nomeNormalizado;
  final Value<int> categoriaId;
  final Value<bool> categoriaManual;
  const ProdutosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.nomeNormalizado = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.categoriaManual = const Value.absent(),
  });
  ProdutosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String nomeNormalizado,
    required int categoriaId,
    this.categoriaManual = const Value.absent(),
  }) : nome = Value(nome),
       nomeNormalizado = Value(nomeNormalizado),
       categoriaId = Value(categoriaId);
  static Insertable<Produto> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? nomeNormalizado,
    Expression<int>? categoriaId,
    Expression<bool>? categoriaManual,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (nomeNormalizado != null) 'nome_normalizado': nomeNormalizado,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (categoriaManual != null) 'categoria_manual': categoriaManual,
    });
  }

  ProdutosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? nomeNormalizado,
    Value<int>? categoriaId,
    Value<bool>? categoriaManual,
  }) {
    return ProdutosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      nomeNormalizado: nomeNormalizado ?? this.nomeNormalizado,
      categoriaId: categoriaId ?? this.categoriaId,
      categoriaManual: categoriaManual ?? this.categoriaManual,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (nomeNormalizado.present) {
      map['nome_normalizado'] = Variable<String>(nomeNormalizado.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (categoriaManual.present) {
      map['categoria_manual'] = Variable<bool>(categoriaManual.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProdutosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('nomeNormalizado: $nomeNormalizado, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('categoriaManual: $categoriaManual')
          ..write(')'))
        .toString();
  }
}

class $ContasEmailTable extends ContasEmail
    with TableInfo<$ContasEmailTable, ContaEmail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContasEmailTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _enderecoMeta = const VerificationMeta(
    'endereco',
  );
  @override
  late final GeneratedColumn<String> endereco = GeneratedColumn<String>(
    'endereco',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _uidValidityMeta = const VerificationMeta(
    'uidValidity',
  );
  @override
  late final GeneratedColumn<int> uidValidity = GeneratedColumn<int>(
    'uid_validity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimoUidMeta = const VerificationMeta(
    'ultimoUid',
  );
  @override
  late final GeneratedColumn<int> ultimoUid = GeneratedColumn<int>(
    'ultimo_uid',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimaSyncMeta = const VerificationMeta(
    'ultimaSync',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaSync = GeneratedColumn<DateTime>(
    'ultima_sync',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    endereco,
    uidValidity,
    ultimoUid,
    ultimaSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contas_email';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContaEmail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('endereco')) {
      context.handle(
        _enderecoMeta,
        endereco.isAcceptableOrUnknown(data['endereco']!, _enderecoMeta),
      );
    } else if (isInserting) {
      context.missing(_enderecoMeta);
    }
    if (data.containsKey('uid_validity')) {
      context.handle(
        _uidValidityMeta,
        uidValidity.isAcceptableOrUnknown(
          data['uid_validity']!,
          _uidValidityMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_uid')) {
      context.handle(
        _ultimoUidMeta,
        ultimoUid.isAcceptableOrUnknown(data['ultimo_uid']!, _ultimoUidMeta),
      );
    }
    if (data.containsKey('ultima_sync')) {
      context.handle(
        _ultimaSyncMeta,
        ultimaSync.isAcceptableOrUnknown(data['ultima_sync']!, _ultimaSyncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContaEmail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContaEmail(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      endereco: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endereco'],
      )!,
      uidValidity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid_validity'],
      ),
      ultimoUid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ultimo_uid'],
      ),
      ultimaSync: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_sync'],
      ),
    );
  }

  @override
  $ContasEmailTable createAlias(String alias) {
    return $ContasEmailTable(attachedDatabase, alias);
  }
}

class ContaEmail extends DataClass implements Insertable<ContaEmail> {
  final int id;

  /// A senha de app fica no armazenamento seguro do Android, nunca no banco.
  final String endereco;
  final int? uidValidity;
  final int? ultimoUid;
  final DateTime? ultimaSync;
  const ContaEmail({
    required this.id,
    required this.endereco,
    this.uidValidity,
    this.ultimoUid,
    this.ultimaSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['endereco'] = Variable<String>(endereco);
    if (!nullToAbsent || uidValidity != null) {
      map['uid_validity'] = Variable<int>(uidValidity);
    }
    if (!nullToAbsent || ultimoUid != null) {
      map['ultimo_uid'] = Variable<int>(ultimoUid);
    }
    if (!nullToAbsent || ultimaSync != null) {
      map['ultima_sync'] = Variable<DateTime>(ultimaSync);
    }
    return map;
  }

  ContasEmailCompanion toCompanion(bool nullToAbsent) {
    return ContasEmailCompanion(
      id: Value(id),
      endereco: Value(endereco),
      uidValidity: uidValidity == null && nullToAbsent
          ? const Value.absent()
          : Value(uidValidity),
      ultimoUid: ultimoUid == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoUid),
      ultimaSync: ultimaSync == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaSync),
    );
  }

  factory ContaEmail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContaEmail(
      id: serializer.fromJson<int>(json['id']),
      endereco: serializer.fromJson<String>(json['endereco']),
      uidValidity: serializer.fromJson<int?>(json['uidValidity']),
      ultimoUid: serializer.fromJson<int?>(json['ultimoUid']),
      ultimaSync: serializer.fromJson<DateTime?>(json['ultimaSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'endereco': serializer.toJson<String>(endereco),
      'uidValidity': serializer.toJson<int?>(uidValidity),
      'ultimoUid': serializer.toJson<int?>(ultimoUid),
      'ultimaSync': serializer.toJson<DateTime?>(ultimaSync),
    };
  }

  ContaEmail copyWith({
    int? id,
    String? endereco,
    Value<int?> uidValidity = const Value.absent(),
    Value<int?> ultimoUid = const Value.absent(),
    Value<DateTime?> ultimaSync = const Value.absent(),
  }) => ContaEmail(
    id: id ?? this.id,
    endereco: endereco ?? this.endereco,
    uidValidity: uidValidity.present ? uidValidity.value : this.uidValidity,
    ultimoUid: ultimoUid.present ? ultimoUid.value : this.ultimoUid,
    ultimaSync: ultimaSync.present ? ultimaSync.value : this.ultimaSync,
  );
  ContaEmail copyWithCompanion(ContasEmailCompanion data) {
    return ContaEmail(
      id: data.id.present ? data.id.value : this.id,
      endereco: data.endereco.present ? data.endereco.value : this.endereco,
      uidValidity: data.uidValidity.present
          ? data.uidValidity.value
          : this.uidValidity,
      ultimoUid: data.ultimoUid.present ? data.ultimoUid.value : this.ultimoUid,
      ultimaSync: data.ultimaSync.present
          ? data.ultimaSync.value
          : this.ultimaSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContaEmail(')
          ..write('id: $id, ')
          ..write('endereco: $endereco, ')
          ..write('uidValidity: $uidValidity, ')
          ..write('ultimoUid: $ultimoUid, ')
          ..write('ultimaSync: $ultimaSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, endereco, uidValidity, ultimoUid, ultimaSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContaEmail &&
          other.id == this.id &&
          other.endereco == this.endereco &&
          other.uidValidity == this.uidValidity &&
          other.ultimoUid == this.ultimoUid &&
          other.ultimaSync == this.ultimaSync);
}

class ContasEmailCompanion extends UpdateCompanion<ContaEmail> {
  final Value<int> id;
  final Value<String> endereco;
  final Value<int?> uidValidity;
  final Value<int?> ultimoUid;
  final Value<DateTime?> ultimaSync;
  const ContasEmailCompanion({
    this.id = const Value.absent(),
    this.endereco = const Value.absent(),
    this.uidValidity = const Value.absent(),
    this.ultimoUid = const Value.absent(),
    this.ultimaSync = const Value.absent(),
  });
  ContasEmailCompanion.insert({
    this.id = const Value.absent(),
    required String endereco,
    this.uidValidity = const Value.absent(),
    this.ultimoUid = const Value.absent(),
    this.ultimaSync = const Value.absent(),
  }) : endereco = Value(endereco);
  static Insertable<ContaEmail> custom({
    Expression<int>? id,
    Expression<String>? endereco,
    Expression<int>? uidValidity,
    Expression<int>? ultimoUid,
    Expression<DateTime>? ultimaSync,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (endereco != null) 'endereco': endereco,
      if (uidValidity != null) 'uid_validity': uidValidity,
      if (ultimoUid != null) 'ultimo_uid': ultimoUid,
      if (ultimaSync != null) 'ultima_sync': ultimaSync,
    });
  }

  ContasEmailCompanion copyWith({
    Value<int>? id,
    Value<String>? endereco,
    Value<int?>? uidValidity,
    Value<int?>? ultimoUid,
    Value<DateTime?>? ultimaSync,
  }) {
    return ContasEmailCompanion(
      id: id ?? this.id,
      endereco: endereco ?? this.endereco,
      uidValidity: uidValidity ?? this.uidValidity,
      ultimoUid: ultimoUid ?? this.ultimoUid,
      ultimaSync: ultimaSync ?? this.ultimaSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (endereco.present) {
      map['endereco'] = Variable<String>(endereco.value);
    }
    if (uidValidity.present) {
      map['uid_validity'] = Variable<int>(uidValidity.value);
    }
    if (ultimoUid.present) {
      map['ultimo_uid'] = Variable<int>(ultimoUid.value);
    }
    if (ultimaSync.present) {
      map['ultima_sync'] = Variable<DateTime>(ultimaSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContasEmailCompanion(')
          ..write('id: $id, ')
          ..write('endereco: $endereco, ')
          ..write('uidValidity: $uidValidity, ')
          ..write('ultimoUid: $ultimoUid, ')
          ..write('ultimaSync: $ultimaSync')
          ..write(')'))
        .toString();
  }
}

class $PedidosCompraTable extends PedidosCompra
    with TableInfo<$PedidosCompraTable, PedidoCompra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PedidosCompraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ModeloEmail, String> modelo =
      GeneratedColumn<String>(
        'modelo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ModeloEmail>($PedidosCompraTable.$convertermodelo);
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consultoriaMeta = const VerificationMeta(
    'consultoria',
  );
  @override
  late final GeneratedColumn<int> consultoria = GeneratedColumn<int>(
    'consultoria',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descontoMeta = const VerificationMeta(
    'desconto',
  );
  @override
  late final GeneratedColumn<int> desconto = GeneratedColumn<int>(
    'desconto',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashbackMeta = const VerificationMeta(
    'cashback',
  );
  @override
  late final GeneratedColumn<int> cashback = GeneratedColumn<int>(
    'cashback',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freteMeta = const VerificationMeta('frete');
  @override
  late final GeneratedColumn<int> frete = GeneratedColumn<int>(
    'frete',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formaPagamentoMeta = const VerificationMeta(
    'formaPagamento',
  );
  @override
  late final GeneratedColumn<String> formaPagamento = GeneratedColumn<String>(
    'forma_pagamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _impressaoDigitalMeta = const VerificationMeta(
    'impressaoDigital',
  );
  @override
  late final GeneratedColumn<String> impressaoDigital = GeneratedColumn<String>(
    'impressao_digital',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<StatusCompra, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StatusCompra>($PedidosCompraTable.$converterstatus);
  static const VerificationMeta _avisosMeta = const VerificationMeta('avisos');
  @override
  late final GeneratedColumn<String> avisos = GeneratedColumn<String>(
    'avisos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    data,
    modelo,
    subtotal,
    consultoria,
    desconto,
    cashback,
    frete,
    total,
    formaPagamento,
    impressaoDigital,
    status,
    avisos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedidos_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<PedidoCompra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    }
    if (data.containsKey('consultoria')) {
      context.handle(
        _consultoriaMeta,
        consultoria.isAcceptableOrUnknown(
          data['consultoria']!,
          _consultoriaMeta,
        ),
      );
    }
    if (data.containsKey('desconto')) {
      context.handle(
        _descontoMeta,
        desconto.isAcceptableOrUnknown(data['desconto']!, _descontoMeta),
      );
    }
    if (data.containsKey('cashback')) {
      context.handle(
        _cashbackMeta,
        cashback.isAcceptableOrUnknown(data['cashback']!, _cashbackMeta),
      );
    }
    if (data.containsKey('frete')) {
      context.handle(
        _freteMeta,
        frete.isAcceptableOrUnknown(data['frete']!, _freteMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('forma_pagamento')) {
      context.handle(
        _formaPagamentoMeta,
        formaPagamento.isAcceptableOrUnknown(
          data['forma_pagamento']!,
          _formaPagamentoMeta,
        ),
      );
    }
    if (data.containsKey('impressao_digital')) {
      context.handle(
        _impressaoDigitalMeta,
        impressaoDigital.isAcceptableOrUnknown(
          data['impressao_digital']!,
          _impressaoDigitalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_impressaoDigitalMeta);
    }
    if (data.containsKey('avisos')) {
      context.handle(
        _avisosMeta,
        avisos.isAcceptableOrUnknown(data['avisos']!, _avisosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PedidoCompra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PedidoCompra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      modelo: $PedidosCompraTable.$convertermodelo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}modelo'],
        )!,
      ),
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      ),
      consultoria: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consultoria'],
      ),
      desconto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}desconto'],
      ),
      cashback: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cashback'],
      ),
      frete: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frete'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      ),
      formaPagamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forma_pagamento'],
      ),
      impressaoDigital: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}impressao_digital'],
      )!,
      status: $PedidosCompraTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      avisos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avisos'],
      )!,
    );
  }

  @override
  $PedidosCompraTable createAlias(String alias) {
    return $PedidosCompraTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ModeloEmail, String, String> $convertermodelo =
      const EnumNameConverter<ModeloEmail>(ModeloEmail.values);
  static JsonTypeConverter2<StatusCompra, String, String> $converterstatus =
      const EnumNameConverter<StatusCompra>(StatusCompra.values);
}

class PedidoCompra extends DataClass implements Insertable<PedidoCompra> {
  final int id;

  /// Data do e-mail de aprovação.
  final DateTime data;
  final ModeloEmail modelo;
  final int? subtotal;

  /// CONSULTORIA: comissão que ela recebe em dinheiro.
  final int? consultoria;
  final int? desconto;

  /// CASHBACK UTILIZADO: abatido do que ela pagou (o TOTAL do e-mail não desconta).
  final int? cashback;
  final int? frete;

  /// TOTAL do e-mail. Gasto real = total − cashback.
  final int? total;
  final String? formaPagamento;

  /// Mesmo pedido recebido em contas diferentes tem a mesma impressão digital.
  final String impressaoDigital;
  final StatusCompra status;

  /// Avisos da conferência, um por linha.
  final String avisos;
  const PedidoCompra({
    required this.id,
    required this.data,
    required this.modelo,
    this.subtotal,
    this.consultoria,
    this.desconto,
    this.cashback,
    this.frete,
    this.total,
    this.formaPagamento,
    required this.impressaoDigital,
    required this.status,
    required this.avisos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data'] = Variable<DateTime>(data);
    {
      map['modelo'] = Variable<String>(
        $PedidosCompraTable.$convertermodelo.toSql(modelo),
      );
    }
    if (!nullToAbsent || subtotal != null) {
      map['subtotal'] = Variable<int>(subtotal);
    }
    if (!nullToAbsent || consultoria != null) {
      map['consultoria'] = Variable<int>(consultoria);
    }
    if (!nullToAbsent || desconto != null) {
      map['desconto'] = Variable<int>(desconto);
    }
    if (!nullToAbsent || cashback != null) {
      map['cashback'] = Variable<int>(cashback);
    }
    if (!nullToAbsent || frete != null) {
      map['frete'] = Variable<int>(frete);
    }
    if (!nullToAbsent || total != null) {
      map['total'] = Variable<int>(total);
    }
    if (!nullToAbsent || formaPagamento != null) {
      map['forma_pagamento'] = Variable<String>(formaPagamento);
    }
    map['impressao_digital'] = Variable<String>(impressaoDigital);
    {
      map['status'] = Variable<String>(
        $PedidosCompraTable.$converterstatus.toSql(status),
      );
    }
    map['avisos'] = Variable<String>(avisos);
    return map;
  }

  PedidosCompraCompanion toCompanion(bool nullToAbsent) {
    return PedidosCompraCompanion(
      id: Value(id),
      data: Value(data),
      modelo: Value(modelo),
      subtotal: subtotal == null && nullToAbsent
          ? const Value.absent()
          : Value(subtotal),
      consultoria: consultoria == null && nullToAbsent
          ? const Value.absent()
          : Value(consultoria),
      desconto: desconto == null && nullToAbsent
          ? const Value.absent()
          : Value(desconto),
      cashback: cashback == null && nullToAbsent
          ? const Value.absent()
          : Value(cashback),
      frete: frete == null && nullToAbsent
          ? const Value.absent()
          : Value(frete),
      total: total == null && nullToAbsent
          ? const Value.absent()
          : Value(total),
      formaPagamento: formaPagamento == null && nullToAbsent
          ? const Value.absent()
          : Value(formaPagamento),
      impressaoDigital: Value(impressaoDigital),
      status: Value(status),
      avisos: Value(avisos),
    );
  }

  factory PedidoCompra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PedidoCompra(
      id: serializer.fromJson<int>(json['id']),
      data: serializer.fromJson<DateTime>(json['data']),
      modelo: $PedidosCompraTable.$convertermodelo.fromJson(
        serializer.fromJson<String>(json['modelo']),
      ),
      subtotal: serializer.fromJson<int?>(json['subtotal']),
      consultoria: serializer.fromJson<int?>(json['consultoria']),
      desconto: serializer.fromJson<int?>(json['desconto']),
      cashback: serializer.fromJson<int?>(json['cashback']),
      frete: serializer.fromJson<int?>(json['frete']),
      total: serializer.fromJson<int?>(json['total']),
      formaPagamento: serializer.fromJson<String?>(json['formaPagamento']),
      impressaoDigital: serializer.fromJson<String>(json['impressaoDigital']),
      status: $PedidosCompraTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      avisos: serializer.fromJson<String>(json['avisos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'data': serializer.toJson<DateTime>(data),
      'modelo': serializer.toJson<String>(
        $PedidosCompraTable.$convertermodelo.toJson(modelo),
      ),
      'subtotal': serializer.toJson<int?>(subtotal),
      'consultoria': serializer.toJson<int?>(consultoria),
      'desconto': serializer.toJson<int?>(desconto),
      'cashback': serializer.toJson<int?>(cashback),
      'frete': serializer.toJson<int?>(frete),
      'total': serializer.toJson<int?>(total),
      'formaPagamento': serializer.toJson<String?>(formaPagamento),
      'impressaoDigital': serializer.toJson<String>(impressaoDigital),
      'status': serializer.toJson<String>(
        $PedidosCompraTable.$converterstatus.toJson(status),
      ),
      'avisos': serializer.toJson<String>(avisos),
    };
  }

  PedidoCompra copyWith({
    int? id,
    DateTime? data,
    ModeloEmail? modelo,
    Value<int?> subtotal = const Value.absent(),
    Value<int?> consultoria = const Value.absent(),
    Value<int?> desconto = const Value.absent(),
    Value<int?> cashback = const Value.absent(),
    Value<int?> frete = const Value.absent(),
    Value<int?> total = const Value.absent(),
    Value<String?> formaPagamento = const Value.absent(),
    String? impressaoDigital,
    StatusCompra? status,
    String? avisos,
  }) => PedidoCompra(
    id: id ?? this.id,
    data: data ?? this.data,
    modelo: modelo ?? this.modelo,
    subtotal: subtotal.present ? subtotal.value : this.subtotal,
    consultoria: consultoria.present ? consultoria.value : this.consultoria,
    desconto: desconto.present ? desconto.value : this.desconto,
    cashback: cashback.present ? cashback.value : this.cashback,
    frete: frete.present ? frete.value : this.frete,
    total: total.present ? total.value : this.total,
    formaPagamento: formaPagamento.present
        ? formaPagamento.value
        : this.formaPagamento,
    impressaoDigital: impressaoDigital ?? this.impressaoDigital,
    status: status ?? this.status,
    avisos: avisos ?? this.avisos,
  );
  PedidoCompra copyWithCompanion(PedidosCompraCompanion data) {
    return PedidoCompra(
      id: data.id.present ? data.id.value : this.id,
      data: data.data.present ? data.data.value : this.data,
      modelo: data.modelo.present ? data.modelo.value : this.modelo,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      consultoria: data.consultoria.present
          ? data.consultoria.value
          : this.consultoria,
      desconto: data.desconto.present ? data.desconto.value : this.desconto,
      cashback: data.cashback.present ? data.cashback.value : this.cashback,
      frete: data.frete.present ? data.frete.value : this.frete,
      total: data.total.present ? data.total.value : this.total,
      formaPagamento: data.formaPagamento.present
          ? data.formaPagamento.value
          : this.formaPagamento,
      impressaoDigital: data.impressaoDigital.present
          ? data.impressaoDigital.value
          : this.impressaoDigital,
      status: data.status.present ? data.status.value : this.status,
      avisos: data.avisos.present ? data.avisos.value : this.avisos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PedidoCompra(')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('modelo: $modelo, ')
          ..write('subtotal: $subtotal, ')
          ..write('consultoria: $consultoria, ')
          ..write('desconto: $desconto, ')
          ..write('cashback: $cashback, ')
          ..write('frete: $frete, ')
          ..write('total: $total, ')
          ..write('formaPagamento: $formaPagamento, ')
          ..write('impressaoDigital: $impressaoDigital, ')
          ..write('status: $status, ')
          ..write('avisos: $avisos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    data,
    modelo,
    subtotal,
    consultoria,
    desconto,
    cashback,
    frete,
    total,
    formaPagamento,
    impressaoDigital,
    status,
    avisos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PedidoCompra &&
          other.id == this.id &&
          other.data == this.data &&
          other.modelo == this.modelo &&
          other.subtotal == this.subtotal &&
          other.consultoria == this.consultoria &&
          other.desconto == this.desconto &&
          other.cashback == this.cashback &&
          other.frete == this.frete &&
          other.total == this.total &&
          other.formaPagamento == this.formaPagamento &&
          other.impressaoDigital == this.impressaoDigital &&
          other.status == this.status &&
          other.avisos == this.avisos);
}

class PedidosCompraCompanion extends UpdateCompanion<PedidoCompra> {
  final Value<int> id;
  final Value<DateTime> data;
  final Value<ModeloEmail> modelo;
  final Value<int?> subtotal;
  final Value<int?> consultoria;
  final Value<int?> desconto;
  final Value<int?> cashback;
  final Value<int?> frete;
  final Value<int?> total;
  final Value<String?> formaPagamento;
  final Value<String> impressaoDigital;
  final Value<StatusCompra> status;
  final Value<String> avisos;
  const PedidosCompraCompanion({
    this.id = const Value.absent(),
    this.data = const Value.absent(),
    this.modelo = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.consultoria = const Value.absent(),
    this.desconto = const Value.absent(),
    this.cashback = const Value.absent(),
    this.frete = const Value.absent(),
    this.total = const Value.absent(),
    this.formaPagamento = const Value.absent(),
    this.impressaoDigital = const Value.absent(),
    this.status = const Value.absent(),
    this.avisos = const Value.absent(),
  });
  PedidosCompraCompanion.insert({
    this.id = const Value.absent(),
    required DateTime data,
    required ModeloEmail modelo,
    this.subtotal = const Value.absent(),
    this.consultoria = const Value.absent(),
    this.desconto = const Value.absent(),
    this.cashback = const Value.absent(),
    this.frete = const Value.absent(),
    this.total = const Value.absent(),
    this.formaPagamento = const Value.absent(),
    required String impressaoDigital,
    required StatusCompra status,
    this.avisos = const Value.absent(),
  }) : data = Value(data),
       modelo = Value(modelo),
       impressaoDigital = Value(impressaoDigital),
       status = Value(status);
  static Insertable<PedidoCompra> custom({
    Expression<int>? id,
    Expression<DateTime>? data,
    Expression<String>? modelo,
    Expression<int>? subtotal,
    Expression<int>? consultoria,
    Expression<int>? desconto,
    Expression<int>? cashback,
    Expression<int>? frete,
    Expression<int>? total,
    Expression<String>? formaPagamento,
    Expression<String>? impressaoDigital,
    Expression<String>? status,
    Expression<String>? avisos,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (data != null) 'data': data,
      if (modelo != null) 'modelo': modelo,
      if (subtotal != null) 'subtotal': subtotal,
      if (consultoria != null) 'consultoria': consultoria,
      if (desconto != null) 'desconto': desconto,
      if (cashback != null) 'cashback': cashback,
      if (frete != null) 'frete': frete,
      if (total != null) 'total': total,
      if (formaPagamento != null) 'forma_pagamento': formaPagamento,
      if (impressaoDigital != null) 'impressao_digital': impressaoDigital,
      if (status != null) 'status': status,
      if (avisos != null) 'avisos': avisos,
    });
  }

  PedidosCompraCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? data,
    Value<ModeloEmail>? modelo,
    Value<int?>? subtotal,
    Value<int?>? consultoria,
    Value<int?>? desconto,
    Value<int?>? cashback,
    Value<int?>? frete,
    Value<int?>? total,
    Value<String?>? formaPagamento,
    Value<String>? impressaoDigital,
    Value<StatusCompra>? status,
    Value<String>? avisos,
  }) {
    return PedidosCompraCompanion(
      id: id ?? this.id,
      data: data ?? this.data,
      modelo: modelo ?? this.modelo,
      subtotal: subtotal ?? this.subtotal,
      consultoria: consultoria ?? this.consultoria,
      desconto: desconto ?? this.desconto,
      cashback: cashback ?? this.cashback,
      frete: frete ?? this.frete,
      total: total ?? this.total,
      formaPagamento: formaPagamento ?? this.formaPagamento,
      impressaoDigital: impressaoDigital ?? this.impressaoDigital,
      status: status ?? this.status,
      avisos: avisos ?? this.avisos,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (modelo.present) {
      map['modelo'] = Variable<String>(
        $PedidosCompraTable.$convertermodelo.toSql(modelo.value),
      );
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (consultoria.present) {
      map['consultoria'] = Variable<int>(consultoria.value);
    }
    if (desconto.present) {
      map['desconto'] = Variable<int>(desconto.value);
    }
    if (cashback.present) {
      map['cashback'] = Variable<int>(cashback.value);
    }
    if (frete.present) {
      map['frete'] = Variable<int>(frete.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (formaPagamento.present) {
      map['forma_pagamento'] = Variable<String>(formaPagamento.value);
    }
    if (impressaoDigital.present) {
      map['impressao_digital'] = Variable<String>(impressaoDigital.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PedidosCompraTable.$converterstatus.toSql(status.value),
      );
    }
    if (avisos.present) {
      map['avisos'] = Variable<String>(avisos.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidosCompraCompanion(')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('modelo: $modelo, ')
          ..write('subtotal: $subtotal, ')
          ..write('consultoria: $consultoria, ')
          ..write('desconto: $desconto, ')
          ..write('cashback: $cashback, ')
          ..write('frete: $frete, ')
          ..write('total: $total, ')
          ..write('formaPagamento: $formaPagamento, ')
          ..write('impressaoDigital: $impressaoDigital, ')
          ..write('status: $status, ')
          ..write('avisos: $avisos')
          ..write(')'))
        .toString();
  }
}

class $ItensCompraTable extends ItensCompra
    with TableInfo<$ItensCompraTable, ItemCompra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensCompraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos_compra (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _marcaMeta = const VerificationMeta('marca');
  @override
  late final GeneratedColumn<String> marca = GeneratedColumn<String>(
    'marca',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<int> quantidade = GeneratedColumn<int>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoDeMeta = const VerificationMeta(
    'precoDe',
  );
  @override
  late final GeneratedColumn<int> precoDe = GeneratedColumn<int>(
    'preco_de',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoPorMeta = const VerificationMeta(
    'precoPor',
  );
  @override
  late final GeneratedColumn<int> precoPor = GeneratedColumn<int>(
    'preco_por',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pedidoId,
    produtoId,
    marca,
    quantidade,
    precoDe,
    precoPor,
    valor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemCompra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidoIdMeta);
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('marca')) {
      context.handle(
        _marcaMeta,
        marca.isAcceptableOrUnknown(data['marca']!, _marcaMeta),
      );
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('preco_de')) {
      context.handle(
        _precoDeMeta,
        precoDe.isAcceptableOrUnknown(data['preco_de']!, _precoDeMeta),
      );
    } else if (isInserting) {
      context.missing(_precoDeMeta);
    }
    if (data.containsKey('preco_por')) {
      context.handle(
        _precoPorMeta,
        precoPor.isAcceptableOrUnknown(data['preco_por']!, _precoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_precoPorMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemCompra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemCompra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedido_id'],
      )!,
      produtoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produto_id'],
      )!,
      marca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marca'],
      ),
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantidade'],
      )!,
      precoDe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preco_de'],
      )!,
      precoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preco_por'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $ItensCompraTable createAlias(String alias) {
    return $ItensCompraTable(attachedDatabase, alias);
  }
}

class ItemCompra extends DataClass implements Insertable<ItemCompra> {
  final int id;
  final int pedidoId;
  final int produtoId;

  /// "Natura" ou "Avon" (pedido misto do Minha Loja); null no modelo antigo.
  final String? marca;
  final int quantidade;

  /// Preço unitário "De" e "Por" (o que ela pagou, antes do rateio do pedido).
  final int precoDe;
  final int precoPor;

  /// Valor da linha no e-mail (deveria ser precoPor × quantidade).
  final int valor;
  const ItemCompra({
    required this.id,
    required this.pedidoId,
    required this.produtoId,
    this.marca,
    required this.quantidade,
    required this.precoDe,
    required this.precoPor,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pedido_id'] = Variable<int>(pedidoId);
    map['produto_id'] = Variable<int>(produtoId);
    if (!nullToAbsent || marca != null) {
      map['marca'] = Variable<String>(marca);
    }
    map['quantidade'] = Variable<int>(quantidade);
    map['preco_de'] = Variable<int>(precoDe);
    map['preco_por'] = Variable<int>(precoPor);
    map['valor'] = Variable<int>(valor);
    return map;
  }

  ItensCompraCompanion toCompanion(bool nullToAbsent) {
    return ItensCompraCompanion(
      id: Value(id),
      pedidoId: Value(pedidoId),
      produtoId: Value(produtoId),
      marca: marca == null && nullToAbsent
          ? const Value.absent()
          : Value(marca),
      quantidade: Value(quantidade),
      precoDe: Value(precoDe),
      precoPor: Value(precoPor),
      valor: Value(valor),
    );
  }

  factory ItemCompra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemCompra(
      id: serializer.fromJson<int>(json['id']),
      pedidoId: serializer.fromJson<int>(json['pedidoId']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      marca: serializer.fromJson<String?>(json['marca']),
      quantidade: serializer.fromJson<int>(json['quantidade']),
      precoDe: serializer.fromJson<int>(json['precoDe']),
      precoPor: serializer.fromJson<int>(json['precoPor']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pedidoId': serializer.toJson<int>(pedidoId),
      'produtoId': serializer.toJson<int>(produtoId),
      'marca': serializer.toJson<String?>(marca),
      'quantidade': serializer.toJson<int>(quantidade),
      'precoDe': serializer.toJson<int>(precoDe),
      'precoPor': serializer.toJson<int>(precoPor),
      'valor': serializer.toJson<int>(valor),
    };
  }

  ItemCompra copyWith({
    int? id,
    int? pedidoId,
    int? produtoId,
    Value<String?> marca = const Value.absent(),
    int? quantidade,
    int? precoDe,
    int? precoPor,
    int? valor,
  }) => ItemCompra(
    id: id ?? this.id,
    pedidoId: pedidoId ?? this.pedidoId,
    produtoId: produtoId ?? this.produtoId,
    marca: marca.present ? marca.value : this.marca,
    quantidade: quantidade ?? this.quantidade,
    precoDe: precoDe ?? this.precoDe,
    precoPor: precoPor ?? this.precoPor,
    valor: valor ?? this.valor,
  );
  ItemCompra copyWithCompanion(ItensCompraCompanion data) {
    return ItemCompra(
      id: data.id.present ? data.id.value : this.id,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      marca: data.marca.present ? data.marca.value : this.marca,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      precoDe: data.precoDe.present ? data.precoDe.value : this.precoDe,
      precoPor: data.precoPor.present ? data.precoPor.value : this.precoPor,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemCompra(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('marca: $marca, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoDe: $precoDe, ')
          ..write('precoPor: $precoPor, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pedidoId,
    produtoId,
    marca,
    quantidade,
    precoDe,
    precoPor,
    valor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemCompra &&
          other.id == this.id &&
          other.pedidoId == this.pedidoId &&
          other.produtoId == this.produtoId &&
          other.marca == this.marca &&
          other.quantidade == this.quantidade &&
          other.precoDe == this.precoDe &&
          other.precoPor == this.precoPor &&
          other.valor == this.valor);
}

class ItensCompraCompanion extends UpdateCompanion<ItemCompra> {
  final Value<int> id;
  final Value<int> pedidoId;
  final Value<int> produtoId;
  final Value<String?> marca;
  final Value<int> quantidade;
  final Value<int> precoDe;
  final Value<int> precoPor;
  final Value<int> valor;
  const ItensCompraCompanion({
    this.id = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.marca = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.precoDe = const Value.absent(),
    this.precoPor = const Value.absent(),
    this.valor = const Value.absent(),
  });
  ItensCompraCompanion.insert({
    this.id = const Value.absent(),
    required int pedidoId,
    required int produtoId,
    this.marca = const Value.absent(),
    required int quantidade,
    required int precoDe,
    required int precoPor,
    required int valor,
  }) : pedidoId = Value(pedidoId),
       produtoId = Value(produtoId),
       quantidade = Value(quantidade),
       precoDe = Value(precoDe),
       precoPor = Value(precoPor),
       valor = Value(valor);
  static Insertable<ItemCompra> custom({
    Expression<int>? id,
    Expression<int>? pedidoId,
    Expression<int>? produtoId,
    Expression<String>? marca,
    Expression<int>? quantidade,
    Expression<int>? precoDe,
    Expression<int>? precoPor,
    Expression<int>? valor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (produtoId != null) 'produto_id': produtoId,
      if (marca != null) 'marca': marca,
      if (quantidade != null) 'quantidade': quantidade,
      if (precoDe != null) 'preco_de': precoDe,
      if (precoPor != null) 'preco_por': precoPor,
      if (valor != null) 'valor': valor,
    });
  }

  ItensCompraCompanion copyWith({
    Value<int>? id,
    Value<int>? pedidoId,
    Value<int>? produtoId,
    Value<String?>? marca,
    Value<int>? quantidade,
    Value<int>? precoDe,
    Value<int>? precoPor,
    Value<int>? valor,
  }) {
    return ItensCompraCompanion(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      produtoId: produtoId ?? this.produtoId,
      marca: marca ?? this.marca,
      quantidade: quantidade ?? this.quantidade,
      precoDe: precoDe ?? this.precoDe,
      precoPor: precoPor ?? this.precoPor,
      valor: valor ?? this.valor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (marca.present) {
      map['marca'] = Variable<String>(marca.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<int>(quantidade.value);
    }
    if (precoDe.present) {
      map['preco_de'] = Variable<int>(precoDe.value);
    }
    if (precoPor.present) {
      map['preco_por'] = Variable<int>(precoPor.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensCompraCompanion(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('marca: $marca, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoDe: $precoDe, ')
          ..write('precoPor: $precoPor, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }
}

class $EmailsBrutosTable extends EmailsBrutos
    with TableInfo<$EmailsBrutosTable, EmailBruto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmailsBrutosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<int> contaId = GeneratedColumn<int>(
    'conta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contas_email (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<int> uid = GeneratedColumn<int>(
    'uid',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assuntoMeta = const VerificationMeta(
    'assunto',
  );
  @override
  late final GeneratedColumn<String> assunto = GeneratedColumn<String>(
    'assunto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conteudoGzipMeta = const VerificationMeta(
    'conteudoGzip',
  );
  @override
  late final GeneratedColumn<Uint8List> conteudoGzip =
      GeneratedColumn<Uint8List>(
        'conteudo_gzip',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _versaoParserMeta = const VerificationMeta(
    'versaoParser',
  );
  @override
  late final GeneratedColumn<int> versaoParser = GeneratedColumn<int>(
    'versao_parser',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StatusEmail, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StatusEmail>($EmailsBrutosTable.$converterstatus);
  static const VerificationMeta _erroMeta = const VerificationMeta('erro');
  @override
  late final GeneratedColumn<String> erro = GeneratedColumn<String>(
    'erro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos_compra (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contaId,
    messageId,
    uid,
    data,
    assunto,
    conteudoGzip,
    versaoParser,
    status,
    erro,
    pedidoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emails_brutos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmailBruto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contaIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('assunto')) {
      context.handle(
        _assuntoMeta,
        assunto.isAcceptableOrUnknown(data['assunto']!, _assuntoMeta),
      );
    } else if (isInserting) {
      context.missing(_assuntoMeta);
    }
    if (data.containsKey('conteudo_gzip')) {
      context.handle(
        _conteudoGzipMeta,
        conteudoGzip.isAcceptableOrUnknown(
          data['conteudo_gzip']!,
          _conteudoGzipMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conteudoGzipMeta);
    }
    if (data.containsKey('versao_parser')) {
      context.handle(
        _versaoParserMeta,
        versaoParser.isAcceptableOrUnknown(
          data['versao_parser']!,
          _versaoParserMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versaoParserMeta);
    }
    if (data.containsKey('erro')) {
      context.handle(
        _erroMeta,
        erro.isAcceptableOrUnknown(data['erro']!, _erroMeta),
      );
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contaId, messageId},
  ];
  @override
  EmailBruto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmailBruto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conta_id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid'],
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      assunto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assunto'],
      )!,
      conteudoGzip: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}conteudo_gzip'],
      )!,
      versaoParser: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}versao_parser'],
      )!,
      status: $EmailsBrutosTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      erro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}erro'],
      ),
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedido_id'],
      ),
    );
  }

  @override
  $EmailsBrutosTable createAlias(String alias) {
    return $EmailsBrutosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StatusEmail, String, String> $converterstatus =
      const EnumNameConverter<StatusEmail>(StatusEmail.values);
}

class EmailBruto extends DataClass implements Insertable<EmailBruto> {
  final int id;
  final int contaId;
  final String messageId;
  final int? uid;
  final DateTime data;
  final String assunto;

  /// O .eml inteiro, compactado: permite reprocessar quando o parser melhorar.
  final Uint8List conteudoGzip;
  final int versaoParser;
  final StatusEmail status;
  final String? erro;
  final int? pedidoId;
  const EmailBruto({
    required this.id,
    required this.contaId,
    required this.messageId,
    this.uid,
    required this.data,
    required this.assunto,
    required this.conteudoGzip,
    required this.versaoParser,
    required this.status,
    this.erro,
    this.pedidoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['conta_id'] = Variable<int>(contaId);
    map['message_id'] = Variable<String>(messageId);
    if (!nullToAbsent || uid != null) {
      map['uid'] = Variable<int>(uid);
    }
    map['data'] = Variable<DateTime>(data);
    map['assunto'] = Variable<String>(assunto);
    map['conteudo_gzip'] = Variable<Uint8List>(conteudoGzip);
    map['versao_parser'] = Variable<int>(versaoParser);
    {
      map['status'] = Variable<String>(
        $EmailsBrutosTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || erro != null) {
      map['erro'] = Variable<String>(erro);
    }
    if (!nullToAbsent || pedidoId != null) {
      map['pedido_id'] = Variable<int>(pedidoId);
    }
    return map;
  }

  EmailsBrutosCompanion toCompanion(bool nullToAbsent) {
    return EmailsBrutosCompanion(
      id: Value(id),
      contaId: Value(contaId),
      messageId: Value(messageId),
      uid: uid == null && nullToAbsent ? const Value.absent() : Value(uid),
      data: Value(data),
      assunto: Value(assunto),
      conteudoGzip: Value(conteudoGzip),
      versaoParser: Value(versaoParser),
      status: Value(status),
      erro: erro == null && nullToAbsent ? const Value.absent() : Value(erro),
      pedidoId: pedidoId == null && nullToAbsent
          ? const Value.absent()
          : Value(pedidoId),
    );
  }

  factory EmailBruto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmailBruto(
      id: serializer.fromJson<int>(json['id']),
      contaId: serializer.fromJson<int>(json['contaId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      uid: serializer.fromJson<int?>(json['uid']),
      data: serializer.fromJson<DateTime>(json['data']),
      assunto: serializer.fromJson<String>(json['assunto']),
      conteudoGzip: serializer.fromJson<Uint8List>(json['conteudoGzip']),
      versaoParser: serializer.fromJson<int>(json['versaoParser']),
      status: $EmailsBrutosTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      erro: serializer.fromJson<String?>(json['erro']),
      pedidoId: serializer.fromJson<int?>(json['pedidoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contaId': serializer.toJson<int>(contaId),
      'messageId': serializer.toJson<String>(messageId),
      'uid': serializer.toJson<int?>(uid),
      'data': serializer.toJson<DateTime>(data),
      'assunto': serializer.toJson<String>(assunto),
      'conteudoGzip': serializer.toJson<Uint8List>(conteudoGzip),
      'versaoParser': serializer.toJson<int>(versaoParser),
      'status': serializer.toJson<String>(
        $EmailsBrutosTable.$converterstatus.toJson(status),
      ),
      'erro': serializer.toJson<String?>(erro),
      'pedidoId': serializer.toJson<int?>(pedidoId),
    };
  }

  EmailBruto copyWith({
    int? id,
    int? contaId,
    String? messageId,
    Value<int?> uid = const Value.absent(),
    DateTime? data,
    String? assunto,
    Uint8List? conteudoGzip,
    int? versaoParser,
    StatusEmail? status,
    Value<String?> erro = const Value.absent(),
    Value<int?> pedidoId = const Value.absent(),
  }) => EmailBruto(
    id: id ?? this.id,
    contaId: contaId ?? this.contaId,
    messageId: messageId ?? this.messageId,
    uid: uid.present ? uid.value : this.uid,
    data: data ?? this.data,
    assunto: assunto ?? this.assunto,
    conteudoGzip: conteudoGzip ?? this.conteudoGzip,
    versaoParser: versaoParser ?? this.versaoParser,
    status: status ?? this.status,
    erro: erro.present ? erro.value : this.erro,
    pedidoId: pedidoId.present ? pedidoId.value : this.pedidoId,
  );
  EmailBruto copyWithCompanion(EmailsBrutosCompanion data) {
    return EmailBruto(
      id: data.id.present ? data.id.value : this.id,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      uid: data.uid.present ? data.uid.value : this.uid,
      data: data.data.present ? data.data.value : this.data,
      assunto: data.assunto.present ? data.assunto.value : this.assunto,
      conteudoGzip: data.conteudoGzip.present
          ? data.conteudoGzip.value
          : this.conteudoGzip,
      versaoParser: data.versaoParser.present
          ? data.versaoParser.value
          : this.versaoParser,
      status: data.status.present ? data.status.value : this.status,
      erro: data.erro.present ? data.erro.value : this.erro,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmailBruto(')
          ..write('id: $id, ')
          ..write('contaId: $contaId, ')
          ..write('messageId: $messageId, ')
          ..write('uid: $uid, ')
          ..write('data: $data, ')
          ..write('assunto: $assunto, ')
          ..write('conteudoGzip: $conteudoGzip, ')
          ..write('versaoParser: $versaoParser, ')
          ..write('status: $status, ')
          ..write('erro: $erro, ')
          ..write('pedidoId: $pedidoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    contaId,
    messageId,
    uid,
    data,
    assunto,
    $driftBlobEquality.hash(conteudoGzip),
    versaoParser,
    status,
    erro,
    pedidoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailBruto &&
          other.id == this.id &&
          other.contaId == this.contaId &&
          other.messageId == this.messageId &&
          other.uid == this.uid &&
          other.data == this.data &&
          other.assunto == this.assunto &&
          $driftBlobEquality.equals(other.conteudoGzip, this.conteudoGzip) &&
          other.versaoParser == this.versaoParser &&
          other.status == this.status &&
          other.erro == this.erro &&
          other.pedidoId == this.pedidoId);
}

class EmailsBrutosCompanion extends UpdateCompanion<EmailBruto> {
  final Value<int> id;
  final Value<int> contaId;
  final Value<String> messageId;
  final Value<int?> uid;
  final Value<DateTime> data;
  final Value<String> assunto;
  final Value<Uint8List> conteudoGzip;
  final Value<int> versaoParser;
  final Value<StatusEmail> status;
  final Value<String?> erro;
  final Value<int?> pedidoId;
  const EmailsBrutosCompanion({
    this.id = const Value.absent(),
    this.contaId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.uid = const Value.absent(),
    this.data = const Value.absent(),
    this.assunto = const Value.absent(),
    this.conteudoGzip = const Value.absent(),
    this.versaoParser = const Value.absent(),
    this.status = const Value.absent(),
    this.erro = const Value.absent(),
    this.pedidoId = const Value.absent(),
  });
  EmailsBrutosCompanion.insert({
    this.id = const Value.absent(),
    required int contaId,
    required String messageId,
    this.uid = const Value.absent(),
    required DateTime data,
    required String assunto,
    required Uint8List conteudoGzip,
    required int versaoParser,
    required StatusEmail status,
    this.erro = const Value.absent(),
    this.pedidoId = const Value.absent(),
  }) : contaId = Value(contaId),
       messageId = Value(messageId),
       data = Value(data),
       assunto = Value(assunto),
       conteudoGzip = Value(conteudoGzip),
       versaoParser = Value(versaoParser),
       status = Value(status);
  static Insertable<EmailBruto> custom({
    Expression<int>? id,
    Expression<int>? contaId,
    Expression<String>? messageId,
    Expression<int>? uid,
    Expression<DateTime>? data,
    Expression<String>? assunto,
    Expression<Uint8List>? conteudoGzip,
    Expression<int>? versaoParser,
    Expression<String>? status,
    Expression<String>? erro,
    Expression<int>? pedidoId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contaId != null) 'conta_id': contaId,
      if (messageId != null) 'message_id': messageId,
      if (uid != null) 'uid': uid,
      if (data != null) 'data': data,
      if (assunto != null) 'assunto': assunto,
      if (conteudoGzip != null) 'conteudo_gzip': conteudoGzip,
      if (versaoParser != null) 'versao_parser': versaoParser,
      if (status != null) 'status': status,
      if (erro != null) 'erro': erro,
      if (pedidoId != null) 'pedido_id': pedidoId,
    });
  }

  EmailsBrutosCompanion copyWith({
    Value<int>? id,
    Value<int>? contaId,
    Value<String>? messageId,
    Value<int?>? uid,
    Value<DateTime>? data,
    Value<String>? assunto,
    Value<Uint8List>? conteudoGzip,
    Value<int>? versaoParser,
    Value<StatusEmail>? status,
    Value<String?>? erro,
    Value<int?>? pedidoId,
  }) {
    return EmailsBrutosCompanion(
      id: id ?? this.id,
      contaId: contaId ?? this.contaId,
      messageId: messageId ?? this.messageId,
      uid: uid ?? this.uid,
      data: data ?? this.data,
      assunto: assunto ?? this.assunto,
      conteudoGzip: conteudoGzip ?? this.conteudoGzip,
      versaoParser: versaoParser ?? this.versaoParser,
      status: status ?? this.status,
      erro: erro ?? this.erro,
      pedidoId: pedidoId ?? this.pedidoId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contaId.present) {
      map['conta_id'] = Variable<int>(contaId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<int>(uid.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (assunto.present) {
      map['assunto'] = Variable<String>(assunto.value);
    }
    if (conteudoGzip.present) {
      map['conteudo_gzip'] = Variable<Uint8List>(conteudoGzip.value);
    }
    if (versaoParser.present) {
      map['versao_parser'] = Variable<int>(versaoParser.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $EmailsBrutosTable.$converterstatus.toSql(status.value),
      );
    }
    if (erro.present) {
      map['erro'] = Variable<String>(erro.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmailsBrutosCompanion(')
          ..write('id: $id, ')
          ..write('contaId: $contaId, ')
          ..write('messageId: $messageId, ')
          ..write('uid: $uid, ')
          ..write('data: $data, ')
          ..write('assunto: $assunto, ')
          ..write('conteudoGzip: $conteudoGzip, ')
          ..write('versaoParser: $versaoParser, ')
          ..write('status: $status, ')
          ..write('erro: $erro, ')
          ..write('pedidoId: $pedidoId')
          ..write(')'))
        .toString();
  }
}

class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefoneMeta = const VerificationMeta(
    'telefone',
  );
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
    'telefone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, telefone, criadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('telefone')) {
      context.handle(
        _telefoneMeta,
        telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta),
      );
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      telefone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone'],
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final int id;
  final String nome;
  final String? telefone;
  final DateTime criadoEm;
  const Cliente({
    required this.id,
    required this.nome,
    this.telefone,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || telefone != null) {
      map['telefone'] = Variable<String>(telefone);
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      nome: Value(nome),
      telefone: telefone == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone),
      criadoEm: Value(criadoEm),
    );
  }

  factory Cliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      telefone: serializer.fromJson<String?>(json['telefone']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'telefone': serializer.toJson<String?>(telefone),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  Cliente copyWith({
    int? id,
    String? nome,
    Value<String?> telefone = const Value.absent(),
    DateTime? criadoEm,
  }) => Cliente(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    telefone: telefone.present ? telefone.value : this.telefone,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, telefone, criadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.telefone == this.telefone &&
          other.criadoEm == this.criadoEm);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> telefone;
  final Value<DateTime> criadoEm;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.telefone = const Value.absent(),
    this.criadoEm = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.telefone = const Value.absent(),
    this.criadoEm = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Cliente> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? telefone,
    Expression<DateTime>? criadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (telefone != null) 'telefone': telefone,
      if (criadoEm != null) 'criado_em': criadoEm,
    });
  }

  ClientesCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? telefone,
    Value<DateTime>? criadoEm,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      criadoEm: criadoEm ?? this.criadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }
}

class $VendasTable extends Vendas with TableInfo<$VendasTable, Venda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VendasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    check: () => ComparableExpr(total).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    data,
    total,
    observacao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vendas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Venda> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Venda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Venda(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
    );
  }

  @override
  $VendasTable createAlias(String alias) {
    return $VendasTable(attachedDatabase, alias);
  }
}

class Venda extends DataClass implements Insertable<Venda> {
  final int id;
  final int? clienteId;
  final DateTime data;

  /// Preço combinado com o cliente (livre).
  final int total;
  final String? observacao;
  const Venda({
    required this.id,
    this.clienteId,
    required this.data,
    required this.total,
    this.observacao,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || clienteId != null) {
      map['cliente_id'] = Variable<int>(clienteId);
    }
    map['data'] = Variable<DateTime>(data);
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    return map;
  }

  VendasCompanion toCompanion(bool nullToAbsent) {
    return VendasCompanion(
      id: Value(id),
      clienteId: clienteId == null && nullToAbsent
          ? const Value.absent()
          : Value(clienteId),
      data: Value(data),
      total: Value(total),
      observacao: observacao == null && nullToAbsent
          ? const Value.absent()
          : Value(observacao),
    );
  }

  factory Venda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Venda(
      id: serializer.fromJson<int>(json['id']),
      clienteId: serializer.fromJson<int?>(json['clienteId']),
      data: serializer.fromJson<DateTime>(json['data']),
      total: serializer.fromJson<int>(json['total']),
      observacao: serializer.fromJson<String?>(json['observacao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clienteId': serializer.toJson<int?>(clienteId),
      'data': serializer.toJson<DateTime>(data),
      'total': serializer.toJson<int>(total),
      'observacao': serializer.toJson<String?>(observacao),
    };
  }

  Venda copyWith({
    int? id,
    Value<int?> clienteId = const Value.absent(),
    DateTime? data,
    int? total,
    Value<String?> observacao = const Value.absent(),
  }) => Venda(
    id: id ?? this.id,
    clienteId: clienteId.present ? clienteId.value : this.clienteId,
    data: data ?? this.data,
    total: total ?? this.total,
    observacao: observacao.present ? observacao.value : this.observacao,
  );
  Venda copyWithCompanion(VendasCompanion data) {
    return Venda(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      data: data.data.present ? data.data.value : this.data,
      total: data.total.present ? data.total.value : this.total,
      observacao: data.observacao.present
          ? data.observacao.value
          : this.observacao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Venda(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('data: $data, ')
          ..write('total: $total, ')
          ..write('observacao: $observacao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, clienteId, data, total, observacao);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Venda &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.data == this.data &&
          other.total == this.total &&
          other.observacao == this.observacao);
}

class VendasCompanion extends UpdateCompanion<Venda> {
  final Value<int> id;
  final Value<int?> clienteId;
  final Value<DateTime> data;
  final Value<int> total;
  final Value<String?> observacao;
  const VendasCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.data = const Value.absent(),
    this.total = const Value.absent(),
    this.observacao = const Value.absent(),
  });
  VendasCompanion.insert({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    required DateTime data,
    required int total,
    this.observacao = const Value.absent(),
  }) : data = Value(data),
       total = Value(total);
  static Insertable<Venda> custom({
    Expression<int>? id,
    Expression<int>? clienteId,
    Expression<DateTime>? data,
    Expression<int>? total,
    Expression<String>? observacao,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (data != null) 'data': data,
      if (total != null) 'total': total,
      if (observacao != null) 'observacao': observacao,
    });
  }

  VendasCompanion copyWith({
    Value<int>? id,
    Value<int?>? clienteId,
    Value<DateTime>? data,
    Value<int>? total,
    Value<String?>? observacao,
  }) {
    return VendasCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      data: data ?? this.data,
      total: total ?? this.total,
      observacao: observacao ?? this.observacao,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VendasCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('data: $data, ')
          ..write('total: $total, ')
          ..write('observacao: $observacao')
          ..write(')'))
        .toString();
  }
}

class $ItensVendaTable extends ItensVenda
    with TableInfo<$ItensVendaTable, ItemVenda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensVendaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vendaIdMeta = const VerificationMeta(
    'vendaId',
  );
  @override
  late final GeneratedColumn<int> vendaId = GeneratedColumn<int>(
    'venda_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vendas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<int> quantidade = GeneratedColumn<int>(
    'quantidade',
    aliasedName,
    false,
    check: () => ComparableExpr(quantidade).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoUnitarioMeta = const VerificationMeta(
    'precoUnitario',
  );
  @override
  late final GeneratedColumn<int> precoUnitario = GeneratedColumn<int>(
    'preco_unitario',
    aliasedName,
    false,
    check: () => ComparableExpr(precoUnitario).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vendaId,
    produtoId,
    descricao,
    quantidade,
    precoUnitario,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_venda';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemVenda> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('venda_id')) {
      context.handle(
        _vendaIdMeta,
        vendaId.isAcceptableOrUnknown(data['venda_id']!, _vendaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vendaIdMeta);
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('preco_unitario')) {
      context.handle(
        _precoUnitarioMeta,
        precoUnitario.isAcceptableOrUnknown(
          data['preco_unitario']!,
          _precoUnitarioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precoUnitarioMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemVenda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemVenda(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vendaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}venda_id'],
      )!,
      produtoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produto_id'],
      ),
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantidade'],
      )!,
      precoUnitario: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preco_unitario'],
      )!,
    );
  }

  @override
  $ItensVendaTable createAlias(String alias) {
    return $ItensVendaTable(attachedDatabase, alias);
  }
}

class ItemVenda extends DataClass implements Insertable<ItemVenda> {
  final int id;
  final int vendaId;

  /// Opcional: liga a venda a um produto comprado (para estoque e lucro por item).
  final int? produtoId;
  final String descricao;
  final int quantidade;
  final int precoUnitario;
  const ItemVenda({
    required this.id,
    required this.vendaId,
    this.produtoId,
    required this.descricao,
    required this.quantidade,
    required this.precoUnitario,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['venda_id'] = Variable<int>(vendaId);
    if (!nullToAbsent || produtoId != null) {
      map['produto_id'] = Variable<int>(produtoId);
    }
    map['descricao'] = Variable<String>(descricao);
    map['quantidade'] = Variable<int>(quantidade);
    map['preco_unitario'] = Variable<int>(precoUnitario);
    return map;
  }

  ItensVendaCompanion toCompanion(bool nullToAbsent) {
    return ItensVendaCompanion(
      id: Value(id),
      vendaId: Value(vendaId),
      produtoId: produtoId == null && nullToAbsent
          ? const Value.absent()
          : Value(produtoId),
      descricao: Value(descricao),
      quantidade: Value(quantidade),
      precoUnitario: Value(precoUnitario),
    );
  }

  factory ItemVenda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemVenda(
      id: serializer.fromJson<int>(json['id']),
      vendaId: serializer.fromJson<int>(json['vendaId']),
      produtoId: serializer.fromJson<int?>(json['produtoId']),
      descricao: serializer.fromJson<String>(json['descricao']),
      quantidade: serializer.fromJson<int>(json['quantidade']),
      precoUnitario: serializer.fromJson<int>(json['precoUnitario']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vendaId': serializer.toJson<int>(vendaId),
      'produtoId': serializer.toJson<int?>(produtoId),
      'descricao': serializer.toJson<String>(descricao),
      'quantidade': serializer.toJson<int>(quantidade),
      'precoUnitario': serializer.toJson<int>(precoUnitario),
    };
  }

  ItemVenda copyWith({
    int? id,
    int? vendaId,
    Value<int?> produtoId = const Value.absent(),
    String? descricao,
    int? quantidade,
    int? precoUnitario,
  }) => ItemVenda(
    id: id ?? this.id,
    vendaId: vendaId ?? this.vendaId,
    produtoId: produtoId.present ? produtoId.value : this.produtoId,
    descricao: descricao ?? this.descricao,
    quantidade: quantidade ?? this.quantidade,
    precoUnitario: precoUnitario ?? this.precoUnitario,
  );
  ItemVenda copyWithCompanion(ItensVendaCompanion data) {
    return ItemVenda(
      id: data.id.present ? data.id.value : this.id,
      vendaId: data.vendaId.present ? data.vendaId.value : this.vendaId,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      precoUnitario: data.precoUnitario.present
          ? data.precoUnitario.value
          : this.precoUnitario,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemVenda(')
          ..write('id: $id, ')
          ..write('vendaId: $vendaId, ')
          ..write('produtoId: $produtoId, ')
          ..write('descricao: $descricao, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoUnitario: $precoUnitario')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vendaId, produtoId, descricao, quantidade, precoUnitario);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemVenda &&
          other.id == this.id &&
          other.vendaId == this.vendaId &&
          other.produtoId == this.produtoId &&
          other.descricao == this.descricao &&
          other.quantidade == this.quantidade &&
          other.precoUnitario == this.precoUnitario);
}

class ItensVendaCompanion extends UpdateCompanion<ItemVenda> {
  final Value<int> id;
  final Value<int> vendaId;
  final Value<int?> produtoId;
  final Value<String> descricao;
  final Value<int> quantidade;
  final Value<int> precoUnitario;
  const ItensVendaCompanion({
    this.id = const Value.absent(),
    this.vendaId = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.descricao = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.precoUnitario = const Value.absent(),
  });
  ItensVendaCompanion.insert({
    this.id = const Value.absent(),
    required int vendaId,
    this.produtoId = const Value.absent(),
    required String descricao,
    required int quantidade,
    required int precoUnitario,
  }) : vendaId = Value(vendaId),
       descricao = Value(descricao),
       quantidade = Value(quantidade),
       precoUnitario = Value(precoUnitario);
  static Insertable<ItemVenda> custom({
    Expression<int>? id,
    Expression<int>? vendaId,
    Expression<int>? produtoId,
    Expression<String>? descricao,
    Expression<int>? quantidade,
    Expression<int>? precoUnitario,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vendaId != null) 'venda_id': vendaId,
      if (produtoId != null) 'produto_id': produtoId,
      if (descricao != null) 'descricao': descricao,
      if (quantidade != null) 'quantidade': quantidade,
      if (precoUnitario != null) 'preco_unitario': precoUnitario,
    });
  }

  ItensVendaCompanion copyWith({
    Value<int>? id,
    Value<int>? vendaId,
    Value<int?>? produtoId,
    Value<String>? descricao,
    Value<int>? quantidade,
    Value<int>? precoUnitario,
  }) {
    return ItensVendaCompanion(
      id: id ?? this.id,
      vendaId: vendaId ?? this.vendaId,
      produtoId: produtoId ?? this.produtoId,
      descricao: descricao ?? this.descricao,
      quantidade: quantidade ?? this.quantidade,
      precoUnitario: precoUnitario ?? this.precoUnitario,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vendaId.present) {
      map['venda_id'] = Variable<int>(vendaId.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<int>(quantidade.value);
    }
    if (precoUnitario.present) {
      map['preco_unitario'] = Variable<int>(precoUnitario.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensVendaCompanion(')
          ..write('id: $id, ')
          ..write('vendaId: $vendaId, ')
          ..write('produtoId: $produtoId, ')
          ..write('descricao: $descricao, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoUnitario: $precoUnitario')
          ..write(')'))
        .toString();
  }
}

class $PagamentosTable extends Pagamentos
    with TableInfo<$PagamentosTable, Pagamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagamentosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vendaIdMeta = const VerificationMeta(
    'vendaId',
  );
  @override
  late final GeneratedColumn<int> vendaId = GeneratedColumn<int>(
    'venda_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vendas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    check: () => ComparableExpr(valor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formaMeta = const VerificationMeta('forma');
  @override
  late final GeneratedColumn<String> forma = GeneratedColumn<String>(
    'forma',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, vendaId, data, valor, forma];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagamentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pagamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('venda_id')) {
      context.handle(
        _vendaIdMeta,
        vendaId.isAcceptableOrUnknown(data['venda_id']!, _vendaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vendaIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('forma')) {
      context.handle(
        _formaMeta,
        forma.isAcceptableOrUnknown(data['forma']!, _formaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pagamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pagamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vendaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}venda_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      forma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forma'],
      ),
    );
  }

  @override
  $PagamentosTable createAlias(String alias) {
    return $PagamentosTable(attachedDatabase, alias);
  }
}

class Pagamento extends DataClass implements Insertable<Pagamento> {
  final int id;
  final int vendaId;
  final DateTime data;
  final int valor;
  final String? forma;
  const Pagamento({
    required this.id,
    required this.vendaId,
    required this.data,
    required this.valor,
    this.forma,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['venda_id'] = Variable<int>(vendaId);
    map['data'] = Variable<DateTime>(data);
    map['valor'] = Variable<int>(valor);
    if (!nullToAbsent || forma != null) {
      map['forma'] = Variable<String>(forma);
    }
    return map;
  }

  PagamentosCompanion toCompanion(bool nullToAbsent) {
    return PagamentosCompanion(
      id: Value(id),
      vendaId: Value(vendaId),
      data: Value(data),
      valor: Value(valor),
      forma: forma == null && nullToAbsent
          ? const Value.absent()
          : Value(forma),
    );
  }

  factory Pagamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pagamento(
      id: serializer.fromJson<int>(json['id']),
      vendaId: serializer.fromJson<int>(json['vendaId']),
      data: serializer.fromJson<DateTime>(json['data']),
      valor: serializer.fromJson<int>(json['valor']),
      forma: serializer.fromJson<String?>(json['forma']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vendaId': serializer.toJson<int>(vendaId),
      'data': serializer.toJson<DateTime>(data),
      'valor': serializer.toJson<int>(valor),
      'forma': serializer.toJson<String?>(forma),
    };
  }

  Pagamento copyWith({
    int? id,
    int? vendaId,
    DateTime? data,
    int? valor,
    Value<String?> forma = const Value.absent(),
  }) => Pagamento(
    id: id ?? this.id,
    vendaId: vendaId ?? this.vendaId,
    data: data ?? this.data,
    valor: valor ?? this.valor,
    forma: forma.present ? forma.value : this.forma,
  );
  Pagamento copyWithCompanion(PagamentosCompanion data) {
    return Pagamento(
      id: data.id.present ? data.id.value : this.id,
      vendaId: data.vendaId.present ? data.vendaId.value : this.vendaId,
      data: data.data.present ? data.data.value : this.data,
      valor: data.valor.present ? data.valor.value : this.valor,
      forma: data.forma.present ? data.forma.value : this.forma,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pagamento(')
          ..write('id: $id, ')
          ..write('vendaId: $vendaId, ')
          ..write('data: $data, ')
          ..write('valor: $valor, ')
          ..write('forma: $forma')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vendaId, data, valor, forma);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pagamento &&
          other.id == this.id &&
          other.vendaId == this.vendaId &&
          other.data == this.data &&
          other.valor == this.valor &&
          other.forma == this.forma);
}

class PagamentosCompanion extends UpdateCompanion<Pagamento> {
  final Value<int> id;
  final Value<int> vendaId;
  final Value<DateTime> data;
  final Value<int> valor;
  final Value<String?> forma;
  const PagamentosCompanion({
    this.id = const Value.absent(),
    this.vendaId = const Value.absent(),
    this.data = const Value.absent(),
    this.valor = const Value.absent(),
    this.forma = const Value.absent(),
  });
  PagamentosCompanion.insert({
    this.id = const Value.absent(),
    required int vendaId,
    required DateTime data,
    required int valor,
    this.forma = const Value.absent(),
  }) : vendaId = Value(vendaId),
       data = Value(data),
       valor = Value(valor);
  static Insertable<Pagamento> custom({
    Expression<int>? id,
    Expression<int>? vendaId,
    Expression<DateTime>? data,
    Expression<int>? valor,
    Expression<String>? forma,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vendaId != null) 'venda_id': vendaId,
      if (data != null) 'data': data,
      if (valor != null) 'valor': valor,
      if (forma != null) 'forma': forma,
    });
  }

  PagamentosCompanion copyWith({
    Value<int>? id,
    Value<int>? vendaId,
    Value<DateTime>? data,
    Value<int>? valor,
    Value<String?>? forma,
  }) {
    return PagamentosCompanion(
      id: id ?? this.id,
      vendaId: vendaId ?? this.vendaId,
      data: data ?? this.data,
      valor: valor ?? this.valor,
      forma: forma ?? this.forma,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vendaId.present) {
      map['venda_id'] = Variable<int>(vendaId.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (forma.present) {
      map['forma'] = Variable<String>(forma.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagamentosCompanion(')
          ..write('id: $id, ')
          ..write('vendaId: $vendaId, ')
          ..write('data: $data, ')
          ..write('valor: $valor, ')
          ..write('forma: $forma')
          ..write(')'))
        .toString();
  }
}

class $PedidosEmanaPayTable extends PedidosEmanaPay
    with TableInfo<$PedidosEmanaPayTable, PedidoEmanaPay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PedidosEmanaPayTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lucroMeta = const VerificationMeta('lucro');
  @override
  late final GeneratedColumn<int> lucro = GeneratedColumn<int>(
    'lucro',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StatusEmanaPay, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StatusEmanaPay>($PedidosEmanaPayTable.$converterstatus);
  static const VerificationMeta _formaPagamentoMeta = const VerificationMeta(
    'formaPagamento',
  );
  @override
  late final GeneratedColumn<String> formaPagamento = GeneratedColumn<String>(
    'forma_pagamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parcelasMeta = const VerificationMeta(
    'parcelas',
  );
  @override
  late final GeneratedColumn<int> parcelas = GeneratedColumn<int>(
    'parcelas',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES pedidos_compra (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    numero,
    data,
    valor,
    lucro,
    status,
    formaPagamento,
    parcelas,
    pedidoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedidos_emana_pay';
  @override
  VerificationContext validateIntegrity(
    Insertable<PedidoEmanaPay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('lucro')) {
      context.handle(
        _lucroMeta,
        lucro.isAcceptableOrUnknown(data['lucro']!, _lucroMeta),
      );
    } else if (isInserting) {
      context.missing(_lucroMeta);
    }
    if (data.containsKey('forma_pagamento')) {
      context.handle(
        _formaPagamentoMeta,
        formaPagamento.isAcceptableOrUnknown(
          data['forma_pagamento']!,
          _formaPagamentoMeta,
        ),
      );
    }
    if (data.containsKey('parcelas')) {
      context.handle(
        _parcelasMeta,
        parcelas.isAcceptableOrUnknown(data['parcelas']!, _parcelasMeta),
      );
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PedidoEmanaPay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PedidoEmanaPay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      lucro: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lucro'],
      )!,
      status: $PedidosEmanaPayTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      formaPagamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forma_pagamento'],
      ),
      parcelas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parcelas'],
      ),
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedido_id'],
      ),
    );
  }

  @override
  $PedidosEmanaPayTable createAlias(String alias) {
    return $PedidosEmanaPayTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StatusEmanaPay, String, String> $converterstatus =
      const EnumNameConverter<StatusEmanaPay>(StatusEmanaPay.values);
}

class PedidoEmanaPay extends DataClass implements Insertable<PedidoEmanaPay> {
  final int id;

  /// "Id do Pedido" (o número do pedido na Natura).
  final String numero;
  final DateTime data;

  /// "Valor Total": o que ela pagou (TOTAL do e-mail − cashback).
  final int valor;

  /// "Lucro da Venda": comissão que cai na conta (0 se cancelado).
  final int lucro;
  final StatusEmanaPay status;
  final String? formaPagamento;
  final int? parcelas;
  final int? pedidoId;
  const PedidoEmanaPay({
    required this.id,
    required this.numero,
    required this.data,
    required this.valor,
    required this.lucro,
    required this.status,
    this.formaPagamento,
    this.parcelas,
    this.pedidoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['numero'] = Variable<String>(numero);
    map['data'] = Variable<DateTime>(data);
    map['valor'] = Variable<int>(valor);
    map['lucro'] = Variable<int>(lucro);
    {
      map['status'] = Variable<String>(
        $PedidosEmanaPayTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || formaPagamento != null) {
      map['forma_pagamento'] = Variable<String>(formaPagamento);
    }
    if (!nullToAbsent || parcelas != null) {
      map['parcelas'] = Variable<int>(parcelas);
    }
    if (!nullToAbsent || pedidoId != null) {
      map['pedido_id'] = Variable<int>(pedidoId);
    }
    return map;
  }

  PedidosEmanaPayCompanion toCompanion(bool nullToAbsent) {
    return PedidosEmanaPayCompanion(
      id: Value(id),
      numero: Value(numero),
      data: Value(data),
      valor: Value(valor),
      lucro: Value(lucro),
      status: Value(status),
      formaPagamento: formaPagamento == null && nullToAbsent
          ? const Value.absent()
          : Value(formaPagamento),
      parcelas: parcelas == null && nullToAbsent
          ? const Value.absent()
          : Value(parcelas),
      pedidoId: pedidoId == null && nullToAbsent
          ? const Value.absent()
          : Value(pedidoId),
    );
  }

  factory PedidoEmanaPay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PedidoEmanaPay(
      id: serializer.fromJson<int>(json['id']),
      numero: serializer.fromJson<String>(json['numero']),
      data: serializer.fromJson<DateTime>(json['data']),
      valor: serializer.fromJson<int>(json['valor']),
      lucro: serializer.fromJson<int>(json['lucro']),
      status: $PedidosEmanaPayTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      formaPagamento: serializer.fromJson<String?>(json['formaPagamento']),
      parcelas: serializer.fromJson<int?>(json['parcelas']),
      pedidoId: serializer.fromJson<int?>(json['pedidoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'numero': serializer.toJson<String>(numero),
      'data': serializer.toJson<DateTime>(data),
      'valor': serializer.toJson<int>(valor),
      'lucro': serializer.toJson<int>(lucro),
      'status': serializer.toJson<String>(
        $PedidosEmanaPayTable.$converterstatus.toJson(status),
      ),
      'formaPagamento': serializer.toJson<String?>(formaPagamento),
      'parcelas': serializer.toJson<int?>(parcelas),
      'pedidoId': serializer.toJson<int?>(pedidoId),
    };
  }

  PedidoEmanaPay copyWith({
    int? id,
    String? numero,
    DateTime? data,
    int? valor,
    int? lucro,
    StatusEmanaPay? status,
    Value<String?> formaPagamento = const Value.absent(),
    Value<int?> parcelas = const Value.absent(),
    Value<int?> pedidoId = const Value.absent(),
  }) => PedidoEmanaPay(
    id: id ?? this.id,
    numero: numero ?? this.numero,
    data: data ?? this.data,
    valor: valor ?? this.valor,
    lucro: lucro ?? this.lucro,
    status: status ?? this.status,
    formaPagamento: formaPagamento.present
        ? formaPagamento.value
        : this.formaPagamento,
    parcelas: parcelas.present ? parcelas.value : this.parcelas,
    pedidoId: pedidoId.present ? pedidoId.value : this.pedidoId,
  );
  PedidoEmanaPay copyWithCompanion(PedidosEmanaPayCompanion data) {
    return PedidoEmanaPay(
      id: data.id.present ? data.id.value : this.id,
      numero: data.numero.present ? data.numero.value : this.numero,
      data: data.data.present ? data.data.value : this.data,
      valor: data.valor.present ? data.valor.value : this.valor,
      lucro: data.lucro.present ? data.lucro.value : this.lucro,
      status: data.status.present ? data.status.value : this.status,
      formaPagamento: data.formaPagamento.present
          ? data.formaPagamento.value
          : this.formaPagamento,
      parcelas: data.parcelas.present ? data.parcelas.value : this.parcelas,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PedidoEmanaPay(')
          ..write('id: $id, ')
          ..write('numero: $numero, ')
          ..write('data: $data, ')
          ..write('valor: $valor, ')
          ..write('lucro: $lucro, ')
          ..write('status: $status, ')
          ..write('formaPagamento: $formaPagamento, ')
          ..write('parcelas: $parcelas, ')
          ..write('pedidoId: $pedidoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    numero,
    data,
    valor,
    lucro,
    status,
    formaPagamento,
    parcelas,
    pedidoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PedidoEmanaPay &&
          other.id == this.id &&
          other.numero == this.numero &&
          other.data == this.data &&
          other.valor == this.valor &&
          other.lucro == this.lucro &&
          other.status == this.status &&
          other.formaPagamento == this.formaPagamento &&
          other.parcelas == this.parcelas &&
          other.pedidoId == this.pedidoId);
}

class PedidosEmanaPayCompanion extends UpdateCompanion<PedidoEmanaPay> {
  final Value<int> id;
  final Value<String> numero;
  final Value<DateTime> data;
  final Value<int> valor;
  final Value<int> lucro;
  final Value<StatusEmanaPay> status;
  final Value<String?> formaPagamento;
  final Value<int?> parcelas;
  final Value<int?> pedidoId;
  const PedidosEmanaPayCompanion({
    this.id = const Value.absent(),
    this.numero = const Value.absent(),
    this.data = const Value.absent(),
    this.valor = const Value.absent(),
    this.lucro = const Value.absent(),
    this.status = const Value.absent(),
    this.formaPagamento = const Value.absent(),
    this.parcelas = const Value.absent(),
    this.pedidoId = const Value.absent(),
  });
  PedidosEmanaPayCompanion.insert({
    this.id = const Value.absent(),
    required String numero,
    required DateTime data,
    required int valor,
    required int lucro,
    required StatusEmanaPay status,
    this.formaPagamento = const Value.absent(),
    this.parcelas = const Value.absent(),
    this.pedidoId = const Value.absent(),
  }) : numero = Value(numero),
       data = Value(data),
       valor = Value(valor),
       lucro = Value(lucro),
       status = Value(status);
  static Insertable<PedidoEmanaPay> custom({
    Expression<int>? id,
    Expression<String>? numero,
    Expression<DateTime>? data,
    Expression<int>? valor,
    Expression<int>? lucro,
    Expression<String>? status,
    Expression<String>? formaPagamento,
    Expression<int>? parcelas,
    Expression<int>? pedidoId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (numero != null) 'numero': numero,
      if (data != null) 'data': data,
      if (valor != null) 'valor': valor,
      if (lucro != null) 'lucro': lucro,
      if (status != null) 'status': status,
      if (formaPagamento != null) 'forma_pagamento': formaPagamento,
      if (parcelas != null) 'parcelas': parcelas,
      if (pedidoId != null) 'pedido_id': pedidoId,
    });
  }

  PedidosEmanaPayCompanion copyWith({
    Value<int>? id,
    Value<String>? numero,
    Value<DateTime>? data,
    Value<int>? valor,
    Value<int>? lucro,
    Value<StatusEmanaPay>? status,
    Value<String?>? formaPagamento,
    Value<int?>? parcelas,
    Value<int?>? pedidoId,
  }) {
    return PedidosEmanaPayCompanion(
      id: id ?? this.id,
      numero: numero ?? this.numero,
      data: data ?? this.data,
      valor: valor ?? this.valor,
      lucro: lucro ?? this.lucro,
      status: status ?? this.status,
      formaPagamento: formaPagamento ?? this.formaPagamento,
      parcelas: parcelas ?? this.parcelas,
      pedidoId: pedidoId ?? this.pedidoId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (lucro.present) {
      map['lucro'] = Variable<int>(lucro.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PedidosEmanaPayTable.$converterstatus.toSql(status.value),
      );
    }
    if (formaPagamento.present) {
      map['forma_pagamento'] = Variable<String>(formaPagamento.value);
    }
    if (parcelas.present) {
      map['parcelas'] = Variable<int>(parcelas.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidosEmanaPayCompanion(')
          ..write('id: $id, ')
          ..write('numero: $numero, ')
          ..write('data: $data, ')
          ..write('valor: $valor, ')
          ..write('lucro: $lucro, ')
          ..write('status: $status, ')
          ..write('formaPagamento: $formaPagamento, ')
          ..write('parcelas: $parcelas, ')
          ..write('pedidoId: $pedidoId')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $ProdutosTable produtos = $ProdutosTable(this);
  late final $ContasEmailTable contasEmail = $ContasEmailTable(this);
  late final $PedidosCompraTable pedidosCompra = $PedidosCompraTable(this);
  late final $ItensCompraTable itensCompra = $ItensCompraTable(this);
  late final $EmailsBrutosTable emailsBrutos = $EmailsBrutosTable(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $VendasTable vendas = $VendasTable(this);
  late final $ItensVendaTable itensVenda = $ItensVendaTable(this);
  late final $PagamentosTable pagamentos = $PagamentosTable(this);
  late final $PedidosEmanaPayTable pedidosEmanaPay = $PedidosEmanaPayTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categorias,
    produtos,
    contasEmail,
    pedidosCompra,
    itensCompra,
    emailsBrutos,
    clientes,
    vendas,
    itensVenda,
    pagamentos,
    pedidosEmanaPay,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos_compra',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itens_compra', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contas_email',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('emails_brutos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos_compra',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('emails_brutos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'clientes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vendas', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vendas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itens_venda', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'produtos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itens_venda', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vendas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pagamentos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos_compra',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pedidos_emana_pay', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CategoriasTableCreateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      required String nome,
      required int cor,
      Value<int> ordem,
    });
typedef $$CategoriasTableUpdateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<int> cor,
      Value<int> ordem,
    });

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProdutosTable, List<Produto>> _produtosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.produtos,
    aliasName: 'categorias__id__produtos__categoria_id',
  );

  $$ProdutosTableProcessedTableManager get produtosRefs {
    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_produtosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> produtosRefs(
    Expression<bool> Function($$ProdutosTableFilterComposer f) f,
  ) {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  Expression<T> produtosRefs<T extends Object>(
    Expression<T> Function($$ProdutosTableAnnotationComposer a) f,
  ) {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool produtosRefs})
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<int> cor = const Value.absent(),
                Value<int> ordem = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nome: nome,
                cor: cor,
                ordem: ordem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required int cor,
                Value<int> ordem = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nome: nome,
                cor: cor,
                ordem: ordem,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produtosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (produtosRefs) db.produtos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (produtosRefs)
                    await $_getPrefetchedDataByColumns<
                      Categoria,
                      $CategoriasTable,
                      Produto,
                      $ProdutosTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._produtosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasTableReferences(
                            db,
                            table,
                            p0,
                          ).produtosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool produtosRefs})
    >;
typedef $$ProdutosTableCreateCompanionBuilder =
    ProdutosCompanion Function({
      Value<int> id,
      required String nome,
      required String nomeNormalizado,
      required int categoriaId,
      Value<bool> categoriaManual,
    });
typedef $$ProdutosTableUpdateCompanionBuilder =
    ProdutosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> nomeNormalizado,
      Value<int> categoriaId,
      Value<bool> categoriaManual,
    });

final class $$ProdutosTableReferences
    extends BaseReferences<_$AppDatabase, $ProdutosTable, Produto> {
  $$ProdutosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('produtos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItensCompraTable, List<ItemCompra>>
  _itensCompraRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensCompra,
    aliasName: 'produtos__id__itens_compra__produto_id',
  );

  $$ItensCompraTableProcessedTableManager get itensCompraRefs {
    final manager = $$ItensCompraTableTableManager(
      $_db,
      $_db.itensCompra,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItensVendaTable, List<ItemVenda>>
  _itensVendaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensVenda,
    aliasName: 'produtos__id__itens_venda__produto_id',
  );

  $$ItensVendaTableProcessedTableManager get itensVendaRefs {
    final manager = $$ItensVendaTableTableManager(
      $_db,
      $_db.itensVenda,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensVendaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProdutosTableFilterComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomeNormalizado => $composableBuilder(
    column: $table.nomeNormalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get categoriaManual => $composableBuilder(
    column: $table.categoriaManual,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itensCompraRefs(
    Expression<bool> Function($$ItensCompraTableFilterComposer f) f,
  ) {
    final $$ItensCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCompra,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCompraTableFilterComposer(
            $db: $db,
            $table: $db.itensCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itensVendaRefs(
    Expression<bool> Function($$ItensVendaTableFilterComposer f) f,
  ) {
    final $$ItensVendaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensVenda,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensVendaTableFilterComposer(
            $db: $db,
            $table: $db.itensVenda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProdutosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomeNormalizado => $composableBuilder(
    column: $table.nomeNormalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get categoriaManual => $composableBuilder(
    column: $table.categoriaManual,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProdutosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get nomeNormalizado => $composableBuilder(
    column: $table.nomeNormalizado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get categoriaManual => $composableBuilder(
    column: $table.categoriaManual,
    builder: (column) => column,
  );

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itensCompraRefs<T extends Object>(
    Expression<T> Function($$ItensCompraTableAnnotationComposer a) f,
  ) {
    final $$ItensCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCompra,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.itensCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itensVendaRefs<T extends Object>(
    Expression<T> Function($$ItensVendaTableAnnotationComposer a) f,
  ) {
    final $$ItensVendaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensVenda,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensVendaTableAnnotationComposer(
            $db: $db,
            $table: $db.itensVenda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProdutosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProdutosTable,
          Produto,
          $$ProdutosTableFilterComposer,
          $$ProdutosTableOrderingComposer,
          $$ProdutosTableAnnotationComposer,
          $$ProdutosTableCreateCompanionBuilder,
          $$ProdutosTableUpdateCompanionBuilder,
          (Produto, $$ProdutosTableReferences),
          Produto,
          PrefetchHooks Function({
            bool categoriaId,
            bool itensCompraRefs,
            bool itensVendaRefs,
          })
        > {
  $$ProdutosTableTableManager(_$AppDatabase db, $ProdutosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProdutosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProdutosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProdutosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> nomeNormalizado = const Value.absent(),
                Value<int> categoriaId = const Value.absent(),
                Value<bool> categoriaManual = const Value.absent(),
              }) => ProdutosCompanion(
                id: id,
                nome: nome,
                nomeNormalizado: nomeNormalizado,
                categoriaId: categoriaId,
                categoriaManual: categoriaManual,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String nomeNormalizado,
                required int categoriaId,
                Value<bool> categoriaManual = const Value.absent(),
              }) => ProdutosCompanion.insert(
                id: id,
                nome: nome,
                nomeNormalizado: nomeNormalizado,
                categoriaId: categoriaId,
                categoriaManual: categoriaManual,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProdutosTable, Produto>(table),
                  $$ProdutosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoriaId = false,
                itensCompraRefs = false,
                itensVendaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itensCompraRefs) db.itensCompra,
                    if (itensVendaRefs) db.itensVenda,
                  ],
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
                        if (categoriaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoriaId,
                                    referencedTable: $$ProdutosTableReferences
                                        ._categoriaIdTable(db),
                                    referencedColumn: $$ProdutosTableReferences
                                        ._categoriaIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itensCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          Produto,
                          $ProdutosTable,
                          ItemCompra,
                          $ItensCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProdutosTableReferences
                              ._itensCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'produto_id',
                          typedResults: items,
                        ),
                      if (itensVendaRefs)
                        await $_getPrefetchedDataByColumns<
                          Produto,
                          $ProdutosTable,
                          ItemVenda,
                          $ItensVendaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProdutosTableReferences
                              ._itensVendaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensVendaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'produto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProdutosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProdutosTable,
      Produto,
      $$ProdutosTableFilterComposer,
      $$ProdutosTableOrderingComposer,
      $$ProdutosTableAnnotationComposer,
      $$ProdutosTableCreateCompanionBuilder,
      $$ProdutosTableUpdateCompanionBuilder,
      (Produto, $$ProdutosTableReferences),
      Produto,
      PrefetchHooks Function({
        bool categoriaId,
        bool itensCompraRefs,
        bool itensVendaRefs,
      })
    >;
typedef $$ContasEmailTableCreateCompanionBuilder =
    ContasEmailCompanion Function({
      Value<int> id,
      required String endereco,
      Value<int?> uidValidity,
      Value<int?> ultimoUid,
      Value<DateTime?> ultimaSync,
    });
typedef $$ContasEmailTableUpdateCompanionBuilder =
    ContasEmailCompanion Function({
      Value<int> id,
      Value<String> endereco,
      Value<int?> uidValidity,
      Value<int?> ultimoUid,
      Value<DateTime?> ultimaSync,
    });

final class $$ContasEmailTableReferences
    extends BaseReferences<_$AppDatabase, $ContasEmailTable, ContaEmail> {
  $$ContasEmailTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EmailsBrutosTable, List<EmailBruto>>
  _emailsBrutosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emailsBrutos,
    aliasName: 'contas_email__id__emails_brutos__conta_id',
  );

  $$EmailsBrutosTableProcessedTableManager get emailsBrutosRefs {
    final manager = $$EmailsBrutosTableTableManager(
      $_db,
      $_db.emailsBrutos,
    ).filter((f) => f.contaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_emailsBrutosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContasEmailTableFilterComposer
    extends Composer<_$AppDatabase, $ContasEmailTable> {
  $$ContasEmailTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endereco => $composableBuilder(
    column: $table.endereco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ultimoUid => $composableBuilder(
    column: $table.ultimoUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> emailsBrutosRefs(
    Expression<bool> Function($$EmailsBrutosTableFilterComposer f) f,
  ) {
    final $$EmailsBrutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emailsBrutos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmailsBrutosTableFilterComposer(
            $db: $db,
            $table: $db.emailsBrutos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContasEmailTableOrderingComposer
    extends Composer<_$AppDatabase, $ContasEmailTable> {
  $$ContasEmailTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endereco => $composableBuilder(
    column: $table.endereco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ultimoUid => $composableBuilder(
    column: $table.ultimoUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContasEmailTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContasEmailTable> {
  $$ContasEmailTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get endereco =>
      $composableBuilder(column: $table.endereco, builder: (column) => column);

  GeneratedColumn<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ultimoUid =>
      $composableBuilder(column: $table.ultimoUid, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => column,
  );

  Expression<T> emailsBrutosRefs<T extends Object>(
    Expression<T> Function($$EmailsBrutosTableAnnotationComposer a) f,
  ) {
    final $$EmailsBrutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emailsBrutos,
      getReferencedColumn: (t) => t.contaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmailsBrutosTableAnnotationComposer(
            $db: $db,
            $table: $db.emailsBrutos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContasEmailTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContasEmailTable,
          ContaEmail,
          $$ContasEmailTableFilterComposer,
          $$ContasEmailTableOrderingComposer,
          $$ContasEmailTableAnnotationComposer,
          $$ContasEmailTableCreateCompanionBuilder,
          $$ContasEmailTableUpdateCompanionBuilder,
          (ContaEmail, $$ContasEmailTableReferences),
          ContaEmail,
          PrefetchHooks Function({bool emailsBrutosRefs})
        > {
  $$ContasEmailTableTableManager(_$AppDatabase db, $ContasEmailTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContasEmailTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContasEmailTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContasEmailTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> endereco = const Value.absent(),
                Value<int?> uidValidity = const Value.absent(),
                Value<int?> ultimoUid = const Value.absent(),
                Value<DateTime?> ultimaSync = const Value.absent(),
              }) => ContasEmailCompanion(
                id: id,
                endereco: endereco,
                uidValidity: uidValidity,
                ultimoUid: ultimoUid,
                ultimaSync: ultimaSync,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String endereco,
                Value<int?> uidValidity = const Value.absent(),
                Value<int?> ultimoUid = const Value.absent(),
                Value<DateTime?> ultimaSync = const Value.absent(),
              }) => ContasEmailCompanion.insert(
                id: id,
                endereco: endereco,
                uidValidity: uidValidity,
                ultimoUid: ultimoUid,
                ultimaSync: ultimaSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContasEmailTable, ContaEmail>(table),
                  $$ContasEmailTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({emailsBrutosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (emailsBrutosRefs) db.emailsBrutos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (emailsBrutosRefs)
                    await $_getPrefetchedDataByColumns<
                      ContaEmail,
                      $ContasEmailTable,
                      EmailBruto,
                      $EmailsBrutosTable
                    >(
                      currentTable: table,
                      referencedTable: $$ContasEmailTableReferences
                          ._emailsBrutosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ContasEmailTableReferences(
                            db,
                            table,
                            p0,
                          ).emailsBrutosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'conta_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ContasEmailTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContasEmailTable,
      ContaEmail,
      $$ContasEmailTableFilterComposer,
      $$ContasEmailTableOrderingComposer,
      $$ContasEmailTableAnnotationComposer,
      $$ContasEmailTableCreateCompanionBuilder,
      $$ContasEmailTableUpdateCompanionBuilder,
      (ContaEmail, $$ContasEmailTableReferences),
      ContaEmail,
      PrefetchHooks Function({bool emailsBrutosRefs})
    >;
typedef $$PedidosCompraTableCreateCompanionBuilder =
    PedidosCompraCompanion Function({
      Value<int> id,
      required DateTime data,
      required ModeloEmail modelo,
      Value<int?> subtotal,
      Value<int?> consultoria,
      Value<int?> desconto,
      Value<int?> cashback,
      Value<int?> frete,
      Value<int?> total,
      Value<String?> formaPagamento,
      required String impressaoDigital,
      required StatusCompra status,
      Value<String> avisos,
    });
typedef $$PedidosCompraTableUpdateCompanionBuilder =
    PedidosCompraCompanion Function({
      Value<int> id,
      Value<DateTime> data,
      Value<ModeloEmail> modelo,
      Value<int?> subtotal,
      Value<int?> consultoria,
      Value<int?> desconto,
      Value<int?> cashback,
      Value<int?> frete,
      Value<int?> total,
      Value<String?> formaPagamento,
      Value<String> impressaoDigital,
      Value<StatusCompra> status,
      Value<String> avisos,
    });

final class $$PedidosCompraTableReferences
    extends BaseReferences<_$AppDatabase, $PedidosCompraTable, PedidoCompra> {
  $$PedidosCompraTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ItensCompraTable, List<ItemCompra>>
  _itensCompraRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensCompra,
    aliasName: 'pedidos_compra__id__itens_compra__pedido_id',
  );

  $$ItensCompraTableProcessedTableManager get itensCompraRefs {
    final manager = $$ItensCompraTableTableManager(
      $_db,
      $_db.itensCompra,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EmailsBrutosTable, List<EmailBruto>>
  _emailsBrutosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emailsBrutos,
    aliasName: 'pedidos_compra__id__emails_brutos__pedido_id',
  );

  $$EmailsBrutosTableProcessedTableManager get emailsBrutosRefs {
    final manager = $$EmailsBrutosTableTableManager(
      $_db,
      $_db.emailsBrutos,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_emailsBrutosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PedidosEmanaPayTable, List<PedidoEmanaPay>>
  _pedidosEmanaPayRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pedidosEmanaPay,
    aliasName: 'pedidos_compra__id__pedidos_emana_pay__pedido_id',
  );

  $$PedidosEmanaPayTableProcessedTableManager get pedidosEmanaPayRefs {
    final manager = $$PedidosEmanaPayTableTableManager(
      $_db,
      $_db.pedidosEmanaPay,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pedidosEmanaPayRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PedidosCompraTableFilterComposer
    extends Composer<_$AppDatabase, $PedidosCompraTable> {
  $$PedidosCompraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ModeloEmail, ModeloEmail, String> get modelo =>
      $composableBuilder(
        column: $table.modelo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consultoria => $composableBuilder(
    column: $table.consultoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get desconto => $composableBuilder(
    column: $table.desconto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashback => $composableBuilder(
    column: $table.cashback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frete => $composableBuilder(
    column: $table.frete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get impressaoDigital => $composableBuilder(
    column: $table.impressaoDigital,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StatusCompra, StatusCompra, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get avisos => $composableBuilder(
    column: $table.avisos,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itensCompraRefs(
    Expression<bool> Function($$ItensCompraTableFilterComposer f) f,
  ) {
    final $$ItensCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCompra,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCompraTableFilterComposer(
            $db: $db,
            $table: $db.itensCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> emailsBrutosRefs(
    Expression<bool> Function($$EmailsBrutosTableFilterComposer f) f,
  ) {
    final $$EmailsBrutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emailsBrutos,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmailsBrutosTableFilterComposer(
            $db: $db,
            $table: $db.emailsBrutos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pedidosEmanaPayRefs(
    Expression<bool> Function($$PedidosEmanaPayTableFilterComposer f) f,
  ) {
    final $$PedidosEmanaPayTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidosEmanaPay,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosEmanaPayTableFilterComposer(
            $db: $db,
            $table: $db.pedidosEmanaPay,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PedidosCompraTableOrderingComposer
    extends Composer<_$AppDatabase, $PedidosCompraTable> {
  $$PedidosCompraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consultoria => $composableBuilder(
    column: $table.consultoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get desconto => $composableBuilder(
    column: $table.desconto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashback => $composableBuilder(
    column: $table.cashback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frete => $composableBuilder(
    column: $table.frete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get impressaoDigital => $composableBuilder(
    column: $table.impressaoDigital,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avisos => $composableBuilder(
    column: $table.avisos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PedidosCompraTableAnnotationComposer
    extends Composer<_$AppDatabase, $PedidosCompraTable> {
  $$PedidosCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ModeloEmail, String> get modelo =>
      $composableBuilder(column: $table.modelo, builder: (column) => column);

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<int> get consultoria => $composableBuilder(
    column: $table.consultoria,
    builder: (column) => column,
  );

  GeneratedColumn<int> get desconto =>
      $composableBuilder(column: $table.desconto, builder: (column) => column);

  GeneratedColumn<int> get cashback =>
      $composableBuilder(column: $table.cashback, builder: (column) => column);

  GeneratedColumn<int> get frete =>
      $composableBuilder(column: $table.frete, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get impressaoDigital => $composableBuilder(
    column: $table.impressaoDigital,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StatusCompra, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get avisos =>
      $composableBuilder(column: $table.avisos, builder: (column) => column);

  Expression<T> itensCompraRefs<T extends Object>(
    Expression<T> Function($$ItensCompraTableAnnotationComposer a) f,
  ) {
    final $$ItensCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCompra,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.itensCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> emailsBrutosRefs<T extends Object>(
    Expression<T> Function($$EmailsBrutosTableAnnotationComposer a) f,
  ) {
    final $$EmailsBrutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emailsBrutos,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmailsBrutosTableAnnotationComposer(
            $db: $db,
            $table: $db.emailsBrutos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pedidosEmanaPayRefs<T extends Object>(
    Expression<T> Function($$PedidosEmanaPayTableAnnotationComposer a) f,
  ) {
    final $$PedidosEmanaPayTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidosEmanaPay,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosEmanaPayTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidosEmanaPay,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PedidosCompraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PedidosCompraTable,
          PedidoCompra,
          $$PedidosCompraTableFilterComposer,
          $$PedidosCompraTableOrderingComposer,
          $$PedidosCompraTableAnnotationComposer,
          $$PedidosCompraTableCreateCompanionBuilder,
          $$PedidosCompraTableUpdateCompanionBuilder,
          (PedidoCompra, $$PedidosCompraTableReferences),
          PedidoCompra,
          PrefetchHooks Function({
            bool itensCompraRefs,
            bool emailsBrutosRefs,
            bool pedidosEmanaPayRefs,
          })
        > {
  $$PedidosCompraTableTableManager(_$AppDatabase db, $PedidosCompraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PedidosCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PedidosCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PedidosCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<ModeloEmail> modelo = const Value.absent(),
                Value<int?> subtotal = const Value.absent(),
                Value<int?> consultoria = const Value.absent(),
                Value<int?> desconto = const Value.absent(),
                Value<int?> cashback = const Value.absent(),
                Value<int?> frete = const Value.absent(),
                Value<int?> total = const Value.absent(),
                Value<String?> formaPagamento = const Value.absent(),
                Value<String> impressaoDigital = const Value.absent(),
                Value<StatusCompra> status = const Value.absent(),
                Value<String> avisos = const Value.absent(),
              }) => PedidosCompraCompanion(
                id: id,
                data: data,
                modelo: modelo,
                subtotal: subtotal,
                consultoria: consultoria,
                desconto: desconto,
                cashback: cashback,
                frete: frete,
                total: total,
                formaPagamento: formaPagamento,
                impressaoDigital: impressaoDigital,
                status: status,
                avisos: avisos,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime data,
                required ModeloEmail modelo,
                Value<int?> subtotal = const Value.absent(),
                Value<int?> consultoria = const Value.absent(),
                Value<int?> desconto = const Value.absent(),
                Value<int?> cashback = const Value.absent(),
                Value<int?> frete = const Value.absent(),
                Value<int?> total = const Value.absent(),
                Value<String?> formaPagamento = const Value.absent(),
                required String impressaoDigital,
                required StatusCompra status,
                Value<String> avisos = const Value.absent(),
              }) => PedidosCompraCompanion.insert(
                id: id,
                data: data,
                modelo: modelo,
                subtotal: subtotal,
                consultoria: consultoria,
                desconto: desconto,
                cashback: cashback,
                frete: frete,
                total: total,
                formaPagamento: formaPagamento,
                impressaoDigital: impressaoDigital,
                status: status,
                avisos: avisos,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PedidosCompraTable, PedidoCompra>(table),
                  $$PedidosCompraTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                itensCompraRefs = false,
                emailsBrutosRefs = false,
                pedidosEmanaPayRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itensCompraRefs) db.itensCompra,
                    if (emailsBrutosRefs) db.emailsBrutos,
                    if (pedidosEmanaPayRefs) db.pedidosEmanaPay,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itensCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          PedidoCompra,
                          $PedidosCompraTable,
                          ItemCompra,
                          $ItensCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$PedidosCompraTableReferences
                              ._itensCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PedidosCompraTableReferences(
                                db,
                                table,
                                p0,
                              ).itensCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                      if (emailsBrutosRefs)
                        await $_getPrefetchedDataByColumns<
                          PedidoCompra,
                          $PedidosCompraTable,
                          EmailBruto,
                          $EmailsBrutosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PedidosCompraTableReferences
                              ._emailsBrutosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PedidosCompraTableReferences(
                                db,
                                table,
                                p0,
                              ).emailsBrutosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                      if (pedidosEmanaPayRefs)
                        await $_getPrefetchedDataByColumns<
                          PedidoCompra,
                          $PedidosCompraTable,
                          PedidoEmanaPay,
                          $PedidosEmanaPayTable
                        >(
                          currentTable: table,
                          referencedTable: $$PedidosCompraTableReferences
                              ._pedidosEmanaPayRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PedidosCompraTableReferences(
                                db,
                                table,
                                p0,
                              ).pedidosEmanaPayRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PedidosCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PedidosCompraTable,
      PedidoCompra,
      $$PedidosCompraTableFilterComposer,
      $$PedidosCompraTableOrderingComposer,
      $$PedidosCompraTableAnnotationComposer,
      $$PedidosCompraTableCreateCompanionBuilder,
      $$PedidosCompraTableUpdateCompanionBuilder,
      (PedidoCompra, $$PedidosCompraTableReferences),
      PedidoCompra,
      PrefetchHooks Function({
        bool itensCompraRefs,
        bool emailsBrutosRefs,
        bool pedidosEmanaPayRefs,
      })
    >;
typedef $$ItensCompraTableCreateCompanionBuilder =
    ItensCompraCompanion Function({
      Value<int> id,
      required int pedidoId,
      required int produtoId,
      Value<String?> marca,
      required int quantidade,
      required int precoDe,
      required int precoPor,
      required int valor,
    });
typedef $$ItensCompraTableUpdateCompanionBuilder =
    ItensCompraCompanion Function({
      Value<int> id,
      Value<int> pedidoId,
      Value<int> produtoId,
      Value<String?> marca,
      Value<int> quantidade,
      Value<int> precoDe,
      Value<int> precoPor,
      Value<int> valor,
    });

final class $$ItensCompraTableReferences
    extends BaseReferences<_$AppDatabase, $ItensCompraTable, ItemCompra> {
  $$ItensCompraTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PedidosCompraTable _pedidoIdTable(_$AppDatabase db) => db
      .pedidosCompra
      .createAlias('itens_compra__pedido_id__pedidos_compra__id');

  $$PedidosCompraTableProcessedTableManager get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id')!;

    final manager = $$PedidosCompraTableTableManager(
      $_db,
      $_db.pedidosCompra,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias('itens_compra__produto_id__produtos__id');

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensCompraTableFilterComposer
    extends Composer<_$AppDatabase, $ItensCompraTable> {
  $$ItensCompraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precoDe => $composableBuilder(
    column: $table.precoDe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precoPor => $composableBuilder(
    column: $table.precoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  $$PedidosCompraTableFilterComposer get pedidoId {
    final $$PedidosCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableFilterComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCompraTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensCompraTable> {
  $$ItensCompraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precoDe => $composableBuilder(
    column: $table.precoDe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precoPor => $composableBuilder(
    column: $table.precoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$PedidosCompraTableOrderingComposer get pedidoId {
    final $$PedidosCompraTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableOrderingComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCompraTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensCompraTable> {
  $$ItensCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get marca =>
      $composableBuilder(column: $table.marca, builder: (column) => column);

  GeneratedColumn<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precoDe =>
      $composableBuilder(column: $table.precoDe, builder: (column) => column);

  GeneratedColumn<int> get precoPor =>
      $composableBuilder(column: $table.precoPor, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$PedidosCompraTableAnnotationComposer get pedidoId {
    final $$PedidosCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCompraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensCompraTable,
          ItemCompra,
          $$ItensCompraTableFilterComposer,
          $$ItensCompraTableOrderingComposer,
          $$ItensCompraTableAnnotationComposer,
          $$ItensCompraTableCreateCompanionBuilder,
          $$ItensCompraTableUpdateCompanionBuilder,
          (ItemCompra, $$ItensCompraTableReferences),
          ItemCompra,
          PrefetchHooks Function({bool pedidoId, bool produtoId})
        > {
  $$ItensCompraTableTableManager(_$AppDatabase db, $ItensCompraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItensCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pedidoId = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<String?> marca = const Value.absent(),
                Value<int> quantidade = const Value.absent(),
                Value<int> precoDe = const Value.absent(),
                Value<int> precoPor = const Value.absent(),
                Value<int> valor = const Value.absent(),
              }) => ItensCompraCompanion(
                id: id,
                pedidoId: pedidoId,
                produtoId: produtoId,
                marca: marca,
                quantidade: quantidade,
                precoDe: precoDe,
                precoPor: precoPor,
                valor: valor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int pedidoId,
                required int produtoId,
                Value<String?> marca = const Value.absent(),
                required int quantidade,
                required int precoDe,
                required int precoPor,
                required int valor,
              }) => ItensCompraCompanion.insert(
                id: id,
                pedidoId: pedidoId,
                produtoId: produtoId,
                marca: marca,
                quantidade: quantidade,
                precoDe: precoDe,
                precoPor: precoPor,
                valor: valor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItensCompraTable, ItemCompra>(table),
                  $$ItensCompraTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pedidoId = false, produtoId = false}) {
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
                    if (pedidoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.pedidoId,
                                referencedTable: $$ItensCompraTableReferences
                                    ._pedidoIdTable(db),
                                referencedColumn: $$ItensCompraTableReferences
                                    ._pedidoIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (produtoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produtoId,
                                referencedTable: $$ItensCompraTableReferences
                                    ._produtoIdTable(db),
                                referencedColumn: $$ItensCompraTableReferences
                                    ._produtoIdTable(db)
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

typedef $$ItensCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensCompraTable,
      ItemCompra,
      $$ItensCompraTableFilterComposer,
      $$ItensCompraTableOrderingComposer,
      $$ItensCompraTableAnnotationComposer,
      $$ItensCompraTableCreateCompanionBuilder,
      $$ItensCompraTableUpdateCompanionBuilder,
      (ItemCompra, $$ItensCompraTableReferences),
      ItemCompra,
      PrefetchHooks Function({bool pedidoId, bool produtoId})
    >;
typedef $$EmailsBrutosTableCreateCompanionBuilder =
    EmailsBrutosCompanion Function({
      Value<int> id,
      required int contaId,
      required String messageId,
      Value<int?> uid,
      required DateTime data,
      required String assunto,
      required Uint8List conteudoGzip,
      required int versaoParser,
      required StatusEmail status,
      Value<String?> erro,
      Value<int?> pedidoId,
    });
typedef $$EmailsBrutosTableUpdateCompanionBuilder =
    EmailsBrutosCompanion Function({
      Value<int> id,
      Value<int> contaId,
      Value<String> messageId,
      Value<int?> uid,
      Value<DateTime> data,
      Value<String> assunto,
      Value<Uint8List> conteudoGzip,
      Value<int> versaoParser,
      Value<StatusEmail> status,
      Value<String?> erro,
      Value<int?> pedidoId,
    });

final class $$EmailsBrutosTableReferences
    extends BaseReferences<_$AppDatabase, $EmailsBrutosTable, EmailBruto> {
  $$EmailsBrutosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContasEmailTable _contaIdTable(_$AppDatabase db) =>
      db.contasEmail.createAlias('emails_brutos__conta_id__contas_email__id');

  $$ContasEmailTableProcessedTableManager get contaId {
    final $_column = $_itemColumn<int>('conta_id')!;

    final manager = $$ContasEmailTableTableManager(
      $_db,
      $_db.contasEmail,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PedidosCompraTable _pedidoIdTable(_$AppDatabase db) => db
      .pedidosCompra
      .createAlias('emails_brutos__pedido_id__pedidos_compra__id');

  $$PedidosCompraTableProcessedTableManager? get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id');
    if ($_column == null) return null;
    final manager = $$PedidosCompraTableTableManager(
      $_db,
      $_db.pedidosCompra,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EmailsBrutosTableFilterComposer
    extends Composer<_$AppDatabase, $EmailsBrutosTable> {
  $$EmailsBrutosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assunto => $composableBuilder(
    column: $table.assunto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get conteudoGzip => $composableBuilder(
    column: $table.conteudoGzip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versaoParser => $composableBuilder(
    column: $table.versaoParser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StatusEmail, StatusEmail, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get erro => $composableBuilder(
    column: $table.erro,
    builder: (column) => ColumnFilters(column),
  );

  $$ContasEmailTableFilterComposer get contaId {
    final $$ContasEmailTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasEmail,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasEmailTableFilterComposer(
            $db: $db,
            $table: $db.contasEmail,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosCompraTableFilterComposer get pedidoId {
    final $$PedidosCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableFilterComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmailsBrutosTableOrderingComposer
    extends Composer<_$AppDatabase, $EmailsBrutosTable> {
  $$EmailsBrutosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assunto => $composableBuilder(
    column: $table.assunto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get conteudoGzip => $composableBuilder(
    column: $table.conteudoGzip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versaoParser => $composableBuilder(
    column: $table.versaoParser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get erro => $composableBuilder(
    column: $table.erro,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContasEmailTableOrderingComposer get contaId {
    final $$ContasEmailTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasEmail,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasEmailTableOrderingComposer(
            $db: $db,
            $table: $db.contasEmail,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosCompraTableOrderingComposer get pedidoId {
    final $$PedidosCompraTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableOrderingComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmailsBrutosTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmailsBrutosTable> {
  $$EmailsBrutosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<String> get assunto =>
      $composableBuilder(column: $table.assunto, builder: (column) => column);

  GeneratedColumn<Uint8List> get conteudoGzip => $composableBuilder(
    column: $table.conteudoGzip,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versaoParser => $composableBuilder(
    column: $table.versaoParser,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StatusEmail, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get erro =>
      $composableBuilder(column: $table.erro, builder: (column) => column);

  $$ContasEmailTableAnnotationComposer get contaId {
    final $$ContasEmailTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contaId,
      referencedTable: $db.contasEmail,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContasEmailTableAnnotationComposer(
            $db: $db,
            $table: $db.contasEmail,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosCompraTableAnnotationComposer get pedidoId {
    final $$PedidosCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmailsBrutosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmailsBrutosTable,
          EmailBruto,
          $$EmailsBrutosTableFilterComposer,
          $$EmailsBrutosTableOrderingComposer,
          $$EmailsBrutosTableAnnotationComposer,
          $$EmailsBrutosTableCreateCompanionBuilder,
          $$EmailsBrutosTableUpdateCompanionBuilder,
          (EmailBruto, $$EmailsBrutosTableReferences),
          EmailBruto,
          PrefetchHooks Function({bool contaId, bool pedidoId})
        > {
  $$EmailsBrutosTableTableManager(_$AppDatabase db, $EmailsBrutosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmailsBrutosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmailsBrutosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmailsBrutosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> contaId = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int?> uid = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<String> assunto = const Value.absent(),
                Value<Uint8List> conteudoGzip = const Value.absent(),
                Value<int> versaoParser = const Value.absent(),
                Value<StatusEmail> status = const Value.absent(),
                Value<String?> erro = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
              }) => EmailsBrutosCompanion(
                id: id,
                contaId: contaId,
                messageId: messageId,
                uid: uid,
                data: data,
                assunto: assunto,
                conteudoGzip: conteudoGzip,
                versaoParser: versaoParser,
                status: status,
                erro: erro,
                pedidoId: pedidoId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int contaId,
                required String messageId,
                Value<int?> uid = const Value.absent(),
                required DateTime data,
                required String assunto,
                required Uint8List conteudoGzip,
                required int versaoParser,
                required StatusEmail status,
                Value<String?> erro = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
              }) => EmailsBrutosCompanion.insert(
                id: id,
                contaId: contaId,
                messageId: messageId,
                uid: uid,
                data: data,
                assunto: assunto,
                conteudoGzip: conteudoGzip,
                versaoParser: versaoParser,
                status: status,
                erro: erro,
                pedidoId: pedidoId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmailsBrutosTable, EmailBruto>(table),
                  $$EmailsBrutosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contaId = false, pedidoId = false}) {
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
                    if (contaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contaId,
                                referencedTable: $$EmailsBrutosTableReferences
                                    ._contaIdTable(db),
                                referencedColumn: $$EmailsBrutosTableReferences
                                    ._contaIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (pedidoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.pedidoId,
                                referencedTable: $$EmailsBrutosTableReferences
                                    ._pedidoIdTable(db),
                                referencedColumn: $$EmailsBrutosTableReferences
                                    ._pedidoIdTable(db)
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

typedef $$EmailsBrutosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmailsBrutosTable,
      EmailBruto,
      $$EmailsBrutosTableFilterComposer,
      $$EmailsBrutosTableOrderingComposer,
      $$EmailsBrutosTableAnnotationComposer,
      $$EmailsBrutosTableCreateCompanionBuilder,
      $$EmailsBrutosTableUpdateCompanionBuilder,
      (EmailBruto, $$EmailsBrutosTableReferences),
      EmailBruto,
      PrefetchHooks Function({bool contaId, bool pedidoId})
    >;
typedef $$ClientesTableCreateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      required String nome,
      Value<String?> telefone,
      Value<DateTime> criadoEm,
    });
typedef $$ClientesTableUpdateCompanionBuilder =
    ClientesCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String?> telefone,
      Value<DateTime> criadoEm,
    });

final class $$ClientesTableReferences
    extends BaseReferences<_$AppDatabase, $ClientesTable, Cliente> {
  $$ClientesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VendasTable, List<Venda>> _vendasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.vendas,
    aliasName: 'clientes__id__vendas__cliente_id',
  );

  $$VendasTableProcessedTableManager get vendasRefs {
    final manager = $$VendasTableTableManager(
      $_db,
      $_db.vendas,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_vendasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientesTableFilterComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> vendasRefs(
    Expression<bool> Function($$VendasTableFilterComposer f) f,
  ) {
    final $$VendasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableFilterComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  Expression<T> vendasRefs<T extends Object>(
    Expression<T> Function($$VendasTableAnnotationComposer a) f,
  ) {
    final $$VendasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableAnnotationComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientesTable,
          Cliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (Cliente, $$ClientesTableReferences),
          Cliente,
          PrefetchHooks Function({bool vendasRefs})
        > {
  $$ClientesTableTableManager(_$AppDatabase db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> telefone = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                nome: nome,
                telefone: telefone,
                criadoEm: criadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> telefone = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
              }) => ClientesCompanion.insert(
                id: id,
                nome: nome,
                telefone: telefone,
                criadoEm: criadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientesTable, Cliente>(table),
                  $$ClientesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vendasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (vendasRefs) db.vendas],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (vendasRefs)
                    await $_getPrefetchedDataByColumns<
                      Cliente,
                      $ClientesTable,
                      Venda,
                      $VendasTable
                    >(
                      currentTable: table,
                      referencedTable: $$ClientesTableReferences
                          ._vendasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ClientesTableReferences(db, table, p0).vendasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'cliente_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientesTable,
      Cliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (Cliente, $$ClientesTableReferences),
      Cliente,
      PrefetchHooks Function({bool vendasRefs})
    >;
typedef $$VendasTableCreateCompanionBuilder =
    VendasCompanion Function({
      Value<int> id,
      Value<int?> clienteId,
      required DateTime data,
      required int total,
      Value<String?> observacao,
    });
typedef $$VendasTableUpdateCompanionBuilder =
    VendasCompanion Function({
      Value<int> id,
      Value<int?> clienteId,
      Value<DateTime> data,
      Value<int> total,
      Value<String?> observacao,
    });

final class $$VendasTableReferences
    extends BaseReferences<_$AppDatabase, $VendasTable, Venda> {
  $$VendasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$AppDatabase db) =>
      db.clientes.createAlias('vendas__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager? get clienteId {
    final $_column = $_itemColumn<int>('cliente_id');
    if ($_column == null) return null;
    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItensVendaTable, List<ItemVenda>>
  _itensVendaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensVenda,
    aliasName: 'vendas__id__itens_venda__venda_id',
  );

  $$ItensVendaTableProcessedTableManager get itensVendaRefs {
    final manager = $$ItensVendaTableTableManager(
      $_db,
      $_db.itensVenda,
    ).filter((f) => f.vendaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensVendaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagamentosTable, List<Pagamento>>
  _pagamentosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagamentos,
    aliasName: 'vendas__id__pagamentos__venda_id',
  );

  $$PagamentosTableProcessedTableManager get pagamentosRefs {
    final manager = $$PagamentosTableTableManager(
      $_db,
      $_db.pagamentos,
    ).filter((f) => f.vendaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VendasTableFilterComposer
    extends Composer<_$AppDatabase, $VendasTable> {
  $$VendasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itensVendaRefs(
    Expression<bool> Function($$ItensVendaTableFilterComposer f) f,
  ) {
    final $$ItensVendaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensVenda,
      getReferencedColumn: (t) => t.vendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensVendaTableFilterComposer(
            $db: $db,
            $table: $db.itensVenda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagamentosRefs(
    Expression<bool> Function($$PagamentosTableFilterComposer f) f,
  ) {
    final $$PagamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentos,
      getReferencedColumn: (t) => t.vendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosTableFilterComposer(
            $db: $db,
            $table: $db.pagamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VendasTableOrderingComposer
    extends Composer<_$AppDatabase, $VendasTable> {
  $$VendasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VendasTableAnnotationComposer
    extends Composer<_$AppDatabase, $VendasTable> {
  $$VendasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itensVendaRefs<T extends Object>(
    Expression<T> Function($$ItensVendaTableAnnotationComposer a) f,
  ) {
    final $$ItensVendaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensVenda,
      getReferencedColumn: (t) => t.vendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensVendaTableAnnotationComposer(
            $db: $db,
            $table: $db.itensVenda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagamentosRefs<T extends Object>(
    Expression<T> Function($$PagamentosTableAnnotationComposer a) f,
  ) {
    final $$PagamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagamentos,
      getReferencedColumn: (t) => t.vendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.pagamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VendasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VendasTable,
          Venda,
          $$VendasTableFilterComposer,
          $$VendasTableOrderingComposer,
          $$VendasTableAnnotationComposer,
          $$VendasTableCreateCompanionBuilder,
          $$VendasTableUpdateCompanionBuilder,
          (Venda, $$VendasTableReferences),
          Venda,
          PrefetchHooks Function({
            bool clienteId,
            bool itensVendaRefs,
            bool pagamentosRefs,
          })
        > {
  $$VendasTableTableManager(_$AppDatabase db, $VendasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VendasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VendasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VendasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> clienteId = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
              }) => VendasCompanion(
                id: id,
                clienteId: clienteId,
                data: data,
                total: total,
                observacao: observacao,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> clienteId = const Value.absent(),
                required DateTime data,
                required int total,
                Value<String?> observacao = const Value.absent(),
              }) => VendasCompanion.insert(
                id: id,
                clienteId: clienteId,
                data: data,
                total: total,
                observacao: observacao,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VendasTable, Venda>(table),
                  $$VendasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clienteId = false,
                itensVendaRefs = false,
                pagamentosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itensVendaRefs) db.itensVenda,
                    if (pagamentosRefs) db.pagamentos,
                  ],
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
                        if (clienteId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.clienteId,
                                    referencedTable: $$VendasTableReferences
                                        ._clienteIdTable(db),
                                    referencedColumn: $$VendasTableReferences
                                        ._clienteIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itensVendaRefs)
                        await $_getPrefetchedDataByColumns<
                          Venda,
                          $VendasTable,
                          ItemVenda,
                          $ItensVendaTable
                        >(
                          currentTable: table,
                          referencedTable: $$VendasTableReferences
                              ._itensVendaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VendasTableReferences(
                                db,
                                table,
                                p0,
                              ).itensVendaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'venda_id',
                          typedResults: items,
                        ),
                      if (pagamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Venda,
                          $VendasTable,
                          Pagamento,
                          $PagamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$VendasTableReferences
                              ._pagamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VendasTableReferences(
                                db,
                                table,
                                p0,
                              ).pagamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'venda_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VendasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VendasTable,
      Venda,
      $$VendasTableFilterComposer,
      $$VendasTableOrderingComposer,
      $$VendasTableAnnotationComposer,
      $$VendasTableCreateCompanionBuilder,
      $$VendasTableUpdateCompanionBuilder,
      (Venda, $$VendasTableReferences),
      Venda,
      PrefetchHooks Function({
        bool clienteId,
        bool itensVendaRefs,
        bool pagamentosRefs,
      })
    >;
typedef $$ItensVendaTableCreateCompanionBuilder =
    ItensVendaCompanion Function({
      Value<int> id,
      required int vendaId,
      Value<int?> produtoId,
      required String descricao,
      required int quantidade,
      required int precoUnitario,
    });
typedef $$ItensVendaTableUpdateCompanionBuilder =
    ItensVendaCompanion Function({
      Value<int> id,
      Value<int> vendaId,
      Value<int?> produtoId,
      Value<String> descricao,
      Value<int> quantidade,
      Value<int> precoUnitario,
    });

final class $$ItensVendaTableReferences
    extends BaseReferences<_$AppDatabase, $ItensVendaTable, ItemVenda> {
  $$ItensVendaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VendasTable _vendaIdTable(_$AppDatabase db) =>
      db.vendas.createAlias('itens_venda__venda_id__vendas__id');

  $$VendasTableProcessedTableManager get vendaId {
    final $_column = $_itemColumn<int>('venda_id')!;

    final manager = $$VendasTableTableManager(
      $_db,
      $_db.vendas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias('itens_venda__produto_id__produtos__id');

  $$ProdutosTableProcessedTableManager? get produtoId {
    final $_column = $_itemColumn<int>('produto_id');
    if ($_column == null) return null;
    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensVendaTableFilterComposer
    extends Composer<_$AppDatabase, $ItensVendaTable> {
  $$ItensVendaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  $$VendasTableFilterComposer get vendaId {
    final $$VendasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableFilterComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensVendaTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensVendaTable> {
  $$ItensVendaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  $$VendasTableOrderingComposer get vendaId {
    final $$VendasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableOrderingComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensVendaTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensVendaTable> {
  $$ItensVendaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => column,
  );

  $$VendasTableAnnotationComposer get vendaId {
    final $$VendasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableAnnotationComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensVendaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensVendaTable,
          ItemVenda,
          $$ItensVendaTableFilterComposer,
          $$ItensVendaTableOrderingComposer,
          $$ItensVendaTableAnnotationComposer,
          $$ItensVendaTableCreateCompanionBuilder,
          $$ItensVendaTableUpdateCompanionBuilder,
          (ItemVenda, $$ItensVendaTableReferences),
          ItemVenda,
          PrefetchHooks Function({bool vendaId, bool produtoId})
        > {
  $$ItensVendaTableTableManager(_$AppDatabase db, $ItensVendaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensVendaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensVendaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItensVendaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vendaId = const Value.absent(),
                Value<int?> produtoId = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int> quantidade = const Value.absent(),
                Value<int> precoUnitario = const Value.absent(),
              }) => ItensVendaCompanion(
                id: id,
                vendaId: vendaId,
                produtoId: produtoId,
                descricao: descricao,
                quantidade: quantidade,
                precoUnitario: precoUnitario,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vendaId,
                Value<int?> produtoId = const Value.absent(),
                required String descricao,
                required int quantidade,
                required int precoUnitario,
              }) => ItensVendaCompanion.insert(
                id: id,
                vendaId: vendaId,
                produtoId: produtoId,
                descricao: descricao,
                quantidade: quantidade,
                precoUnitario: precoUnitario,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItensVendaTable, ItemVenda>(table),
                  $$ItensVendaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vendaId = false, produtoId = false}) {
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
                    if (vendaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vendaId,
                                referencedTable: $$ItensVendaTableReferences
                                    ._vendaIdTable(db),
                                referencedColumn: $$ItensVendaTableReferences
                                    ._vendaIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (produtoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produtoId,
                                referencedTable: $$ItensVendaTableReferences
                                    ._produtoIdTable(db),
                                referencedColumn: $$ItensVendaTableReferences
                                    ._produtoIdTable(db)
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

typedef $$ItensVendaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensVendaTable,
      ItemVenda,
      $$ItensVendaTableFilterComposer,
      $$ItensVendaTableOrderingComposer,
      $$ItensVendaTableAnnotationComposer,
      $$ItensVendaTableCreateCompanionBuilder,
      $$ItensVendaTableUpdateCompanionBuilder,
      (ItemVenda, $$ItensVendaTableReferences),
      ItemVenda,
      PrefetchHooks Function({bool vendaId, bool produtoId})
    >;
typedef $$PagamentosTableCreateCompanionBuilder =
    PagamentosCompanion Function({
      Value<int> id,
      required int vendaId,
      required DateTime data,
      required int valor,
      Value<String?> forma,
    });
typedef $$PagamentosTableUpdateCompanionBuilder =
    PagamentosCompanion Function({
      Value<int> id,
      Value<int> vendaId,
      Value<DateTime> data,
      Value<int> valor,
      Value<String?> forma,
    });

final class $$PagamentosTableReferences
    extends BaseReferences<_$AppDatabase, $PagamentosTable, Pagamento> {
  $$PagamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VendasTable _vendaIdTable(_$AppDatabase db) =>
      db.vendas.createAlias('pagamentos__venda_id__vendas__id');

  $$VendasTableProcessedTableManager get vendaId {
    final $_column = $_itemColumn<int>('venda_id')!;

    final manager = $$VendasTableTableManager(
      $_db,
      $_db.vendas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagamentosTableFilterComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forma => $composableBuilder(
    column: $table.forma,
    builder: (column) => ColumnFilters(column),
  );

  $$VendasTableFilterComposer get vendaId {
    final $$VendasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableFilterComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableOrderingComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forma => $composableBuilder(
    column: $table.forma,
    builder: (column) => ColumnOrderings(column),
  );

  $$VendasTableOrderingComposer get vendaId {
    final $$VendasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableOrderingComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagamentosTable> {
  $$PagamentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<String> get forma =>
      $composableBuilder(column: $table.forma, builder: (column) => column);

  $$VendasTableAnnotationComposer get vendaId {
    final $$VendasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vendaId,
      referencedTable: $db.vendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VendasTableAnnotationComposer(
            $db: $db,
            $table: $db.vendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagamentosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagamentosTable,
          Pagamento,
          $$PagamentosTableFilterComposer,
          $$PagamentosTableOrderingComposer,
          $$PagamentosTableAnnotationComposer,
          $$PagamentosTableCreateCompanionBuilder,
          $$PagamentosTableUpdateCompanionBuilder,
          (Pagamento, $$PagamentosTableReferences),
          Pagamento,
          PrefetchHooks Function({bool vendaId})
        > {
  $$PagamentosTableTableManager(_$AppDatabase db, $PagamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagamentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vendaId = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<String?> forma = const Value.absent(),
              }) => PagamentosCompanion(
                id: id,
                vendaId: vendaId,
                data: data,
                valor: valor,
                forma: forma,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vendaId,
                required DateTime data,
                required int valor,
                Value<String?> forma = const Value.absent(),
              }) => PagamentosCompanion.insert(
                id: id,
                vendaId: vendaId,
                data: data,
                valor: valor,
                forma: forma,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagamentosTable, Pagamento>(table),
                  $$PagamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vendaId = false}) {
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
                    if (vendaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vendaId,
                                referencedTable: $$PagamentosTableReferences
                                    ._vendaIdTable(db),
                                referencedColumn: $$PagamentosTableReferences
                                    ._vendaIdTable(db)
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

typedef $$PagamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagamentosTable,
      Pagamento,
      $$PagamentosTableFilterComposer,
      $$PagamentosTableOrderingComposer,
      $$PagamentosTableAnnotationComposer,
      $$PagamentosTableCreateCompanionBuilder,
      $$PagamentosTableUpdateCompanionBuilder,
      (Pagamento, $$PagamentosTableReferences),
      Pagamento,
      PrefetchHooks Function({bool vendaId})
    >;
typedef $$PedidosEmanaPayTableCreateCompanionBuilder =
    PedidosEmanaPayCompanion Function({
      Value<int> id,
      required String numero,
      required DateTime data,
      required int valor,
      required int lucro,
      required StatusEmanaPay status,
      Value<String?> formaPagamento,
      Value<int?> parcelas,
      Value<int?> pedidoId,
    });
typedef $$PedidosEmanaPayTableUpdateCompanionBuilder =
    PedidosEmanaPayCompanion Function({
      Value<int> id,
      Value<String> numero,
      Value<DateTime> data,
      Value<int> valor,
      Value<int> lucro,
      Value<StatusEmanaPay> status,
      Value<String?> formaPagamento,
      Value<int?> parcelas,
      Value<int?> pedidoId,
    });

final class $$PedidosEmanaPayTableReferences
    extends
        BaseReferences<_$AppDatabase, $PedidosEmanaPayTable, PedidoEmanaPay> {
  $$PedidosEmanaPayTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PedidosCompraTable _pedidoIdTable(_$AppDatabase db) => db
      .pedidosCompra
      .createAlias('pedidos_emana_pay__pedido_id__pedidos_compra__id');

  $$PedidosCompraTableProcessedTableManager? get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id');
    if ($_column == null) return null;
    final manager = $$PedidosCompraTableTableManager(
      $_db,
      $_db.pedidosCompra,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PedidosEmanaPayTableFilterComposer
    extends Composer<_$AppDatabase, $PedidosEmanaPayTable> {
  $$PedidosEmanaPayTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lucro => $composableBuilder(
    column: $table.lucro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StatusEmanaPay, StatusEmanaPay, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parcelas => $composableBuilder(
    column: $table.parcelas,
    builder: (column) => ColumnFilters(column),
  );

  $$PedidosCompraTableFilterComposer get pedidoId {
    final $$PedidosCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableFilterComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PedidosEmanaPayTableOrderingComposer
    extends Composer<_$AppDatabase, $PedidosEmanaPayTable> {
  $$PedidosEmanaPayTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lucro => $composableBuilder(
    column: $table.lucro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parcelas => $composableBuilder(
    column: $table.parcelas,
    builder: (column) => ColumnOrderings(column),
  );

  $$PedidosCompraTableOrderingComposer get pedidoId {
    final $$PedidosCompraTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableOrderingComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PedidosEmanaPayTableAnnotationComposer
    extends Composer<_$AppDatabase, $PedidosEmanaPayTable> {
  $$PedidosEmanaPayTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<int> get lucro =>
      $composableBuilder(column: $table.lucro, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StatusEmanaPay, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get formaPagamento => $composableBuilder(
    column: $table.formaPagamento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parcelas =>
      $composableBuilder(column: $table.parcelas, builder: (column) => column);

  $$PedidosCompraTableAnnotationComposer get pedidoId {
    final $$PedidosCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidosCompra,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PedidosEmanaPayTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PedidosEmanaPayTable,
          PedidoEmanaPay,
          $$PedidosEmanaPayTableFilterComposer,
          $$PedidosEmanaPayTableOrderingComposer,
          $$PedidosEmanaPayTableAnnotationComposer,
          $$PedidosEmanaPayTableCreateCompanionBuilder,
          $$PedidosEmanaPayTableUpdateCompanionBuilder,
          (PedidoEmanaPay, $$PedidosEmanaPayTableReferences),
          PedidoEmanaPay,
          PrefetchHooks Function({bool pedidoId})
        > {
  $$PedidosEmanaPayTableTableManager(
    _$AppDatabase db,
    $PedidosEmanaPayTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PedidosEmanaPayTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PedidosEmanaPayTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PedidosEmanaPayTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> numero = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<int> lucro = const Value.absent(),
                Value<StatusEmanaPay> status = const Value.absent(),
                Value<String?> formaPagamento = const Value.absent(),
                Value<int?> parcelas = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
              }) => PedidosEmanaPayCompanion(
                id: id,
                numero: numero,
                data: data,
                valor: valor,
                lucro: lucro,
                status: status,
                formaPagamento: formaPagamento,
                parcelas: parcelas,
                pedidoId: pedidoId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String numero,
                required DateTime data,
                required int valor,
                required int lucro,
                required StatusEmanaPay status,
                Value<String?> formaPagamento = const Value.absent(),
                Value<int?> parcelas = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
              }) => PedidosEmanaPayCompanion.insert(
                id: id,
                numero: numero,
                data: data,
                valor: valor,
                lucro: lucro,
                status: status,
                formaPagamento: formaPagamento,
                parcelas: parcelas,
                pedidoId: pedidoId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PedidosEmanaPayTable, PedidoEmanaPay>(table),
                  $$PedidosEmanaPayTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pedidoId = false}) {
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
                    if (pedidoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.pedidoId,
                                referencedTable:
                                    $$PedidosEmanaPayTableReferences
                                        ._pedidoIdTable(db),
                                referencedColumn:
                                    $$PedidosEmanaPayTableReferences
                                        ._pedidoIdTable(db)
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

typedef $$PedidosEmanaPayTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PedidosEmanaPayTable,
      PedidoEmanaPay,
      $$PedidosEmanaPayTableFilterComposer,
      $$PedidosEmanaPayTableOrderingComposer,
      $$PedidosEmanaPayTableAnnotationComposer,
      $$PedidosEmanaPayTableCreateCompanionBuilder,
      $$PedidosEmanaPayTableUpdateCompanionBuilder,
      (PedidoEmanaPay, $$PedidosEmanaPayTableReferences),
      PedidoEmanaPay,
      PrefetchHooks Function({bool pedidoId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$ProdutosTableTableManager get produtos =>
      $$ProdutosTableTableManager(_db, _db.produtos);
  $$ContasEmailTableTableManager get contasEmail =>
      $$ContasEmailTableTableManager(_db, _db.contasEmail);
  $$PedidosCompraTableTableManager get pedidosCompra =>
      $$PedidosCompraTableTableManager(_db, _db.pedidosCompra);
  $$ItensCompraTableTableManager get itensCompra =>
      $$ItensCompraTableTableManager(_db, _db.itensCompra);
  $$EmailsBrutosTableTableManager get emailsBrutos =>
      $$EmailsBrutosTableTableManager(_db, _db.emailsBrutos);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$VendasTableTableManager get vendas =>
      $$VendasTableTableManager(_db, _db.vendas);
  $$ItensVendaTableTableManager get itensVenda =>
      $$ItensVendaTableTableManager(_db, _db.itensVenda);
  $$PagamentosTableTableManager get pagamentos =>
      $$PagamentosTableTableManager(_db, _db.pagamentos);
  $$PedidosEmanaPayTableTableManager get pedidosEmanaPay =>
      $$PedidosEmanaPayTableTableManager(_db, _db.pedidosEmanaPay);
}
