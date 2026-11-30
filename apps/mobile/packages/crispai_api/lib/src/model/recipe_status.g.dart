// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecipeStatus _$draft = const RecipeStatus._('draft');
const RecipeStatus _$published = const RecipeStatus._('published');
const RecipeStatus _$archived = const RecipeStatus._('archived');

RecipeStatus _$valueOf(String name) {
  switch (name) {
    case 'draft':
      return _$draft;
    case 'published':
      return _$published;
    case 'archived':
      return _$archived;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecipeStatus> _$values =
    BuiltSet<RecipeStatus>(const <RecipeStatus>[
  _$draft,
  _$published,
  _$archived,
]);

class _$RecipeStatusMeta {
  const _$RecipeStatusMeta();
  RecipeStatus get draft => _$draft;
  RecipeStatus get published => _$published;
  RecipeStatus get archived => _$archived;
  RecipeStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<RecipeStatus> get values => _$values;
}

abstract class _$RecipeStatusMixin {
  // ignore: non_constant_identifier_names
  _$RecipeStatusMeta get RecipeStatus => const _$RecipeStatusMeta();
}

Serializer<RecipeStatus> _$recipeStatusSerializer = _$RecipeStatusSerializer();

class _$RecipeStatusSerializer implements PrimitiveSerializer<RecipeStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'draft': 'draft',
    'published': 'published',
    'archived': 'archived',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'draft': 'draft',
    'published': 'published',
    'archived': 'archived',
  };

  @override
  final Iterable<Type> types = const <Type>[RecipeStatus];
  @override
  final String wireName = 'RecipeStatus';

  @override
  Object serialize(Serializers serializers, RecipeStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecipeStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecipeStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
