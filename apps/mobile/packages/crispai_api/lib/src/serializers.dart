//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:crispai_api/src/date_serializer.dart';
import 'package:crispai_api/src/model/date.dart';

import 'package:crispai_api/src/model/accepted.dart';
import 'package:crispai_api/src/model/activity_item.dart';
import 'package:crispai_api/src/model/activity_kind.dart';
import 'package:crispai_api/src/model/activity_recipe.dart';
import 'package:crispai_api/src/model/activity_scope.dart';
import 'package:crispai_api/src/model/activity_visibility.dart';
import 'package:crispai_api/src/model/admin_ingredient_suggestion.dart';
import 'package:crispai_api/src/model/admin_report.dart';
import 'package:crispai_api/src/model/admin_report_page.dart';
import 'package:crispai_api/src/model/admin_verification.dart';
import 'package:crispai_api/src/model/admin_verification_page.dart';
import 'package:crispai_api/src/model/admin_verification_queue.dart';
import 'package:crispai_api/src/model/allergen_out.dart';
import 'package:crispai_api/src/model/amount.dart';
import 'package:crispai_api/src/model/announcement_audience.dart';
import 'package:crispai_api/src/model/announcement_channels.dart';
import 'package:crispai_api/src/model/announcement_in.dart';
import 'package:crispai_api/src/model/announcement_list.dart';
import 'package:crispai_api/src/model/announcement_out.dart';
import 'package:crispai_api/src/model/announcement_settings.dart';
import 'package:crispai_api/src/model/approve_suggestion_in.dart';
import 'package:crispai_api/src/model/approve_verification_in.dart';
import 'package:crispai_api/src/model/auth_provider.dart';
import 'package:crispai_api/src/model/auth_result.dart';
import 'package:crispai_api/src/model/category_out.dart';
import 'package:crispai_api/src/model/change_password_request.dart';
import 'package:crispai_api/src/model/check_status.dart';
import 'package:crispai_api/src/model/client_kind.dart';
import 'package:crispai_api/src/model/collection_in.dart';
import 'package:crispai_api/src/model/collection_out.dart';
import 'package:crispai_api/src/model/collection_update.dart';
import 'package:crispai_api/src/model/collection_visibility.dart';
import 'package:crispai_api/src/model/comment_in.dart';
import 'package:crispai_api/src/model/comment_out.dart';
import 'package:crispai_api/src/model/comment_pin_in.dart';
import 'package:crispai_api/src/model/comment_update.dart';
import 'package:crispai_api/src/model/cooked_in.dart';
import 'package:crispai_api/src/model/cooked_out.dart';
import 'package:crispai_api/src/model/cooking_session_in.dart';
import 'package:crispai_api/src/model/cooking_session_out.dart';
import 'package:crispai_api/src/model/cuisine_out.dart';
import 'package:crispai_api/src/model/default_avatar.dart';
import 'package:crispai_api/src/model/detected_timer.dart';
import 'package:crispai_api/src/model/dietary_flag_out.dart';
import 'package:crispai_api/src/model/difficulty.dart';
import 'package:crispai_api/src/model/dimension.dart';
import 'package:crispai_api/src/model/dismiss_report_in.dart';
import 'package:crispai_api/src/model/eligibility_check.dart';
import 'package:crispai_api/src/model/eligibility_item.dart';
import 'package:crispai_api/src/model/email_notification_settings.dart';
import 'package:crispai_api/src/model/equipment.dart';
import 'package:crispai_api/src/model/equipment_in.dart';
import 'package:crispai_api/src/model/field_error.dart';
import 'package:crispai_api/src/model/field_error_loc_inner.dart';
import 'package:crispai_api/src/model/forgot_password_request.dart';
import 'package:crispai_api/src/model/http_validation_error.dart';
import 'package:crispai_api/src/model/in_app_notification_settings.dart';
import 'package:crispai_api/src/model/ingredient_category_out.dart';
import 'package:crispai_api/src/model/ingredient_detail.dart';
import 'package:crispai_api/src/model/ingredient_line.dart';
import 'package:crispai_api/src/model/ingredient_line_in.dart';
import 'package:crispai_api/src/model/ingredient_line_in_id.dart';
import 'package:crispai_api/src/model/ingredient_match.dart';
import 'package:crispai_api/src/model/ingredient_match_in.dart';
import 'package:crispai_api/src/model/ingredient_match_out.dart';
import 'package:crispai_api/src/model/ingredient_ref.dart';
import 'package:crispai_api/src/model/ingredient_section.dart';
import 'package:crispai_api/src/model/ingredient_section_in.dart';
import 'package:crispai_api/src/model/ingredient_suggest_in.dart';
import 'package:crispai_api/src/model/like_state.dart';
import 'package:crispai_api/src/model/liveness.dart';
import 'package:crispai_api/src/model/login_request.dart';
import 'package:crispai_api/src/model/logout_request.dart';
import 'package:crispai_api/src/model/max.dart';
import 'package:crispai_api/src/model/me.dart';
import 'package:crispai_api/src/model/me_update.dart';
import 'package:crispai_api/src/model/measurement_system.dart';
import 'package:crispai_api/src/model/media_kind.dart';
import 'package:crispai_api/src/model/media_out.dart';
import 'package:crispai_api/src/model/media_ref.dart';
import 'package:crispai_api/src/model/media_status.dart';
import 'package:crispai_api/src/model/mfa_code.dart';
import 'package:crispai_api/src/model/mfa_status.dart';
import 'package:crispai_api/src/model/min.dart';
import 'package:crispai_api/src/model/model_source.dart';
import 'package:crispai_api/src/model/moderation_state.dart';
import 'package:crispai_api/src/model/my_verification.dart';
import 'package:crispai_api/src/model/notification_out.dart';
import 'package:crispai_api/src/model/notification_settings.dart';
import 'package:crispai_api/src/model/notification_type.dart';
import 'package:crispai_api/src/model/notifications_read_in.dart';
import 'package:crispai_api/src/model/o_auth_login_request.dart';
import 'package:crispai_api/src/model/page_activity_item.dart';
import 'package:crispai_api/src/model/page_comment_out.dart';
import 'package:crispai_api/src/model/page_cooked_out.dart';
import 'package:crispai_api/src/model/page_ingredient_match.dart';
import 'package:crispai_api/src/model/page_notification_out.dart';
import 'package:crispai_api/src/model/page_recipe_summary.dart';
import 'package:crispai_api/src/model/page_user_summary.dart';
import 'package:crispai_api/src/model/parse_ingredients_in.dart';
import 'package:crispai_api/src/model/parse_timers_in.dart';
import 'package:crispai_api/src/model/parsed_ingredient.dart';
import 'package:crispai_api/src/model/problem.dart';
import 'package:crispai_api/src/model/profile_link.dart';
import 'package:crispai_api/src/model/push_config.dart';
import 'package:crispai_api/src/model/push_device_in.dart';
import 'package:crispai_api/src/model/push_device_list.dart';
import 'package:crispai_api/src/model/push_device_out.dart';
import 'package:crispai_api/src/model/push_device_remove_in.dart';
import 'package:crispai_api/src/model/push_notification_settings.dart';
import 'package:crispai_api/src/model/push_platform.dart';
import 'package:crispai_api/src/model/quantity.dart';
import 'package:crispai_api/src/model/quantity_in.dart';
import 'package:crispai_api/src/model/quiet_hours.dart';
import 'package:crispai_api/src/model/rating_in.dart';
import 'package:crispai_api/src/model/rating_state.dart';
import 'package:crispai_api/src/model/reaction_count.dart';
import 'package:crispai_api/src/model/reaction_emoji.dart';
import 'package:crispai_api/src/model/reaction_in.dart';
import 'package:crispai_api/src/model/reaction_summary.dart';
import 'package:crispai_api/src/model/reaction_target.dart';
import 'package:crispai_api/src/model/readiness.dart';
import 'package:crispai_api/src/model/recipe_document.dart';
import 'package:crispai_api/src/model/recipe_in.dart';
import 'package:crispai_api/src/model/recipe_link.dart';
import 'package:crispai_api/src/model/recipe_save_result.dart';
import 'package:crispai_api/src/model/recipe_status.dart';
import 'package:crispai_api/src/model/recipe_summary.dart';
import 'package:crispai_api/src/model/recipe_visibility_in.dart';
import 'package:crispai_api/src/model/refresh_request.dart';
import 'package:crispai_api/src/model/register_request.dart';
import 'package:crispai_api/src/model/reject_suggestion_in.dart';
import 'package:crispai_api/src/model/reject_verification_in.dart';
import 'package:crispai_api/src/model/relationship.dart';
import 'package:crispai_api/src/model/report_in.dart';
import 'package:crispai_api/src/model/report_out.dart';
import 'package:crispai_api/src/model/report_queue.dart';
import 'package:crispai_api/src/model/report_reason.dart';
import 'package:crispai_api/src/model/report_status.dart';
import 'package:crispai_api/src/model/report_target.dart';
import 'package:crispai_api/src/model/reported_content.dart';
import 'package:crispai_api/src/model/reset_password_request.dart';
import 'package:crispai_api/src/model/resolve_action.dart';
import 'package:crispai_api/src/model/resolve_report_in.dart';
import 'package:crispai_api/src/model/restore_in.dart';
import 'package:crispai_api/src/model/revision.dart';
import 'package:crispai_api/src/model/revision_detail.dart';
import 'package:crispai_api/src/model/revoke_verification_in.dart';
import 'package:crispai_api/src/model/role.dart';
import 'package:crispai_api/src/model/save_state.dart';
import 'package:crispai_api/src/model/scaling.dart';
import 'package:crispai_api/src/model/servings.dart';
import 'package:crispai_api/src/model/servings1.dart';
import 'package:crispai_api/src/model/servings2.dart';
import 'package:crispai_api/src/model/servings_in.dart';
import 'package:crispai_api/src/model/shopping_item_in.dart';
import 'package:crispai_api/src/model/shopping_item_out.dart';
import 'package:crispai_api/src/model/shopping_item_update.dart';
import 'package:crispai_api/src/model/shopping_items_in.dart';
import 'package:crispai_api/src/model/source_in.dart';
import 'package:crispai_api/src/model/source_type.dart';
import 'package:crispai_api/src/model/stats.dart';
import 'package:crispai_api/src/model/step.dart';
import 'package:crispai_api/src/model/step_in.dart';
import 'package:crispai_api/src/model/step_in_ingredient_ids_inner.dart';
import 'package:crispai_api/src/model/step_section.dart';
import 'package:crispai_api/src/model/step_section_in.dart';
import 'package:crispai_api/src/model/suggestion_status.dart';
import 'package:crispai_api/src/model/tag_out.dart';
import 'package:crispai_api/src/model/taxonomy_ref.dart';
import 'package:crispai_api/src/model/temperature_c.dart';
import 'package:crispai_api/src/model/timer.dart';
import 'package:crispai_api/src/model/timer_in.dart';
import 'package:crispai_api/src/model/timer_state.dart';
import 'package:crispai_api/src/model/times.dart';
import 'package:crispai_api/src/model/times_in.dart';
import 'package:crispai_api/src/model/totp_setup.dart';
import 'package:crispai_api/src/model/unit_out.dart';
import 'package:crispai_api/src/model/unit_ref.dart';
import 'package:crispai_api/src/model/unit_system.dart';
import 'package:crispai_api/src/model/unread_count.dart';
import 'package:crispai_api/src/model/unsubscribe_in.dart';
import 'package:crispai_api/src/model/unsubscribe_out.dart';
import 'package:crispai_api/src/model/upload_instructions.dart';
import 'package:crispai_api/src/model/upload_request.dart';
import 'package:crispai_api/src/model/upload_ticket.dart';
import 'package:crispai_api/src/model/user_profile.dart';
import 'package:crispai_api/src/model/user_summary.dart';
import 'package:crispai_api/src/model/validation_error.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:crispai_api/src/model/verification_request.dart';
import 'package:crispai_api/src/model/verification_request_in.dart';
import 'package:crispai_api/src/model/verification_status.dart';
import 'package:crispai_api/src/model/verify_email_request.dart';
import 'package:crispai_api/src/model/viewer_state.dart';
import 'package:crispai_api/src/model/visibility.dart';
import 'package:crispai_api/src/model/web_push_config.dart';
import 'package:crispai_api/src/model/web_push_keys.dart';

