# מודל דומיין מוצע
הפרדה: Definition → Template → Plan → Execution. פעילות במאגר אינה שיבוץ; שיבוץ אינו ביצוע. תמונת תוכנית מקורית נשמרת לכל הפעלה, תוכנית חיה נפרדת, ומקטעי ביצוע בפועל נפרדים.

```mermaid
erDiagram
 ACTIVITY_DEFINITION o|--o{ PLANNED_ACTIVITY : source
 ACTIVITY_DEFINITION o|--o{ TEMPLATE_ACTIVITY : source
 ROUTINE_TEMPLATE ||--o{ TEMPLATE_ACTIVITY : contains
 TIME_BLOCK ||--o{ PLANNED_ACTIVITY : contains
 TIME_BLOCK ||--o{ EXECUTION_SESSION : runs
 EXECUTION_SESSION ||--o{ SESSION_ACTIVITY : contains
 SESSION_ACTIVITY ||--o| ACTIVITY_EXECUTION : records
 ACTIVITY_EXECUTION ||--o{ EXECUTION_INTERVAL : measures
 EXECUTION_SESSION ||--o{ SESSION_INTERVAL : measures
 EXECUTION_SESSION ||--o{ PENDING_DECISION : waits
```

TimeBlock: day/range/budget/implicit; implicit open activity may have no deadline. DayPlan יכול להיות תצוגה מחושבת ולא טבלה. RecurrenceRule ו-RecurrenceException מייצגים סדרה וחריגים. ActivityDependency מוצע לקשרי start/end + offset; מניעת מעגלים. חפיפה מותרת רק לפי הגדרת משתמש, לא אילוצי תאימות. ReminderRule שייך להגדרה/תבנית/שיבוץ/מופע לפי הצורך; SoundAsset קובץ מקומי. PendingDecision מצב מתמשך ולא חלון UI.

כללים: מזהים יציבים; משך חיובי כאשר קצוב; min ≤ target ≤ max; אין מסגרת מקוננת; לכל היותר session אחד שאינו סגור (גם paused/awaiting); אין התחלה חדשה בזמן השהיה או החלטה ממתינה; שיבוץ חוזר מקבל מזהה נפרד; מחיקת מקור לא מוחקת היסטוריה. הצעה: archive למקור בשימוש, snapshot לשדות מוצגים. אין צורך בטבלת revisions מלאה אם snapshot מספיק. היקף שינוי במאגר נבחר בכל שינוי. היסטוריה מתוקנת ישירות ללא audit של ערכים ישנים.
