//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/suggestion_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_ingredient_suggestion.g.dart';

/// An ingredient an author added, for the staff review queue.
///
/// Properties:
/// * [id] 
/// * [slug] 
/// * [names] 
/// * [category] 
/// * [status] 
/// * [createdAt] 
/// * [createdBy] 
/// * [lines] - Recipe lines linked to it.
/// * [similar] - Catalog ingredients with a close name.
@BuiltValue()
abstract class AdminIngredientSuggestion implements Built<AdminIngredientSuggestion, AdminIngredientSuggestionBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'slug')
  String get slug;

  @BuiltValueField(wireName: r'names')
  BuiltMap<String, String> get names;

  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'status')
  SuggestionStatus get status;
  // enum statusEnum {  pending,  active,  rejected,  };

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'created_by')
  UserSummary? get createdBy;

  /// Recipe lines linked to it.
  @BuiltValueField(wireName: r'lines')
  int get lines;

  /// Catalog ingredients with a close name.
  @BuiltValueField(wireName: r'similar')
  BuiltList<IngredientRef> get similar;

  AdminIngredientSuggestion._();

  factory AdminIngredientSuggestion([void updates(AdminIngredientSuggestionBuilder b)]) = _$AdminIngredientSuggestion;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminIngredientSuggestionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminIngredientSuggestion> get serializer => _$AdminIngredientSuggestionSerializer();
}

class _$AdminIngredientSuggestionSerializer implements PrimitiveSerializer<AdminIngredientSuggestion> {
  @override
  final Iterable<Type> types = const [AdminIngredientSuggestion, _$AdminIngredientSuggestion];

  @override
  final String wireName = r'AdminIngredientSuggestion';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminIngredientSuggestion object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'slug';
    yield serializers.serialize(
      object.slug,
      specifiedType: const FullType(String),
    );
    yield r'names';
    yield serializers.serialize(
      object.names,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
    );
    yield r'category';
    yield object.category == null ? null : serializers.serialize(
      object.category,
      specifiedType: const FullType.nullable(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SuggestionStatus),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'created_by';
    yield object.createdBy == null ? null : serializers.serialize(
      object.createdBy,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'lines';
    yield serializers.serialize(
      object.lines,
      specifiedType: const FullType(int),
    );
    yield r'similar';
    yield serializers.serialize(
      object.similar,
      specifiedType: const FullType(BuiltList, [FullType(IngredientRef)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminIngredientSuggestion object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminIngredientSuggestionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'slug':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.slug = valueDes;
          break;
        case r'names':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.names.replace(valueDes);
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SuggestionStatus),
          ) as SuggestionStatus;
          result.status = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'created_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.createdBy.replace(valueDes);
          break;
        case r'lines':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.lines = valueDes;
          break;
        case r'similar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IngredientRef)]),
          ) as BuiltList<IngredientRef>;
          result.similar.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminIngredientSuggestion deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminIngredientSuggestionBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

