# Iniciar o cron no console do template de projeto

> **Data:** 2026-12-04 · **Status:** concluída · **Escopo:** `template/deploy-project/.docker/Console/init.sh`
> **Vizinhos:** `2026-12-04-scaffold-reescreve-caminho-do-horizon.md`

## Contexto

O `init.sh` do container `php-console` instalava o crontab e chamava `/usr/bin/supervisord`. O
`supervisord.conf` do template tem `nodaemon=true`, então o script parava ali, em primeiro plano.
O daemon do cron nunca era iniciado e o `schedule:run` do projeto não rodava. Nada acusava o
problema: o container ficava saudável e o Horizon funcionava.

Prova: num projeto recém-gerado, `ps aux` no `php-console` mostrava só o `supervisord`.

Um segundo efeito aparecia em máquina limpa: o console sobe antes de o `php-api` terminar o
`composer install`, e o Horizon morria em loop por falta do `vendor/`.

## Escopo

- Iniciar o `cron` antes do Supervisor.
- Esperar `vendor/autoload.php` da API antes de subir o Supervisor.
- Trocar a chamada por `exec`, para o Supervisor ser o processo principal do container.

## Aceite

- Projeto gerado pelo `deploy-scaffold-project`: `ps aux` no `php-console` mostra `cron` e
  `artisan horizon`; `supervisorctl status` mostra `horizon RUNNING`.

Projetos já gerados não mudam sozinhos: o `init.sh` é cópia. Quem quiser a correção copia o
arquivo do template.

---
💻 · P · sem dependências · ref: `deploy-scaffold-project`
