-- Conteúdo inicial do SDR na Prática. Exemplos ficcionais; sem dados de clientes.

insert into public.courses(id,title,description,published) values('sdr-pratica-v1','SDR na Prática','Trilha inicial independente para formação de SDRs no setor contábil.',true) on conflict(id) do update set title=excluded.title,description=excluded.description,published=excluded.published;

insert into public.modules(id,course_id,sort_order,title,goal) values('u00','sdr-pratica-v1',0,'Boas-vindas e primeiros passos','Entenda a trilha e comece com curiosidade, sem precisar saber contabilidade.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l00','u00',0,'Seu ponto de partida','Você vai aprender em pequenas etapas: compreender, observar um exemplo, praticar e revisar. Errar uma resposta é parte do treino; o importante é entender o raciocínio.','Ao ouvir uma sigla desconhecida, anote a dúvida e confirme antes de explicar a um cliente.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l00-q0','u00-l00',0,'O que fazer ao errar uma questão?','["Recomeçar todo o curso","Ler a explicação e tentar aplicar o raciocínio","Pular o assunto para sempre"]'::jsonb,'A correção transforma a tentativa em aprendizagem; seu progresso não é apagado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l00-q1','u00-l00',1,'Preciso ser contadora para iniciar a trilha?','["Sim, é pré-requisito","Não; a trilha começa do zero","Só se já conhecer impostos"]'::jsonb,'A formação apresenta os conceitos básicos sem pressupor conhecimento prévio.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l00-q2','u00-l00',2,'Quando surgir uma informação institucional sem fonte, devo…','["Adivinhar pelo contexto","Dizer que precisa de confirmação","Prometer que existe"]'::jsonb,'Informação comercial precisa estar respaldada por fonte ou confirmação interna.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l01','u00',1,'Como estudar em sessões curtas','Uma sessão curta funciona melhor quando tem um objetivo claro. Leia com atenção, responda sem pressa e registre o conceito que ainda parece confuso.','Hoje: diferenciar lead de cliente. Amanhã: praticar uma pergunta de descoberta.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l01-q0','u00-l01',0,'Qual é uma boa meta para uma sessão curta?','["Ler tudo sem pausa","Aprender um conceito e praticá-lo","Decorar todas as siglas"]'::jsonb,'Um objetivo pequeno facilita foco e revisão.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l01-q1','u00-l01',1,'O que ajuda a fixar uma ideia?','["Só marcar a alternativa","Entender por que a resposta faz sentido","Evitar exemplos"]'::jsonb,'A explicação liga o conceito à decisão prática.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l01-q2','u00-l01',2,'Se uma lição ficar difícil, o melhor próximo passo é…','["Revisar o exemplo e tentar de novo","Apagar o progresso","Concluir sem ler"]'::jsonb,'A repetição com feedback faz parte da trilha.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l02','u00',2,'Seu diagnóstico inicial','O diagnóstico mostra assuntos para priorizar, não mede seu valor nem bloqueia o curso. Use suas respostas sinceras para escolher o que revisar.','Se CNPJ e CNAE parecem iguais, marque a dúvida: a trilha explica a diferença na Unidade 03.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l02-q0','u00-l02',0,'Para que serve o diagnóstico?','["Classificar quem pode trabalhar","Sugerir assuntos para revisar","Liberar somente quem acerta tudo"]'::jsonb,'É uma avaliação formativa e sem caráter eliminatório.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l02-q1','u00-l02',1,'Você não sabe responder uma pergunta. O que fazer?','["Escolher uma hipótese e depois estudar","Inventar uma certeza ao cliente","Desistir da conta"]'::jsonb,'A incerteza é um ponto de partida para aprendizagem, não algo a esconder.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u00-l02-q2','u00-l02',2,'Seu resultado baixo deve…','["Apagar XP","Orientar a revisão","Bloquear todas as lições"]'::jsonb,'O curso não pune dificuldade; direciona prática adicional.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u00-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u01','sdr-pratica-v1',1,'Fundamentos da profissão de SDR','Entenda pré-vendas, prospecção, qualificação e passagem de oportunidades.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l00','u01',0,'O papel da pessoa SDR','SDR vem de Sales Development Representative. Em muitas equipes, a função pesquisa e inicia conversas, compreende contexto e identifica se faz sentido encaminhar uma oportunidade.','Uma empresa demonstra interesse em organizar a área fiscal. A SDR registra a necessidade e combina uma conversa com o especialista.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l00-q0','u01-l00',0,'Qual é a responsabilidade central do SDR?','["Fazer diagnóstico contábil","Abrir conversas e qualificar oportunidades","Definir o preço final"]'::jsonb,'O SDR prepara a conversa comercial; questões técnicas e propostas cabem à equipe responsável.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l00-q1','u01-l00',1,'A pessoa SDR deve calcular o imposto provável do lead?','["Sim, para provar valor","Não; deve encaminhar a questão técnica","Só se pesquisar na internet"]'::jsonb,'Cálculo depende de análise profissional e contexto completo.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l00-q2','u01-l00',2,'Um bom encaminhamento registra…','["Apenas o nome do lead","Contexto, necessidade e próximo passo combinado","Uma conclusão tributária"]'::jsonb,'A passagem clara evita que o cliente repita tudo e apoia a equipe.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l01','u01',1,'Lead, prospect e funil','Lead é um contato que pode ter interesse ou aderência. Prospect é um potencial cliente que passou por alguma avaliação de perfil. O funil descreve etapas do processo comercial.','Um contato encontrado em uma lista ainda não confirmou necessidade: é um lead a pesquisar, não uma venda garantida.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l01-q0','u01-l01',0,'Contato recém-identificado, ainda sem conversa: o que é?','["Cliente ativo","Lead","Contrato"]'::jsonb,'É um contato potencial, ainda sem validação comercial.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l01-q1','u01-l01',1,'O funil representa…','["A estrutura do escritório","Etapas da jornada comercial","O cálculo de impostos"]'::jsonb,'Ele ajuda a acompanhar onde cada oportunidade está.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l01-q2','u01-l01',2,'Qualificação transforma automaticamente um lead em cliente?','["Sim","Não; indica aderência e próximo passo","Somente se responder rápido"]'::jsonb,'Qualificação orienta prioridade, mas não garante contratação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l02','u01',2,'Rotina e passagem de oportunidade','Uma rotina de SDR pode incluir planejamento, pesquisa, contato, registro no CRM, retorno combinado e passagem. O acordo entre SDR e closer define o que é uma oportunidade pronta.','Antes da reunião, anote quem participa, motivo do contato, dúvidas e horário acordado.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l02-q0','u01-l02',0,'Depois de combinar um retorno, a SDR deve…','["Registrar data e contexto","Esperar lembrar depois","Reiniciar a prospecção do zero"]'::jsonb,'Registro reduz esquecimentos e mantém continuidade.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l02-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l02-q1','u01-l02',1,'A passagem de oportunidade deve acontecer…','["Com informações úteis e consentimento sobre o próximo passo","Sem informar o cliente","Com uma promessa de fechamento"]'::jsonb,'Transparência e contexto ajudam o cliente e o time.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u01-l02-q2','u01-l02',2,'Quem determina critérios de oportunidade?','["A SDR sozinha","A empresa e o time comercial","O lead, sem processo"]'::jsonb,'Critérios devem ser alinhados internamente e documentados.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u01-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u02','sdr-pratica-v1',2,'Conhecendo a Everest','Consulte fontes oficiais e apresente serviços sem prometer resultados.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l00','u02',0,'Como apresentar a empresa com segurança','A Everest se apresenta em seu site como empresa de gestão contábil e empresarial. A página institucional fala em parceria com empreendedores e em simplificar informações de negócio. Isso descreve o posicionamento publicado, não garante um resultado específico.','Uma apresentação prudente: “A Everest divulga serviços de gestão contábil e empresarial. Posso entender seu contexto e conectar você à equipe para avaliar o que faz sentido.”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l00-q0','u02-l00',0,'O que sustenta uma afirmação institucional?','["Uma publicação oficial consultável","Uma suposição da SDR","Um comentário antigo de terceiro"]'::jsonb,'A central da Everest registra a fonte oficial para consulta.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l00-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l00-q1','u02-l00',1,'Posso afirmar que todo cliente reduzirá impostos?','["Sim, se a página fala em planejamento","Não; resultado depende de análise","Sim, como forma de abordagem"]'::jsonb,'Uma possibilidade divulgada não é garantia individual.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l00-q2','u02-l00',2,'A página diz “atendimento para todo Brasil”. Posso apresentar isso?','["Sim, atribuindo à página e conferindo atualização","Não, nunca citar alcance","Sim, como uma garantia de prazo"]'::jsonb,'Use fonte, data de conferência e escale condições específicas.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l00-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l01','u02',1,'Serviços contábeis e rotinas','A página de soluções descreve assessoria contábil, fiscal e de departamento pessoal, além de contabilidade consultiva. A finalidade geral de um serviço não responde automaticamente se ele se aplica a um caso específico.','Pergunta segura: “Como vocês organizam hoje as rotinas fiscais e o envio de documentos?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l01-q0','u02-l01',0,'Quem avalia se uma empresa precisa trocar regime tributário?','["A SDR durante a primeira ligação","O profissional responsável, após análise","Qualquer pessoa com o CNAE"]'::jsonb,'A SDR identifica sinais e encaminha; não presta consultoria técnica.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l01-q1','u02-l01',1,'Departamento pessoal costuma lidar com…','["Rotinas relacionadas a vínculos e folha","Prospectar novos clientes","Definir marca"]'::jsonb,'Essa é uma explicação geral; o escopo da Everest deve ser conferido na fonte.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l01-q2','u02-l01',2,'Uma descrição do serviço permite dizer que ele inclui tudo?','["Sim","Não; descreva apenas o divulgado e confirme escopo","Sim, se o lead pedir"]'::jsonb,'O escopo exato e as condições precisam de validação interna.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l02','u02',2,'Serviços por segmento e fontes','O site possui páginas específicas para saúde, advocacia, construção civil e autônomos/MEI. Essas páginas divulgam exemplos de atendimento, mas não substituem avaliação de elegibilidade ou proposta.','Para um consultório, pergunte sobre a forma atual de organização e encaminhe dúvidas sobre CNES à equipe que conhece o escopo vigente.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l02-q0','u02-l02',0,'Onde consultar o que a Everest divulga para saúde?','["Na página oficial de especialidade","Em uma resposta inventada por IA","Em qualquer anúncio antigo"]'::jsonb,'A Central de Conhecimento associa cada tema ao endereço oficial.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l02-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l02-q1','u02-l02',1,'A SDR pode garantir inscrição no CNES em qualquer situação?','["Sim","Não; deve confirmar escopo e caso com especialista","Sim, se o lead pedir urgência"]'::jsonb,'A publicação informa assistência, não autoriza garantir prazo ou resultado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l02-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u02-l02-q2','u02-l02',2,'O site publicou um serviço, mas faltam preço e prazo. O que responder?','["Informação precisa ser confirmada com a equipe responsável","Inventar uma faixa","Prometer retorno amanhã"]'::jsonb,'O produto sinaliza explicitamente os campos sem confirmação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u02-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u03','sdr-pratica-v1',3,'Contabilidade sem mistério','Aprenda o vocabulário suficiente para conduzir uma conversa inicial.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l00','u03',0,'CNPJ, CNAE e natureza da empresa','CNPJ identifica uma pessoa jurídica no cadastro. CNAE descreve atividades econômicas. O número cadastral não explica sozinho a operação real nem determina a melhor tributação.','Uma empresa pode ter atividade principal e secundárias; confirme o que realmente faz em vez de inferir tudo pelo cadastro.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l00-q0','u03-l00',0,'O que o CNPJ identifica?','["Uma pessoa jurídica no cadastro","O lucro do negócio","O regime tributário automaticamente"]'::jsonb,'Cadastro não é demonstração financeira nem decisão tributária.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l00-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l00-q1','u03-l00',1,'O CNAE descreve…','["Atividade econômica cadastrada","Faturamento do mês","Quantidade de funcionários"]'::jsonb,'A atividade precisa ser interpretada com o contexto do negócio.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l00-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l00-q2','u03-l00',2,'É seguro definir necessidade só pelo CNAE?','["Sim","Não; confirme atividade e contexto","Sim, se for um CNAE conhecido"]'::jsonb,'Registros podem não contar a história completa da operação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l01','u03',1,'Receita, custos e caixa','Receita é valor obtido com vendas ou serviços no contexto contábil. Custo e despesa têm usos diferentes na análise financeira. Fluxo de caixa observa entradas e saídas de dinheiro ao longo do tempo.','Uma clínica pode emitir uma nota agora e receber depois; receita e entrada de caixa não são necessariamente simultâneas.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l01-q0','u03-l01',0,'Receita e saldo em caixa são sempre a mesma coisa?','["Sim","Não","Só para MEI"]'::jsonb,'A data de reconhecimento e a data de recebimento podem diferir.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l01-q1','u03-l01',1,'O fluxo de caixa ajuda a observar…','["Entradas e saídas ao longo do tempo","Somente impostos anuais","O CNAE correto"]'::jsonb,'É uma ferramenta de acompanhamento financeiro.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l01-q2','u03-l01',2,'Uma dúvida sobre margem e lucro de um lead deve ser…','["Respondida com número inventado","Explorada e encaminhada para análise profissional","Usada como promessa comercial"]'::jsonb,'A SDR pode investigar a necessidade sem produzir diagnóstico financeiro.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l02','u03',2,'Regime tributário e obrigações','Simples Nacional, Lucro Presumido e Lucro Real são regimes tributários com regras distintas. Elegibilidade e adequação dependem de atividade, receitas, estrutura e regras vigentes.','Se um empresário pergunta qual regime paga menos, registre o contexto e peça uma conversa técnica; não conclua a partir de uma única informação.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l02-q0','u03-l02',0,'Qual regime é melhor para toda empresa?','["Simples","Lucro Presumido","Nenhum serve para todas; exige análise"]'::jsonb,'Não há resposta universal; caso e regra vigente importam.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l02-q0',2) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l02-q1','u03-l02',1,'Uma obrigação acessória é…','["Informação que pode precisar ser entregue ao fisco","Uma técnica de abordagem","Uma promessa de economia"]'::jsonb,'O termo geral se refere a declarações/informações exigidas conforme a situação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u03-l02-q2','u03-l02',2,'Para comparar regimes, a SDR deve…','["Pedir contexto e encaminhar","Escolher o mais barato pela internet","Garantir economia"]'::jsonb,'A comparação precisa ser feita por profissional habilitado com dados adequados.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u03-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u04','sdr-pratica-v1',4,'Pesquisa empresarial e CNPJ','Pesquise com finalidade profissional, fontes oficiais e respeito à privacidade.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l00','u04',0,'Preparar uma pesquisa útil','Pesquise apenas informações necessárias para qualificar o contato. Registre fonte e data; se houver divergência entre dados públicos e relato do empresário, faça uma pergunta neutra.','“Vi que a atividade cadastrada parece ser consultoria; continua sendo a principal atividade de vocês?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l00-q0','u04-l00',0,'Uma boa pesquisa prévia deve…','["Coletar o máximo possível, sem critério","Usar fontes relevantes e registrar a origem","Substituir a conversa"]'::jsonb,'Pesquisa serve para orientar perguntas, não para presumir necessidades.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l00-q1','u04-l00',1,'Se o cadastro parecer desatualizado, você deve…','["Apontar o fato como acusação","Confirmar com uma pergunta aberta","Ignorar o que o lead disser"]'::jsonb,'Perguntas neutras corrigem hipóteses sem constrangimento.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l00-q2','u04-l00',2,'Qual é a boa prática com dados pessoais?','["Usar tudo que encontrar","Limitar-se ao necessário e às regras internas","Compartilhar em grupos"]'::jsonb,'Finalidade, necessidade e segurança orientam o tratamento.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l01','u04',1,'Consultar CNPJ com fontes oficiais','Para situação cadastral e comprovante, use serviços oficiais da Receita Federal/REDESIM conforme disponibilidade. O Laboratório de CNPJ da plataforma não consulta dados reais: ele treina como interpretar campos em exemplos fictícios.','No cenário didático, confira situação, data e atividade; não confunda situação cadastral com saúde financeira.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l01-q0','u04-l01',0,'Situação cadastral ativa comprova que a empresa é lucrativa?','["Sim","Não","Só se tiver funcionários"]'::jsonb,'O status cadastral não revela desempenho financeiro.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l01-q1','u04-l01',1,'A ferramenta interna consulta CNPJs reais?','["Sim, consulta automática","Não; é um exercício com exemplo fictício","Sim, via base de clientes"]'::jsonb,'Ela demonstra leitura de campos e aponta links oficiais.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l01-q2','u04-l01',2,'Onde verificar os dados oficiais?','["No serviço da Receita Federal/REDESIM","Em um palpite do buscador","Em uma planilha pessoal"]'::jsonb,'Use a fonte pública oficial para consulta atualizada.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l02','u04',2,'Transformar pesquisa em hipótese','Uma hipótese de necessidade ajuda a escolher perguntas; não deve ser apresentada como diagnóstico. Separe fato observado, dúvida a validar e próximo passo.','Fato: a empresa tem mais de uma atividade cadastrada. Hipótese: talvez a operação tenha mudado. Pergunta: “Quais serviços hoje representam a maior parte do negócio?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l02-q0','u04-l02',0,'Qual frase distingue hipótese de fato?','["“Notei X; isso ainda reflete sua operação?”","“Sei exatamente o que você precisa”","“Seu cadastro prova que paga imposto demais”"]'::jsonb,'A primeira frase convida à validação sem afirmar conclusão.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l02-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l02-q1','u04-l02',1,'O objetivo da pesquisa é…','["Prever o imposto","Personalizar uma pergunta relevante","Garantir uma reunião"]'::jsonb,'Pesquisa melhora contexto, mas não substitui diagnóstico.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l02-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u04-l02-q2','u04-l02',2,'Ao achar uma inconsistência, registre…','["Uma conclusão definitiva","Fonte, data e pergunta de confirmação","Só o CPF do contato"]'::jsonb,'Esse registro ajuda o especialista a conferir o caso.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u04-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u05','sdr-pratica-v1',5,'Perfis de leads','Adapte ritmo, canal e próximo passo ao contexto e à disposição do contato.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l00','u05',0,'Lead frio, morno e quente','Esses rótulos descrevem sinais de engajamento no processo, não o valor da pessoa. Frio: sem interação recente; morno: algum interesse; quente: necessidade e intenção de avançar mais claras.','Uma indicação pode ser morna, mas ainda é preciso entender necessidade e autorização para conversar.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l00-q0','u05-l00',0,'Um lead frio deve receber…','["Pressão imediata","Contexto breve e pergunta simples","Uma proposta técnica"]'::jsonb,'Contato inicial deve ser respeitoso e de baixa fricção.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l00-q1','u05-l00',1,'Lead quente significa venda garantida?','["Sim","Não; apenas sinais de avanço","Sim, se respondeu rápido"]'::jsonb,'Intenção é sinal, não contrato.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l00-q2','u05-l00',2,'O que define a temperatura do lead?','["Um rótulo permanente","Sinais observáveis e atualizados","A intuição isolada"]'::jsonb,'Registre os sinais e revise conforme a conversa evolui.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l01','u05',1,'Segmento e contexto de negócio','Segmentos têm rotinas e vocabulários próprios. Faça perguntas para entender modelo de receita, operação e prioridade, sem tratar todas as empresas de um setor como iguais.','Dois escritórios de advocacia podem ter equipe, volume de honorários e prioridades bem diferentes.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l01-q0','u05-l01',0,'Como adaptar uma abordagem a um segmento?','["Perguntar sobre a operação específica","Usar estereótipos","Copiar a mesma promessa"]'::jsonb,'Personalização deve partir do que o próprio contato conta.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l01-q1','u05-l01',1,'O segmento de saúde permite concluir qual regime usar?','["Sim","Não; contexto e análise são necessários","Sim, se for clínica"]'::jsonb,'Segmento não é suficiente para conclusão tributária.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l01-q2','u05-l01',2,'Qual é um sinal de aderência?','["Necessidade relacionada ao serviço divulgado","Uma suposição de renda","Não responder uma vez"]'::jsonb,'Aderência conecta necessidade observada ao escopo verificável.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l02','u05',2,'Prioridade e próximo passo','Priorize de acordo com critérios definidos pela equipe, como aderência, urgência relatada e disponibilidade para conversar. Não invente prioridade nem esconda limitações.','“Pelo que você contou, faz sentido marcar uma conversa de avaliação com a equipe?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l02-q0','u05-l02',0,'Quem define a prioridade comercial?','["Critérios alinhados pela equipe","A quantidade de emojis","Uma impressão sem registro"]'::jsonb,'Critérios consistentes tornam a triagem mais justa e útil.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l02-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l02-q1','u05-l02',1,'Se não há aderência agora, você deve…','["Forçar uma reunião","Registrar e encerrar com respeito, conforme processo","Inventar urgência"]'::jsonb,'Um não no momento pode ser respeitado e registrado conforme política.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l02-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u05-l02-q2','u05-l02',2,'Um próximo passo claro inclui…','["Responsável e combinação de retorno","Uma promessa vaga","Nenhuma data"]'::jsonb,'Acordo concreto reduz atrito e esquecimentos.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u05-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u06','sdr-pratica-v1',6,'Comunicação e abordagem','Conduza uma conversa clara, humana e sem pressão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l00','u06',0,'Abertura e contexto','Uma boa abertura identifica quem fala, explica por que entrou em contato e pede espaço para uma pergunta curta. Evite fingir relação ou urgência.','“Olá, sou Ana da equipe de pré-vendas. Estou entrando em contato porque você pediu informações sobre contabilidade para clínicas. Posso fazer uma pergunta rápida?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l00-q0','u06-l00',0,'Uma abertura clara deve…','["Dizer quem fala e contextualizar","Esconder o objetivo","Criar urgência falsa"]'::jsonb,'Transparência ajuda a pessoa a decidir se quer continuar.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l00-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l00-q1','u06-l00',1,'Qual pedido respeita o tempo?','["“Preciso de 30 minutos agora”","“Posso fazer uma pergunta rápida?”","“Você tem obrigação de responder”"]'::jsonb,'Permissão explícita reduz pressão.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l00-q2','u06-l00',2,'Você não conhece a pessoa. Deve dizer…','["“Como combinamos ontem”","A verdade sobre a origem do contato","Que é indicação, para gerar confiança"]'::jsonb,'Não invente contexto nem vínculo.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l01','u06',1,'Escuta ativa e perguntas','Faça uma pergunta por vez. Escute sem completar a frase da pessoa e confirme o que entendeu antes de apresentar um próximo passo.','“Então hoje o maior desafio é acompanhar as despesas da obra, certo?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l01-q0','u06-l01',0,'Depois de ouvir uma necessidade, é útil…','["Resumir e confirmar","Mudar de assunto","Ler um roteiro inteiro"]'::jsonb,'A confirmação mostra escuta e corrige mal-entendidos.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l01-q1','u06-l01',1,'Qual pergunta abre espaço para contexto?','["“Você não acha caro?”","“Como funciona isso hoje?”","“Você precisa contratar já?”"]'::jsonb,'Pergunta aberta estimula explicação sem sugerir uma resposta.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l01-q2','u06-l01',2,'Falar sem interrupção é sempre escuta ativa?','["Sim","Não; também é preciso acompanhar e confirmar","Só no telefone"]'::jsonb,'Escuta inclui atenção, pergunta e confirmação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l02','u06',2,'Mensagem escrita e acompanhamento','Mensagens curtas devem ter contexto, intenção e um convite fácil de responder. O follow-up deve respeitar o combinado e a política da empresa.','“Oi, Paula. Retomo nossa conversa sobre organização financeira. Ainda faz sentido marcarmos uma conversa com a equipe? Se preferir, posso encerrar por aqui.”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l02-q0','u06-l02',0,'Um follow-up respeitoso inclui…','["Contexto e opção de não continuar","Várias cobranças seguidas","Uma ameaça de perder benefício"]'::jsonb,'A pessoa deve poder recusar sem constrangimento.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l02-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l02-q1','u06-l02',1,'O melhor momento do retorno é…','["O que foi combinado ou permitido","A cada hora","Quando a SDR lembrar"]'::jsonb,'Cadência precisa respeitar o acordo e as regras internas.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u06-l02-q2','u06-l02',2,'Uma mensagem deve provar…','["Que a empresa garante economia","Por que o contato é relevante","Que o cliente está errado"]'::jsonb,'Relevância é melhor que exagero.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u06-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u07','sdr-pratica-v1',7,'Perguntas de qualificação','Descubra contexto, prioridade, impacto e processo de decisão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l00','u07',0,'Contexto e processo atual','Comece entendendo como o processo funciona hoje, quem participa e o que a empresa quer melhorar. Não transforme qualificação em interrogatório.','“Como vocês enviam documentos para a contabilidade hoje?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l00-q0','u07-l00',0,'Qual sequência favorece uma conversa?','["Perguntas abertas, escuta e aprofundamento","Dez perguntas em sequência","Preço antes do contexto"]'::jsonb,'O ritmo deve acompanhar a resposta do contato.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l00-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l00-q1','u07-l00',1,'Qual pergunta explora processo?','["“Quem errou?”","“Como fazem hoje?”","“Você entende de contabilidade?”"]'::jsonb,'A pergunta coleta contexto sem culpar.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l00-q2','u07-l00',2,'A SDR deve coletar dados além do necessário?','["Sim","Não; apenas o que ajuda o propósito comercial","Sim, para preencher CRM"]'::jsonb,'Minimização de dados protege a pessoa e a empresa.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l01','u07',1,'Problema, impacto e prioridade','Entender a dificuldade e o impacto percebido ajuda a decidir se há valor em envolver um especialista. Deixe o próprio empresário descrever consequências e prioridade.','“Quando esse controle atrasa, o que fica mais difícil para você?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l01-q0','u07-l01',0,'Quem deve definir o impacto do problema?','["O próprio cliente, com suas palavras","A SDR por ele","Um anúncio"]'::jsonb,'Não atribua uma dor que a pessoa não relatou.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l01-q1','u07-l01',1,'A resposta “não é prioridade agora” indica…','["Que a pessoa precisa ser pressionada","Um sinal para alinhar próximo passo ou encerrar","Que o lead é ruim"]'::jsonb,'Respeite prioridade e registre o que foi combinado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l01-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l01-q2','u07-l01',2,'O que é uma pergunta de impacto?','["“O que isso dificulta no dia a dia?”","“Você quer pagar menos, certo?”","“Vai contratar quando?”"]'::jsonb,'Ela explora consequências sem conduzir a resposta.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l02','u07',2,'Decisor, processo e agenda','Mapeie quem participa da decisão e como uma avaliação acontece. Peça permissão antes de envolver outras pessoas e confirme data, canal e participantes.','“Quem mais gostaria de participar dessa conversa para avaliar o processo?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l02-q0','u07-l02',0,'Por que perguntar quem participa?','["Para excluir pessoas","Para convidar os envolvidos certos","Para pressionar o dono"]'::jsonb,'Uma reunião útil inclui quem precisa avaliar o tema.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l02-q1','u07-l02',1,'Antes de agendar, confirme…','["Data, canal, objetivo e participantes","Somente o nome","Que o contrato será assinado"]'::jsonb,'Confirmação reduz faltas e expectativas incorretas.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u07-l02-q2','u07-l02',2,'A agenda deve ser apresentada como…','["Uma avaliação com a equipe","Uma garantia de resultado","Uma contratação obrigatória"]'::jsonb,'Seja honesta sobre o propósito da reunião.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u07-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u08','sdr-pratica-v1',8,'Objeções e situações difíceis','Responda com empatia, esclareça sem discutir e saiba quando escalar.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l00','u08',0,'Ouvir antes de responder','Uma objeção é uma preocupação ou condição, não um convite para debate. Acolha, faça uma pergunta de esclarecimento e responda dentro do que você sabe.','“Entendo. Quando você diz que está caro, está comparando com uma proposta ou com o orçamento previsto?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l00-q0','u08-l00',0,'O primeiro passo diante de uma objeção é…','["Contradizer","Ouvir e esclarecer o que a pessoa quer dizer","Dar desconto"]'::jsonb,'Compreender a preocupação evita uma resposta genérica.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l00-q1','u08-l00',1,'Se a pergunta exigir cálculo tributário, você deve…','["Adivinhar","Encaminhar à equipe técnica","Usar uma promessa"]'::jsonb,'Questões técnicas precisam de avaliação adequada.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l00-q2','u08-l00',2,'Empatia significa concordar com tudo?','["Sim","Não; significa reconhecer e compreender","Só em atendimento presencial"]'::jsonb,'É possível acolher sem prometer ou validar uma afirmação técnica.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l01','u08',1,'Preço, confiança e momento','Sem tabela confirmada, não invente preço. Explore o que a pessoa considera importante e ofereça encaminhamento para uma proposta adequada, se fizer sentido.','“Não tenho um valor confirmado para o seu caso. Posso pedir que a equipe avalie o contexto e explique a proposta?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l01-q0','u08-l01',0,'Não há preço publicado. Responda…','["“Custa R$ 500”","“O valor precisa ser confirmado com a equipe”","“É sempre barato”"]'::jsonb,'Preço e condições comerciais não devem ser inventados.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l01-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l01-q1','u08-l01',1,'“Já tenho contador.” Uma pergunta útil é…','["“O que funciona bem e o que gostaria de melhorar?”","“Então seu contador é ruim”","“Troque hoje”"]'::jsonb,'A pergunta entende satisfação sem atacar terceiros.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l01-q2','u08-l01',2,'Se a pessoa não quer conversar agora…','["Respeite e confirme se aceita retorno","Insista até ceder","Aumente o tom"]'::jsonb,'A autonomia do contato deve ser respeitada.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l02','u08',2,'Desescalar e encaminhar','Quando surgir reclamação, urgência, risco jurídico ou dúvida sensível, mantenha tom calmo, registre o essencial e siga o canal interno de encaminhamento.','“Quero garantir que sua dúvida chegue a quem pode avaliar. Posso registrar o contexto e pedir que a equipe responsável retorne?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l02-q0','u08-l02',0,'Uma reclamação deve ser…','["Debatida pela SDR","Escutada, registrada e encaminhada conforme processo","Apagada do CRM"]'::jsonb,'Escalonamento correto preserva contexto e encaminha à pessoa preparada.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l02-q1','u08-l02',1,'O que evitar durante tensão?','["Interromper e atribuir culpa","Falar com calma","Confirmar o próximo passo"]'::jsonb,'Evite escalada e acusações.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u08-l02-q2','u08-l02',2,'Se não sabe a resposta, diga…','["“Essa informação precisa ser confirmada com a equipe responsável”","“Com certeza”","“Pesquisei e acho que”"]'::jsonb,'É a resposta segura indicada pela plataforma para lacunas.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u08-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u09','sdr-pratica-v1',9,'Especialização por segmento','Use contexto setorial para perguntar melhor, sem presumir situações.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l00','u09',0,'Saúde e profissionais liberais','A página da Everest para saúde cita médicos, dentistas, fisioterapeutas e psicólogos e descreve temas como gestão contábil especializada, consultoria financeira e CNES. Confirme escopo e aplicabilidade com a equipe.','“Sua atividade é como profissional autônomo, clínica ou ambos?” pode esclarecer a estrutura sem pressupor regime.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l00-q0','u09-l00',0,'O site lista inscrição/manutenção CNES. A SDR pode garantir prazo?','["Sim","Não; prazo depende de caso e precisa ser confirmado","Sim, se o cliente for médico"]'::jsonb,'A publicação descreve suporte, não um prazo garantido.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l00-q1','u09-l00',1,'Como abrir conversa com clínica?','["Perguntar sobre estrutura e desafio atual","Afirmar que paga imposto demais","Recomendar um regime"]'::jsonb,'Contexto vem antes da recomendação.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l00-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l00-q2','u09-l00',2,'Um profissional de saúde pode ser sempre MEI?','["Sim","Não presuma; encaminhe elegibilidade à equipe","Sim, se trabalha sozinho"]'::jsonb,'Elegibilidade depende de atividade e regras vigentes.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l01','u09',1,'Advocacia e construção civil','As páginas da Everest citam, para advocacia, gestão de honorários e gestão financeira; para construção civil, gestão de custos de obras, CNO e outros temas publicados. A necessidade real deve ser investigada.','“Como vocês acompanham hoje receitas e despesas por obra?” é pergunta de contexto, não diagnóstico.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l01-q0','u09-l01',0,'Em construção civil, qual pergunta é exploratória?','["“Como controlam custos por obra hoje?”","“Seu RET está errado”","“Garanto redução de custo”"]'::jsonb,'Pergunte pelo processo sem concluir o problema.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l01-q1','u09-l01',1,'Na advocacia, a página cita gestão de…','["Honorários","Estoque farmacêutico","Folha hospitalar"]'::jsonb,'A fonte oficial da especialidade descreve gestão de honorários.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l01-q2','u09-l01',2,'Falar em CNO autoriza garantir regularização em qualquer caso?','["Sim","Não","Sim, sem documentos"]'::jsonb,'Escopo, documentos e situação precisam de avaliação técnica.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l02','u09',2,'MEI, autônomos e demais setores','A página de autônomos/MEI publica temas como planejamento tributário, emissão e controle de notas e regularização. Para outros segmentos, verifique se há descrição específica antes de atribuir serviços.','Um lead MEI pergunta sobre limite e obrigações: registre a pergunta e confirme a regra vigente com material oficial/equipe.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l02-q0','u09-l02',0,'Uma lista da página geral mostra um serviço específico para todo setor?','["Sim","Não; confira a página e escopo aplicável","Sim, porque existe no site"]'::jsonb,'Divulgação geral não comprova aplicabilidade a todos os casos.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l02-q1','u09-l02',1,'Uma dúvida de limite do MEI deve ser respondida usando…','["Uma regra memorizada sem data","Fonte oficial atual ou encaminhamento","Uma comparação com outro cliente"]'::jsonb,'Regras podem mudar e dependem de contexto.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l02-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u09-l02-q2','u09-l02',2,'A plataforma usa exemplos de clientes reais?','["Sim, dados copiados","Não; cenários de treino são fictícios","Sim, sem nome"]'::jsonb,'O material de prática não usa dados reais de clientes.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u09-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u10','sdr-pratica-v1',10,'LGPD, ética e segurança','Proteja dados, respeite preferências e faça afirmações responsáveis.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l00','u10',0,'Dados pessoais e finalidade','Dados pessoais identificam ou podem identificar uma pessoa. Use apenas dados necessários para finalidade legítima e siga políticas, avisos e bases legais definidos pela empresa.','Não copie documentos de um contato para notas abertas quando basta registrar “prefere retorno por e-mail”.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l00-q0','u10-l00',0,'O que é minimização de dados?','["Coletar tudo","Usar só o necessário para a finalidade","Salvar em qualquer planilha"]'::jsonb,'Menos exposição reduz risco e mantém o propósito claro.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l00-q1','u10-l00',1,'Um CNPJ é dado pessoal em todos os contextos?','["Sempre","Nunca; contexto importa e dados associados podem identificar pessoas","Só em e-mail"]'::jsonb,'Dados de pessoa jurídica e dados pessoais têm tratamentos distintos; avalie o contexto.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l00-q2','u10-l00',2,'Onde registrar informação sensível?','["Em notas sem controle","No sistema aprovado e apenas quando necessário","Em mensagens pessoais"]'::jsonb,'Siga controles e políticas internas de segurança.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l00-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l01','u10',1,'Consentimento, preferência e contato','Respeite descadastro, oposição e preferências de canal segundo processo interno. Identifique-se e explique a origem do contato; não esconda como os dados foram obtidos.','“Se não quiser receber novos contatos, posso registrar sua preferência agora.”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l01-q0','u10-l01',0,'A pessoa pede para parar contatos. Você deve…','["Registrar e seguir o processo de bloqueio","Trocar de número e insistir","Apagar o pedido"]'::jsonb,'A preferência precisa ser respeitada no processo aprovado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l01-q1','u10-l01',1,'Transparência no contato inclui…','["Identificação e motivo","Fingir ser cliente","Ocultar a empresa"]'::jsonb,'A pessoa precisa saber quem a procurou e por quê.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l01-q2','u10-l01',2,'Pode compartilhar a lista de leads com terceiros?','["Sim","Não sem autorização e processo adequado","Sim, se for comercial"]'::jsonb,'Compartilhamento de dados exige análise e controles.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l01-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l02','u10',2,'Ética na conversa comercial','Não use medo, urgência falsa, garantias sem base ou comparação depreciativa. Diferencie uma informação publicada de um resultado que depende de análise.','“A empresa divulga consultoria tributária; a equipe pode avaliar se existe oportunidade no seu caso” é mais responsável que “vamos reduzir seus impostos”.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l02-q0','u10-l02',0,'Qual frase é ética?','["“Garantimos economia”","“A equipe avalia se existe oportunidade no seu caso”","“Seu contador está fazendo errado”"]'::jsonb,'A frase não transforma um serviço em promessa de resultado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l02-q1','u10-l02',1,'Uma concorrente cometeu erro?','["A SDR deve acusá-la","Não; evite julgamento e foque no contexto relatado","Sim, para criar urgência"]'::jsonb,'A conversa deve ser profissional e verificável.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l02-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u10-l02-q2','u10-l02',2,'Um elogio publicado comprova resultado para qualquer futuro cliente?','["Sim","Não; é uma experiência individual publicada","Sim, se citar o nome"]'::jsonb,'Depoimentos não são garantia universal.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u10-l02-q2',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u11','sdr-pratica-v1',11,'Técnicas avançadas de SDR','Organize cadência, CRM, indicadores e conversas com consistência.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l00','u11',0,'Cadência e experimentação','Cadência define tentativas e intervalos por canal, respeitando preferências e políticas. Teste uma mudança de cada vez e avalie qualidade além de volume.','Se muitos contatos respondem “não lembro de você”, revise clareza do contexto antes de aumentar tentativas.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l00-q0','u11-l00',0,'Uma cadência responsável é…','["Ilimitada","Planejada, respeitosa e alinhada à política","Idêntica para todas as pessoas"]'::jsonb,'Cadência combina contexto, frequência e regras internas.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l00-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l00-q1','u11-l00',1,'Ao testar nova mensagem, é melhor…','["Mudar tudo ao mesmo tempo","Alterar um elemento e acompanhar resultados","Julgar por uma resposta"]'::jsonb,'Uma mudança controlada ajuda a interpretar o resultado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l00-q2','u11-l00',2,'Qual indicador complementa volume de contatos?','["Qualidade das conversas e aderência","Tamanho do teclado","Número de emojis"]'::jsonb,'Volume sozinho não mede qualidade ou resultado comercial.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l00-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l01','u11',1,'CRM e registro de qualidade','Registre fatos, palavras do contato, estágio, fonte e próximo passo. Separe observação de opinião e evite armazenar dados excessivos.','Fato: “pediu retorno em 15 de maio”. Opinião a evitar: “não se importa com a empresa”.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l01-q0','u11-l01',0,'Um bom registro descreve…','["Fatos e acordo realizado","Diagnóstico pessoal","Rumores"]'::jsonb,'Registros objetivos ajudam o time e reduzem julgamento.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l01-q1','u11-l01',1,'Para que serve o CRM?','["Guardar histórico e organizar oportunidades","Substituir escuta","Definir tributação"]'::jsonb,'O CRM é ferramenta de processo comercial.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l01-q2','u11-l01',2,'O que incluir no próximo passo?','["Responsável, ação e data quando combinados","Uma suposição","Informações sem relação"]'::jsonb,'Clareza facilita continuidade.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l02','u11',2,'Indicadores e melhoria contínua','Indicadores como tentativas, conversas, reuniões e oportunidades ajudam a detectar etapas do funil. Analise definições e contexto; não compare pessoas sem considerar carteira e processo.','Muitas tentativas e poucas conversas podem indicar problema de dados, canal, horário ou mensagem; investigue antes de concluir.') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l02-q0','u11-l02',0,'Uma taxa de conversão baixa prova que a SDR falhou?','["Sim","Não; investigue canal, lista, definição e contexto","Sim, sem análise"]'::jsonb,'Métricas são sinais para investigar, não julgamento isolado.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l02-q1','u11-l02',1,'Qual é uma boa prática de revisão?','["Escolher um indicador, entender a etapa e testar melhoria","Mudar a meta para esconder números","Comparar sem contexto"]'::jsonb,'A análise deve gerar aprendizado acionável.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u11-l02-q2','u11-l02',2,'Reuniões agendadas devem ser avaliadas junto com…','["Aderência e comparecimento","A cor do CRM","A quantidade de mensagens pessoais"]'::jsonb,'Qualidade da oportunidade importa além do volume.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u11-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.modules(id,course_id,sort_order,title,goal) values('u12','sdr-pratica-v1',12,'Desafio final: SDR preparada','Integre pesquisa, conversa, qualificação, ética e passagem de bastão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l00','u12',0,'Caso integrado: pesquisar e abrir','Antes de uma conversa, reúna fatos de fontes adequadas, formule uma hipótese e planeje uma abertura transparente. Não use cadastro como diagnóstico.','Cenário fictício: escritório de arquitetura. Fonte pública mostra atividade; valide com “Essa atividade ainda representa a maior parte do trabalho de vocês?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l00-q0','u12-l00',0,'Qual é a ordem mais segura?','["Pesquisar, formular hipótese, validar com pergunta","Pesquisar e apresentar diagnóstico","Afirmar economia e marcar reunião"]'::jsonb,'Observação e hipótese devem ser confirmadas pelo contato.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l00-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l00-q1','u12-l00',1,'O cenário do exercício representa um cliente real?','["Sim","Não; é fictício","Só se tiver CNPJ"]'::jsonb,'O curso usa empresas hipotéticas para prática.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l00-q1',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l00-q2','u12-l00',2,'Uma abertura transparente diz…','["Quem fala e por que está entrando em contato","Que a reunião já está marcada","Que conhece a empresa pessoalmente"]'::jsonb,'A pessoa precisa entender contexto e poder escolher.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l00-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l01','u12',1,'Caso integrado: descobrir e encaminhar','Escute a necessidade, pergunte pelo processo e prioridade, identifique quem deve participar e proponha um próximo passo alinhado ao que foi dito.','Cliente: “A gente se perde nos custos por obra”. SDR: “Como controlam isso hoje e quem acompanha os números?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l01-q0','u12-l01',0,'Qual resposta demonstra boa qualificação?','["Perguntar pelo processo atual e impacto","Recomendar um regime","Garantir economia"]'::jsonb,'Perguntas ajudam a entender sem avançar em recomendação técnica.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l01-q0',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l01-q1','u12-l01',1,'Antes de passar para a equipe, registre…','["Necessidade, contexto e combinado","Uma conclusão tributária","Dados pessoais não necessários"]'::jsonb,'A equipe recebe o que ajuda a conversa seguinte.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l01-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l01-q2','u12-l01',2,'Ao convidar para conversa técnica, prometa…','["Uma avaliação do contexto","Um resultado financeiro","Uma aprovação"]'::jsonb,'Apresente o próximo passo sem prometer conclusão.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l01-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l02','u12',2,'Caso integrado: objeção e fechamento do ciclo','Acolha a objeção, esclareça, responda apenas o que sabe e combine um próximo passo ou encerramento. Uma boa SDR sabe quando avançar e quando parar.','“Entendo que não seja o momento. Você prefere que eu encerre o contato ou posso retornar em outro período?”') on conflict(id) do update set title=excluded.title,explanation=excluded.explanation,example=excluded.example;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l02-q0','u12-l02',0,'“Me manda um preço agora.” Você não tem tabela. O que fazer?','["Inventar valor","Explicar que precisa confirmar e oferecer encaminhamento","Oferecer desconto"]'::jsonb,'Preço exige fonte e aprovação atual.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l02-q0',1) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l02-q1','u12-l02',1,'Qual sinal indica encerramento respeitoso?','["A pessoa recusa contato e você registra a preferência","A pessoa demora 5 minutos","A SDR quer aumentar o volume"]'::jsonb,'Respeitar a recusa protege a experiência e o processo.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l02-q1',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation) values('u12-l02-q2','u12-l02',2,'Uma simulação avalia…','["Aprendizagem e raciocínio","A identidade da pessoa","Conhecimento contábil de especialista"]'::jsonb,'O treino é acolhedor e oferece feedback prático.') on conflict(id) do update set prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;

