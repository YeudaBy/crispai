//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/visibility.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recipe_visibility_in.g.dart';

/// RecipeVisibilityIn
///
/// Properties:
/// * [visibility] 
@BuiltValue()
abstract class RecipeVisibilityIn implements Built<RecipeVisibilityIn, RecipeVisibilityInBuilder> {
  @BuiltValueField(wireName: r'visibility')
  Visibility get visibility;
  // enum visibilityEnum {  public,  unlisted,  private,  };

  RecipeVisibilityIn._();

  factory RecipeVisibilityIn([void updates(RecipeVisibilityInBuilder b)]) = _$RecipeVisibilityIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecipeVisibilityInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecipeVisibilityIn> get serializer => _$RecipeVisibilityInSerializer();
}

class _$RecipeVisibilityInSerializer implements PrimitiveSerializer<RecipeVisibilityIn> {
  @override
  final Iterable<Type> types = const [RecipeVisibilityIn, _$RecipeVisibilityIn];

  @override
  final String wireName = r'RecipeVisibilityIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecipeVisibilityIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'visibility';
    yield serializers.serialize(
      object.visibility,
      specifiedType: const FullType(Visibility),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecipeVisibilityIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecipeVisibilityInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Visibility),
          ) as Visibility;
          result.visibility = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecipeVisibilityIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecipeVisibilityInBuilder();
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

