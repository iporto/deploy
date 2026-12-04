#!/bin/bash

# Configuração para rodar CRON
chmod 0644 /etc/cron.d/crontab
/usr/bin/crontab /etc/cron.d/crontab

# Sobe o daemon do cron em background. Instalar o crontab não basta: sem o
# daemon o schedule:run nunca roda — e o supervisord abaixo fica em primeiro
# plano (nodaemon=true), então nada depois dele chega a executar.
cron

# O Horizon precisa do vendor/ da API. Numa máquina limpa o php-api ainda está no
# `composer install` quando este container sobe, e o Horizon morreria em loop.
until [ -f /var/www/html/api.__DOMAIN__/vendor/autoload.php ]; do
  echo "aguardando vendor/ da API..."
  sleep 5
done

# Supervisor em primeiro plano: é o processo principal do container.
exec /usr/bin/supervisord