insert into private.exercise_answer_keys(exercise_id,correct_index) values('u12-l02-q2',0) on conflict(exercise_id) do update set correct_index=excluded.correct_index;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-0','Apresentação institucional e soluções gerais','https://everestcontabilidade.com/','2026-11-30','apresentação, serviços gerais e posicionamento') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-1','Soluções da Everest','https://everestcontabilidade.com/nossas-solucoes-contabilidade-em-salvador/','2026-11-30','assessoria, legalização, BPO, MEI, fiscal, pessoal e outros') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-2','Especialidade: saúde','https://everestcontabilidade.com/contabilidade-para-saude/','2026-11-30','saúde, CNES, consultoria financeira e gestão contábil') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-3','Especialidade: advocacia','https://everestcontabilidade.com/contabilidade-para-advogados/','2026-11-30','honorários e gestão financeira de escritórios') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-4','Especialidade: construção civil','https://everestcontabilidade.com/contabilidade-para-construcao-civil/','2026-11-30','custos de obra, RET, licitações, financiamentos e CNO') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-5','Autônomos e MEI','https://everestcontabilidade.com/contabilidade-profissional-liberal/','2026-11-30','planejamento, notas fiscais, regularização e suporte') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-0','Assessoria contábil','Registro e classificação de movimentações, relatórios e apoio para compreender a situação do negócio.','Como vocês organizam e enviam as informações contábeis hoje?','Não garantir resultado financeiro nem escopo além da página.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-1','Departamento fiscal','Rotinas fiscais, apuração e obrigações conforme a descrição publicada.','Como são acompanhadas as rotinas fiscais hoje?','Não recomendar regime ou afirmar redução de imposto.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-2','Departamento pessoal','A página descreve rotinas relacionadas a vínculos, folha, férias e obrigações trabalhistas.','Como sua equipe organiza as rotinas ligadas aos funcionários?','Não dar orientação trabalhista específica.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-3','Contabilidade consultiva','Interpretação de dados e processos para apoiar decisões, conforme escopo descrito.','Que informação de gestão é mais difícil de acompanhar?','Não afirmar crescimento ou resultado garantido.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-4','BPO financeiro','A página institucional divulga serviços operacionais financeiros.','Quais rotinas financeiras consomem mais tempo hoje?','Não presumir que qualquer rotina está incluída. Confirmar escopo e condições.','everest-0') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-5','Consultoria tributária','A página divulga planejamento tributário estratégico.','Quando foi feita a última análise tributária da empresa?','Não prometer economia ou redução tributária.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-6','Recuperação de crédito tributário','A página descreve análise de pagamentos tributários e possíveis créditos.','A equipe já avaliou se há pagamentos passíveis de revisão?','Não garantir existência, valor ou prazo de recuperação.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-7','Legalização de empresas','A página descreve apoio à abertura e formalização de empresa.','Em que etapa está a formalização e qual atividade será exercida?','Não prometer prazo ou custo total.','everest-1') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-8','Saúde: serviços divulgados','Página específica cita gestão contábil, consultoria financeira e CNES.','Você atua como autônomo, clínica ou em ambos os formatos?','Confirmar aplicabilidade, documentos e prazos com especialista.','everest-2') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-9','Advocacia: serviços divulgados','Página específica cita gestão de honorários, sociedade e gestão financeira.','Como vocês acompanham honorários e despesas hoje?','Não dar parecer jurídico ou contábil.','everest-3') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-10','Construção civil: serviços divulgados','Página específica cita custos de obras, RET, licitações, financiamentos e CNO.','Como são separados e acompanhados os custos por projeto?','Não indicar RET, prazo ou resultado sem análise.','everest-4') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values('service-11','Autônomos e MEI','Página específica publica planejamento, notas fiscais e regularização.','Qual rotina administrativa ou fiscal gera mais dúvida hoje?','Não afirmar elegibilidade MEI nem regra sem fonte atual.','everest-5') on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l00','everest-0') on conflict do nothing;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l01','everest-1') on conflict do nothing;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l02','everest-2') on conflict do nothing;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l02','everest-3') on conflict do nothing;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l02','everest-4') on conflict do nothing;

