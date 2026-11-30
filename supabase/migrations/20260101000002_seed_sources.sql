-- Données initiales (sources, PAS de fausses offres)
insert into public.sources (name, website_url, source_type, integration_type, is_active) values
('ReliefWeb','https://reliefweb.int','ngo','api',true),
('Emploi.mg','https://www.emploi.mg','job_board','manual_link',true),
('Offres ONG Madagascar','https://reliefweb.int/jobs','ngo','api',true)
on conflict do nothing;
