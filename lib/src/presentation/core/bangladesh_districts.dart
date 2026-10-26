import 'ibadah_location.dart';

/// The 64 administrative districts of Bangladesh.
///
/// This is the default value of `IbadahWidget.locations`, so a widget that does
/// not pass a location list behaves exactly as it did before the package
/// supported other countries.
///
/// Pass your own list — of any countries — to show somewhere else:
///
/// ```dart
/// IbadahWidget(
///   locations: const [
///     IbadahLocation(city: 'Dhaka', country: 'Bangladesh'),
///     IbadahLocation(city: 'Mecca', country: 'Saudi Arabia'),
///   ],
///   ...
/// )
/// ```
const List<IbadahLocation> bangladeshDistricts = [
  IbadahLocation(city: "Bagerhat", country: "Bangladesh"),
  IbadahLocation(city: "Bandarban", country: "Bangladesh"),
  IbadahLocation(city: "Barguna", country: "Bangladesh"),
  IbadahLocation(city: "Barisal", country: "Bangladesh"),
  IbadahLocation(city: "Bhola", country: "Bangladesh"),
  IbadahLocation(city: "Bogura", country: "Bangladesh"),
  IbadahLocation(city: "Brahmanbaria", country: "Bangladesh"),
  IbadahLocation(city: "Chandpur", country: "Bangladesh"),
  IbadahLocation(city: "Chapai Nawabganj", country: "Bangladesh"),
  IbadahLocation(city: "Chattogram", country: "Bangladesh"),
  IbadahLocation(city: "Chuadanga", country: "Bangladesh"),
  IbadahLocation(city: "Cox's Bazar", country: "Bangladesh"),
  IbadahLocation(city: "Cumilla", country: "Bangladesh"),
  IbadahLocation(city: "Dhaka", country: "Bangladesh"),
  IbadahLocation(city: "Dinajpur", country: "Bangladesh"),
  IbadahLocation(city: "Faridpur", country: "Bangladesh"),
  IbadahLocation(city: "Feni", country: "Bangladesh"),
  IbadahLocation(city: "Gaibandha", country: "Bangladesh"),
  IbadahLocation(city: "Gazipur", country: "Bangladesh"),
  IbadahLocation(city: "Gopalganj", country: "Bangladesh"),
  IbadahLocation(city: "Habiganj", country: "Bangladesh"),
  IbadahLocation(city: "Jamalpur", country: "Bangladesh"),
  IbadahLocation(city: "Jashore", country: "Bangladesh"),
  IbadahLocation(city: "Jhalokathi", country: "Bangladesh"),
  IbadahLocation(city: "Jhenaidah", country: "Bangladesh"),
  IbadahLocation(city: "Joypurhat", country: "Bangladesh"),
  IbadahLocation(city: "Khagrachari", country: "Bangladesh"),
  IbadahLocation(city: "Khulna", country: "Bangladesh"),
  IbadahLocation(city: "Kishoreganj", country: "Bangladesh"),
  IbadahLocation(city: "Kurigram", country: "Bangladesh"),
  IbadahLocation(city: "Kushtia", country: "Bangladesh"),
  IbadahLocation(city: "Lakshmipur", country: "Bangladesh"),
  IbadahLocation(city: "Lalmonirhat", country: "Bangladesh"),
  IbadahLocation(city: "Madaripur", country: "Bangladesh"),
  IbadahLocation(city: "Magura", country: "Bangladesh"),
  IbadahLocation(city: "Manikganj", country: "Bangladesh"),
  IbadahLocation(city: "Meherpur", country: "Bangladesh"),
  IbadahLocation(city: "Moulvibazar", country: "Bangladesh"),
  IbadahLocation(city: "Munshiganj", country: "Bangladesh"),
  IbadahLocation(city: "Mymensingh", country: "Bangladesh"),
  IbadahLocation(city: "Naogaon", country: "Bangladesh"),
  IbadahLocation(city: "Narail", country: "Bangladesh"),
  IbadahLocation(city: "Narayanganj", country: "Bangladesh"),
  IbadahLocation(city: "Narsingdi", country: "Bangladesh"),
  IbadahLocation(city: "Natore", country: "Bangladesh"),
  IbadahLocation(city: "Netrokona", country: "Bangladesh"),
  IbadahLocation(city: "Nilphamari", country: "Bangladesh"),
  IbadahLocation(city: "Noakhali", country: "Bangladesh"),
  IbadahLocation(city: "Pabna", country: "Bangladesh"),
  IbadahLocation(city: "Panchagarh", country: "Bangladesh"),
  IbadahLocation(city: "Patuakhali", country: "Bangladesh"),
  IbadahLocation(city: "Pirojpur", country: "Bangladesh"),
  IbadahLocation(city: "Rajbari", country: "Bangladesh"),
  IbadahLocation(city: "Rajshahi", country: "Bangladesh"),
  IbadahLocation(city: "Rangamati", country: "Bangladesh"),
  IbadahLocation(city: "Rangpur", country: "Bangladesh"),
  IbadahLocation(city: "Satkhira", country: "Bangladesh"),
  IbadahLocation(city: "Shariatpur", country: "Bangladesh"),
  IbadahLocation(city: "Sherpur", country: "Bangladesh"),
  IbadahLocation(city: "Sirajganj", country: "Bangladesh"),
  IbadahLocation(city: "Sunamganj", country: "Bangladesh"),
  IbadahLocation(city: "Sylhet", country: "Bangladesh"),
  IbadahLocation(city: "Tangail", country: "Bangladesh"),
  IbadahLocation(city: "Thakurgaon", country: "Bangladesh"),
];

