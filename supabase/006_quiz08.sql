-- 8차시 while 반복 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('08', 1, '(O/X) while의 조건이 처음부터 거짓이면 블록은 한 번도 실행되지 않는다.', array['O','X']::text[], array['1'], 'O · 조건을 먼저 검사하고, 거짓이면 바로 빠져나가요.'),
('08', 2, '(O/X) i = 0 / while i < 3: i += 1 이 끝나면 i는 3이다.', array['O','X']::text[], array['1'], 'O · i가 3이 되는 순간 3 < 3이 거짓이 되어 멈춰요.'),
('08', 3, '끝나지 않는(무한) 반복은?', array['i = 0 / while i < 5: i += 1','i = 5 / while i > 0: i -= 1','i = 1 / while i != 10: i += 2','n = 8 / while n > 1: n //= 2']::text[], array['3'], '③ · i가 1, 3, 5, 7, 9, 11 …로 10을 건너뛰어요.'),
('08', 4, 'n = 1234 / s = 0 / while n > 0: s += n % 10; n //= 10 이 끝난 뒤 s의 값은?', null, array['10'], '1 + 2 + 3 + 4 = 10'),
('08', 5, 'x = 1 / while x < 50: x *= 2 가 끝난 뒤 x의 값은?', null, array['64'], '32 < 50이라 한 번 더 곱해 64에서 멈춰요.'),
('08', 6, 'n = 100 / c = 0 / while n >= 1: n //= 10; c += 1 이 끝난 뒤 c의 값은?', null, array['3'], '100 → 10 → 1 → 0, 세 번 나눠요. 자릿수 세기예요.')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
