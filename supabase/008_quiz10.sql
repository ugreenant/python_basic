-- 10차시 반복 응용 확인 문제 (교사 화면 '문제 관리'에서 고쳐도 돼요)
insert into public.quiz_items (lesson, q_no, question, options, answers, explain) values
('10', 1, '(O/X) 중첩 반복 안쪽의 break는 가장 안쪽 반복 하나만 끝낸다.', array['O','X']::text[], array['1'], 'O · 바깥 반복은 계속 돌아요.'),
('10', 2, 's = 0 / for i in range(1, 10): if i % 3 == 0: continue / s += i 가 끝난 뒤 s의 값은?', null, array['27'], '3, 6, 9를 빼고 1 + 2 + 4 + 5 + 7 + 8 = 27'),
('10', 3, 'for i in range(10): if i * i > 20: break / print(i) 의 출력은?', null, array['5'], '5 × 5 = 25 > 20에서 멈춰요.'),
('10', 4, '84와 36의 최대공약수는?', null, array['12'], '(84, 36) → (36, 12) → (12, 0) · 12'),
('10', 5, 'n이 소수인지 확인할 때 나눠 볼 i는 어디까지면 충분할까?', array['n - 1까지','n // 2까지','i * i <= n인 동안','n까지']::text[], array['3'], '③ · 합성수는 √n 이하의 약수를 반드시 가져요.'),
('10', 6, '4와 6의 최소공배수는?', null, array['12'], '4 × 6 // 2 = 12')
on conflict (lesson, q_no) do update set
  question = excluded.question, options = excluded.options,
  answers = excluded.answers, explain = excluded.explain;
