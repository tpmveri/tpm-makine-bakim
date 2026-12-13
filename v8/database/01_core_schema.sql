
-- TPM V8 isolated cloud schema. Fresh project; V7 untouched.
create schema if not exists tpm_private;
revoke all on schema tpm_private from public, anon, authenticated;
grant usage on schema tpm_private to authenticated;

create table public.tpm_profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text not null unique,
 full_name text not null default 'Yeni Kullanıcı',
 department text not null default 'Diğer',
 job_title text not null default '',
 role text not null default 'Kullanıcı'
   check (role in ('Yönetici','Üst Yönetim','Bakım Yönetici','Bakımcı','Operatör','Kalite','İSG Uzmanı','Kullanıcı')),
 active boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.tpm_profiles enable row level security;
revoke all on public.tpm_profiles from anon;
grant select, update on public.tpm_profiles to authenticated;

create function tpm_private.is_active() returns boolean language sql stable
security definer set search_path = ''
as $$ select exists (select 1 from public.tpm_profiles p where p.id=(select auth.uid()) and p.active) $$;
create function tpm_private.is_admin() returns boolean language sql stable
security definer set search_path = ''
as $$ select exists (select 1 from public.tpm_profiles p where p.id=(select auth.uid()) and p.active and p.role='Yönetici') $$;
create function tpm_private.is_manager() returns boolean language sql stable
security definer set search_path = ''
as $$ select exists (select 1 from public.tpm_profiles p where p.id=(select auth.uid()) and p.active and p.role in ('Yönetici','Üst Yönetim','Bakım Yönetici')) $$;
create function tpm_private.is_maintenance() returns boolean language sql stable
security definer set search_path = ''
as $$ select exists (select 1 from public.tpm_profiles p where p.id=(select auth.uid()) and p.active and (p.role in ('Yönetici','Üst Yönetim','Bakım Yönetici','Bakımcı') or p.department ilike '%bakım%' or p.department ilike '%bakim%')) $$;
create function tpm_private.user_role() returns text language sql stable
security definer set search_path = ''
as $$ select p.role from public.tpm_profiles p where p.id=(select auth.uid()) and p.active limit 1 $$;
revoke all on function tpm_private.is_active(), tpm_private.is_admin(), tpm_private.is_manager(), tpm_private.is_maintenance(), tpm_private.user_role() from public;
grant execute on function tpm_private.is_active(), tpm_private.is_admin(), tpm_private.is_manager(), tpm_private.is_maintenance(), tpm_private.user_role() to authenticated;

create function tpm_private.auth_profile_sync() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare v_is_owner boolean;
begin
  -- Never trust client supplied user_metadata for roles or access.
  v_is_owner := pg_catalog.lower(new.email)='tpmveridepo@gmail.com'
                and new.email_confirmed_at is not null;
  insert into public.tpm_profiles(id,email,full_name,role,active,department)
  values(new.id,pg_catalog.lower(new.email),
         pg_catalog.coalesce(pg_catalog.nullif(new.raw_user_meta_data->>'full_name',''),'Yeni Kullanıcı'),
         case when v_is_owner then 'Yönetici' else 'Kullanıcı' end,
         v_is_owner,
         case when v_is_owner then 'Bakım' else 'Diğer' end)
  on conflict (id) do update set
      email=excluded.email,
      role=case when v_is_owner then 'Yönetici' else public.tpm_profiles.role end,
      active=case when v_is_owner then true else public.tpm_profiles.active end;
  return new;
end $$;
revoke all on function tpm_private.auth_profile_sync() from public, anon, authenticated;
create trigger tpm_v8_auth_profile_insert after insert on auth.users
for each row execute function tpm_private.auth_profile_sync();
create trigger tpm_v8_auth_profile_confirm after update of email_confirmed_at, email on auth.users
for each row execute function tpm_private.auth_profile_sync();

