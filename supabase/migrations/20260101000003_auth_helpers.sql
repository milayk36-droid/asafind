-- AsaFind Phase 6 - Helpers Auth (executer apres migration 01)
create or replace function public.handle_new_user() returns trigger as $$
begin
  insert into public.profiles (id, username, full_name, email)
  values (new.id, coalesce(new.raw_user_meta_data->>'username', 'user_'||substr(new.id::text,1,8)), coalesce(new.raw_user_meta_data->>'full_name',''), new.email)
  on conflict (id) do nothing;
  return new;
end; $$ language plpgsql security definer;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
create or replace function public.get_security_question(p_identifier text) returns table(question text) as $$
declare v_user uuid;
begin
  select id into v_user from public.profiles where email = lower(p_identifier) or username = p_identifier limit 1;
  if v_user is null then return; end if;
  return query select sq.question from public.security_questions sq where sq.user_id = v_user;
end; $$ language plpgsql security definer;
