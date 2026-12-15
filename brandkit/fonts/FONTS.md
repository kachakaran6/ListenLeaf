# Fonts

| Family | Role | Status in this kit |
|---|---|---|
| Poppins (300/400/500/700) | headings | **bundled** in `fonts/Poppins/` |
| Inter (400/500/600/700) | body/UI | **bundled** in `fonts/Inter/` |
| Noto Sans Devanagari | Hindi | **NOT bundled** - run `fonts/scripts/fetch_fonts.ps1` (Windows) or `.sh` |
| Noto Sans Gujarati | Gujarati | **NOT bundled** - same script |
| Atkinson Hyperlegible (400/700) | dyslexia-friendly option | **NOT bundled** - same script |

Why not bundled: the kit was assembled in an offline sandbox that had Poppins and Inter only. The script pulls the other three once from the official Google Fonts repository. If a URL 404s, download the family from fonts.google.com and save it under the same file name.
All five families are licensed under the SIL Open Font License 1.1 (free to bundle in an app). Keep each family's OFL text in `assets/fonts/licenses/` when copying.

Decision: Atkinson Hyperlegible is the dyslexia-friendly font (OpenDyslexic dropped: Atkinson was designed for legibility, has a proper bold, and is OFL). Logged in DECISIONS.md.

## pubspec.yaml snippet
```yaml
flutter:
  uses-material-design: true
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins/Poppins-Light.ttf
          weight: 300
        - asset: assets/fonts/Poppins/Poppins-Regular.ttf
          weight: 400
        - asset: assets/fonts/Poppins/Poppins-Medium.ttf
          weight: 500
        - asset: assets/fonts/Poppins/Poppins-Bold.ttf
          weight: 700
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter/Inter-Regular.otf
          weight: 400
        - asset: assets/fonts/Inter/Inter-Medium.otf
          weight: 500
        - asset: assets/fonts/Inter/Inter-SemiBold.otf
          weight: 600
        - asset: assets/fonts/Inter/Inter-Bold.otf
          weight: 700
    - family: NotoSansDevanagari
      fonts:
        - asset: assets/fonts/NotoSansDevanagari/NotoSansDevanagari-Variable.ttf
    - family: NotoSansGujarati
      fonts:
        - asset: assets/fonts/NotoSansGujarati/NotoSansGujarati-Variable.ttf
    - family: AtkinsonHyperlegible
      fonts:
        - asset: assets/fonts/AtkinsonHyperlegible/AtkinsonHyperlegible-Regular.ttf
          weight: 400
        - asset: assets/fonts/AtkinsonHyperlegible/AtkinsonHyperlegible-Bold.ttf
          weight: 700
```
The Noto variable fonts render at their default weight; if bold regional text looks too light, swap in static Medium/Bold files.
Poppins has no SemiBold in this kit: use w500 or w700.
