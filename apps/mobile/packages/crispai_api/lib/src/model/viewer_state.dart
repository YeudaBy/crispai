//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'viewer_state.g.dart';

/// ViewerState
///
/// Properties:
/// * [canEdit] 
/// * [liked] 
/// * [saved] 
/// * [rating] 
@BuiltValue()
abstract class ViewerState implements Built<ViewerState, ViewerStateBuilder> {
  @BuiltValueField(wireName: r'can_edit')
  bool get canEdit;

  @BuiltValueField(wireName: r'liked')
  bool? get liked;

  @BuiltValueField(wireName: r'saved')
  bool? get saved;

  @BuiltValueField(wireName: r'rating')
  int? get rating;

  ViewerState._();

  factory ViewerState([void updates(ViewerStateBuilder b)]) = _$ViewerState;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ViewerStateBuilder b) => b
      ..liked = false
      ..saved = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ViewerState> get serializer => _$ViewerStateSerializer();
}

class _$ViewerStateSerializer implements PrimitiveSerializer<ViewerState> {
  @override
  final Iterable<Type> types = const [ViewerState, _$ViewerState];

  @override
  final String wireName = r'ViewerState';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ViewerState object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'can_edit';
    yield serializers.serialize(
      object.canEdit,
      specifiedType: const FullType(bool),
    );
    if (object.liked != null) {
      yield r'liked';
      yield serializers.serialize(
        object.liked,
        specifiedType: const FullType(bool),
      );
    }
    if (object.saved != null) {
      yield r'saved';
      yield serializers.serialize(
        object.saved,
        specifiedType: const FullType(bool),
      );
    }
    if (object.rating != null) {
      yield r'rating';
      yield serializers.serialize(
        object.rating,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ViewerState object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ViewerStateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'can_edit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.canEdit = valueDes;
          break;
        case r'liked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.liked = valueDes;
          break;
        case r'saved':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.saved = valueDes;
          break;
        case r'rating':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.rating = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ViewerState deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ViewerStateBuilder();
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

