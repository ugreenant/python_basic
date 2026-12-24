-- 11 ~ 18차시 확인 문제 + 1차시 5번 문제 고침 + 틀린 문제 해설 보여 주기 (한 번에 실행하면 돼요. 여러 번 실행해도 같은 결과예요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('11', 1, '"Python"[1:4]의 결과는? (따옴표 없이)', null, array['yth'], '1, 2, 3번 글자 · 4번은 끝이라 빠져요.'),
('11', 2, '"abcdef"[::-1]의 결과는? (따옴표 없이)', null, array['fedcba'], '간격 -1은 거꾸로 읽어요.'),
('11', 3, '(O/X) s = "abc" / s[0] = "z" 는 에러가 난다.', array['O','X']::text[], array['1'], 'O · 문자열은 바꿀 수 없어요. "z" + s[1:]처럼 새로 만들어요.'),
('11', 4, '"banana".count("a")의 값은?', null, array['3'], 'b-a-n-a-n-a · a가 세 번'),
('11', 5, '"hello world"를 "Hello World"로 바꾸는 메서드는?', array['upper()','capitalize()','title()','swapcase()']::text[], array['3'], '③ · 단어마다 첫 글자를 대문자로. capitalize는 문장 첫 글자만.'),
('11', 6, 'chr((ord("Y") - ord("A") + 3) % 26 + ord("A"))의 결과는? (따옴표 없이)', null, array['B'], 'Y(24) + 3 = 27, 27 % 26 = 1 → B'),
('12', 1, 'a = [3, 1, 2] / a.append(5) 뒤 len(a)의 값은?', null, array['4'], '맨 뒤에 하나 넣어 [3, 1, 2, 5]'),
('12', 2, '(O/X) b = a 로 만든 뒤 b.append(1)을 하면 a도 바뀐다.', array['O','X']::text[], array['1'], 'O · b와 a는 같은 리스트를 가리켜요. 복사는 a[:]'),
('12', 3, 'a = [4, 2, 7] / a.sort() 뒤 a[0]의 값은?', null, array['2'], '오름차순 정렬 [2, 4, 7]'),
('12', 4, 'a = [3, 1] 일 때 print(a.sort())의 출력은?', array['[1, 3]','[3, 1]','None','에러']::text[], array['3'], '③ · sort는 a를 바꾸고 None을 돌려줘요. 새 리스트가 필요하면 sorted(a)'),
('12', 5, 'sum([1, 2, 3, 4]) / len([1, 2, 3, 4])의 값은?', null, array['2.5'], '10 / 4 = 2.5'),
('12', 6, 'a = [1, 2, 3, 4, 5] 일 때 a[1:4]의 결과는?', null, array['[2, 3, 4]','[2,3,4]'], '1, 2, 3번 원소'),
('13', 1, 'g = [[1, 2, 3], [4, 5, 6]] 일 때 g[1][2]의 값은?', null, array['6'], '1번 행 [4, 5, 6]의 2번 칸'),
('13', 2, 'g = [[1, 2, 3], [4, 5, 6]] 일 때 len(g)의 값은?', null, array['2'], '행의 개수예요. 열의 개수는 len(g[0]) = 3'),
('13', 3, '[x * x for x in range(4)]의 결과는?', array['[0, 1, 4, 9]','[1, 4, 9, 16]','[0, 1, 2, 3]','[0, 2, 4, 6]']::text[], array['1'], '① · x = 0, 1, 2, 3을 제곱'),
('13', 4, '(O/X) a = [[0] * 3] * 3 / a[0][0] = 1 을 실행하면 a[1][0]도 1이 된다.', array['O','X']::text[], array['1'], 'O · 같은 행을 세 번 가리켜요. [[0] * 3 for _ in range(3)]으로 만드세요.'),
('13', 5, 'len([x for x in range(1, 11) if x % 2 == 0])의 값은?', null, array['5'], '2, 4, 6, 8, 10'),
('13', 6, 'g = [[1, 2], [3, 4]] / t = 0 / for row in g: for x in row: t += x 뒤 t의 값은?', null, array['10'], '모든 칸의 합 1 + 2 + 3 + 4'),
('14', 1, 'len(set([1, 2, 2, 3, 3, 3]))의 값은?', null, array['3'], '중복을 없애면 {1, 2, 3}'),
('14', 2, 'd = {"a": 1, "b": 2} / d["a"] = 5 뒤 d["a"] + d["b"]의 값은?', null, array['7'], '있는 키에 넣으면 값이 바뀌어요. 5 + 2'),
('14', 3, '(O/X) 튜플 t = (1, 2, 3)은 t[0] = 9 로 바꿀 수 있다.', array['O','X']::text[], array['2'], 'X · 튜플은 바꿀 수 없어요(TypeError).'),
('14', 4, '딕셔너리 d에 키 k가 없을 때 에러 없이 0을 돌려주는 코드는?', array['d[k]','d.get(k, 0)','d.keys(k)','d.find(k)']::text[], array['2'], '② · d[k]는 KeyError'),
('14', 5, '{1, 2, 3} & {2, 3, 4} 의 원소 개수는?', null, array['2'], '교집합 {2, 3}'),
('14', 6, 'cnt = {} / for ch in "hello": cnt[ch] = cnt.get(ch, 0) + 1 뒤 cnt["l"]의 값은?', null, array['2'], 'l이 두 번 나와요.'),
('15', 1, 'def f(x): return x * x + 1 일 때 f(3)의 값은?', null, array['10'], '3 × 3 + 1'),
('15', 2, '(O/X) return이 없는 함수를 호출하면 None을 돌려받는다.', array['O','X']::text[], array['1'], 'O'),
('15', 3, 'def g(a, b=2): return a * b 일 때 g(5)의 값은?', null, array['10'], 'b는 기본값 2'),
('15', 4, 'x = 1 / def h(): x = 7 / h() / print(x) 의 출력은?', null, array['1'], '함수 안의 x는 지역 변수라 밖의 x는 그대로예요.'),
('15', 5, '함수 안에서 return이 실행되면?', array['다음 줄을 계속 실행한다','함수가 바로 끝나고 값을 돌려준다','프로그램 전체가 끝난다','함수를 처음부터 다시 실행한다']::text[], array['2'], '②'),
('15', 6, 'def two(a, b): return a + b, a - b / s, d = two(7, 3) 뒤 s * d의 값은?', null, array['40'], 's = 10, d = 4'),
('16', 1, 'def f(n): return 1 if n == 0 else n * f(n - 1) 일 때 f(4)의 값은?', null, array['24'], '4 × 3 × 2 × 1 × 1'),
('16', 2, '(O/X) 재귀 함수에는 더 이상 자신을 부르지 않는 종료 조건이 있어야 한다.', array['O','X']::text[], array['1'], 'O · 없으면 RecursionError'),
('16', 3, 'sorted(["ccc", "a", "bb"], key=len)[0]의 결과는? (따옴표 없이)', null, array['a'], '길이 순 정렬'),
('16', 4, '(lambda x, y: x * y)(3, 4)의 값은?', null, array['12'], '이름 없는 함수를 바로 호출'),
('16', 5, 'math 모듈의 최대공약수 함수를 바르게 쓰는 코드는?', array['import math / math.gcd(12, 8)','import gcd / gcd(12, 8)','math.gcd(12, 8) (import 없이)','from gcd import math']::text[], array['1'], '① · from math import gcd 후 gcd(12, 8)도 돼요.'),
('16', 6, '원판 3개짜리 하노이 탑을 옮기는 최소 이동 횟수는?', null, array['7'], '2³ − 1'),
('17', 1, '파일 끝에 내용을 덧붙이는 open 모드는?', array['"r"','"w"','"a"','"x"']::text[], array['3'], '③ · "w"는 원래 내용을 지워요.'),
('17', 2, '(O/X) with open(...) as f: 블록이 끝나면 파일이 자동으로 닫힌다.', array['O','X']::text[], array['1'], 'O'),
('17', 3, '"kim,90,85".split(",")[2]의 결과는? (따옴표 없이)', null, array['85'], '["kim", "90", "85"]의 2번'),
('17', 4, 'int("abc")를 실행하면 나는 에러(예외)의 이름은?', null, array['ValueError'], '자료형은 문자열로 맞지만 값을 정수로 바꿀 수 없어요.'),
('17', 5, 'try: print(1 / 0) / except ZeroDivisionError: print("zero") 의 출력은?', null, array['zero'], '0으로 나누기 예외를 잡아요.'),
('17', 6, 'try: x = int("5") / except ValueError: print("A") / else: print("B") 의 출력은?', null, array['B'], '예외가 없으면 else가 실행돼요.'),
('18', 1, 'int("ff", 16)의 값은?', null, array['255'], '15 × 16 + 15'),
('18', 2, '0.1 + 0.2 == 0.3 의 결과는?', array['True','False','에러','0.3']::text[], array['2'], '② · 부동소수점 오차 (3차시)'),
('18', 3, '"Python"[::-1][:2]의 결과는? (따옴표 없이)', null, array['no'], '뒤집으면 nohtyP, 앞의 두 글자'),
('18', 4, 'len({x % 3 for x in range(10)})의 값은?', null, array['3'], '나머지는 0, 1, 2 세 가지'),
('18', 5, 'def f(n): return n if n < 2 else f(n - 1) + f(n - 2) 일 때 f(7)의 값은?', null, array['13'], '0, 1, 1, 2, 3, 5, 8, 13'),
('18', 6, 'try: print(int("12") // 0) / except ZeroDivisionError: print("Z") 의 출력은?', null, array['Z'], 'int("12")는 괜찮지만 0으로 나누기에서 예외')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;

-- 1차시 5번: 빈칸 위치를 문제에 보이게 고쳐요
update public.quiz_items
   set question = '화면에 C:\data 를 출력하려면 print("C:___data")의 ___ 자리에 무엇을 써야 할까?'
 where lesson = '01' and q_no = 5;

-- 확인 문제를 제출하면 틀린 문제의 정답과 해설을 함께 돌려줘요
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
grant execute on function public.submit_quiz(text, jsonb) to authenticated;
