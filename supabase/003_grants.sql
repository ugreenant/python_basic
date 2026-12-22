-- =========================================================
-- 테이블 권한 (schema.sql, 002_activity.sql 다음에 한 번 실행)
-- 최근 Supabase 프로젝트는 새 테이블에 접근 권한을 자동으로 주지 않아요.
-- 로그인한 사용자(authenticated)에게 필요한 권한만 줘요.
-- 실제로 무엇을 보고 쓸 수 있는지는 각 테이블의 보안 규칙(RLS)이 다시 걸러요.
-- 로그인하지 않은 사람(anon)은 함수 get_quiz로 문제만 볼 수 있어요.
-- =========================================================
grant usage on schema public to anon, authenticated;

grant select on public.profiles to authenticated;
grant update (name, student_no, boj_id) on public.profiles to authenticated;

grant select, insert, update, delete on public.quiz_items to authenticated;  -- 교사만 (RLS)
grant select, insert, delete on public.submissions to authenticated;
grant select, insert, delete on public.events to authenticated;
grant select on public.lesson_progress to authenticated;
