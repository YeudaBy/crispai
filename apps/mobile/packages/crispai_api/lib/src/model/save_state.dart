//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'save_state.g.dart';

/// SaveState
///
/// Properties:
/// * [saved] 
/// * [saveCount] 
@BuiltValue()
abstract class SaveState implements Built<SaveState, SaveStateBuilder> {
  @BuiltValueField(wireName: r'saved')
  bool get saved;

  @BuiltValueField(wireName: r'save_count')
  int get saveCount;

  SaveState._();

  factory SaveState([void updates(SaveStateBuilder b)]) = _$SaveState;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaveStateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaveState> get serializer => _$SaveStateSerializer();
}

class _$SaveStateSerializer implements PrimitiveSerializer<SaveState> {
  @override
  final Iterable<Type> types = const [SaveState, _$SaveState];

  @override
  final String wireName = r'SaveState';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaveState object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'saved';
    yield serializers.serialize(
      object.saved,
      specifiedType: const FullType(bool),
    );
    yield r'save_count';
    yield serializers.serialize(
      object.saveCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SaveState object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SaveStateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'saved':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.saved = valueDes;
          break;
        case r'save_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.saveCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SaveState deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaveStateBuilder();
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

