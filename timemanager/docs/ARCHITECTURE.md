# ארכיטקטורה מוצעת
Modular Monolith + Clean Architecture. אפליקציה אחת, מסד מקומי אחד, ללא microservices או מערכת plugins דינמית. Feature-first; לא לכפות ארבע שכבות על מודול קטן.

```mermaid
flowchart TD
 UI[Flutter presentation] --> APP[Application use cases]
 APP --> DOMAIN[Pure Dart domain]
 APP --> PORTS[Repository and platform ports]
 INFRA[Drift and OS adapters] --> PORTS
```

| מודול | אחריות / חוזה מוצע |
|---|---|
| calendar | תצוגות, המרות עבריות, חזרתיות לועזית |
| activities | ActivityService: הגדרות ושינוי לפי היקף נבחר |
| templates | TemplateService: שמירה והפקת תוכנית |
| planning | PlanningService: עריכה, Undo/Redo, שיבוץ |
| scheduling | SchedulingService: חישוב סדר וזמנים, בדיקת תלויות |
| allocation | AllocationService: הצעה ללא כתיבה |
| execution | ExecutionService: פקודות התחלה/השהיה/סיום והחלטות |
| time_measurement | ClockPort: UTC, monotonic, חישוב מקטעים |
| notifications | NotificationPort: תזמון/ביטול/התאמת יכולות |
| history | HistoryService: שאילתות ותיקונים |
| statistics | StatisticsService: חישוב מדדים מהיסטוריה |
| settings | העדפות, לוקליזציה, ערכות עיצוב |
| backup | גיבוי עקבי, שחזור, ייצוא |

תיקיות מוצעות: lib/app, lib/core, lib/modules/<module>/{domain,application,data,presentation} לפי צורך; assets, test, integration_test, docs. Composition root מחבר מתאמים. UI לא כותב SQL. Domain אינו תלוי ב-Flutter/Riverpod/Drift. מנועי תזמון והקצאה פונקציות טהורות ככל האפשר. פקודות ביצוע מסודרות דרך בעל מצב יחיד גם בחלון צף; אין טיימרים עצמאיים בחלונות. אירועים פנימיים כגון ActivityCompleted מאפשרים מודולים עתידיים לצרוך מידע בלי תלות הפוכה; אין צורך ב-Event Sourcing מלא.

טרנזקציה אחת לשינוי עסקי; התראות OS אינן חלק מטרנזקציית SQLite ולכן נדרש reconciliation לאחר commit ובפתיחה. פקודות כפולות צריכות להיות idempotent או להידחות לפי גרסת מצב. הצעת הקצאה כוללת revision כדי למנוע אישור תוכנית מיושנת. כל אלה הצעות טכניות.
