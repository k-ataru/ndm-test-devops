#!/bin/sh
set -e

# Парсим CHAIN_ORDER в номера позиций
p1=$(echo "$CHAIN_ORDER" | cut -d',' -f1)
p2=$(echo "$CHAIN_ORDER" | cut -d',' -f2)
p3=$(echo "$CHAIN_ORDER" | cut -d',' -f3)

# Ищем место в цепочке текущего nginx и следующего
if [ "$NGINX_POSITION" = "$p1" ]; then
    my_idx=0; next="$p2"
elif [ "$NGINX_POSITION" = "$p2" ]; then
    my_idx=1; next="$p3"
elif [ "$NGINX_POSITION" = "$p3" ]; then
    my_idx=2; next=""
else
    echo "ERROR: NGINX_POSITION=$NGINX_POSITION not found in CHAIN_ORDER=$CHAIN_ORDER" >&2
    exit 1
fi

# Определяем форвард - на следующего в цепочке или на приложение
if [ $((my_idx + 1)) -lt "$CHAIN_LINK" ] && [ -n "$next" ]; then
    UPSTREAM="nginx-0${next}:80"
else
    UPSTREAM="app:8080"
fi

export UPSTREAM
echo "nginx-0${NGINX_POSITION}: CHAIN_ORDER=$CHAIN_ORDER  CHAIN_LINK=$CHAIN_LINK  upstream=$UPSTREAM"

# Подставляем сформированные значения апстрим в шаблон
envsubst '${UPSTREAM}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

exec nginx -g "daemon off;"
