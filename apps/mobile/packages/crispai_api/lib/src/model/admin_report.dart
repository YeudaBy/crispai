//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/reported_content.dart';
import 'package:crispai_api/src/model/report_status.dart';
import 'package:crispai_api/src/model/report_reason.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_report.g.dart';

/// AdminReport
///
/// Properties:
/// * [id] 
/// * [target] 
/// * [reason] 
/// * [details] 
/// * [urgent] - The reporter marked it urgent. Listed first.
/// * [status] 
/// * [reporter] 
/// * [assignee] 
/// * [resolutionNote] 
/// * [resolvedAt] 
/// * [createdAt] 
/// * [openReportsOnTarget] - Open or in-review reports on the same content, this one included.
@BuiltValue()
abstract class AdminReport implements Built<AdminReport, AdminReportBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'target')
  ReportedContent get target;

  @BuiltValueField(wireName: r'reason')
  ReportReason get reason;
  // enum reasonEnum {  spam,  abuse,  copyright,  dangerous,  nsfw,  impersonation,  other,  };

  @BuiltValueField(wireName: r'details')
  String? get details;

  /// The reporter marked it urgent. Listed first.
  @BuiltValueField(wireName: r'urgent')
  bool get urgent;

  @BuiltValueField(wireName: r'status')
  ReportStatus get status;
  // enum statusEnum {  open,  in_review,  actioned,  dismissed,  };

  @BuiltValueField(wireName: r'reporter')
  UserSummary? get reporter;

  @BuiltValueField(wireName: r'assignee')
  UserSummary? get assignee;

  @BuiltValueField(wireName: r'resolution_note')
  String? get resolutionNote;

  @BuiltValueField(wireName: r'resolved_at')
  DateTime? get resolvedAt;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  /// Open or in-review reports on the same content, this one included.
  @BuiltValueField(wireName: r'open_reports_on_target')
  int get openReportsOnTarget;

  AdminReport._();

  factory AdminReport([void updates(AdminReportBuilder b)]) = _$AdminReport;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminReportBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminReport> get serializer => _$AdminReportSerializer();
}

class _$AdminReportSerializer implements PrimitiveSerializer<AdminReport> {
  @override
  final Iterable<Type> types = const [AdminReport, _$AdminReport];

  @override
  final String wireName = r'AdminReport';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminReport object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'target';
    yield serializers.serialize(
      object.target,
      specifiedType: const FullType(ReportedContent),
    );
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(ReportReason),
    );
    yield r'details';
    yield object.details == null ? null : serializers.serialize(
      object.details,
      specifiedType: const FullType.nullable(String),
    );
    yield r'urgent';
    yield serializers.serialize(
      object.urgent,
      specifiedType: const FullType(bool),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(ReportStatus),
    );
    yield r'reporter';
    yield object.reporter == null ? null : serializers.serialize(
      object.reporter,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'assignee';
    yield object.assignee == null ? null : serializers.serialize(
      object.assignee,
      specifiedType: const FullType.nullable(UserSummary),
    );
    yield r'resolution_note';
    yield object.resolutionNote == null ? null : serializers.serialize(
      object.resolutionNote,
      specifiedType: const FullType.nullable(String),
    );
    yield r'resolved_at';
    yield object.resolvedAt == null ? null : serializers.serialize(
      object.resolvedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'open_reports_on_target';
    yield serializers.serialize(
      object.openReportsOnTarget,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminReport object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminReportBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'target':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportedContent),
          ) as ReportedContent;
          result.target.replace(valueDes);
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportReason),
          ) as ReportReason;
          result.reason = valueDes;
          break;
        case r'details':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.details = valueDes;
          break;
        case r'urgent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.urgent = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportStatus),
          ) as ReportStatus;
          result.status = valueDes;
          break;
        case r'reporter':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.reporter.replace(valueDes);
          break;
        case r'assignee':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UserSummary),
          ) as UserSummary?;
          if (valueDes == null) continue;
          result.assignee.replace(valueDes);
          break;
        case r'resolution_note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.resolutionNote = valueDes;
          break;
        case r'resolved_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.resolvedAt = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'open_reports_on_target':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.openReportsOnTarget = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminReport deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminReportBuilder();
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

