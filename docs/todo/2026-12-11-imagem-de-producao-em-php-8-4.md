# Alinhar a imagem de produção do build centralizado ao PHP 8.4

> **Data:** 2026-12-11 · **Status:** concluída · **Escopo:** `template/deploy-project/.docker/Code/`, `README.md`
> **Vizinhos:** `2026-12-11-template-de-projeto-no-padrao-do-kit.md`

## Contexto

O compose de DEV do template passou a `iporto99/php-8-4:2.0` (âncora `PHP_IMAGE`). Os
Dockerfiles de produção que o `deploy-scaffold-project` gera em `.docker/Code/<app>/` continuam
em `FROM iporto99/php-8-3:1.5`.

Prova: `grep -n FROM template/deploy-project/.docker/Code/Dockerfile.*` mostra `php-8-3:1.5` nos
dois. O `README.md` (seção do `deploy-scaffold-app`) diz que a base é "a mesma do dev, o que
garante paridade de runtime", o que deixou de ser verdade.

A troca não é só a tag. A `php-8-4:2.0` traz `zz-app.ini` com opcache de produção e um
HEALTHCHECK em `/ping` na 9000; o `entrypoint.sh`, o `supervisord.conf` e o `nginx.conf` de
`.docker/Code/` precisam ser conferidos contra isso.

## Escopo

- Trocar a base dos dois Dockerfiles para `iporto99/php-8-4:2.0`.
- Conferir pool, healthcheck e opcache do container de produção com a imagem nova.
- Corrigir a nota do `README.md`.

## Aceite

- Imagem `api` e `web` de um projeto gerado constroem e sobem saudáveis com a base 8.4.

## Resultado

- `FROM iporto99/php-8-4:2.0` nos dois Dockerfiles. O pool da base casa com o de produção
  (`www-data`, porta 9000, `ping.path=/ping` no `zzz-app.conf`), e o `entrypoint.sh` detecta
  o `www-data` sozinho.
- O HEALTHCHECK herdado da base pergunta direto ao FPM. Nos papéis worker e scheduler não roda
  FPM, então o container ficaria unhealthy para sempre. Os Dockerfiles passam a ter um
  HEALTHCHECK por papel: no web, `curl` em `/fpm-ping` na 80, que passa por nginx e FPM sem
  tocar no Laravel; no worker e no scheduler, o PID 1 é o próprio `artisan`.
- `nginx.conf`: `/fpm-ping` aceita só `127.0.0.1` (de fora, 403) e `client_max_body_size` foi
  para 64M, igual ao `post_max_size` do `zz-app.ini`.
- `entrypoint.sh`: aviso de que, com `validate_timestamps=0`, um `artisan config:cache` rodado
  depois do boot não chega ao FPM. É preciso redeploy ou restart.
- `supervisord.conf`: nada a mudar. A base não traz `/etc/supervisord.conf`, e o do template
  entra limpo.

Prova: projeto gerado pelo `deploy-scaffold-project` com um Laravel 13 limpo em `app/`. As
imagens `api` e `web` constroem; os containers web, api e scheduler ficam `healthy`; a home
responde 200 e o `/up` também; o FPM reporta PHP 8.4.27, `validate_timestamps=0`, JIT
`tracing`, `memory_limit` 512M e `post_max_size` 64M.

Atenção para quem migrar: a 8.4 não tem `ext-imap`, que a 8.3:1.5 trazia, porque o PHP 8.4
tirou a extensão do core. Um app que exige `ext-imap` no `composer.json` quebra no
`composer install` do build. Projetos já gerados não mudam sozinhos: o Dockerfile é cópia.

---
💻 · M · depende de um build de teste · ref: `_artefatos_de_build`
