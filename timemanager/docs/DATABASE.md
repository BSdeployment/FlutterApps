# SQLite / Drift — סכימה לוגית מוצעת
לא DDL סופי. UUID או מזהה יציב אחר; זמנים בפועל UTC integer milliseconds, משכים integer milliseconds; תכנון מקומי כולל תאריך, שעה, IANA timezone. null לזמן פתוח, לא 0. Foreign keys פעילים.

| טבלה | שדות מרכזיים מוצעים |
|---|---|
| activity_definitions | id,name,description,color,icon,timer_type,target,min,max,priority,start_mode,created_at,updated_at,archived_at |
| routine_templates | id,name,description,block_mode,budget,updated_at |
| template_activities | id,template_id,definition_id?,sort_order,configuration_snapshot,offset |
| template_dependencies | id,template_id,predecessor_id,successor_id,relation,offset |
| time_blocks | id,name,mode,local_date,start_local,end_local,timezone,budget,template_id?,recurrence_id?,implicit,revision |
| planned_activities | id,block_id,definition_id?,name,description,sort_order,timer_type,duration,min,max,priority,start_mode,scheduling_mode,offset |
| activity_dependencies | id,block_id,predecessor_id,successor_id,relation,offset |
| recurrence_rules | id,rule,local_anchor,timezone,source_block_id |
| recurrence_exceptions | id,rule_id,occurrence_key,action,replacement_block_id? |
| execution_sessions | id,block_id,started_at,ended_at,status,original_budget,current_budget,original_plan_snapshot,revision |
| session_activities | id,session_id,planned_activity_id?,configuration_snapshot,sort_order,live_offset,status |
| activity_executions | id,session_activity_id,started_at,ended_at,original_duration,allocated_duration,timer_state,result,notes |
| execution_intervals | id,execution_id,type,start_at,end_at?,clock_metadata? |
| session_intervals | id,session_id,type,start_at,end_at? |
| pending_decisions | id,session_id,session_activity_id?,type,occurred_at,state,payload |
| reminder_rules | id,owner_reference,event,offset,enabled,sound_id?,vibration,visual |
| scheduled_notifications | id,logical_key,platform_id,due_at,revision,state |
| sound_assets | id,display_name,relative_path,mime_type |
| user_settings | key,value,version |

owner_reference: להכריע בין FK מפורשים עם CHECK לבין טבלאות קישור; לא להשאיר polymorphic FK ללא תקינות. תלות session עשויה לדרוש session_dependencies או snapshot מובנה. אינדקסים: תאריכי מסגרות, session/block, intervals/execution, decisions/session/state, notifications/due; unique occurrence key לכל סדרה; unique partial index למסגרת פעילה אחת; unique session_activity_id לביצוע אם אין retry פנימי. אין cascade ממקור להיסטוריה; cascade רק לילדים שאין להם היסטוריה עצמאית. שמירת תוכנית מקורית בפורמט JSON עם schema version מוצעת.

מיגרציות קדימה עם בדיקות מגיבויים ישנים. גיבוי באמצעות snapshot עקבי של SQLite (לא העתקת קובץ פתוח תוך התעלמות מ-WAL). שחזור staging, בדיקת integrity, schema version, נתיבים וקבצים, החלפה אטומית ככל האפשר, rollback במקרה כשל, reconciliation להתראות. גיבוי ידני כולל DB והגדרות וקובצי שמע; CSV UTF-8 עם escaping והגנה מפני formula injection; JSON עם גרסה. אין ייצוא אוטומטי. Undo/Redo בתכנון: פקודות הפיכות/תמונות לפני ואחרי, פעולה מורכבת אחת; התמדה בין הפעלות לא הוחלטה. אין טיוטות; עריכה זמנית בזיכרון אינה טיוטה שמורה.