/// The same 64 districts as [bangladeshDistricts], with Bengali labels and
/// sorted in Bengali alphabetical order.
///
/// Only the labels are Bengali: `city` and `country` stay in English, because
/// they are what the prayer-time API geocodes. Swap lists with the locale and
/// the selected district is kept, since `IbadahWidget` matches locations by
/// city and country rather than by label:
///
/// ```dart
/// IbadahWidget(
///   currentLocale: locale,
///   locations: locale == 'bn' ? bangladeshDistrictsBn : bangladeshDistricts,
///   ...
/// )
/// ```
const List<IbadahLocation> bangladeshDistrictsBn = [
  IbadahLocation(
      city: "Cox's Bazar", country: "Bangladesh", label: "কক্সবাজার"),
  IbadahLocation(
      city: "Kishoreganj", country: "Bangladesh", label: "কিশোরগঞ্জ"),
  IbadahLocation(city: "Kurigram", country: "Bangladesh", label: "কুড়িগ্রাম"),
  IbadahLocation(city: "Cumilla", country: "Bangladesh", label: "কুমিল্লা"),
  IbadahLocation(city: "Kushtia", country: "Bangladesh", label: "কুষ্টিয়া"),
  IbadahLocation(city: "Khagrachari", country: "Bangladesh", label: "খাগড়াছড়ি"),
  IbadahLocation(city: "Khulna", country: "Bangladesh", label: "খুলনা"),
  IbadahLocation(city: "Gaibandha", country: "Bangladesh", label: "গাইবান্ধা"),
  IbadahLocation(city: "Gazipur", country: "Bangladesh", label: "গাজীপুর"),
  IbadahLocation(city: "Gopalganj", country: "Bangladesh", label: "গোপালগঞ্জ"),
  IbadahLocation(city: "Chattogram", country: "Bangladesh", label: "চট্টগ্রাম"),
  IbadahLocation(city: "Chandpur", country: "Bangladesh", label: "চাঁদপুর"),
  IbadahLocation(
      city: "Chapai Nawabganj", country: "Bangladesh", label: "চাঁপাইনবাবগঞ্জ"),
  IbadahLocation(city: "Chuadanga", country: "Bangladesh", label: "চুয়াডাঙ্গা"),
  IbadahLocation(city: "Joypurhat", country: "Bangladesh", label: "জয়পুরহাট"),
  IbadahLocation(city: "Jamalpur", country: "Bangladesh", label: "জামালপুর"),
  IbadahLocation(city: "Jhalokathi", country: "Bangladesh", label: "ঝালকাঠি"),
  IbadahLocation(city: "Jhenaidah", country: "Bangladesh", label: "ঝিনাইদহ"),
  IbadahLocation(city: "Tangail", country: "Bangladesh", label: "টাঙ্গাইল"),
  IbadahLocation(city: "Thakurgaon", country: "Bangladesh", label: "ঠাকুরগাঁও"),
  IbadahLocation(city: "Dhaka", country: "Bangladesh", label: "ঢাকা"),
  IbadahLocation(city: "Dinajpur", country: "Bangladesh", label: "দিনাজপুর"),
  IbadahLocation(city: "Naogaon", country: "Bangladesh", label: "নওগাঁ"),
  IbadahLocation(city: "Narail", country: "Bangladesh", label: "নড়াইল"),
  IbadahLocation(city: "Narsingdi", country: "Bangladesh", label: "নরসিংদী"),
  IbadahLocation(city: "Natore", country: "Bangladesh", label: "নাটোর"),
  IbadahLocation(
      city: "Narayanganj", country: "Bangladesh", label: "নারায়ণগঞ্জ"),
  IbadahLocation(city: "Nilphamari", country: "Bangladesh", label: "নীলফামারী"),
  IbadahLocation(city: "Netrokona", country: "Bangladesh", label: "নেত্রকোণা"),
  IbadahLocation(city: "Noakhali", country: "Bangladesh", label: "নোয়াখালী"),
  IbadahLocation(city: "Panchagarh", country: "Bangladesh", label: "পঞ্চগড়"),
  IbadahLocation(city: "Patuakhali", country: "Bangladesh", label: "পটুয়াখালী"),
  IbadahLocation(city: "Pabna", country: "Bangladesh", label: "পাবনা"),
  IbadahLocation(city: "Pirojpur", country: "Bangladesh", label: "পিরোজপুর"),
  IbadahLocation(city: "Faridpur", country: "Bangladesh", label: "ফরিদপুর"),
  IbadahLocation(city: "Feni", country: "Bangladesh", label: "ফেনী"),
  IbadahLocation(city: "Bogura", country: "Bangladesh", label: "বগুড়া"),
  IbadahLocation(city: "Barguna", country: "Bangladesh", label: "বরগুনা"),
  IbadahLocation(city: "Barisal", country: "Bangladesh", label: "বরিশাল"),
  IbadahLocation(city: "Bagerhat", country: "Bangladesh", label: "বাগেরহাট"),
  IbadahLocation(city: "Bandarban", country: "Bangladesh", label: "বান্দরবান"),
  IbadahLocation(
      city: "Brahmanbaria", country: "Bangladesh", label: "ব্রাহ্মণবাড়িয়া"),
  IbadahLocation(city: "Bhola", country: "Bangladesh", label: "ভোলা"),
  IbadahLocation(city: "Mymensingh", country: "Bangladesh", label: "ময়মনসিংহ"),
  IbadahLocation(city: "Magura", country: "Bangladesh", label: "মাগুরা"),
  IbadahLocation(city: "Madaripur", country: "Bangladesh", label: "মাদারীপুর"),
  IbadahLocation(city: "Manikganj", country: "Bangladesh", label: "মানিকগঞ্জ"),
  IbadahLocation(
      city: "Munshiganj", country: "Bangladesh", label: "মুন্সিগঞ্জ"),
  IbadahLocation(city: "Meherpur", country: "Bangladesh", label: "মেহেরপুর"),
  IbadahLocation(
      city: "Moulvibazar", country: "Bangladesh", label: "মৌলভীবাজার"),
  IbadahLocation(city: "Jashore", country: "Bangladesh", label: "যশোর"),
  IbadahLocation(city: "Rangpur", country: "Bangladesh", label: "রংপুর"),
  IbadahLocation(city: "Rangamati", country: "Bangladesh", label: "রাঙ্গামাটি"),
  IbadahLocation(city: "Rajbari", country: "Bangladesh", label: "রাজবাড়ী"),
  IbadahLocation(city: "Rajshahi", country: "Bangladesh", label: "রাজশাহী"),
  IbadahLocation(
      city: "Lakshmipur", country: "Bangladesh", label: "লক্ষ্মীপুর"),
  IbadahLocation(
      city: "Lalmonirhat", country: "Bangladesh", label: "লালমনিরহাট"),
  IbadahLocation(city: "Shariatpur", country: "Bangladesh", label: "শরীয়তপুর"),
  IbadahLocation(city: "Sherpur", country: "Bangladesh", label: "শেরপুর"),
  IbadahLocation(city: "Satkhira", country: "Bangladesh", label: "সাতক্ষীরা"),
  IbadahLocation(city: "Sirajganj", country: "Bangladesh", label: "সিরাজগঞ্জ"),
  IbadahLocation(city: "Sylhet", country: "Bangladesh", label: "সিলেট"),
  IbadahLocation(city: "Sunamganj", country: "Bangladesh", label: "সুনামগঞ্জ"),
  IbadahLocation(city: "Habiganj", country: "Bangladesh", label: "হবিগঞ্জ"),
];

/// The location a widget falls back to when no `initialLocation` is given and
/// nothing is cached.
///
/// Kept as Dhaka — the default before the package supported other countries —
/// so an existing `IbadahWidget()` opens on the same city it always has, even
/// though [bangladeshDistricts] is sorted alphabetically.
const IbadahLocation kDefaultIbadahLocation = IbadahLocation(
  city: "Dhaka",
  country: "Bangladesh",
);
