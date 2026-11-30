//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'collection_visibility.g.dart';

class CollectionVisibility extends EnumClass {

  @BuiltValueEnumConst(wireName: r'private')
  static const CollectionVisibility private = _$private;
  @BuiltValueEnumConst(wireName: r'public')
  static const CollectionVisibility public = _$public;

  static Serializer<CollectionVisibility> get serializer => _$collectionVisibilitySerializer;

  const CollectionVisibility._(String name): super(name);

  static BuiltSet<CollectionVisibility> get values => _$values;
  static CollectionVisibility valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class CollectionVisibilityMixin = Object with _$CollectionVisibilityMixin;

