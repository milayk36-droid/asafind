# 4. Modèle de données (PostgreSQL)

Tables : sources, jobs, profiles, security_questions, favorites, saved_searches, notifications, sync_logs
Voir sql/01_schema.sql pour DDL complet.

## Points clés
- jobs.external_id + source_id UNIQUE (déduplication)
- jobs.status : active / expired / removed, last_verified_at
- profiles.id = auth.users.id, username UNIQUE (citext), email UNIQUE
- security_questions : user_id UNIQUE, question (texte choisi parmi liste), answer_hash (argon2/bcrypt via Edge Function, JAMAIS en clair, JAMAIS lisible client, RLS : aucune lecture directe)
- favorites (user_id, job_id) UNIQUE
- saved_searches : keywords, location, category, employment_type, work_mode, notifications_enabled
- notifications : is_read, déduplication par (user_id, job_id, type)
- sync_logs : traçabilité connecteurs
- Index : jobs(title), jobs(location), jobs(published_at), jobs(source_id), jobs(status)
- RLS : jobs/sources lecture publique active ; profiles/favorites/saved_searches/notifications = owner only ; security_questions = NO SELECT client, accès via fonction SECURITY DEFINER uniquement.
