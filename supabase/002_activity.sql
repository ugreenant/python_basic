-- =========================================================
-- 학습 활동 기록 (schema.sql 다음에 한 번 실행)
-- 로그인한 학생이 교안에서 한 일을 모두 남겨요.
--   open    차시 열기            slide   슬라이드 보기 (1초 이상 머문 장)
--   leave   차시 나가기 (머문 시간) step    단계별 보기 '다음'
--   run     실행 따라가기         bits    비트 켜고 끄기
--   fill    손으로 채우기 채점     chip    O/X 고르기 채점
--   quiz    확인 문제 제출        problem 백준 문제 열기
--   detail  '펼쳐 보기' 열기      tool    ASCII 표, UTF-8 검사기 같은 차시별 도구
-- 다시 실행해도 안전해요.
-- =========================================================

create table if not exists public.events (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references public.profiles on delete cascade,
  lesson      text not null,
  type        text not null,
  target      text,                 -- 슬라이드 제목, 문제 번호 등
  data        jsonb,                -- 단계, 점수, 입력값 등
  created_at  timestamptz not null default now()
);
create index if not exists events_user_lesson on public.events (user_id, lesson, created_at);

alter table public.events enable row level security;
drop policy if exists "본인 또는 교사 조회" on public.events;
create policy "본인 또는 교사 조회" on public.events for select
  using (user_id = auth.uid() or public.is_teacher());
drop policy if exists "본인 기록" on public.events;
create policy "본인 기록" on public.events for insert
  with check (user_id = auth.uid());
drop policy if exists "교사 삭제" on public.events;
create policy "교사 삭제" on public.events for delete using (public.is_teacher());

-- 학생 × 차시 요약: 본 슬라이드 수, 머문 시간, 활동 수, 연 백준 문제 수
-- security_invoker라서 학생은 자기 것만, 교사는 모두 보여요.
create or replace view public.lesson_progress with (security_invoker = true) as
select
  user_id,
  lesson,
  count(distinct target) filter (where type = 'slide')                    as slides_seen,
  max((data->>'n')::int) filter (where type = 'slide')                    as slides_total,
  coalesce(sum((data->>'sec')::int) filter (where type = 'leave'), 0)     as seconds,
  count(*) filter (where type in ('step','run','bits','fill','chip','tool','detail')) as actions,
  count(distinct target) filter (where type = 'problem')                  as problems_opened,
  count(*) filter (where type = 'open')                                   as visits,
  min(created_at)                                                         as first_at,
  max(created_at)                                                         as last_at
from public.events
group by user_id, lesson;

grant select, insert, delete on public.events to authenticated;
grant select on public.lesson_progress to authenticated;
