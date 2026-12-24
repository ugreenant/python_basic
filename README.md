# 파이썬 기초 18차시 교안

과학고 합격생을 위한 파이썬 기초 강의 사이트예요. 차시마다 슬라이드로 개념 설명, 실행 따라가기, 손으로 채우기, 백준 문제, 확인 문제가 이어져요.
사이트는 서버 없이 GitHub Pages로 배포하고, 로그인과 학생 기록, 확인 문제는 Supabase(무료 Postgres DB)에 저장해요.

```
python-basic/
├── index.html          차시 목록 (메인)
├── login.html          로그인 · 가입 · 내 기록
├── teacher.html        교사 화면 (성적 현황, 학생 기록, 문제 관리, 사용자 관리)
├── assets/
│   ├── common.css      공통 디자인
│   ├── common.js       공통 기능 (슬라이드, 채점, 활동, DB 연동)
│   ├── course.js       18차시 목록
│   └── config.js       Supabase 연결 설정  ← 직접 채워야 해요
├── lessons/            차시별 교안 (01 ~ 18 모두 준비됨)
└── supabase/
    ├── schema.sql        DB 구조와 보안 규칙
    ├── seed.sql          확인 문제 초기 데이터
    ├── 002_activity.sql  학습 활동 기록 (events, lesson_progress)
    ├── 003_grants.sql    테이블 권한 (2026-12-22 이전에 설치한 DB에만 실행)
    ├── 004_quiz06.sql    6차시 확인 문제
    ├── 005_quiz07.sql    7차시 확인 문제
    ├── 006_quiz08.sql    8차시 확인 문제
    ├── 007_quiz09.sql    9차시 확인 문제
    ├── 008_quiz10.sql    10차시 확인 문제
    ├── 009_quiz11.sql    11차시 확인 문제 (010에 포함)
    └── 010_quiz11_18.sql 11 ~ 18차시 확인 문제 + 틀린 문제 해설 기능
```

`config.js`가 비어 있어도 교안은 그대로 열려요. 이때는 로그인, 기록 저장, 확인 문제만 빠져요.

## 1. Supabase 프로젝트 만들기 (10분)

1. [supabase.com](https://supabase.com)에 GitHub 계정으로 가입하고 **New project**를 만들어요. Region은 **Northeast Asia (Seoul)** 를 고르세요.
2. 왼쪽 메뉴 **SQL Editor**를 열고 `supabase/schema.sql` 내용을 붙여 넣어 **Run** 해요.
3. 같은 곳에서 `supabase/seed.sql`을 붙여 넣어 **Run** 해요. 1~5차시 확인 문제 30개가 들어가요.
4. 이어서 `supabase/002_activity.sql`을 **Run** 해요. 학생의 모든 학습 활동을 남기는 `events` 테이블이 생겨요.
   (이 저장소를 처음부터 설치할 때는 `003_grants.sql`이 필요 없어요. 앞의 두 파일에 권한이 들어 있어요.)
5. **Authentication → Sign In / Providers → Email** 에서
   - 학생이 이메일 확인 없이 바로 쓰게 하려면 **Confirm email** 을 꺼요. 켜 두면 가입 후 확인 메일의 링크를 눌러야 로그인돼요.
6. **Authentication → URL Configuration** 의 **Site URL** 에 배포한 주소(아래 3번의 GitHub Pages 주소)를 넣어요.

## 2. 사이트와 DB 연결하기

**Project Settings → API Keys** 에서 두 값을 복사해 `assets/config.js`에 넣고 커밋해요.

```js
window.PY_CONFIG = {
  url: 'https://<프로젝트ID>.supabase.co',
  key: '<anon public 키 또는 publishable 키>'
};
```

이 키는 브라우저에 공개되어도 되는 키예요. 데이터는 `schema.sql`의 보안 규칙(RLS)으로 보호돼요.
**service_role(secret) 키는 절대 넣지 마세요.** 그 키는 모든 보안 규칙을 무시해요.

## 3. GitHub Pages로 배포하기

1. 저장소 **Settings → Pages** 에서 Source를 **Deploy from a branch**, Branch를 **main / (root)** 로 저장해요.
2. 1~2분 뒤 `https://<아이디>.github.io/python-basic/` 에서 열려요.
3. 무료 계정은 **Public 저장소**만 Pages를 쓸 수 있어요. 개인 서버에 올릴 때는 폴더 전체를 웹 루트에 복사하면 돼요.

## 4. 첫 교사 계정 지정하기

1. 사이트의 **로그인 · 가입** 에서 선생님 계정으로 가입해요.
2. Supabase **SQL Editor** 에서 이메일만 바꿔 실행해요.

```sql
update public.profiles set role = 'teacher'
where id = (select id from auth.users where email = '선생님@이메일');
```

그다음부터는 교사 화면의 **사용자 관리** 탭에서 다른 선생님을 교사로 바꿀 수 있어요.

## 무엇이 어디에 저장되나요

| 테이블 | 내용 | 누가 볼 수 있나 |
|---|---|---|
| `profiles` | 이름, 학번, 백준 아이디, 역할 | 본인, 교사 |
| `quiz_items` | 확인 문제, 보기, **정답**, 해설 | 교사만 (학생은 `get_quiz`로 문제와 보기만) |
| `submissions` | 손으로 채우기 채점 결과, 확인 문제 제출 | 본인, 교사 |
| `events` | 모든 학습 활동: 차시 열기, 본 슬라이드, 머문 시간, 단계 보기, 실행 따라가기, 비트 토글, 채점, 펼쳐 보기, 백준 문제 열기, ASCII 표·UTF-8 검사기 사용 | 본인, 교사 |
| `lesson_progress` | `events`를 학생 × 차시로 모은 요약 (교사 화면 '학습 활동' 탭) | 본인, 교사 |

- 확인 문제는 `submit_quiz` 함수가 서버에서 채점하고 기록해요. 학생은 맞고 틀림만 받고 정답은 받지 못해요. 점수를 직접 써넣는 것도 막혀 있어요.
- 학습 활동은 로그인한 학생만 남아요. 5초마다 모아서 보내고, 페이지를 떠날 때도 보내요. 머문 시간은 화면이 보이는 동안만 세요.
- 손으로 채우기는 연습용이라 정답이 페이지 안에 있어요. 결과는 학생이 로그인했을 때만 기록돼요.
- 주관식 정답은 앞뒤 공백, 연속 공백, 대소문자를 무시하고 비교해요. 인정할 답이 여러 개면 정답 칸에 한 줄씩 적어요.

## 새 차시 추가하기

1. `lessons/`에 기존 차시를 복사해 내용을 바꾸고, `<body ... data-lesson="06">` 번호를 맞춰요.
2. `assets/course.js`에서 그 차시의 네 번째 칸에 파일 경로를 적으면 메인 페이지 카드가 링크로 바뀌어요.
3. 확인 문제는 교사 화면 **문제 관리** 에서 차시를 골라 추가해요. 페이지에는 `PY.quiz('#quiz');` 한 줄만 두면 돼요.
