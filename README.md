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

O projeto de desenvolvimento ligado a este trabalho é `DUOSDR` (`tevxfimliwgbdygodwhu`). As migrations e o catálogo público estão em `supabase/`.

1. As três migrations anteriores e o catálogo completo já foram aplicados ao projeto DUOSDR. As migrations `20261201133200_secure_locked_lesson_content.sql` e `20261201140000_invoker_lesson_content.sql` movem o conteúdo para o schema privado, restringem a API pública e validam a liberação com RLS e uma função `SECURITY INVOKER`.
2. `node scripts/build-seed.mjs` gera somente títulos, objetivos e demais dados públicos. Não inclui explicações, perguntas, alternativas ou gabaritos. Uma nova instalação precisa de uma cópia segura do banco para provisionar esses corpos de lição.
3. `supabase-config.js` já aponta para o projeto DUOSDR com chave **publishable**. Para usar outro projeto, substitua esses dois valores em Project Settings → API.
4. Nunca use chave `service_role` ou `secret` no navegador. A RLS precisa permanecer ativa.
5. Configure autenticação por e-mail no Supabase e ajuste a URL de redirecionamento para o endereço da aplicação.

O catálogo público pode ser regenerado após alterações nos títulos e objetivos. O comando escreve apenas `supabase/seed.sql`.

### Autorização administrativa (Prompt 5A)

A migration `20261201150000_administrative_rbac.sql` amplia a tabela existente `user_roles` para os papéis `STUDENT`, `ADMIN`, `DEV` e `OWNER`, sem criar uma tabela paralela. A inscrição pública sempre cria `STUDENT`; papéis e permissões não podem ser alterados diretamente pelo navegador. RPCs validam o ator no banco, e políticas RLS isolam permissões, configurações e registros administrativos.

O primeiro `OWNER` não é criado pelo cadastro nem por uma RPC pública. Após aplicar a migration, uma pessoa que já tenha acesso confiável ao SQL Editor do projeto deve conferir a identidade e executar uma única vez, substituindo o e-mail pelo de uma conta verificada que controla:

```sql
do $$
declare v_user uuid; v_matches integer; v_ids uuid[];
begin
  select count(*), array_agg(id) into v_matches, v_ids
  from auth.users
  where lower(email) = lower('owner@example.com')
    and email_confirmed_at is not null;
  if v_matches <> 1 then raise exception 'Expected exactly one verified owner account'; end if;
  v_user := v_ids[1];
  insert into public.user_roles(user_id, role) values (v_user, 'OWNER');
end;
$$;
```

Somente o `OWNER` pode atribuir/revogar papéis `ADMIN` ou `DEV`; a API não tem operação que conceda `OWNER`. `ADMIN` pode conceder `ai_training` e `module_access`. Uma exceção de módulo não cria progresso nem XP e continua exigindo as lições anteriores dentro daquele módulo. Concessões por e-mail ficam pendentes até o Supabase Auth confirmar o mesmo endereço e são então associadas ao `auth.users.id`.

`admin_settings` aceita apenas chaves não secretas de controle de IA. Chaves de provedor devem ser configuradas como secrets de Supabase Edge Functions; nunca no frontend ou nessa tabela. A migration inclui concessão/revogação por RPC, gestão limitada de papel e configuração, trilha de auditoria de ações efetivamente executadas, e mantém `get_lesson_content` como `SECURITY INVOKER`.

Os cenários de banco estão em `supabase/tests/admin_rbac.sql`; o teste abre uma transação com contas fictícias e termina em `ROLLBACK`.

## Conhecimento institucional e fontes

As 13 unidades agora apresentam cada aula em três níveis (entender, aplicar e utilizar no trabalho) e exibem uma seção **Fontes e referências** com instituição/autor, URL, assunto, publicação/atualização, data de consulta, tipo, afirmações apoiadas e ciclo sugerido de revisão. A curadoria atual registra 28 fontes oficiais, educacionais, especializadas e institucionais, consultadas em `2026-12-01`. A aplicação sinaliza referências com revisão vencida conforme a data de consulta e o ciclo definido para cada tipo.

As regras tributárias, trabalhistas, contábeis e de privacidade têm revisão sugerida a cada 90 dias e antes de orientar alguém; as fontes institucionais da Everest, a cada 90 dias e antes de apresentar um serviço; materiais comerciais, anualmente ou quando a metodologia mudar. Essa cadência é uma rotina editorial, não garantia de atualização automática. Para legislação, consultar a fonte oficial vigente. Se algo da Everest não estiver confirmado institucionalmente, usar: “Informação não confirmada nas fontes institucionais disponíveis. Consultar a gestão da Everest.” Nenhum texto promocional foi tratado como garantia de preço, elegibilidade, prazo, escopo ou resultado.

## Configuração opcional de IA

Não há chamada à OpenAI nesta versão. As simulações são roteirizadas e continuam disponíveis sem chave. Se IA for adicionada futuramente, a chave deve ficar exclusivamente em um backend/Edge Function, com limites de custo, contexto e tentativas. `.env.example` documenta variáveis possíveis sem credenciais.

## Segurança e limitações conhecidas

- No modo local, dados ficam apenas neste navegador e não são autenticação segura nem sincronização entre dispositivos. Lições e XP exigem uma sessão Supabase; o modo local não libera atividades.
- No modo Supabase, progresso e tentativas são isolados por `auth.uid()`. As respostas corretas vêm do banco, e o XP é fixo no trigger do banco; o cliente não pode escolher a quantidade.
- O feedback do simulador é heurístico e local, não avaliação de IA ou de desempenho profissional.
- A Central Everest precisa de revisão interna antes de ser usada como material aprovado de vendas. A data indica a conferência das páginas, não uma garantia de que elas não mudaram depois.
- Não existe painel administrativo, Google login, voz ou geração de exercícios por IA nesta primeira entrega.

## Verificações executadas

- `node --test tests/*.test.mjs`: testes de estrutura/cobertura do conteúdo e fluxo de demonstração (login local, lição, três respostas e XP).
- `node --check` nos arquivos JavaScript do app e scripts.
- Contagem anterior no Supabase: 13 unidades, 39 lições, 117 exercícios, 6 fontes, 12 serviços e 12 cenários; RLS ligada nas 21 tabelas públicas. A lista curada de referências de aprendizagem é mantida no frontend em `content.js` e não altera o schema do Supabase.
- Supabase Security Advisor: sem alertas. Os índices de chaves estrangeiras sinalizados pelo Performance Advisor foram adicionados.
- O navegador Playwright não alcançou `localhost` por restrição de rede do ambiente e bloqueou `file://`; o fluxo visual completo em navegador real não foi verificado nesta sessão.

