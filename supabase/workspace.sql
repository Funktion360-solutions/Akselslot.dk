-- Applied migration in Funktion360. Do not rerun.
begin;
create table akselslot.workspace_items (
 id uuid primary key default gen_random_uuid(),
 kind text not null check (kind in ('idea','source')),
 title text not null check(length(trim(title)) between 1 and 300),
 category text not null default '',
 notes text not null default '',
 link text not null default '' check(link='' or link ~* '^https?://'),
 stage text not null default 'idea' check(stage in ('idea','research','writing','ready','archived')),
 due_date date,
 updated_at timestamptz not null default now()
);
create table akselslot.cv_entries (
 id uuid primary key default gen_random_uuid(),
 section text not null check(section in ('role','work','education')),
 title text not null check(length(trim(title)) between 1 and 300),
 org text not null default '',
 period text not null default '',
 description text not null default '',
 state text not null default 'previous' check(state in ('previous','current','future')),
 position integer not null default 100,
 visible boolean not null default false,
 updated_at timestamptz not null default now()
);
alter table akselslot.workspace_items enable row level security;
alter table akselslot.cv_entries enable row level security;
revoke all on akselslot.workspace_items,akselslot.cv_entries from public,anon,authenticated;
grant select,insert,update,delete on akselslot.workspace_items,akselslot.cv_entries to authenticated;
grant select on akselslot.cv_entries to anon;
create policy workspace_admin on akselslot.workspace_items for all to authenticated using ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true') with check ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true');
create policy cv_admin on akselslot.cv_entries for all to authenticated using ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true') with check ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true');
create policy cv_public on akselslot.cv_entries for select to anon,authenticated using (visible);
create trigger workspace_touch before update on akselslot.workspace_items for each row execute function akselslot.editorial_touch();
create trigger cv_touch before update on akselslot.cv_entries for each row execute function akselslot.editorial_touch();
insert into akselslot.cv_entries(section,title,org,period,description,state,position,visible) values
('role','Valgt studenterrepræsentant','Studienævnet · Socialrådgiveruddannelsen, AAU','Tiltrædelse 1. februar 2027','Valgt ved kampvalg. Fokus på overgangen mellem studieordningerne, gennemsigtighed og tydeligere kommunikation om uddannelsen.','future',10,true),
('role','Bestyrelsesmedlem','Social Videnskabelig Forening (SoFiA)','Oktober 2026 – nu','Studenterforeningsliv, faglige fællesskaber og arrangementer. Moderator ved SoFiA & Monopolet i november 2026.','current',20,true),
('role','Hovedbestyrelsesmedlem','Danske Skoleelever','Tidligere','Nationalt elevdemokrati og organisatorisk bestyrelsesarbejde.','previous',30,true),
('role','Lokalbestyrelsesformand','Danske Skoleelever · Himmerland','Tidligere','Lokalt elevdemokrati og ledelse af foreningsarbejde.','previous',40,true),
('role','Elevdemokratisk engagement','Aalborg Fælleselevråd','Tidligere','Engagement i elevernes repræsentation og indflydelse.','previous',50,true),
('work','Selvstændig','SlotWebBureau','Tidligere · Virksomheden er ophørt','Udvikling af hjemmesider og digitale løsninger, kundedialog og drift af egen virksomhed.','previous',10,true),
('education','Professionsbachelor i socialrådgivning','Aalborg Universitet','September 2025 – nu','Socialt arbejde, jura, samfundsvidenskab og psykologi.','current',10,true),
('education','Højere forberedelseseksamen (HF)','Aalborg Katedralskole','Afsluttet juni 2025','','previous',20,true);
commit;