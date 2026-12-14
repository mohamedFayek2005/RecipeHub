# RecipeHub

RecipeHub is a Flutter recipe discovery app built for the ANU Mobile Programming project. It uses TheMealDB for live recipe search and Firebase for accounts, saved favorites, and text-based user recipes.

## Features

- Email and password sign-in, account creation, password reset, and sign-out.
- Live recipe search with loading, empty, offline, timeout, error, and retry states.
- Typed recipe results and recipe details, including ingredients and instructions.
- A real-time favorites list saved per user in Cloud Firestore.
- User-submitted text recipes saved to Cloud Firestore.
- Responsive Material 3 interface with Explore, Favorites, and Profile navigation.

## Project structure

```text
lib/
  models/       Recipe and user-recipe data models
  providers/    Riverpod API, auth, favorites, and user-recipe providers
  screens/      Auth, Explore, recipe details, favorites, profile, and forms
  services/     TheMealDB and Firebase data services
```

## Run locally

1. Install Flutter and Android Studio.
2. In the Firebase project configured by `lib/firebase_options.dart`, enable Email/Password under Authentication and create a Cloud Firestore database.
3. From this folder, deploy the included Firestore rules with `firebase deploy --only firestore:rules`.
4. Run `flutter pub get`, then `flutter run` from this directory.

The app is designed to run on Firebase's no-cost Spark plan and does not require Cloud Storage. User recipes are text-only; recipes from TheMealDB continue to include their provider-supplied photos.

The external recipe service is TheMealDB's free V1 API. No API key is needed for the documented test key used by this educational app.

## Submission checklist

- Keep generated `build/` and `.dart_tool/` directories out of Git; `.gitignore` already excludes them.
- Review Firebase client configuration before publishing. Never commit Firebase Admin SDK service-account keys.
- Prepare the project report, test results, a demo under five minutes, and an Android APK for the course submission.
