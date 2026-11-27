# Gole example app

One app that shows `gole_core`, `flutter_gole` and `flutter_gole_charts` at work.

| Tab | What it shows |
| --- | --- |
| Basics | Type a number and see it in Gole, with its pairs and the symbol count |
| Widgets | Every widget of `flutter_gole` and `flutter_gole_charts` |
| Label | A shipping label with a 19-digit tracking number |
| Invoice | An invoice table with two decimals |
| Departures | A departure board with a live clock |
| Charts | A line chart and a bar chart with Gole axis titles, tooltips and legend |

The button in the app bar switches every screen between the Ligature and the PUA build of the font.

## Run

The platform folders are not kept in the repository. Create them once, then run:

```sh
flutter create --empty --platforms=web,android .
flutter run -d chrome
```

Run `flutter pub get` in the repository root first; this app is a member of the workspace.
