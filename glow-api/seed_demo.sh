#!/usr/bin/env bash
# Seeds the GLOW demo data on a running API (local or Fly).
#
# Usage:
#   ./seed_demo.sh                                  # production Fly
#   BASE_URL=http://localhost:8000 ./seed_demo.sh   # local API
#
# Run this ONCE after a fresh deploy. The API stores data on the mounted Fly
# volume, so re-running it is only needed after wiping the volume.
set -euo pipefail

BASE_URL="${BASE_URL:-https://glow-api-verdant-stone-2553.fly.dev}"
BASE_URL="${BASE_URL%/}"

say() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }

json_get() { # json_get '<json>' 'key'
  python3 -c 'import json,sys; d=json.loads(sys.argv[1]); print(d.get(sys.argv[2], "") if isinstance(d, dict) else "")' "$1" "$2"
}

say "Health check: $BASE_URL"
curl -fsS "$BASE_URL/health" >/dev/null || curl -fsS "$BASE_URL/api/v1/health" >/dev/null || {
  warn "API is not responding at $BASE_URL"
  exit 1
}

say "1/6 Customer account"
curl -sS -o /tmp/glow_seed_customer.json -w 'HTTP %{http_code}\n' \
  -X POST "$BASE_URL/api/v1/auth/register" \
  -H 'Content-Type: application/json' \
  -d '{
    "fullName": "Cliente Demo",
    "email": "cliente@glow.app",
    "cpfCnpj": "11144477735",
    "phone": "81999990000",
    "password": "Cliente@2026",
    "role": "CUSTOMER"
  }' || true

say "2/6 Salon A - Studio Noir Beleza (will be approved)"
SALON_A=$(curl -sS -X POST "$BASE_URL/api/v1/establishments/onboarding" \
  -H 'Content-Type: application/json' \
  -d '{
    "establishmentName": "Studio Noir Beleza",
    "cpfCnpj": "12345678000190",
    "categories": ["Cabelo", "Estética"],
    "street": "Rua da Aurora",
    "number": "140",
    "complement": "Sala 2",
    "neighborhood": "Centro",
    "city": "Palmares",
    "cep": "55540000",
    "state": "PE",
    "operatingDays": ["SEG", "TER", "QUA", "QUI", "SEX", "SAB"],
    "openingHour": "09:00",
    "closingHour": "19:00",
    "noShowSplitRule": "PROPORTIONAL_COMMISSION",
    "latitude": -8.6833,
    "longitude": -35.5922,
    "ownerFullName": "Douglas Tranquilino",
    "ownerCpf": "05689123400",
    "ownerBirthDate": "12/05/1990",
    "ownerAddress": "Rua da Aurora, 140 - Palmares/PE",
    "ownerSpecialties": ["Gestão", "Cabelo"],
    "ownerPersonalEmail": "douglas@glow.app",
    "ownerInitialPassword": "Glow@2026",
    "ownerPixKeyType": "CPF",
    "ownerPixKey": "05689123400",
    "employees": [
      {
        "fullName": "Lucas P.",
        "cpf": "98765432100",
        "birthDate": "21/08/1995",
        "address": "Rua da Aurora, 200 - Palmares/PE",
        "specialties": ["Corte", "Coloração"],
        "pixKeyType": "CPF",
        "pixKey": "98765432100",
        "personalEmail": "lucas@glow.app",
        "initialPassword": "Glow@2026",
        "commissionPercentage": 50.0,
        "payoutCycle": "SEMANAL"
      }
    ],
    "services": [
      {"name": "Corte Feminino + Escova", "description": "Corte e finalização", "durationMinutes": 45, "bufferMinutes": 10, "supplyFixedCost": 8.0, "fullPrice": 75.0},
      {"name": "Hidratação Premium", "description": "Máscara de argan", "durationMinutes": 60, "bufferMinutes": 10, "supplyFixedCost": 12.0, "fullPrice": 120.0},
      {"name": "Coloração Completa", "description": "Coloração e tratamento", "durationMinutes": 120, "bufferMinutes": 15, "supplyFixedCost": 35.0, "fullPrice": 280.0}
    ]
  }')
echo "$SALON_A" > /tmp/glow_seed_salon_a.json

EST_A_ID=$(json_get "$SALON_A" establishmentId)
OWNER_A_EMAIL=$(json_get "$SALON_A" ownerCorporateEmail)
WALLET_A=$(json_get "$SALON_A" asaasWalletId)
if [ -z "$EST_A_ID" ]; then
  warn "Could not create Salon A. Response:"
  cat /tmp/glow_seed_salon_a.json
  exit 1
fi
echo "Salon A id: $EST_A_ID"
echo "Owner email: $OWNER_A_EMAIL"

say "3/6 Approve Salon A"
APPROVED=$(curl -sS -X PATCH "$BASE_URL/api/v1/admin/establishments/$EST_A_ID/approve")
WALLET_A=$(json_get "$APPROVED" asaasWalletId)
echo "Asaas wallet: ${WALLET_A:-<none>}"

