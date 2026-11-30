//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'revision.g.dart';

/// Revision
///
/// Properties:
/// * [revisionNumber] 
/// * [createdAt] 
@BuiltValue()
abstract class Revision implements Built<Revision, RevisionBuilder> {
  @BuiltValueField(wireName: r'revision_number')
  int get revisionNumber;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  Revision._();

  factory Revision([void updates(RevisionBuilder b)]) = _$Revision;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RevisionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Revision> get serializer => _$RevisionSerializer();
}

class _$RevisionSerializer implements PrimitiveSerializer<Revision> {
  @override
  final Iterable<Type> types = const [Revision, _$Revision];

  @override
  final String wireName = r'Revision';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Revision object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'revision_number';
    yield serializers.serialize(
      object.revisionNumber,
      specifiedType: const FullType(int),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Revision object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RevisionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'revision_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.revisionNumber = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Revision deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RevisionBuilder();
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

