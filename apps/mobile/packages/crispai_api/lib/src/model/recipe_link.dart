//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recipe_link.g.dart';

/// RecipeLink
///
/// Properties:
/// * [url] 
/// * [platform] 
/// * [kind] 
/// * [embedUrl] 
@BuiltValue()
abstract class RecipeLink implements Built<RecipeLink, RecipeLinkBuilder> {
  @BuiltValueField(wireName: r'url')
  String get url;

  @BuiltValueField(wireName: r'platform')
  RecipeLinkPlatformEnum get platform;
  // enum platformEnum {  youtube,  tiktok,  instagram,  facebook,  other,  };

  @BuiltValueField(wireName: r'kind')
  RecipeLinkKindEnum get kind;
  // enum kindEnum {  video,  post,  link,  };

  @BuiltValueField(wireName: r'embed_url')
  String? get embedUrl;

  RecipeLink._();

  factory RecipeLink([void updates(RecipeLinkBuilder b)]) = _$RecipeLink;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecipeLinkBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecipeLink> get serializer => _$RecipeLinkSerializer();
}

class _$RecipeLinkSerializer implements PrimitiveSerializer<RecipeLink> {
  @override
  final Iterable<Type> types = const [RecipeLink, _$RecipeLink];

  @override
  final String wireName = r'RecipeLink';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecipeLink object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'url';
    yield serializers.serialize(
      object.url,
      specifiedType: const FullType(String),
    );
    yield r'platform';
    yield serializers.serialize(
      object.platform,
      specifiedType: const FullType(RecipeLinkPlatformEnum),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(RecipeLinkKindEnum),
    );
    yield r'embed_url';
    yield object.embedUrl == null ? null : serializers.serialize(
      object.embedUrl,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecipeLink object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecipeLinkBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.url = valueDes;
          break;
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeLinkPlatformEnum),
          ) as RecipeLinkPlatformEnum;
          result.platform = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecipeLinkKindEnum),
          ) as RecipeLinkKindEnum;
          result.kind = valueDes;
          break;
        case r'embed_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.embedUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecipeLink deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecipeLinkBuilder();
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

class RecipeLinkPlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'youtube')
  static const RecipeLinkPlatformEnum youtube = _$recipeLinkPlatformEnum_youtube;
  @BuiltValueEnumConst(wireName: r'tiktok')
  static const RecipeLinkPlatformEnum tiktok = _$recipeLinkPlatformEnum_tiktok;
  @BuiltValueEnumConst(wireName: r'instagram')
  static const RecipeLinkPlatformEnum instagram = _$recipeLinkPlatformEnum_instagram;
  @BuiltValueEnumConst(wireName: r'facebook')
  static const RecipeLinkPlatformEnum facebook = _$recipeLinkPlatformEnum_facebook;
  @BuiltValueEnumConst(wireName: r'other')
  static const RecipeLinkPlatformEnum other = _$recipeLinkPlatformEnum_other;

  static Serializer<RecipeLinkPlatformEnum> get serializer => _$recipeLinkPlatformEnumSerializer;

  const RecipeLinkPlatformEnum._(String name): super(name);

  static BuiltSet<RecipeLinkPlatformEnum> get values => _$recipeLinkPlatformEnumValues;
  static RecipeLinkPlatformEnum valueOf(String name) => _$recipeLinkPlatformEnumValueOf(name);
}

class RecipeLinkKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'video')
  static const RecipeLinkKindEnum video = _$recipeLinkKindEnum_video;
  @BuiltValueEnumConst(wireName: r'post')
  static const RecipeLinkKindEnum post = _$recipeLinkKindEnum_post;
  @BuiltValueEnumConst(wireName: r'link')
  static const RecipeLinkKindEnum link = _$recipeLinkKindEnum_link;

  static Serializer<RecipeLinkKindEnum> get serializer => _$recipeLinkKindEnumSerializer;

  const RecipeLinkKindEnum._(String name): super(name);

  static BuiltSet<RecipeLinkKindEnum> get values => _$recipeLinkKindEnumValues;
  static RecipeLinkKindEnum valueOf(String name) => _$recipeLinkKindEnumValueOf(name);
}

