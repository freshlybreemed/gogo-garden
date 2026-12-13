-- Optional Instagram handle on listener profiles: asked at sign-up, editable on /account,
-- shown as a link on /u/<handle>. Stored without the @, lowercase (IG handles: a-z 0-9 . _ , max 30).

alter table public.profiles add column if not exists instagram text;
alter table public.profiles drop constraint if exists profiles_instagram_format;
alter table public.profiles add constraint profiles_instagram_format
  check (instagram is null or instagram ~ '^[a-z0-9._]{1,30}$');

-- "@Name", "instagram.com/name/", "https://www.instagram.com/name?igsh=…" -> "name"; anything else -> null.
create or replace function public.clean_instagram(raw text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case when c ~ '^[a-z0-9._]{1,30}$' then c end
  from (
    select lower(regexp_replace(regexp_replace(trim(coalesce(raw, '')),
             '^(https?://)?(www\.)?(instagram\.com|instagr\.am)/', '', 'i'),
             '^@|[/?#].*$', '', 'g')) as c
  ) s
$$;

-- New users: also keep the Instagram they gave at sign-up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  full_name text := nullif(trim(new.raw_user_meta_data ->> 'full_name'), '');
begin
  insert into public.profiles (id, display_name, handle, instagram)
  values (new.id, coalesce(full_name, split_part(new.email, '@', 1)), public.free_handle(full_name),
          public.clean_instagram(new.raw_user_meta_data ->> 'instagram'));
  return new;
end;
$$;
