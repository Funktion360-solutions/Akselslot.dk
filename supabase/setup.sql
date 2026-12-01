-- Already applied to Funktion360; do not rerun without checking migration history.
begin;
create schema akselslot;
revoke all on schema akselslot from public;
grant usage on schema akselslot to anon, authenticated;
create table akselslot.editorial_articles (
 id uuid primary key default gen_random_uuid(),
 slug text not null unique check(slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
 title text not null check(length(trim(title))>0),
 category text not null,
 excerpt text not null default '',
 body text not null check(length(trim(body))>0),
 status text not null default 'draft' check(status in ('draft','published')),
 publish_at timestamptz,
 sources jsonb not null default '[]'::jsonb check(jsonb_typeof(sources)='array'),
 updated_at timestamptz not null default now(),
 check(status<>'published' or publish_at is not null)
);
alter table akselslot.editorial_articles enable row level security;
revoke all on akselslot.editorial_articles from anon, authenticated;
grant select on akselslot.editorial_articles to anon,authenticated;
grant insert,update on akselslot.editorial_articles to authenticated;
create policy public_published_read on akselslot.editorial_articles for select to anon, authenticated using (status='published' and publish_at<=now());
create policy editor_read on akselslot.editorial_articles for select to authenticated using ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true');
create policy editor_insert on akselslot.editorial_articles for insert to authenticated with check ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true');
create policy editor_update on akselslot.editorial_articles for update to authenticated using ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true') with check ((select auth.jwt()->'app_metadata'->>'akselslot_admin')='true');
create function akselslot.editorial_touch() returns trigger language plpgsql security invoker set search_path='' as $$begin new.updated_at=now();return new;end;$$;
revoke execute on function akselslot.editorial_touch() from public,anon,authenticated;
create trigger editorial_touch before update on akselslot.editorial_articles for each row execute function akselslot.editorial_touch();
create index editorial_public_idx on akselslot.editorial_articles(status,publish_at desc);
insert into akselslot.editorial_articles(slug,title,category,excerpt,body,status,publish_at) values ('valgt-til-studienaevnet','Jeg er blevet valgt ind i studienævnet','Studenterdemokrati','Efter et kampvalg har mine medstuderende givet mig mandat til at repræsentere dem.',$article$Efter et kampvalg har mine medstuderende givet mig mandat til at repræsentere dem. Det er jeg sgu både glad for og stolt af.

Jeg stillede ikke op for at få endnu en titel på mit CV. Jeg stillede op, fordi jeg mener, at vi som studerende skal have reel indflydelse på den uddannelse, vi bruger tre et halvt år af vores liv på.

Vi står over for en markant reform af socialrådgiveruddannelsen. Jeg er selv en del af den sidste årgang på den nuværende studieordning, og for mig er det afgørende, at vi ikke bliver glemt i overgangen til den nye uddannelse.

Udviklingen af en ny uddannelse må ikke ske på bekostning af kvaliteten af den eksisterende.

Samtidig vil jeg arbejde for større gennemsigtighed i studienævnets beslutninger, bedre kommunikation, tydeligere forventninger til blandt andet eksamener og en stærkere dialog på tværs af årgangene.

Studenterinddragelse skal ikke bare være et pænt ord i et referat. Det skal kunne mærkes i vores hverdag.

Jeg kommer ikke til at være enig i alt, og jeg har heller ikke tænkt mig at være det. Jeg mener, at det er sundt for enhver organisation og institution, at nogen tør stille de kritiske og til tider besværlige spørgsmål.

Det ansvar glæder jeg mig til at tage på mig.

Tak til alle jer, der har sat jeres kryds ved mig. Nu skal tilliden omsættes til handling.$article$,'published','2026-12-01 12:00:00+01');
commit;
-- Assign akselslot_admin=true only to the verified editor account.
-- Do not change global Auth settings in this shared project.
-- Add akselslot to the existing Data API exposed schema list without removing other schemas.
