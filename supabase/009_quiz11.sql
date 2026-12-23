-- 11차시 문자열 심화 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('11', 1, '"Python"[1:4]의 결과는? (따옴표 없이)', null, array['yth'], '1, 2, 3번 글자 · 4번은 끝이라 빠져요.'),
('11', 2, '"abcdef"[::-1]의 결과는? (따옴표 없이)', null, array['fedcba'], '간격 -1은 거꾸로 읽어요.'),
('11', 3, '(O/X) s = "abc" / s[0] = "z" 는 에러가 난다.', array['O','X']::text[], array['1'], 'O · 문자열은 바꿀 수 없어요. "z" + s[1:]처럼 새로 만들어요.'),
('11', 4, '"banana".count("a")의 값은?', null, array['3'], 'b-a-n-a-n-a · a가 세 번'),
('11', 5, '"hello world"를 "Hello World"로 바꾸는 메서드는?', array['upper()','capitalize()','title()','swapcase()']::text[], array['3'], '③ · 단어마다 첫 글자를 대문자로. capitalize는 문장 첫 글자만.'),
('11', 6, 'chr((ord("Y") - ord("A") + 3) % 26 + ord("A"))의 결과는? (따옴표 없이)', null, array['B'], 'Y(24) + 3 = 27, 27 % 26 = 1 → B')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
