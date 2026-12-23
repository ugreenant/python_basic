-- 7차시 조건문 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('07', 1, '(O/X) if 문의 조건 다음 줄은 들여써야 한다.', array['O','X']::text[], array['1'], 'O · 들여쓴 줄들이 if 블록이에요.'),
('07', 2, '(O/X) elif는 위의 조건이 모두 거짓일 때만 검사한다.', array['O','X']::text[], array['1'], 'O · 처음 참인 곳 하나만 실행해요.'),
('07', 3, 'score = 75일 때 if score >= 90: A / elif score >= 70: B / elif score >= 50: C / else: D 의 결과는?', array['A','B','C','D']::text[], array['2'], '② · 90 이상은 거짓, 70 이상에서 처음 참'),
('07', 4, 'bool("0")의 값은?', null, array['True'], '빈 문자열이 아니면 참이에요.'),
('07', 5, 'x = -3일 때 print("양" if x > 0 else "음 또는 0")의 출력은?', null, array['음 또는 0'], '조건이 거짓이라 else 쪽 값'),
('07', 6, 'if 0: print("a") else: print("b") 의 출력은?', null, array['b'], '0은 거짓으로 읽혀요.')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
