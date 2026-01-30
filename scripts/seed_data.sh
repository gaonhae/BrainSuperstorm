#!/bin/bash

# BrainSuperstorm — Cold Start Seed Data Script
# Inserts 100 seed ideas (50 Korean proverbs + 50 English proverbs)
# via the process-idea Edge Function.
#
# Usage:
#   SUPABASE_FUNCTION_URL=https://your-project.supabase.co/functions/v1 \
#   SUPABASE_ANON_KEY=your-anon-key \
#   bash scripts/seed_data.sh

set -euo pipefail

FUNCTION_URL="${SUPABASE_FUNCTION_URL:?Set SUPABASE_FUNCTION_URL}"
ANON_KEY="${SUPABASE_ANON_KEY:?Set SUPABASE_ANON_KEY}"
ENDPOINT="${FUNCTION_URL}/process-idea"

generate_uuid() {
  python3 -c "import uuid; print(uuid.uuid4())" 2>/dev/null || \
  cat /proc/sys/kernel/random/uuid 2>/dev/null || \
  uuidgen
}

submit_idea() {
  local text="$1"
  local user_id
  user_id=$(generate_uuid)

  echo "Submitting: ${text:0:50}..."

  curl -s -X POST "$ENDPOINT" \
    -H "Authorization: Bearer $ANON_KEY" \
    -H "Content-Type: application/json" \
    -H "x-user-id: $user_id" \
    -d "{\"text\": $(echo "$text" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read().strip()))'), \"user_id\": \"$user_id\", \"user_ip\": \"seed-script\"}" \
    > /dev/null

  echo "  Done."
}

# --- Korean Proverbs (50) ---
KOREAN_PROVERBS=(
  "가는 말이 고와야 오는 말이 곱다"
  "가는 날이 장날이다"
  "가랑비에 옷 젖는 줄 모른다"
  "가재는 게 편이다"
  "갈수록 태산이다"
  "같은 값이면 다홍치마"
  "개구리 올챙이 적 생각 못한다"
  "개천에서 용 난다"
  "고래 싸움에 새우 등 터진다"
  "고생 끝에 낙이 온다"
  "공든 탑이 무너지랴"
  "구르는 돌에는 이끼가 끼지 않는다"
  "구슬이 서 말이라도 꿰어야 보배"
  "그림의 떡"
  "금강산도 식후경"
  "기는 놈 위에 나는 놈 있다"
  "꿩 대신 닭"
  "꿩 먹고 알 먹기"
  "남의 떡이 더 커 보인다"
  "낮 말은 새가 듣고 밤 말은 쥐가 듣는다"
  "놓친 고기가 더 크다"
  "누워서 떡 먹기"
  "다 된 밥에 재 뿌리기"
  "달도 차면 기운다"
  "닭 잡아먹고 오리발 내놓기"
  "돌다리도 두들겨 보고 건너라"
  "되로 주고 말로 받는다"
  "등잔 밑이 어둡다"
  "떡 줄 사람은 생각도 안 하는데 김칫국부터 마신다"
  "로마는 하루아침에 이루어지지 않았다"
  "마른 하늘에 날벼락"
  "목마른 놈이 우물 판다"
  "못된 송아지 엉덩이에 뿔난다"
  "물에 빠지면 지푸라기라도 잡는다"
  "미꾸라지 한 마리가 온 웅덩이를 흐린다"
  "바늘 도둑이 소 도둑 된다"
  "백지장도 맞들면 낫다"
  "번개가 잦으면 가뭄이 든다"
  "벼는 익을수록 고개를 숙인다"
  "보기 좋은 떡이 먹기도 좋다"
  "빈 수레가 요란하다"
  "사공이 많으면 배가 산으로 간다"
  "서당 개 삼 년이면 풍월을 읊는다"
  "세 살 버릇 여든까지 간다"
  "소 잃고 외양간 고친다"
  "시작이 반이다"
  "아는 길도 물어 가라"
  "열 번 찍어 안 넘어가는 나무 없다"
  "우물 안 개구리"
  "원숭이도 나무에서 떨어진다"
)

# --- English Proverbs (50) ---
ENGLISH_PROVERBS=(
  "Actions speak louder than words"
  "A journey of a thousand miles begins with a single step"
  "A penny saved is a penny earned"
  "All that glitters is not gold"
  "An apple a day keeps the doctor away"
  "Barking dogs seldom bite"
  "Beauty is in the eye of the beholder"
  "Better late than never"
  "Birds of a feather flock together"
  "Blood is thicker than water"
  "Curiosity killed the cat"
  "Do unto others as you would have them do unto you"
  "Don't bite the hand that feeds you"
  "Don't count your chickens before they hatch"
  "Don't judge a book by its cover"
  "Don't put all your eggs in one basket"
  "Early to bed and early to rise makes a man healthy wealthy and wise"
  "Every cloud has a silver lining"
  "Fortune favors the bold"
  "Give a man a fish and you feed him for a day. Teach a man to fish and you feed him for a lifetime"
  "Good things come to those who wait"
  "Honesty is the best policy"
  "If you want something done right do it yourself"
  "Ignorance is bliss"
  "It takes two to tango"
  "Knowledge is power"
  "Laughter is the best medicine"
  "Look before you leap"
  "Many hands make light work"
  "Necessity is the mother of invention"
  "No man is an island"
  "No pain no gain"
  "Once bitten twice shy"
  "Out of sight out of mind"
  "Patience is a virtue"
  "Practice makes perfect"
  "Rome was not built in a day"
  "Still waters run deep"
  "The early bird catches the worm"
  "The grass is always greener on the other side"
  "The pen is mightier than the sword"
  "Time heals all wounds"
  "Too many cooks spoil the broth"
  "Two heads are better than one"
  "Two wrongs don't make a right"
  "When in Rome do as the Romans do"
  "When life gives you lemons make lemonade"
  "Where there is a will there is a way"
  "You can lead a horse to water but you can't make it drink"
  "You reap what you sow"
)

echo "=== BrainSuperstorm Seed Data Script ==="
echo "Endpoint: $ENDPOINT"
echo "Submitting ${#KOREAN_PROVERBS[@]} Korean + ${#ENGLISH_PROVERBS[@]} English proverbs..."
echo ""

count=0

for proverb in "${KOREAN_PROVERBS[@]}"; do
  submit_idea "$proverb"
  count=$((count + 1))
  sleep 0.5
done

for proverb in "${ENGLISH_PROVERBS[@]}"; do
  submit_idea "$proverb"
  count=$((count + 1))
  sleep 0.5
done

echo ""
echo "=== Done! Submitted $count seed ideas. ==="
