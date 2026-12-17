//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/eligibility_check.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'eligibility_item.g.dart';

/// EligibilityItem
///
/// Properties:
/// * [check] 
/// * [met] 
/// * [required_] 
/// * [current] 
@BuiltValue()
abstract class EligibilityItem implements Built<EligibilityItem, EligibilityItemBuilder> {
  @BuiltValueField(wireName: r'check')
  EligibilityCheck get check;
  // enum checkEnum {  email_verified,  mfa_enabled,  profile_complete,  min_recipes,  account_age,  };

  @BuiltValueField(wireName: r'met')
  bool get met;

  @BuiltValueField(wireName: r'required')
  int? get required_;

  @BuiltValueField(wireName: r'current')
  int? get current;

  EligibilityItem._();

  factory EligibilityItem([void updates(EligibilityItemBuilder b)]) = _$EligibilityItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EligibilityItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EligibilityItem> get serializer => _$EligibilityItemSerializer();
}

class _$EligibilityItemSerializer implements PrimitiveSerializer<EligibilityItem> {
  @override
  final Iterable<Type> types = const [EligibilityItem, _$EligibilityItem];

  @override
  final String wireName = r'EligibilityItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EligibilityItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'check';
    yield serializers.serialize(
      object.check,
      specifiedType: const FullType(EligibilityCheck),
    );
    yield r'met';
    yield serializers.serialize(
      object.met,
      specifiedType: const FullType(bool),
    );
    if (object.required_ != null) {
      yield r'required';
      yield serializers.serialize(
        object.required_,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.current != null) {
      yield r'current';
      yield serializers.serialize(
        object.current,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EligibilityItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EligibilityItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'check':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(EligibilityCheck),
          ) as EligibilityCheck;
          result.check = valueDes;
          break;
        case r'met':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.met = valueDes;
          break;
        case r'required':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.required_ = valueDes;
          break;
        case r'current':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.current = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EligibilityItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EligibilityItemBuilder();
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

