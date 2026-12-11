# Levar o template de projeto ao padrão do kit e da Fábrica

> **Data:** 2026-12-11 · **Status:** concluída · **Escopo:** `template/deploy-project/`, `deploy-scaffold-project`
> **Vizinhos:** `2026-12-11-imagem-de-producao-em-php-8-4.md`

## Contexto

Ao gerar o `deploy.greep.com.br` com `--from-kit`, oito pontos precisaram de correção à mão para
chegar ao que o kit (`deploy.spelt.dev`) e a Fábrica (`deploy.fabricadelead.com.br`) já usam:

1. Compose com `iporto99/php-8-3:1.5` fixo em cada service, sem a âncora `x-php-image` nem
   `x-no-healthcheck`.
2. Sem `zzz-dev.ini` (opcache com `validate_timestamps=1`): editar um `.php` não tinha efeito até
   reiniciar. Sem healthcheck do `php` em `/fpm-ping` na 9001 nem `ping.path` no pool.
3. Sites do nginx com `location ~* .(jpg|...)$` (o ponto casa qualquer caractere) e `PATCH`
   aceito, que a família não usa.
4. `env-www` no profile `www` mesmo quando o projeto nasce com o www.
5. `.gitignore` sem o bloco `PADRAO CODIJO/IPORTO`.
6. Apps gerados sem ignorar `mutagen.yml`: no kit quem ignorava era o `.gitignore` da raiz do
   monorepo, que não vem junto.
7. Credenciais do `--db-env` gravadas no `.env.example` do app, que é versionado e entrava no
   primeiro commit.
8. `.env.example` do projeto com WordPress, Mongo, Traefik e senhas da infra, que não pertencem
   ao projeto.

## Escopo

- Compose do template no modelo da Fábrica: âncora `PHP_IMAGE` (padrão `iporto99/php-8-4:2.0`),
  `x-no-healthcheck` nos services sem FPM, healthcheck do `php` em `/fpm-ping`, mount do
  `zzz-dev.ini` em `php`, `php-api` e `php-console`.
- `.docker/Php/conf.d/zzz-dev.ini` novo; `pm.status_path`/`ping.path` no `zz-docker.conf`.
- Os quatro sites do nginx com o ponto escapado e sem `PATCH`.
- `env-www`: `--apps api,platform,www` põe o service no `development`; sem o www ele continua no
  profile `www`, com o comentário de como ativar. O scaffold resolve pelo marcador
  `__WWW_PROFILE__` e pelas linhas `#@www-off` do template.
- `.gitignore` e `.env.example` do template iguais aos do Greep. O `.env.example` diz que a
  produção sai dos workflows de `.github/` e do Coolify, porque o scaffold ainda gera essa trilha.
- `deploy-scaffold-project`:
  - copia o `zzz-dev.ini`;
  - `_reescrever_env` grava no `.env.example` só o que não é segredo (hosts, URLs, nome do banco)
    e cria o `.env` do app (600) a partir dele, com as credenciais do `--db-env`;
  - `_ignorar_mutagen` acrescenta `mutagen.yml` ao `.gitignore` de cada app;
  - `_iniciar_repos` recusa o commit inicial do app se um `.env` estiver no stage.

## Aceite

Feito em 2026-12-11, num diretório temporário:

```bash
deploy-scaffold-project teste.com --from-kit <kit> --apps api,platform,www \
  --dev-domain teste.io --ip 192.168.66.21 --db-env <creds> --dir <tmp> --apply
```

- Comparado com o Greep, nomes trocados: iguais `.gitignore`, `.rsyncignore`, `.dockerignore`,
  os quatro sites do nginx, `nginx-docker-proxy.conf`, `php.ini`, `php-fpm.conf`, `zzz-dev.ini`,
  `zz-docker.conf`, o Console e o Ssh. Diferenças que ficam, todas esperadas: `env-blog`/`env-docs`
  e seus hosts (só do Greep); o comentário de produção e o aviso de arquitetura no `.env.example`;
  comentários do cabeçalho do compose, do `nginx.conf` e do `init.sh`, em que o template tem a
  redação mais nova. A trilha de build (`.docker/Code/`, `.github/`, `docs/coolify-deploy.md`) o
  Greep removeu de propósito.
- `docker compose --profile development config --services` lista seis services com o www e cinco
  sem ele; com `--profile www` o `env-www` volta.
- Em cada app: `.env.example` sem credenciais, `.env` 600 com as do `--db-env`, nenhum `.env`
  versionado, `mutagen.yml` ignorado.

Projetos já gerados não mudam: os arquivos do template são cópias.

---
💻 · M · sem dependências · ref: `_reescrever_env`, `_ignorar_mutagen`, `template/deploy-project/docker-compose.dev.yml`
