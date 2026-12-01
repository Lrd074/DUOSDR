# SDR na Prática

Aplicação independente de aprendizagem para iniciantes na função de SDR no setor contábil. O projeto não é oficial nem homologado pela Everest. Os exemplos de leads e empresas são ficcionais.

## O que já funciona

- Trilha com 13 unidades, 39 lições e 117 exercícios com explicações.
- Mapa sequencial, progresso local, XP, sequência diária e conquistas.
- Login/cadastro/recuperação de senha pelo Supabase Auth quando configurado; modo local de demonstração sem backend.
- Migração PostgreSQL com RLS por usuário, tentativas validadas no banco e XP fixo concedido em transação ao concluir a lição.
- Simulador demonstrativo roteirizado com 12 cenários e feedback estruturado. Não usa IA nem voz.
- Glossário (40+ termos), 15+ modelos, 30+ objeções, laboratório didático de CNPJ e Central da Everest com fontes.
- Interface adaptável a celular e desktop.
- Meta diária e ranking opcional por apelido. O ranking nunca exibe e-mail ou nome de cadastro.

## Executar localmente

Requer Node.js 20+; a aplicação é estática e usa apenas módulos nativos do Node para servir os arquivos.

```powershell
node scripts/serve.mjs
```

Abra `http://localhost:4173`. O modo local grava perfil e progresso no armazenamento deste navegador. Para limpar o perfil de demonstração, remova a chave `sdr-na-pratica-v1` do `localStorage`.

## Supabase

O projeto de desenvolvimento ligado a este trabalho é `DUOSDR` (`tevxfimliwgbdygodwhu`). A migration e o seed reproduzível estão em `supabase/`.

1. Aplique as migrations em ordem: `20261130000000_sdr_na_pratica.sql`, `20261130001000_private_answer_keys_and_indexes.sql` e `20261130002000_persist_gamification.sql`.
2. Gere/aplique o seed com `node scripts/build-seed.mjs` e execute `supabase/seed.sql` no SQL Editor. O seed usa o schema `private` para manter gabaritos fora da API pública.
3. `supabase-config.js` já aponta para o projeto DUOSDR com chave **publishable**. Para usar outro projeto, substitua esses dois valores em Project Settings → API.
4. Nunca use chave `service_role` ou `secret` no navegador. A RLS precisa permanecer ativa.
5. Configure autenticação por e-mail no Supabase e ajuste a URL de redirecionamento para o endereço da aplicação.

O seed pode ser regenerado após alterações no conteúdo. O comando escreve apenas `supabase/seed.sql`.

## Conhecimento institucional e fontes

As seis páginas institucionais usadas estão registradas em `content.js`, com links e data de conferência `2026-11-30`. Informação sem confirmação de preço, prazo, condição, resultado ou escopo deve ser escalada à equipe responsável. As páginas oficiais têm conteúdo promocional; o curso não transforma alegações gerais em garantias comerciais.

## Configuração opcional de IA

Não há chamada à OpenAI nesta versão. As simulações são roteirizadas e continuam disponíveis sem chave. Se IA for adicionada futuramente, a chave deve ficar exclusivamente em um backend/Edge Function, com limites de custo, contexto e tentativas. `.env.example` documenta variáveis possíveis sem credenciais.

## Segurança e limitações conhecidas

- No modo local, dados ficam apenas neste navegador e não são autenticação segura nem sincronização entre dispositivos.
- No modo Supabase, progresso e tentativas são isolados por `auth.uid()`. As respostas corretas vêm do banco, e o XP é fixo no trigger do banco; o cliente não pode escolher a quantidade.
- O feedback do simulador é heurístico e local, não avaliação de IA ou de desempenho profissional.
- A Central Everest precisa de revisão interna antes de ser usada como material aprovado de vendas. A data indica a conferência das páginas, não uma garantia de que elas não mudaram depois.
- Não existe painel administrativo, Google login, voz ou geração de exercícios por IA nesta primeira entrega.

## Verificações executadas

- `node --test tests/*.test.mjs`: testes de estrutura/cobertura do conteúdo e fluxo de demonstração (login local, lição, três respostas e XP).
- `node --check` nos arquivos JavaScript do app e scripts.
- Contagem no Supabase: 13 unidades, 39 lições, 117 exercícios, 6 fontes, 12 serviços e 12 cenários; RLS ligada nas 21 tabelas públicas.
- Supabase Security Advisor: sem alertas. Os índices de chaves estrangeiras sinalizados pelo Performance Advisor foram adicionados.
- O navegador Playwright não alcançou `localhost` por restrição de rede do ambiente e bloqueou `file://`; o fluxo visual completo em navegador real não foi verificado nesta sessão.