say "4/6 Salon B - Belle Estética (stays pending for SuperAdmin demo)"
curl -sS -o /tmp/glow_seed_salon_b.json -w 'HTTP %{http_code}\n' \
  -X POST "$BASE_URL/api/v1/establishments/onboarding" \
  -H 'Content-Type: application/json' \
  -d '{
    "establishmentName": "Belle Estética Avançada",
    "cpfCnpj": "98765432000110",
    "categories": ["Estética"],
    "street": "Av. Central",
    "number": "88",
    "neighborhood": "Centro",
    "city": "Palmares",
    "cep": "55540000",
    "state": "PE",
    "operatingDays": ["SEG", "TER", "QUA", "QUI", "SEX"],
    "openingHour": "09:00",
    "closingHour": "18:00",
    "noShowSplitRule": "100_SALON",
    "latitude": -8.6841,
    "longitude": -35.5910,
    "ownerFullName": "Mariana Souza",
    "ownerCpf": "52998224725",
    "ownerBirthDate": "03/03/1992",
    "ownerAddress": "Av. Central, 88 - Palmares/PE",
    "ownerSpecialties": ["Estética"],
    "ownerPersonalEmail": "mariana@glow.app",
    "ownerInitialPassword": "Glow@2026",
    "ownerPixKeyType": "CPF",
    "ownerPixKey": "52998224725",
    "employees": [],
    "services": [
      {"name": "Limpeza de Pele", "description": "Limpeza profunda", "durationMinutes": 60, "bufferMinutes": 10, "supplyFixedCost": 15.0, "fullPrice": 160.0}
    ]
  }' || true

say "5/6 Counter settlements on Salon A (Lucas P.)"
EMPLOYEE_A_EMAIL=$(printf '%s' "$SALON_A" | python3 -c 'import json,sys; d=json.load(sys.stdin); e=(d.get("employees") or [{}])[0]; print(e.get("corporateEmail",""))')
if [ -n "$EMPLOYEE_A_EMAIL" ]; then
  curl -sS -X POST "$BASE_URL/api/v1/auth/change-password" \
    -H 'Content-Type: application/json' \
    -d "{\"email\":\"$EMPLOYEE_A_EMAIL\",\"oldPassword\":\"Glow@2026\",\"newPassword\":\"Glow@2026\"}" >/dev/null || true
fi
if [ -n "$OWNER_A_EMAIL" ]; then
  curl -sS -X POST "$BASE_URL/api/v1/auth/change-password" \
    -H 'Content-Type: application/json' \
    -d "{\"email\":\"$OWNER_A_EMAIL\",\"oldPassword\":\"Glow@2026\",\"newPassword\":\"Glow@2026\"}" >/dev/null || true
fi
settle() {
  local booking_id="$1" price="$2" upsell="$3" supply="$4"
  curl -sS -X POST "$BASE_URL/api/v1/establishments/$EST_A_ID/counter-settlement" \
    -H 'Content-Type: application/json' \
    -d "{
      \"bookingId\": \"$booking_id\",
      \"establishmentId\": \"$EST_A_ID\",
      \"employeeCpf\": \"98765432100\",
      \"baseServicePriceCents\": $price,
      \"depositPaidCents\": 1500,
      \"upsellPriceCents\": $upsell,
      \"supplyFixedCostCents\": $supply,
      \"employeeCommissionPercent\": 50.0,
      \"counterPaymentMethod\": \"SALON_PIX\",
      \"isNoShow\": false,
      \"noShowSplitRule\": \"PROPORTIONAL_COMMISSION\"
    }" >/dev/null
  echo "settled $booking_id"
}
settle "bk_seed_001" 7500 0 800
settle "bk_seed_002" 12000 2500 1200
settle "bk_seed_003" 28000 5000 3500

say "6/6 Final state"
ACTIVE=$(curl -sS "$BASE_URL/api/v1/establishments")
PENDING=$(curl -sS "$BASE_URL/api/v1/admin/establishments/pending")
OWNER_DASH=$(curl -sS "$BASE_URL/api/v1/establishments/$EST_A_ID/financial-dashboard")
echo "Active salons: $(printf '%s' "$ACTIVE" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)))')"
echo "Pending salons: $(printf '%s' "$PENDING" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)))')"
echo "Owner dashboard: $OWNER_DASH"

cat <<EOF

Seed finished.

Demo credentials (all passwords are Glow@2026 unless noted):
  SuperAdmin : admin@glow.com / admin123
  Owner      : $OWNER_A_EMAIL
  Employee   : ${EMPLOYEE_A_EMAIL:-<none>} (CPF 98765432100, Lucas P.)
  Customer   : cliente@glow.app / Cliente@2026

Salon A (approved): $EST_A_ID
EOF