part 'serializers.g.dart';

@SerializersFor([
  Accepted,
  ActivityItem,
  ActivityKind,
  ActivityRecipe,
  ActivityScope,
  ActivityVisibility,
  AdminIngredientSuggestion,
  AdminReport,
  AdminReportPage,
  AdminVerification,
  AdminVerificationPage,
  AdminVerificationQueue,
  AllergenOut,
  Amount,
  AnnouncementAudience,
  AnnouncementChannels,
  AnnouncementIn,
  AnnouncementList,
  AnnouncementOut,
  AnnouncementSettings,
  ApproveSuggestionIn,
  ApproveVerificationIn,
  AuthProvider,
  AuthResult,
  CategoryOut,
  ChangePasswordRequest,
  CheckStatus,
  ClientKind,
  CollectionIn,
  CollectionOut,
  CollectionUpdate,
  CollectionVisibility,
  CommentIn,
  CommentOut,
  CommentPinIn,
  CommentUpdate,
  CookedIn,
  CookedOut,
  CookingSessionIn,
  CookingSessionOut,
  CuisineOut,
  DefaultAvatar,
  DetectedTimer,
  DietaryFlagOut,
  Difficulty,
  Dimension,
  DismissReportIn,
  EligibilityCheck,
  EligibilityItem,
  EmailNotificationSettings,
  Equipment,
  EquipmentIn,
  FieldError,
  FieldErrorLocInner,
  ForgotPasswordRequest,
  HTTPValidationError,
  InAppNotificationSettings,
  IngredientCategoryOut,
  IngredientDetail,
  IngredientLine,
  IngredientLineIn,
  IngredientLineInId,
  IngredientMatch,
  IngredientMatchIn,
  IngredientMatchOut,
  IngredientRef,
  IngredientSection,
  IngredientSectionIn,
  IngredientSuggestIn,
  LikeState,
  Liveness,
  LoginRequest,
  LogoutRequest,
  Max,
  Me,
  MeUpdate,
  MeasurementSystem,
  MediaKind,
  MediaOut,
  MediaRef,
  MediaStatus,
  MfaCode,
  MfaStatus,
  Min,
  ModelSource,
  ModerationState,
  MyVerification,
  NotificationOut,
  NotificationSettings,
  NotificationType,
  NotificationsReadIn,
  OAuthLoginRequest,
  PageActivityItem,
  PageCommentOut,
  PageCookedOut,
  PageIngredientMatch,
  PageNotificationOut,
  PageRecipeSummary,
  PageUserSummary,
  ParseIngredientsIn,
  ParseTimersIn,
  ParsedIngredient,
  Problem,
  ProfileLink,
  PushConfig,
  PushDeviceIn,
  PushDeviceList,
  PushDeviceOut,
  PushDeviceRemoveIn,
  PushNotificationSettings,
  PushPlatform,
  Quantity,
  QuantityIn,
  QuietHours,
  RatingIn,
  RatingState,
  ReactionCount,
  ReactionEmoji,
  ReactionIn,
  ReactionSummary,
  ReactionTarget,
  Readiness,
  RecipeDocument,
  RecipeIn,
  RecipeLink,
  RecipeSaveResult,
  RecipeStatus,
  RecipeSummary,
  RecipeVisibilityIn,
  RefreshRequest,
  RegisterRequest,
  RejectSuggestionIn,
  RejectVerificationIn,
  Relationship,
  ReportIn,
  ReportOut,
  ReportQueue,
  ReportReason,
  ReportStatus,
  ReportTarget,
  ReportedContent,
  ResetPasswordRequest,
  ResolveAction,
  ResolveReportIn,
  RestoreIn,
  Revision,
  RevisionDetail,
  RevokeVerificationIn,
  Role,
  SaveState,
  Scaling,
  Servings,
  Servings1,
  Servings2,
  ServingsIn,
  ShoppingItemIn,
  ShoppingItemOut,
  ShoppingItemUpdate,
  ShoppingItemsIn,
  SourceIn,
  SourceType,
  Stats,
  Step,
  StepIn,
  StepInIngredientIdsInner,
  StepSection,
  StepSectionIn,
  SuggestionStatus,
  TagOut,
  TaxonomyRef,
  TemperatureC,
  Timer,
  TimerIn,
  TimerState,
  Times,
  TimesIn,
  TotpSetup,
  UnitOut,
  UnitRef,
  UnitSystem,
  UnreadCount,
  UnsubscribeIn,
  UnsubscribeOut,
  UploadInstructions,
  UploadRequest,
  UploadTicket,
  UserProfile,
  UserSummary,
  ValidationError,
  VerificationKind,
  VerificationRequest,
  VerificationRequestIn,
  VerificationStatus,
  VerifyEmailRequest,
  ViewerState,
  Visibility,
  WebPushConfig,
  WebPushKeys,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CollectionOut)]),
        () => ListBuilder<CollectionOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UnitOut)]),
        () => ListBuilder<UnitOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType.nullable(String)]),
        () => ListBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ShoppingItemOut)]),
        () => ListBuilder<ShoppingItemOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CategoryOut)]),
        () => ListBuilder<CategoryOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AdminIngredientSuggestion)]),
        () => ListBuilder<AdminIngredientSuggestion>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CuisineOut)]),
        () => ListBuilder<CuisineOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(IngredientMatchOut)]),
        () => ListBuilder<IngredientMatchOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(IngredientRef)]),
        () => ListBuilder<IngredientRef>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TagOut)]),
        () => ListBuilder<TagOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Revision)]),
        () => ListBuilder<Revision>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(DetectedTimer)]),
        () => ListBuilder<DetectedTimer>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(DietaryFlagOut)]),
        () => ListBuilder<DietaryFlagOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(IngredientCategoryOut)]),
        () => ListBuilder<IngredientCategoryOut>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ParsedIngredient)]),
        () => ListBuilder<ParsedIngredient>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
