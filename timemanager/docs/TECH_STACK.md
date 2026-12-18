# Stack מוצע — לא נבדק בפועל
Flutter/Dart מועדף על MAUI בשל GUI עשיר, התאמה למובייל ולמחשב ואפשרות Linux. אין צורך ב-Rust כרגע; רק אם מדידה עתידית תצדיק זאת. אין שרת.

| צורך | מועמד |
|---|---|
| UI | Flutter Material 3 |
| State | Riverpod |
| Persistence | Drift + SQLite |
| Navigation | go_router |
| Localization | flutter_localizations, intl |
| Time zones | timezone |
| Notifications | flutter_local_notifications + native adapters |
| Desktop windows | window_manager + פתרון multi-window שייבדק |
| Charts | fl_chart |
| Calendar | table_calendar או תצוגה מותאמת; ספק לוח עברי מקומי לבחירה |
| Files | file_picker/path_provider או חלופות מתאימות |
| Models | freezed/json_serializable רק אם מוצדק |
| Tests | test, flutter_test, integration_test |

לא נקבעו גרסאות. לפני בחירה לבדוק תחזוקה, רישיון, פלטפורמות, הרשאות, תעבורה, תאימות SDK, איכות RTL, גודל, בדיקות. window_manager לבדו אינו מבטיח חלונות מרובים. לבצע ניסויי היתכנות ממוקדים אחרי אישור כתיבת קוד: התראות כשהאפליקציה סגורה, צליל אישי, רטט, פתיחת מסך מהתראה, חלון צף ו-state משותף, לוח עברי וחגים, drag במגע, גיבוי ושחזור בין מכשירים. אין צורך ב-Linux כתנאי לשחרור ראשוני. iOS דורש סביבת build מתאימה עם macOS/Xcode.
