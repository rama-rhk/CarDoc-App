-- Daily AI limits (NFR-13): 5 document reads and 30 chat messages per user per day.
-- Called only by Edge Functions with the service role. The day follows Saudi time.

create or replace function public.consume_ai_quota(p_user uuid, p_kind text, p_limit int)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_day date := (now() at time zone 'Asia/Riyadh')::date;
  v_count int;
begin
  if p_kind = 'doc' then
    insert into public.ai_usage as u (user_id, day, doc_count)
    values (p_user, v_day, 1)
    on conflict (user_id, day) do update
      set doc_count = u.doc_count + 1
      where u.doc_count < p_limit
    returning u.doc_count into v_count;
  elsif p_kind = 'chat' then
    insert into public.ai_usage as u (user_id, day, chat_count)
    values (p_user, v_day, 1)
    on conflict (user_id, day) do update
      set chat_count = u.chat_count + 1
      where u.chat_count < p_limit
    returning u.chat_count into v_count;
  else
    raise exception 'unknown quota kind: %', p_kind;
  end if;

  -- Null means the row existed and was already at the limit.
  return v_count is not null;
end;
$$;

-- Gives a use back when the request failed for a technical reason.
create or replace function public.refund_ai_quota(p_user uuid, p_kind text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_day date := (now() at time zone 'Asia/Riyadh')::date;
begin
  if p_kind = 'doc' then
    update public.ai_usage set doc_count = greatest(doc_count - 1, 0)
      where user_id = p_user and day = v_day;
  elsif p_kind = 'chat' then
    update public.ai_usage set chat_count = greatest(chat_count - 1, 0)
      where user_id = p_user and day = v_day;
  else
    raise exception 'unknown quota kind: %', p_kind;
  end if;
end;
$$;

revoke execute on function public.consume_ai_quota(uuid, text, int) from public, anon, authenticated;
revoke execute on function public.refund_ai_quota(uuid, text) from public, anon, authenticated;
grant execute on function public.consume_ai_quota(uuid, text, int) to service_role;
grant execute on function public.refund_ai_quota(uuid, text) to service_role;
