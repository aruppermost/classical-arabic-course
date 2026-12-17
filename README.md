# Classical Arabic Grammar course

A course app for Classical Arabic grammar, built with Flutter so the same code
runs on **Windows** and **Android** (and later iPhone, Mac or the web).

Courses follow the classical texts. The current focus is **Lāmiyyat al-Afʿāl**
(Ibn Mālik's poem on the verb), then the grammar track: Foundations,
Al-Ajurrumiyya, Mutammimat al-Ajurrumiyya, Qatr al-Nada, Shudhur al-Dhahab and
the Alfiyya with Ibn Aqil. Lāmiyya has 4 lessons (verses 1–6) and Ajurrumiyya 5.

The app works like an online-course platform: a course catalogue, a course page
with its curriculum, a lesson player with a resizable sidebar, quizzes, progress
and a certificate. Reading colours (old-paper by default), panel order and the
place you left off are saved on the device.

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
| `assets/content/courses.json` | The course list, in catalogue order. `"featured": true` puts a course under "Your current focus"; `"file": null` shows "Coming soon". |
| `assets/content/lamiyya_afal.json` | Lāmiyya sections and lessons. A verse has `ar` (first half) and `ar2` (second half). |
| `assets/content/ajurrumiyya.json` | Ajurrumiyya sections and lessons: matn, explanation, key terms, examples, quiz. |
| `assets/content/sources.json` | Source record for each classical text, and font credits. |
| `assets/fonts/` | Amiri and Noto Naskh Arabic (SIL Open Font License; licence files beside them). |
| `lib/` | The app code. `lib/screens/` has one file per screen. |
| `test/` | Automated checks, including a check that every quiz answer is valid. |

## Adding a lesson

Copy a lesson block in the course's JSON file and change it. Each quiz question has
`options` and `answer`, where `answer` counts from 0 (0 is the first option).
Matn lines with `"heading": true` are shown as chapter headings.
Run `flutter test` afterwards: it catches broken files and wrong answer numbers.

## Copyright rules for content

- Use only the classical matn (author long dead). Never copy a modern editor's
  headings, harakat, footnotes, layout or commentary.
- Harakat, translations, explanations and quizzes are written for this app.
- Add a record to `assets/content/sources.json` for every new text.
