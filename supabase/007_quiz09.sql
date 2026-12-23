-- 9차시 for 반복 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('09', 1, '(O/X) range(1, 5)에는 5가 들어 있다.', array['O','X']::text[], array['2'], 'X · 끝 값은 들어가지 않아요. 1, 2, 3, 4예요.'),
('09', 2, 'len(range(0, 10, 3))의 값은?', null, array['4'], '0, 3, 6, 9 · 네 개예요.'),
('09', 3, 'for i in range(___): print(i) 가 5 4 3 2 1을 출력하게 하는 것은?', array['5, 0','5, 1, -1','5, 0, -1','1, 6, -1']::text[], array['3'], '③ · 간격 -1로 5부터 0 전까지 거꾸로'),
('09', 4, 'for i in range(3): / for j in range(2): print("*") 에서 *는 몇 번 출력될까?', null, array['6'], '바깥 3번 × 안쪽 2번 = 6번'),
('09', 5, 's = 0 / for i in range(1, 6): s += i * 2 가 끝난 뒤 s의 값은?', null, array['30'], '2 + 4 + 6 + 8 + 10 = 30'),
('09', 6, 't = "" / for c in "abc": t = c + t / print(t) 의 출력은?', null, array['cba'], '새 글자를 앞에 붙여서 거꾸로 돼요.')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