create policy profiles_select on public.tpm_profiles for select to authenticated
using (id=(select auth.uid()) or (select tpm_private.is_active()) and active or (select tpm_private.is_admin()));
create policy profiles_admin_update on public.tpm_profiles for update to authenticated
using ((select tpm_private.is_admin()))
with check ((select tpm_private.is_admin()));

create function tpm_private.touch_row() returns trigger language plpgsql
set search_path = '' as $$ begin new.updated_at=now(); return new; end $$;

create table public.tpm_machines (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 name text not null,
 department text not null default '',
 line_name text not null default '',
 active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create trigger tpm_machines_touch before update on public.tpm_machines
for each row execute function tpm_private.touch_row();
alter table public.tpm_machines enable row level security;
grant select,insert,update,delete on public.tpm_machines to authenticated;
create policy machines_read on public.tpm_machines for select to authenticated
using ((select tpm_private.is_active()));
create policy machines_insert on public.tpm_machines for insert to authenticated
with check ((select tpm_private.is_manager()));
create policy machines_update on public.tpm_machines for update to authenticated
using ((select tpm_private.is_manager())) with check ((select tpm_private.is_manager()));
create policy machines_delete on public.tpm_machines for delete to authenticated
using ((select tpm_private.is_admin()));

create table public.tpm_faults (
 id uuid primary key default gen_random_uuid(),
 machine_id uuid references public.tpm_machines(id) on delete set null,
 machine_code text not null default '',
 machine_name text not null,
 department text not null default '',
 operator_name text not null default '',
 fault_type text not null default 'Diğer',
 description text not null default '',
 status text not null default 'Açık'
   check(status in ('Açık','Müdahalede','Kapalı')),
 occurred_at timestamptz not null default now(),
 claimed_by uuid references public.tpm_profiles(id) on delete set null,
 closed_at timestamptz,
 closing_note text not null default '',
 cost numeric(14,2) not null default 0 check (cost>=0),
 created_by uuid not null references public.tpm_profiles(id),
 updated_at timestamptz not null default now(),
 check ((status='Kapalı' and closed_at is not null) or (status<>'Kapalı' and closed_at is null))
);
create index tpm_faults_status_time on public.tpm_faults(status,occurred_at desc);
create trigger tpm_faults_touch before update on public.tpm_faults
for each row execute function tpm_private.touch_row();
alter table public.tpm_faults enable row level security;
grant select,insert,update on public.tpm_faults to authenticated;
create policy faults_read on public.tpm_faults for select to authenticated
using ((select tpm_private.is_active()));
create policy faults_insert on public.tpm_faults for insert to authenticated
with check ((select tpm_private.is_active()) and created_by=(select auth.uid()) and status='Açık' and closed_at is null);
create policy faults_update on public.tpm_faults for update to authenticated
using ((select tpm_private.is_maintenance()))
with check ((select tpm_private.is_maintenance()));

create table public.tpm_time_entries (
 id uuid primary key default gen_random_uuid(),
 fault_id uuid not null references public.tpm_faults(id) on delete cascade,
 person_id uuid not null references public.tpm_profiles(id),
 started_at timestamptz not null default now(),
 stopped_at timestamptz,
 note text not null default '',
 created_at timestamptz not null default now(),
 check(stopped_at is null or stopped_at>=started_at)
);
create index tpm_time_entries_fault on public.tpm_time_entries(fault_id,started_at);
create unique index tpm_time_entries_open_unique on public.tpm_time_entries(fault_id,person_id) where stopped_at is null;
alter table public.tpm_time_entries enable row level security;
grant select,insert,update on public.tpm_time_entries to authenticated;
create policy time_read on public.tpm_time_entries for select to authenticated
using ((select tpm_private.is_active()));
create policy time_insert on public.tpm_time_entries for insert to authenticated
with check ((select tpm_private.is_maintenance()) and person_id=(select auth.uid()) and stopped_at is null);
create policy time_update on public.tpm_time_entries for update to authenticated
using ((select tpm_private.is_maintenance()) and person_id=(select auth.uid()))
with check ((select tpm_private.is_maintenance()) and person_id=(select auth.uid()));
