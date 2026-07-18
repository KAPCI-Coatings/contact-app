/// Fill these in with your own Cloudinary account details before running
/// the app. Create a free account at https://cloudinary.com, then:
///
/// 1. Your cloud name is shown on the Cloudinary dashboard home page.
/// 2. Create an UNSIGNED upload preset:
///    Settings -> Upload -> Upload presets -> Add upload preset
///    -> Signing Mode: Unsigned -> (optionally) set a folder like
///    "contact_app" -> Save, then copy its name below.
///
/// Unsigned presets are used here because this is a client-only app with no
/// backend server to hold a Cloudinary API secret. Unsigned uploads are
/// fine for a personal/small-team app; if you need tighter control (e.g.
/// per-user upload quotas, moderation), move uploads behind a small
/// Cloud Function that does a signed upload instead.
class CloudinaryConfig {
  static const String cloudName = 'YOUR_CLOUD_NAME';
  static const String uploadPreset = 'YOUR_UNSIGNED_UPLOAD_PRESET';

  static bool get isConfigured =>
      cloudName != 'YOUR_CLOUD_NAME' && uploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET';

  static Uri get uploadUrl =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
}
