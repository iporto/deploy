# Alinhar a imagem de produção do build centralizado ao PHP 8.4

> **Data:** 2026-12-11 · **Status:** pendente · **Escopo:** `template/deploy-project/.docker/Code/`, `README.md`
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

---
💻 · M · depende de um build de teste · ref: `_artefatos_de_build`
