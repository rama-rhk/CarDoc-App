-- FR-05: a signed-in user deletes their own account (approved 8 Dec).
-- Deleting the auth user cascades to profiles, cars, maintenance_records,
-- reminders and ai_usage (on delete cascade). Only the caller's own row:
-- auth.uid() comes from the session token, not from a parameter.
create function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'not signed in';
  end if;
  delete from auth.users where id = uid;
end;
$$;

revoke execute on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
