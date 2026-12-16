/**
 * The only icon set in the app: Tabler (https://tabler.io/icons), outline style.
 * Thin 1.5 strokes and 20 px by default so icons stay quiet next to text. Icons are decorative
 * (aria-hidden): every control that shows one also has a text label or an aria-label.
 * Never use emoji in the UI. Categories, cuisines, diets and difficulty use our own drawings
 * instead (`taxonomy-icon.tsx`).
 */
import {
  type Icon,
  type IconProps,
  IconArrowRight,
  IconBell,
  IconMoodPlus,
  IconFlame,
  IconLayoutGrid,
  IconBook,
  IconBookmark,
  IconBookmarkFilled,
  IconBrandFacebook,
  IconBrandInstagram,
  IconBrandTiktok,
  IconBrandX,
  IconBrandYoutube,
  IconCheck,
  IconChefHat,
  IconChevronDown,
  IconClock,
  IconConfetti,
  IconDeviceDesktop,
  IconEye,
  IconLock,
  IconEyeOff,
  IconFlag,
  IconFolder,
  IconGripVertical,
  IconGitFork,
  IconHeart,
  IconHeartFilled,
  IconHome,
  IconLink,
  IconDots,
  IconPrinter,
  IconLogout,
  IconMaximize,
  IconMenu2,
  IconMessageCircle,
  IconMinimize,
  IconMinus,
  IconMoon,
  IconPencil,
  IconPhoto,
  IconPin,
  IconPlayerPlay,
  IconPlus,
  IconRosetteDiscountCheck,
  IconSearch,
  IconSettings,
  IconShare,
  IconShoppingCart,
  IconShoppingCartPlus,
  IconToolsKitchen2,
  IconSoup,
  IconStar,
  IconStarFilled,
  IconSun,
  IconSunMoon,
  IconTemperature,
  IconTextDecrease,
  IconTextIncrease,
  IconTrash,
  IconUser,
  IconUserPlus,
  IconWorld,
  IconX,
  IconHomeFilled,
  IconSearchFilled,
  IconShoppingCartFilled,
  IconToolsKitchen2Filled,
  IconUserFilled,
  IconVideo,
  IconSquareRoundedPlus,
  IconSquareRoundedPlusFilled,
  IconBrandAndroid,
  IconLanguage,
  IconRuler2,
  IconWifiOff,
  IconArrowNarrowRight,
  IconClockBolt,
  IconUsers,
  IconUserCheck,
  IconChartBar,
  IconTrendingUp,
  IconSparkles,
  IconAward,
  IconCards,
  IconArrowBackUp,
  IconRotate2,
} from "@tabler/icons-react";

function thin(Base: Icon) {
  function ThinIcon({ size = 20, stroke = 1.5, ...props }: IconProps) {
    return <Base size={size} stroke={stroke} aria-hidden focusable={false} {...props} />;
  }
  ThinIcon.displayName = Base.displayName;
  return ThinIcon;
}

