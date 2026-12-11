//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/activity_visibility.dart';
import 'package:crispai_api/src/model/default_avatar.dart';
import 'package:crispai_api/src/model/profile_link.dart';
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me_update.g.dart';

/// Partial update (JSON Merge Patch semantics: omitted fields are unchanged).
///
/// Properties:
/// * [handle] - Unique public handle: 3–30 of a–z, 0–9, _
/// * [displayName] 
/// * [bio] 
/// * [links] 
/// * [locale] - UI language.
/// * [measurementSystem] 
/// * [activityVisibility] 
/// * [avatarMediaId] 
/// * [defaultAvatar] 
/// * [bannerMediaId] 
@BuiltValue()
abstract class MeUpdate implements Built<MeUpdate, MeUpdateBuilder> {
  /// Unique public handle: 3–30 of a–z, 0–9, _
  @BuiltValueField(wireName: r'handle')
  String? get handle;

  @BuiltValueField(wireName: r'display_name')
  String? get displayName;

  @BuiltValueField(wireName: r'bio')
  String? get bio;

  @BuiltValueField(wireName: r'links')
  BuiltList<ProfileLink>? get links;

  /// UI language.
  @BuiltValueField(wireName: r'locale')
  String? get locale;

  @BuiltValueField(wireName: r'measurement_system')
  MeasurementSystem? get measurementSystem;
  // enum measurementSystemEnum {  metric,  imperial,  };

  @BuiltValueField(wireName: r'activity_visibility')
  ActivityVisibility? get activityVisibility;
  // enum activityVisibilityEnum {  public,  followers,  anonymous,  };

  @BuiltValueField(wireName: r'avatar_media_id')
  String? get avatarMediaId;

  @BuiltValueField(wireName: r'default_avatar')
  DefaultAvatar? get defaultAvatar;
  // enum defaultAvatarEnum {  pot,  whisk,  rolling_pin,  bread,  cookie,  egg,  mug,  spoon,  cupcake,  pan,  };

  @BuiltValueField(wireName: r'banner_media_id')
  String? get bannerMediaId;

  MeUpdate._();

  factory MeUpdate([void updates(MeUpdateBuilder b)]) = _$MeUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MeUpdate> get serializer => _$MeUpdateSerializer();
}

class _$MeUpdateSerializer implements PrimitiveSerializer<MeUpdate> {
  @override
  final Iterable<Type> types = const [MeUpdate, _$MeUpdate];

  @override
  final String wireName = r'MeUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.handle != null) {
      yield r'handle';
      yield serializers.serialize(
        object.handle,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.displayName != null) {
      yield r'display_name';
      yield serializers.serialize(
        object.displayName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.bio != null) {
      yield r'bio';
      yield serializers.serialize(
        object.bio,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.links != null) {
      yield r'links';
      yield serializers.serialize(
        object.links,
        specifiedType: const FullType.nullable(BuiltList, [FullType(ProfileLink)]),
      );
    }
    if (object.locale != null) {
      yield r'locale';
      yield serializers.serialize(
        object.locale,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.measurementSystem != null) {
      yield r'measurement_system';
      yield serializers.serialize(
        object.measurementSystem,
        specifiedType: const FullType.nullable(MeasurementSystem),
      );
    }
    if (object.activityVisibility != null) {
      yield r'activity_visibility';
      yield serializers.serialize(
        object.activityVisibility,
        specifiedType: const FullType.nullable(ActivityVisibility),
      );
    }
    if (object.avatarMediaId != null) {
      yield r'avatar_media_id';
      yield serializers.serialize(
        object.avatarMediaId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.defaultAvatar != null) {
      yield r'default_avatar';
      yield serializers.serialize(
        object.defaultAvatar,
        specifiedType: const FullType.nullable(DefaultAvatar),
      );
    }
    if (object.bannerMediaId != null) {
      yield r'banner_media_id';
      yield serializers.serialize(
        object.bannerMediaId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'handle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.handle = valueDes;
          break;
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.displayName = valueDes;
          break;
        case r'bio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bio = valueDes;
          break;
        case r'links':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ProfileLink)]),
          ) as BuiltList<ProfileLink>?;
          if (valueDes == null) continue;
          result.links.replace(valueDes);
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.locale = valueDes;
          break;
        case r'measurement_system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeasurementSystem),
          ) as MeasurementSystem?;
          if (valueDes == null) continue;
          result.measurementSystem = valueDes;
          break;
        case r'activity_visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ActivityVisibility),
          ) as ActivityVisibility?;
          if (valueDes == null) continue;
          result.activityVisibility = valueDes;
          break;
        case r'avatar_media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.avatarMediaId = valueDes;
          break;
        case r'default_avatar':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DefaultAvatar),
          ) as DefaultAvatar?;
          if (valueDes == null) continue;
          result.defaultAvatar = valueDes;
          break;
        case r'banner_media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bannerMediaId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MeUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeUpdateBuilder();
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

