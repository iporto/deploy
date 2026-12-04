# Reescrever o caminho do Horizon ao instanciar o kit

> **Data:** 2026-12-04 · **Status:** concluída · **Escopo:** `deploy-scaffold-project` (`--from-kit`)
> **Vizinhos:** `2026-12-04-console-do-template-inicia-o-cron.md`

## Contexto

O kit traz `code/api/.supervisord/Horizon.conf` com o caminho absoluto do app no container
(`/var/www/html/api.spelt.dev/artisan`). O `--from-kit` copiava o arquivo sem trocar o caminho, e
a troca ficava como instrução num comentário. Quem não lesse subia o produto com o Horizon
apontando para um diretório inexistente: o programa morria em loop (`FATAL Exited too quickly`)
e a fila ficava parada.

## Escopo

- Depois de copiar cada app, reescrever `/var/www/html/<app>.spelt.dev` para
  `/var/www/html/<app>.<dominio>` nos `.supervisord/*.conf`.
- Aceitar também `<app>.spelt.kit`, nome que o diretório teve no kit até 2026-12.

## Aceite

- `deploy-scaffold-project acme.com --from-kit <kit> --apply` gera
  `code/api.acme.com/.supervisord/Horizon.conf` com `/var/www/html/api.acme.com` nas duas linhas.

---
💻 · P · sem dependências · ref: `_reescrever_supervisord`
