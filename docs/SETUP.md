# Pendências manuais

> Os planos padrão (`starter` e `basic_256mb`) são **pagos**. Confira os valores em render.com/pricing antes do `apply`.

1. Faça o merge do [PR de Postgres](https://github.com/WallanDavid/teste-dev-junior/pull/1) no `teste-dev-junior`.
2. Crie uma conta no Render e uma chave de API. No terminal, defina `RENDER_API_KEY` e `RENDER_OWNER_ID`.
3. Aplique:

   ```bash
   cd infra
   terraform init
   terraform apply
   ```

4. Crie as tabelas e os dados, a partir da raiz e com o código da aplicação em `app/`:

   ```bash
   export DATABASE_URL=$(terraform -chdir=infra output -raw database_url)
   psql "$DATABASE_URL" -f app/database/postgres/schema.sql -f database/reset.sql
   ```

5. No GitHub, grave `DATABASE_URL` como secret e `DEMO_API_URL` (endereço do site seguido de `/api`) como variável. Rode o workflow **Demo** uma vez para conferir.

O state do Terraform guarda a senha do banco. Não o envie para o repositório.
