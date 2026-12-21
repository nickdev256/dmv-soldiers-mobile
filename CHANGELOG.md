# Changelog

What changed in each version of the DMV Soldiers app.

## How versions work

The version lives in `pubspec.yaml`, e.g. `version: 1.0.0+3`:

- **1.0.0** is the version fans see (in the App Store, Google Play and on
  the Profile screen). It reads MAJOR.MINOR.PATCH.
- **+3** is the build number. It must go up for every build uploaded to
  the App Store or Google Play.

The app is on 1.0.0 and counts up from there with every update.

| Change | Bump | Example |
|---|---|---|
| Bug fixes, small tweaks | patch | 1.0.0 → 1.0.1 |
| New screens or features | minor | 1.0.1 → 1.1.0 |
| Very big change (a redesign) | major | 1.4.2 → 2.0.0 |

To bump, run this from `apps/mobile` and add a section below:

```bash
dart run tool/bump_version.dart patch
```

## 1.0.0 — December 16, 2026

- Light and dark themes; the choice is remembered.
- Redesigned Home, Games, Team, Profile, Settings, Notifications,
  Sponsors, Ask the Coach, Privacy and Terms screens.
- Loading skeletons, ready for live data.
- Team photos in page headers; the Home card cross-fades between the
  coach huddle and a lay-up shot.
- Register: country picker with flag and dial code (US by default).
- Sign in: slower logo animation; the phone hint shows +1.
- Onboarding: a fourth slide with the "We are DMV Soldiers" video.
- Guests can browse Home, Games, News and Team without an account;
  Profile, Account settings, Notifications, Partners and Ask the Coach
  ask them to sign in first (Nico).
- First launch: splash, then onboarding, then Home. Later launches go
  straight to Home.
- The app version is shown on the Profile screen.
- Profile card: basketball leather background.
- Onboarding is shown only once per device, even if closed halfway.

## 0.2.0 — December 14, 2026

- Sign in, register, one-time code and password reset with Supabase.
- Home dashboard, Games, Team and Profile screens.
- New logo, team photo and game clip.

## 0.1.0 — December 12, 2026

- First version: animated logo splash, photo and video onboarding.
- App icon and the name "DMV Soldiers".
