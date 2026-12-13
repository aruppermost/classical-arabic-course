# Classical Arabic Grammar course

A course app for Classical Arabic grammar, built with Flutter so the same code
runs on **Windows** and **Android** (and later iPhone, Mac or the web).

Levels follow the classical texts: 0 Foundations, 1 Al-Ajurrumiyya,
2 Mutammimat al-Ajurrumiyya, 3 Qatr al-Nada, 4 Shudhur al-Dhahab,
5 Alfiyya with Ibn Aqil. Level 1 has its first five lessons.

## Getting the app without installing anything

Every push to GitHub builds both apps automatically (see `.github/workflows/build.yml`).

1. Open the repository on GitHub and click **Actions**, then the latest **Build** run.
2. Scroll to **Artifacts** and download:
   - `ClassicalArabic-Windows`: unzip it (twice), then double-click `ClassicalArabic.exe`.
     Windows may show "Windows protected your PC": click **More info**, then **Run anyway**.
   - `ClassicalArabic-Android`: unzip it to get `ClassicalArabic-Android.apk`.
     Copy it to your phone, open it, and allow "Install unknown apps" when asked.

## Running from the code on Windows (for development)

1. Install [Flutter](https://docs.flutter.dev/get-started/install/windows/desktop)
   and **Visual Studio 2022** with the "Desktop development with C++" workload.
2. In a terminal, in this folder: `flutter pub get` then `flutter run -d windows`.
3. For an Android phone: install Android Studio, turn on USB debugging on the
   phone, plug it in, then `flutter run`.

## Where things are

| Path | What it holds |
|---|---|
| `assets/content/levels.json` | The list of levels. A level with `"file": null` shows as "Coming soon". |
| `assets/content/level1_ajurrumiyya.json` | Level 1 lessons: matn, explanation, key terms, examples, quiz. |
| `assets/content/sources.json` | Source record for each classical text, and font credits. |
| `assets/fonts/` | Amiri and Noto Naskh Arabic (SIL Open Font License; licence files beside them). |
| `lib/` | The app code. `lib/screens/` has one file per screen. |
| `test/` | Automated checks, including a check that every quiz answer is valid. |

## Adding a lesson

Copy a lesson block in the level's JSON file and change it. Each quiz question has
`options` and `answer`, where `answer` counts from 0 (0 is the first option).
Matn lines with `"heading": true` are shown as chapter headings.
Run `flutter test` afterwards: it catches broken files and wrong answer numbers.

## Copyright rules for content

- Use only the classical matn (author long dead). Never copy a modern editor's
  headings, harakat, footnotes, layout or commentary.
- Harakat, translations, explanations and quizzes are written for this app.
- Add a record to `assets/content/sources.json` for every new text.
