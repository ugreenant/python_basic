-- 6차시 연산자 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('06', 1, '(O/X) 파이썬에서 -7 // 2 의 결과는 -3이다.', array['O','X']::text[], array['2'], 'X · 파이썬은 아래로 내려서 -4예요.'),
('06', 2, '(O/X) 3 < 5 < 4 의 결과는 False이다.', array['O','X']::text[], array['1'], 'O · 3 < 5 and 5 < 4 이고 뒤쪽이 거짓이에요.'),
('06', 3, '2 + 3 * 4 ** 2 의 값은?', array['50','400','98','80']::text[], array['1'], '① · 4**2=16 → 3*16=48 → 2+48=50'),
('06', 4, '13 % 4 의 값은?', null, array['1'], '13 = 4 × 3 + 1'),
('06', 5, '6 & 3 의 값은? (10진수로)', null, array['2'], '110 & 011 = 010 → 2'),
('06', 6, '1 << 5 의 값은?', null, array['32'], '1을 왼쪽으로 5칸 → 2의 5제곱')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
