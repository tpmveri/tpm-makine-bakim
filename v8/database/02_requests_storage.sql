
create table public.tpm_requests (
 id uuid primary key default gen_random_uuid(),
 category text not null check (category in ('İş Talebi','İSG','Kalite','Öneri')),
 title text not null,
 description text not null default '',
 department text not null default '',
 product_code text not null default '',
 machine_id uuid references public.tpm_machines(id) on delete set null,
 status text not null default 'Açık' check(status in ('Açık','İşlemde','Kapalı')),
 assigned_to uuid references public.tpm_profiles(id) on delete set null,
 created_by uuid not null references public.tpm_profiles(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 closed_at timestamptz
);
create index tpm_requests_category_status on public.tpm_requests(category,status,created_at desc);
create trigger tpm_requests_touch before update on public.tpm_requests for each row
execute function tpm_private.touch_row();
alter table public.tpm_requests enable row level security;
grant select,insert,update on public.tpm_requests to authenticated;
create policy requests_read on public.tpm_requests for select to authenticated
using ((select tpm_private.is_manager()) or ((select tpm_private.is_active()) and (created_by=(select auth.uid()) or assigned_to=(select auth.uid()) or category='İş Talebi' or (category='İSG' and (select tpm_private.user_role())='İSG Uzmanı') or (category='Kalite' and (select tpm_private.user_role())='Kalite'))));
create policy requests_create on public.tpm_requests for insert to authenticated
with check ((select tpm_private.is_active()) and created_by=(select auth.uid()) and status='Açık' and closed_at is null);
create policy requests_update on public.tpm_requests for update to authenticated
using ((select tpm_private.is_manager()) or ((select tpm_private.is_active()) and assigned_to=(select auth.uid())) or ((select tpm_private.is_active()) and ((category='İSG' and (select tpm_private.user_role())='İSG Uzmanı') or (category='Kalite' and (select tpm_private.user_role())='Kalite'))))
with check ((select tpm_private.is_manager()) or ((select tpm_private.is_active()) and assigned_to=(select auth.uid())) or ((select tpm_private.is_active()) and ((category='İSG' and (select tpm_private.user_role())='İSG Uzmanı') or (category='Kalite' and (select tpm_private.user_role())='Kalite'))));
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('tpm-v8-files','tpm-v8-files',false,15728640,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict(id) do nothing;
create policy "tpm_v8_files_read" on storage.objects for select to authenticated
using (bucket_id='tpm-v8-files' and (select tpm_private.is_active()));
create policy "tpm_v8_files_insert" on storage.objects for insert to authenticated
with check (bucket_id='tpm-v8-files' and (select tpm_private.is_active()) and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "tpm_v8_files_update" on storage.objects for update to authenticated
using (bucket_id='tpm-v8-files' and (select tpm_private.is_active()) and ((storage.foldername(name))[1]=(select auth.uid())::text or (select tpm_private.is_admin())))
with check (bucket_id='tpm-v8-files' and (select tpm_private.is_active()) and ((storage.foldername(name))[1]=(select auth.uid())::text or (select tpm_private.is_admin())));
create policy "tpm_v8_files_delete" on storage.objects for delete to authenticated
using (bucket_id='tpm-v8-files' and (select tpm_private.is_admin()));
