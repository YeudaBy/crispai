// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add(Accepted.serializer)
      ..add(AcceptedStatusEnum.serializer)
      ..add(ActivityItem.serializer)
      ..add(ActivityKind.serializer)
      ..add(ActivityRecipe.serializer)
      ..add(ActivityScope.serializer)
      ..add(ActivityVisibility.serializer)
      ..add(AdminIngredientSuggestion.serializer)
      ..add(AdminReport.serializer)
      ..add(AdminReportPage.serializer)
      ..add(AdminVerification.serializer)
      ..add(AdminVerificationPage.serializer)
      ..add(AdminVerificationQueue.serializer)
      ..add(AllergenOut.serializer)
      ..add(Amount.serializer)
      ..add(AnnouncementAudience.serializer)
      ..add(AnnouncementChannels.serializer)
      ..add(AnnouncementIn.serializer)
      ..add(AnnouncementList.serializer)
      ..add(AnnouncementOut.serializer)
      ..add(AnnouncementSettings.serializer)
      ..add(ApproveSuggestionIn.serializer)
      ..add(ApproveVerificationIn.serializer)
      ..add(AuthProvider.serializer)
      ..add(AuthResult.serializer)
      ..add(AuthResultTokenTypeEnum.serializer)
      ..add(CategoryOut.serializer)
      ..add(ChangePasswordRequest.serializer)
      ..add(CheckStatus.serializer)
      ..add(ClientKind.serializer)
      ..add(CollectionIn.serializer)
      ..add(CollectionOut.serializer)
      ..add(CollectionUpdate.serializer)
      ..add(CollectionVisibility.serializer)
      ..add(CommentIn.serializer)
      ..add(CommentOut.serializer)
      ..add(CommentPinIn.serializer)
      ..add(CommentUpdate.serializer)
      ..add(CookedIn.serializer)
      ..add(CookedOut.serializer)
      ..add(CookingSessionIn.serializer)
      ..add(CookingSessionOut.serializer)
      ..add(CuisineOut.serializer)
      ..add(DefaultAvatar.serializer)
      ..add(DetectedTimer.serializer)
      ..add(DietaryFlagOut.serializer)
      ..add(Difficulty.serializer)
      ..add(Dimension.serializer)
      ..add(DismissReportIn.serializer)
      ..add(EligibilityCheck.serializer)
      ..add(EligibilityItem.serializer)
      ..add(EmailNotificationSettings.serializer)
      ..add(Equipment.serializer)
      ..add(EquipmentIn.serializer)
      ..add(FieldError.serializer)
      ..add(FieldErrorLocInner.serializer)
      ..add(ForgotPasswordRequest.serializer)
      ..add(HTTPValidationError.serializer)
      ..add(InAppNotificationSettings.serializer)
      ..add(IngredientCategoryOut.serializer)
      ..add(IngredientDetail.serializer)
      ..add(IngredientLine.serializer)
      ..add(IngredientLineIn.serializer)
      ..add(IngredientLineInId.serializer)
      ..add(IngredientLineMatchSourceEnum.serializer)
      ..add(IngredientMatch.serializer)
      ..add(IngredientMatchIn.serializer)
      ..add(IngredientMatchOut.serializer)
      ..add(IngredientRef.serializer)
      ..add(IngredientSection.serializer)
      ..add(IngredientSectionIn.serializer)
      ..add(IngredientSuggestIn.serializer)
      ..add(LikeState.serializer)
      ..add(Liveness.serializer)
      ..add(LoginRequest.serializer)
      ..add(LogoutRequest.serializer)
      ..add(Max.serializer)
      ..add(Me.serializer)
      ..add(MeSignInMethodsEnum.serializer)
      ..add(MeUpdate.serializer)
      ..add(MeasurementSystem.serializer)
      ..add(MediaKind.serializer)
      ..add(MediaOut.serializer)
      ..add(MediaRef.serializer)
      ..add(MediaStatus.serializer)
      ..add(MfaCode.serializer)
      ..add(MfaStatus.serializer)
      ..add(Min.serializer)
      ..add(ModelSource.serializer)
      ..add(ModerationState.serializer)
      ..add(MyVerification.serializer)
      ..add(NotificationOut.serializer)
      ..add(NotificationSettings.serializer)
      ..add(NotificationType.serializer)
      ..add(NotificationsReadIn.serializer)
      ..add(OAuthLoginRequest.serializer)
      ..add(PageActivityItem.serializer)
      ..add(PageCommentOut.serializer)
      ..add(PageCookedOut.serializer)
      ..add(PageIngredientMatch.serializer)
      ..add(PageNotificationOut.serializer)
      ..add(PageRecipeSummary.serializer)
      ..add(PageUserSummary.serializer)
      ..add(ParseIngredientsIn.serializer)
      ..add(ParseTimersIn.serializer)
      ..add(ParsedIngredient.serializer)
      ..add(Problem.serializer)
      ..add(ProfileLink.serializer)
      ..add(PushConfig.serializer)
      ..add(PushDeviceIn.serializer)
      ..add(PushDeviceList.serializer)
      ..add(PushDeviceOut.serializer)
      ..add(PushDeviceRemoveIn.serializer)
      ..add(PushNotificationSettings.serializer)
      ..add(PushPlatform.serializer)
      ..add(Quantity.serializer)
      ..add(QuantityIn.serializer)
      ..add(QuietHours.serializer)
      ..add(RatingIn.serializer)
      ..add(RatingState.serializer)
      ..add(ReactionCount.serializer)
      ..add(ReactionEmoji.serializer)
      ..add(ReactionIn.serializer)
      ..add(ReactionSummary.serializer)
      ..add(ReactionTarget.serializer)
      ..add(Readiness.serializer)
      ..add(RecipeDocument.serializer)
      ..add(RecipeIn.serializer)
      ..add(RecipeInLanguageEnum.serializer)
      ..add(RecipeLink.serializer)
      ..add(RecipeLinkKindEnum.serializer)
      ..add(RecipeLinkPlatformEnum.serializer)
      ..add(RecipeSaveResult.serializer)
      ..add(RecipeStatus.serializer)
      ..add(RecipeSummary.serializer)
      ..add(RecipeVisibilityIn.serializer)
      ..add(RefreshRequest.serializer)
      ..add(RegisterRequest.serializer)
      ..add(RejectSuggestionIn.serializer)
      ..add(RejectVerificationIn.serializer)
      ..add(Relationship.serializer)
      ..add(ReportIn.serializer)
      ..add(ReportOut.serializer)
      ..add(ReportQueue.serializer)
      ..add(ReportReason.serializer)
      ..add(ReportStatus.serializer)
      ..add(ReportTarget.serializer)
      ..add(ReportedContent.serializer)
      ..add(ResetPasswordRequest.serializer)
      ..add(ResolveAction.serializer)
      ..add(ResolveReportIn.serializer)
      ..add(RestoreIn.serializer)
      ..add(Revision.serializer)
      ..add(RevisionDetail.serializer)
      ..add(RevokeVerificationIn.serializer)
      ..add(Role.serializer)
      ..add(SaveState.serializer)
      ..add(Scaling.serializer)
      ..add(Servings.serializer)
      ..add(Servings1.serializer)
      ..add(Servings2.serializer)
      ..add(ServingsIn.serializer)
      ..add(ShoppingItemIn.serializer)
      ..add(ShoppingItemOut.serializer)
      ..add(ShoppingItemUpdate.serializer)
      ..add(ShoppingItemsIn.serializer)
      ..add(SourceIn.serializer)
      ..add(SourceType.serializer)
      ..add(Stats.serializer)
      ..add(Step.serializer)
      ..add(StepIn.serializer)
      ..add(StepInIngredientIdsInner.serializer)
      ..add(StepInTimeKindEnum.serializer)
      ..add(StepSection.serializer)
      ..add(StepSectionIn.serializer)
      ..add(StepTimeKindEnum.serializer)
      ..add(SuggestionStatus.serializer)
      ..add(TagOut.serializer)
      ..add(TaxonomyRef.serializer)
      ..add(TemperatureC.serializer)
      ..add(Timer.serializer)
      ..add(TimerIn.serializer)
      ..add(TimerState.serializer)
      ..add(Times.serializer)
      ..add(TimesIn.serializer)
      ..add(TotpSetup.serializer)
      ..add(UnitOut.serializer)
      ..add(UnitRef.serializer)
      ..add(UnitSystem.serializer)
      ..add(UnreadCount.serializer)
      ..add(UnsubscribeIn.serializer)
      ..add(UnsubscribeInWhatEnum.serializer)
      ..add(UnsubscribeOut.serializer)
      ..add(UnsubscribeOutWhatEnum.serializer)
      ..add(UploadInstructions.serializer)
      ..add(UploadInstructionsMethodEnum.serializer)
      ..add(UploadRequest.serializer)
      ..add(UploadRequestContentTypeEnum.serializer)
      ..add(UploadTicket.serializer)
      ..add(UserProfile.serializer)
      ..add(UserSummary.serializer)
      ..add(ValidationError.serializer)
      ..add(VerificationKind.serializer)
      ..add(VerificationRequest.serializer)
      ..add(VerificationRequestIn.serializer)
      ..add(VerificationStatus.serializer)
      ..add(VerifyEmailRequest.serializer)
      ..add(ViewerState.serializer)
      ..add(Visibility.serializer)
      ..add(WebPushConfig.serializer)
      ..add(WebPushKeys.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ActivityItem)]),
          () => ListBuilder<ActivityItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AdminReport)]),
          () => ListBuilder<AdminReport>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AdminVerification)]),
          () => ListBuilder<AdminVerification>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AnnouncementOut)]),
          () => ListBuilder<AnnouncementOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CommentOut)]),
          () => ListBuilder<CommentOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CommentOut)]),
          () => ListBuilder<CommentOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CookedOut)]),
          () => ListBuilder<CookedOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(EligibilityItem)]),
          () => ListBuilder<EligibilityItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FieldError)]),
          () => ListBuilder<FieldError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FieldErrorLocInner)]),
          () => ListBuilder<FieldErrorLocInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FieldErrorLocInner)]),
          () => ListBuilder<FieldErrorLocInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientLine)]),
          () => ListBuilder<IngredientLine>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientLineIn)]),
          () => ListBuilder<IngredientLineIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientMatch)]),
          () => ListBuilder<IngredientMatch>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientRef)]),
          () => ListBuilder<IngredientRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AllergenOut)]),
          () => ListBuilder<AllergenOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(MediaRef)]),
          () => ListBuilder<MediaRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(MediaRef)]),
          () => ListBuilder<MediaRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TaxonomyRef)]),
          () => ListBuilder<TaxonomyRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientSection)]),
          () => ListBuilder<IngredientSection>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(StepSection)]),
          () => ListBuilder<StepSection>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Equipment)]),
          () => ListBuilder<Equipment>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RecipeLink)]),
          () => ListBuilder<RecipeLink>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(MediaRef)]),
          () => ListBuilder<MediaRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TaxonomyRef)]),
          () => ListBuilder<TaxonomyRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientSection)]),
          () => ListBuilder<IngredientSection>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(StepSection)]),
          () => ListBuilder<StepSection>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Equipment)]),
          () => ListBuilder<Equipment>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RecipeLink)]),
          () => ListBuilder<RecipeLink>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(NotificationOut)]),
          () => ListBuilder<NotificationOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ProfileLink)]),
          () => ListBuilder<ProfileLink>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ProfileLink)]),
          () => ListBuilder<ProfileLink>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ProfileLink)]),
          () => ListBuilder<ProfileLink>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(MeSignInMethodsEnum)]),
          () => ListBuilder<MeSignInMethodsEnum>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(PushDeviceOut)]),
          () => ListBuilder<PushDeviceOut>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ReactionCount)]),
          () => ListBuilder<ReactionCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RecipeSummary)]),
          () => ListBuilder<RecipeSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ShoppingItemIn)]),
          () => ListBuilder<ShoppingItemIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Step)]),
          () => ListBuilder<Step>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(StepIn)]),
          () => ListBuilder<StepIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(IngredientSectionIn)]),
          () => ListBuilder<IngredientSectionIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(StepSectionIn)]),
          () => ListBuilder<StepSectionIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(EquipmentIn)]),
          () => ListBuilder<EquipmentIn>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TimerState)]),
          () => ListBuilder<TimerState>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TimerState)]),
          () => ListBuilder<TimerState>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Timer)]),
          () => ListBuilder<Timer>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TimerIn)]),
          () => ListBuilder<TimerIn>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(StepInIngredientIdsInner)]),
          () => ListBuilder<StepInIngredientIdsInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(UserSummary)]),
          () => ListBuilder<UserSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ValidationError)]),
          () => ListBuilder<ValidationError>())
      ..addBuilderFactory(
          const FullType(BuiltMap,
              const [const FullType(String), const FullType(CheckStatus)]),
          () => MapBuilder<String, CheckStatus>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(IngredientRef)]),
          () => ListBuilder<IngredientRef>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
