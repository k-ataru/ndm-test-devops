#!/bin/sh
set -e

# Читаем INGRESS и CHAIN_LINK из .env
INGRESS=$(grep '^INGRESS=' .env | cut -d'=' -f2)
CHAIN_LINK=$(grep '^CHAIN_LINK=' .env | cut -d'=' -f2)

if [ -z "$INGRESS" ] || [ -z "$CHAIN_LINK" ]; then
    echo "ERROR: INGRESS и CHAIN_LINK должны быть заданы в .env" >&2
    exit 1
fi

# Формируем список оставшихся nginx (все кроме INGRESS)
remaining=""
for i in 1 2 3; do
    [ "$i" != "$INGRESS" ] && remaining="$remaining $i"
done

# Перемешиваем оставшихся через awk
shuffled=$(echo "$remaining" | tr ' ' '\n' | grep -v '^$' | \
    awk 'BEGIN { srand() } { print rand() "\t" $0 }' | \
    sort -n | awk '{ print $2 }' | tr '\n' ' ' | sed 's/ $//')

# Берём только "CHAIN_LINK - 1" элементов после INGRESS
need=$((CHAIN_LINK - 1))
selected=""
count=0
for n in $shuffled; do
    [ "$count" -ge "$need" ] && break
    selected="$selected,$n"
    count=$((count + 1))
done

CHAIN_ORDER="${INGRESS}${selected}"
export CHAIN_ORDER CHAIN_LINK INGRESS

# Формируем список сервисов для запуска: app + только nginx из CHAIN_ORDER
services="app"
for n in $(echo "$CHAIN_ORDER" | tr ',' ' '); do
    services="$services nginx-0${n}"
done

echo "-------------------------------------"
echo "  INGRESS     = nginx-0${INGRESS}"
echo "  CHAIN_LINK  = ${CHAIN_LINK}"
echo "  CHAIN_ORDER = ${CHAIN_ORDER}"
echo "  SERVICES    = ${services}"
echo "-------------------------------------"
echo ""

CHAIN_ORDER="$CHAIN_ORDER" docker compose up --build $services "$@"
