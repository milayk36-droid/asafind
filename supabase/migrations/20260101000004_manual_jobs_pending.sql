-- AsaFind Phase 11 - Offres manuelles en attente de validation
-- Permet status='pending' pour les offres proposees manuellement. Elles ne sont PAS visibles en lecture publique tant que non validees.
alter table public.jobs drop constraint if exists jobs_status_check;
alter table public.jobs add constraint jobs_status_check check (status in ('active','expired','removed','pending'));
-- RLS deja : lecture publique uniquement status='active', donc pending reste invisible. Parfait.
