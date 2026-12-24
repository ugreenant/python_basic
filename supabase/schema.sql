-- =========================================================
-- 파이썬 기초 교안 DB 구조 (Supabase SQL Editor에서 한 번 실행)
--   profiles     : 학생·교사 정보 (가입하면 자동 생성)
--   quiz_items   : 확인 문제와 정답 (교사만 정답을 볼 수 있음)
--   submissions  : 손으로 채우기 결과, 확인 문제 제출 기록
-- 다시 실행해도 안전하도록 if not exists / or replace 를 썼어요.
-- =========================================================

-- ---------- 프로필 ----------
create table if not exists public.profiles (
  id          uuid primary key references auth.users on delete cascade,
  name        text not null default '',
  student_no  text,
  boj_id      text,
  role        text not null default 'student' check (role in ('student', 'teacher')),
  created_at  timestamptz not null default now()
);

-- 지금 로그인한 사람이 교사인지
create or replace function public.is_teacher() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from profiles where id = auth.uid() and role = 'teacher');
$$;

-- 회원가입하면 프로필을 자동으로 만들어요 (가입 화면의 이름·학번 사용)
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, name, student_no)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', ''), new.raw_user_meta_data->>'student_no')
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
drop policy if exists "본인 또는 교사 조회" on public.profiles;
create policy "본인 또는 교사 조회" on public.profiles for select
  using (id = auth.uid() or public.is_teacher());
drop policy if exists "본인 수정" on public.profiles;
create policy "본인 수정" on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());
-- 학생은 이름·학번·백준 아이디만 고칠 수 있어요 (role은 못 바꿈)
revoke update on public.profiles from authenticated, anon;
grant update (name, student_no, boj_id) on public.profiles to authenticated;

-- 교사가 다른 사람의 역할을 바꿀 때 쓰는 함수
create or replace function public.set_role(p_user uuid, p_role text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_teacher() then raise exception '교사만 바꿀 수 있어요'; end if;
  update profiles set role = p_role where id = p_user;
end $$;

-- ---------- 확인 문제 ----------
create table if not exists public.quiz_items (
  lesson    text not null,            -- '01' ~ '18'
  q_no      int  not null,            -- 1, 2, 3 ...
  question  text not null,
  options   text[],                   -- 객관식 보기 (주관식이면 null)
  answers   text[] not null,          -- 정답 목록. 객관식은 보기 번호 '1'~'5', 주관식은 인정할 답들
  explain   text,                     -- 해설 (교사 화면에서만 보임)
  primary key (lesson, q_no)
);
alter table public.quiz_items enable row level security;
drop policy if exists "교사만" on public.quiz_items;
create policy "교사만" on public.quiz_items for all
  using (public.is_teacher()) with check (public.is_teacher());

-- 학생에게는 정답을 뺀 문제만 보여 줘요
create or replace function public.get_quiz(p_lesson text)
returns table (q_no int, question text, options text[])
language sql stable security definer set search_path = public as $$
  select q_no, question, options from quiz_items where lesson = p_lesson order by q_no;
$$;

-- ---------- 제출 기록 ----------
create table if not exists public.submissions (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references public.profiles on delete cascade,
  lesson      text not null,
  kind        text not null check (kind in ('fill', 'quiz')),
  activity    text not null,          -- 활동 이름 (슬라이드 제목)
  score       int  not null,
  total       int  not null,
  answers     jsonb,
  created_at  timestamptz not null default now()
);
create index if not exists submissions_user_lesson on public.submissions (user_id, lesson);
alter table public.submissions enable row level security;
drop policy if exists "본인 또는 교사 조회" on public.submissions;
create policy "본인 또는 교사 조회" on public.submissions for select
  using (user_id = auth.uid() or public.is_teacher());
-- 손으로 채우기 결과만 직접 저장할 수 있어요. 확인 문제는 아래 함수로만 채점·저장돼요.
drop policy if exists "본인 활동 저장" on public.submissions;
create policy "본인 활동 저장" on public.submissions for insert
  with check (user_id = auth.uid() and kind = 'fill');
drop policy if exists "교사 삭제" on public.submissions;
create policy "교사 삭제" on public.submissions for delete using (public.is_teacher());

-- 답 비교용: 앞뒤 공백 제거, 연속 공백은 하나로, 대소문자 무시
create or replace function public.norm_answer(x text) returns text
language sql immutable as $$
  select lower(regexp_replace(btrim(coalesce(x, '')), '\s+', ' ', 'g'));
$$;

-- 확인 문제 제출: 서버에서 채점하고 기록한 뒤 맞고 틀림만 돌려줘요 (정답은 보내지 않음)
create or replace function public.submit_quiz(p_lesson text, p_answers jsonb)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  r record; ok boolean; n int := 0; s int := 0;
  res jsonb := '{}'::jsonb;
  det jsonb := '{}'::jsonb;
begin
  if auth.uid() is null then raise exception '로그인이 필요해요'; end if;
  for r in select * from quiz_items where lesson = p_lesson order by q_no loop
    n := n + 1;
    ok := exists (select 1 from unnest(r.answers) a
                  where norm_answer(a) = norm_answer(p_answers->>(r.q_no::text)));
    if ok then s := s + 1;
    else
      det := det || jsonb_build_object(r.q_no::text, jsonb_build_object(
               'answers', to_jsonb(r.answers), 'options', to_jsonb(r.options), 'explain', r.explain));
    end if;
    res := res || jsonb_build_object(r.q_no::text, ok);
  end loop;
  insert into submissions (user_id, lesson, kind, activity, score, total, answers)
  values (auth.uid(), p_lesson, 'quiz', '확인 문제', s, n,
          jsonb_build_object('given', p_answers, 'result', res));
  return jsonb_build_object('score', s, 'total', n, 'result', res, 'detail', det);
end $$;

-- 테이블 권한 (새 Supabase 프로젝트는 자동으로 주지 않아요)
grant usage on schema public to anon, authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.quiz_items to authenticated;
grant select, insert, delete on public.submissions to authenticated;

grant execute on function public.get_quiz(text) to anon, authenticated;
grant execute on function public.submit_quiz(text, jsonb) to authenticated;
grant execute on function public.set_role(uuid, text) to authenticated;
grant execute on function public.is_teacher() to anon, authenticated;