export const BellIcon = thin(IconBell);
export const ReactionAddIcon = thin(IconMoodPlus);
/** "See all": points the way the page reads (flip it with `rtl:-scale-x-100`). */
export const ArrowNarrowIcon = thin(IconArrowNarrowRight);
// Home section titles.
export const QuickIcon = thin(IconClockBolt);
export const FollowingIcon = thin(IconUsers);
export const PeopleIcon = thin(IconUsers);
export const DifficultyIcon = thin(IconChartBar);
export const TrendingIcon = thin(IconTrendingUp);
export const NewestIcon = thin(IconSparkles);
export const WeekPickIcon = thin(IconAward);
export const ActivityIcon = thin(IconFlame);
export const DeviceIcon = thin(IconDeviceDesktop);
export const MoonIcon = thin(IconMoon);
export const SunIcon = thin(IconSun);
export const SunMoonIcon = thin(IconSunMoon);
export const BookIcon = thin(IconBook);
export const BookmarkIcon = thin(IconBookmark);
export const BookmarkFilledIcon = thin(IconBookmarkFilled);
export const CheckIcon = thin(IconCheck);
export const ChefHatIcon = thin(IconChefHat);
export const ChevronDownIcon = thin(IconChevronDown);
export const ClockIcon = thin(IconClock);
export const CloseIcon = thin(IconX);
export const ConfettiIcon = thin(IconConfetti);
export const EditIcon = thin(IconPencil);
export const FlagIcon = thin(IconFlag);
export const DotsIcon = thin(IconDots);
export const PrinterIcon = thin(IconPrinter);
export const FolderIcon = thin(IconFolder);
export const GripIcon = thin(IconGripVertical);
export const ForkIcon = thin(IconGitFork);
export const FullscreenIcon = thin(IconMaximize);
export const ExitFullscreenIcon = thin(IconMinimize);
export const HeartIcon = thin(IconHeart);
export const HeartFilledIcon = thin(IconHeartFilled);
export const HomeIcon = thin(IconHome);
export const HomeFilledIcon = thin(IconHomeFilled);
export const LinkIcon = thin(IconLink);
export const LogoutIcon = thin(IconLogout);
export const MenuIcon = thin(IconMenu2);
export const CommentIcon = thin(IconMessageCircle);
/** Points back toward the start of the line: right in Hebrew, left in English. */
export const BackIcon = thin(IconArrowRight);
export const MinusIcon = thin(IconMinus);
export const PhotoIcon = thin(IconPhoto);
export const PinIcon = thin(IconPin);
export const PlayIcon = thin(IconPlayerPlay);
export const PlusIcon = thin(IconPlus);
export const RosetteCheckIcon = thin(IconRosetteDiscountCheck);
export const SearchIcon = thin(IconSearch);
export const SearchFilledIcon = thin(IconSearchFilled);
export const SettingsIcon = thin(IconSettings);
export const ShareIcon = thin(IconShare);
export const CartIcon = thin(IconShoppingCart);
export const CartFilledIcon = thin(IconShoppingCartFilled);
export const CartPlusIcon = thin(IconShoppingCartPlus);
export const PantryIcon = thin(IconToolsKitchen2);
export const PantryFilledIcon = thin(IconToolsKitchen2Filled);
export const NewRecipeIcon = thin(IconSquareRoundedPlus);
export const NewRecipeFilledIcon = thin(IconSquareRoundedPlusFilled);
export const SoupIcon = thin(IconSoup);
export const StarIcon = thin(IconStar);
export const StarFilledIcon = thin(IconStarFilled);
export const TemperatureIcon = thin(IconTemperature);
export const TextSmallerIcon = thin(IconTextDecrease);
export const TextLargerIcon = thin(IconTextIncrease);
export const TrashIcon = thin(IconTrash);
export const UserIcon = thin(IconUser);
export const UserFilledIcon = thin(IconUserFilled);
export const VideoIcon = thin(IconVideo);
export const UserPlusIcon = thin(IconUserPlus);
export const UserCheckIcon = thin(IconUserCheck);
export const WebsiteIcon = thin(IconWorld);
export const InstagramIcon = thin(IconBrandInstagram);
export const TiktokIcon = thin(IconBrandTiktok);
export const YoutubeIcon = thin(IconBrandYoutube);
export const FacebookIcon = thin(IconBrandFacebook);
export const XBrandIcon = thin(IconBrandX);
export const EyeIcon = thin(IconEye);
export const LockIcon = thin(IconLock);
export const EyeOffIcon = thin(IconEyeOff);

export const AllCategoriesIcon = thin(IconLayoutGrid);

// The about page's short list of extras.
export const AndroidIcon = thin(IconBrandAndroid);
export const LanguageIcon = thin(IconLanguage);
export const RulerIcon = thin(IconRuler2);
export const WifiOffIcon = thin(IconWifiOff);
export const SwipeIcon = thin(IconCards);
export const UndoIcon = thin(IconArrowBackUp);
export const FlipIcon = thin(IconRotate2);
