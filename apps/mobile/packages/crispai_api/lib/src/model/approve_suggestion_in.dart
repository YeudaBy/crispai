//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'approve_suggestion_in.g.dart';

/// Staff may fix the names and category while approving.
///
/// Properties:
/// * [nameHe] 
/// * [nameEn] 
/// * [category] 
/// * [parentId] 
@BuiltValue()
abstract class ApproveSuggestionIn implements Built<ApproveSuggestionIn, ApproveSuggestionInBuilder> {
  @BuiltValueField(wireName: r'name_he')
  String? get nameHe;

  @BuiltValueField(wireName: r'name_en')
  String? get nameEn;

  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'parent_id')
  String? get parentId;

  ApproveSuggestionIn._();

  factory ApproveSuggestionIn([void updates(ApproveSuggestionInBuilder b)]) = _$ApproveSuggestionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ApproveSuggestionInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ApproveSuggestionIn> get serializer => _$ApproveSuggestionInSerializer();
}

class _$ApproveSuggestionInSerializer implements PrimitiveSerializer<ApproveSuggestionIn> {
  @override
  final Iterable<Type> types = const [ApproveSuggestionIn, _$ApproveSuggestionIn];

  @override
  final String wireName = r'ApproveSuggestionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ApproveSuggestionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.nameHe != null) {
      yield r'name_he';
      yield serializers.serialize(
        object.nameHe,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.nameEn != null) {
      yield r'name_en';
      yield serializers.serialize(
        object.nameEn,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.parentId != null) {
      yield r'parent_id';
      yield serializers.serialize(
        object.parentId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ApproveSuggestionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ApproveSuggestionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name_he':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nameHe = valueDes;
          break;
        case r'name_en':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nameEn = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'parent_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ApproveSuggestionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ApproveSuggestionInBuilder();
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

