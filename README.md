# Prumo GHT v2

Auditoria 5S + S (Piloto ORG & 5S + S v0.3). Desenvolvido por Kelvin Barbosa.

## Arquivos
- `index.html`: o app (auditor + aba Gestão).
- `config.js`: endereço e chave pública do Supabase. Vazio = modo demonstração (dados só no navegador; senha de teste da Gestão: `prumo`).
- `schema.sql`: banco, segurança, gestores e bucket de fotos.

## Quem vê o quê
- **Auditores** (qualquer pessoa com o link): escolhem nome, unidade, setor, respondem e enviam fotos. Só conseguem **enviar**.
- **Gestão**: e-mail e senha de gestor (Supabase Auth). Veem indicadores, justificativas e fotos. A trava está no banco (RLS), não na tela.

## Passo a passo (resumo)
1. GitHub: repositório **privado** `Prumo-GHT`, suba os 3 arquivos na raiz. Settings > Pages > Deploy from branch > main / root.
2. Supabase (confirme antes com a TI): crie o projeto, SQL Editor, cole `schema.sql` inteiro e rode.
3. Authentication > Providers > Email: desligue "Allow new users to sign up".
4. Authentication > Users > Add user: crie o gestor (e-mail + senha).
5. SQL Editor: `insert into public.gestores(email) values ('email.do.gestor@empresa.com.br');`
6. Project Settings > API: copie **Project URL** e a chave **anon/publishable** para o `config.js` (nunca a `service_role`/`secret`).
7. Faça commit do `config.js`, abra o link do Pages, envie uma auditoria de teste e entre na aba Gestão.

## Pontos a validar
Unidades (filiais) em `UNIDADES`, pontuação em `PONTOS` e grade de setores em `SETORES`, todos no início do script do `index.html`.
