//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/recipe_document.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'revision_detail.g.dart';

/// RevisionDetail
///
/// Properties:
/// * [revisionNumber] 
/// * [createdAt] 
/// * [snapshot] 
@BuiltValue()
abstract class RevisionDetail implements Built<RevisionDetail, RevisionDetailBuilder> {
  @BuiltValueField(wireName: r'revision_number')
  int get revisionNumber;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'snapshot')
  RecipeDocument get snapshot;

  RevisionDetail._();

  factory RevisionDetail([void updates(RevisionDetailBuilder b)]) = _$RevisionDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RevisionDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RevisionDetail> get serializer => _$RevisionDetailSerializer();
}

class _$RevisionDetailSerializer implements PrimitiveSerializer<RevisionDetail> {
  @override
  final Iterable<Type> types = const [RevisionDetail, _$RevisionDetail];

  @override
  final String wireName = r'RevisionDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RevisionDetail object, {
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
    yield r'snapshot';
    yield serializers.serialize(
      object.snapshot,
      specifiedType: const FullType(RecipeDocument),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RevisionDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RevisionDetailBuilder result,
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
        case r'snapshot':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeDocument),
          ) as RecipeDocument;
          result.snapshot.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RevisionDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RevisionDetailBuilder();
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

