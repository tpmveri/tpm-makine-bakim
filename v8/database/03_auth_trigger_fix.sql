create or replace function tpm_private.auth_profile_sync()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare v_is_owner boolean;
begin
  v_is_owner := lower(new.email) = 'tpmveridepo@gmail.com'
                and new.email_confirmed_at is not null;
  insert into public.tpm_profiles(id,email,full_name,role,active,department)
  values(new.id,lower(new.email),
         coalesce(nullif(new.raw_user_meta_data->>'full_name',''),'Yeni Kullanıcı'),
         case when v_is_owner then 'Yönetici' else 'Kullanıcı' end,
         v_is_owner,
         case when v_is_owner then 'Bakım' else 'Diğer' end)
  on conflict(id) do update set
      email = excluded.email,
      role = case when v_is_owner then 'Yönetici'
                  when public.tpm_profiles.email = 'tpmveridepo@gmail.com' then 'Kullanıcı'
                  else public.tpm_profiles.role end,
      active = case when v_is_owner then true
                    when public.tpm_profiles.email = 'tpmveridepo@gmail.com' then false
                    else public.tpm_profiles.active end;
  return new;
end $$;