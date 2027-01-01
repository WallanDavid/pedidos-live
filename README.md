# pedidos-live

Infraestrutura para publicar a [gestão de pedidos](https://github.com/WallanDavid/teste-dev-junior) no Render, com banco gerenciado, smoke test e dados restaurados toda noite.

[![CI](https://github.com/WallanDavid/pedidos-live/actions/workflows/ci.yml/badge.svg)](https://github.com/WallanDavid/pedidos-live/actions/workflows/ci.yml)
[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)](LICENSE)

## Demo

Em breve. O Terraform está pronto e falta criar a conta: veja [`docs/SETUP.md`](docs/SETUP.md).

## Arquitetura

```mermaid
flowchart LR
  user([Navegador]) --> web[Site estático]
  web -- /api --> api[API .NET 8]
  api --> db[(PostgreSQL gerenciado)]
  cron[GitHub Actions, 3h] -- restaura dados --> db
  cron -- smoke test --> api
```

## Testar localmente

Requer Docker e Python 3.

```bash
git clone https://github.com/WallanDavid/pedidos-live
cd pedidos-live
git clone -b feat/postgres https://github.com/WallanDavid/teste-dev-junior app
docker compose up -d --build --wait
python3 scripts/smoke.py http://127.0.0.1:8080
```

O smoke test cria e consulta um pedido, confere a recusa por falta de estoque e o relatório. O CI faz o mesmo a cada push.

## Limitações conhecidas

- A demo é pública e sem login: qualquer pessoa pode criar pedidos, que somem no reset.
- O smoke test deixa um pedido no banco; o reset noturno o remove.

## Licença

[MIT](LICENSE)