insert into public.lesson_sources(lesson_id,source_id) values('u02-l02','everest-5') on conflict do nothing;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-0','Clínica em crescimento','morno','saúde','Marina administra uma clínica pequena. Está organizando documentos e quer entender como funciona o acompanhamento, mas ainda não sabe se deseja trocar de contador.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-1','Advogado autônomo','frio','advocacia','Rafael recebeu uma abordagem por e-mail e está ocupado. Tem dúvidas sobre organização de honorários, mas não quer reunião longa.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-2','Obra com custos dispersos','quente','construção civil','Camila dirige uma empresa de obras. Pediu contato depois de uma indicação e quer conversar sobre controle financeiro por projeto.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-3','MEI com dúvida de rotina','morno','MEI','João trabalha como prestador de serviços e quer entender como organizar notas e obrigações sem receber uma recomendação precipitada.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-4','Empresa de tecnologia satisfeita','frio','tecnologia','Luiza está satisfeita com o contador atual e não quer trocar agora; aceita responder uma pergunta curta.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-5','Escritório de arquitetura','morno','imobiliário','Pedro encontrou uma publicação da empresa. Quer entender o primeiro passo, mas ainda não explicou sua estrutura.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-6','Profissional da saúde com pressa','quente','saúde','Dra. Ana pediu retorno e tem uma questão sobre CNES. Não aceite prometer prazo ou concluir a elegibilidade.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-7','Escritório de advocacia em expansão','morno','advocacia','O sócio quer organizar recebimentos, mas precisa envolver outra pessoa antes de marcar conversa.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-8','Construtora comparando propostas','quente','construção civil','Bianca recebeu propostas de mais de um escritório e compara escopo, não só preço.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-9','Autônomo que pede preço','frio','autônomo','Diego quer um valor imediato e ainda não explicou atividade ou necessidade. A tabela comercial não está disponível no treino.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-10','Indicação sem autorização clara','morno','geral','Uma pessoa diz que um conhecido passou o contato, mas você ainda não sabe se ele autorizou a abordagem. Seja transparente e confirme.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;

insert into public.simulation_scenarios(id,title,temperature,segment,context) values('scenario-11','Lead irritado por excesso de contatos','frio','geral','Sofia pede para parar de receber mensagens. Seu objetivo é acolher, registrar preferência e encerrar sem argumentar.') on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;
