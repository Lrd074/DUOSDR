-- Catálogo público do SDR na Prática. Conteúdo de lições e exercícios não é incluído neste seed.

insert into public.courses(id,title,description,published) values('sdr-pratica-v1','SDR na Prática','Trilha inicial independente para formação de SDRs no setor contábil.',true) on conflict(id) do update set title=excluded.title,description=excluded.description,published=excluded.published;

insert into public.modules(id,course_id,sort_order,title,goal) values('u00','sdr-pratica-v1',0,'Boas-vindas e primeiros passos','Entenda a trilha e comece com curiosidade, sem precisar saber contabilidade.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l00','u00',0,'Seu ponto de partida','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l01','u00',1,'Como estudar em sessões curtas','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u00-l02','u00',2,'Seu diagnóstico inicial','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u01','sdr-pratica-v1',1,'Fundamentos da profissão de SDR','Entenda pré-vendas, prospecção, qualificação e passagem de oportunidades.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l00','u01',0,'O papel da pessoa SDR','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l01','u01',1,'Lead, prospect e funil','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u01-l02','u01',2,'Rotina e passagem de oportunidade','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u02','sdr-pratica-v1',2,'Conhecendo a Everest','Consulte fontes oficiais e apresente serviços sem prometer resultados.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l00','u02',0,'Como apresentar a empresa com segurança','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l01','u02',1,'Serviços contábeis e rotinas','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u02-l02','u02',2,'Serviços por segmento e fontes','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u03','sdr-pratica-v1',3,'Contabilidade sem mistério','Aprenda o vocabulário suficiente para conduzir uma conversa inicial.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l00','u03',0,'CNPJ, CNAE e natureza da empresa','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l01','u03',1,'Receita, custos e caixa','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u03-l02','u03',2,'Regime tributário e obrigações','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u04','sdr-pratica-v1',4,'Pesquisa empresarial e CNPJ','Pesquise com finalidade profissional, fontes oficiais e respeito à privacidade.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l00','u04',0,'Preparar uma pesquisa útil','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l01','u04',1,'Consultar CNPJ com fontes oficiais','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u04-l02','u04',2,'Transformar pesquisa em hipótese','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u05','sdr-pratica-v1',5,'Perfis de leads','Adapte ritmo, canal e próximo passo ao contexto e à disposição do contato.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l00','u05',0,'Lead frio, morno e quente','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l01','u05',1,'Segmento e contexto de negócio','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u05-l02','u05',2,'Prioridade e próximo passo','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u06','sdr-pratica-v1',6,'Comunicação e abordagem','Conduza uma conversa clara, humana e sem pressão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l00','u06',0,'Abertura e contexto','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l01','u06',1,'Escuta ativa e perguntas','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u06-l02','u06',2,'Mensagem escrita e acompanhamento','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u07','sdr-pratica-v1',7,'Perguntas de qualificação','Descubra contexto, prioridade, impacto e processo de decisão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l00','u07',0,'Contexto e processo atual','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l01','u07',1,'Problema, impacto e prioridade','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u07-l02','u07',2,'Decisor, processo e agenda','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u08','sdr-pratica-v1',8,'Objeções e situações difíceis','Responda com empatia, esclareça sem discutir e saiba quando escalar.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l00','u08',0,'Ouvir antes de responder','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l01','u08',1,'Preço, confiança e momento','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u08-l02','u08',2,'Desescalar e encaminhar','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u09','sdr-pratica-v1',9,'Especialização por segmento','Use contexto setorial para perguntar melhor, sem presumir situações.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l00','u09',0,'Saúde e profissionais liberais','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l01','u09',1,'Advocacia e construção civil','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u09-l02','u09',2,'MEI, autônomos e demais setores','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u10','sdr-pratica-v1',10,'LGPD, ética e segurança','Proteja dados, respeite preferências e faça afirmações responsáveis.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l00','u10',0,'Dados pessoais e finalidade','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l01','u10',1,'Consentimento, preferência e contato','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u10-l02','u10',2,'Ética na conversa comercial','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u11','sdr-pratica-v1',11,'Técnicas avançadas de SDR','Organize cadência, CRM, indicadores e conversas com consistência.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l00','u11',0,'Cadência e experimentação','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l01','u11',1,'CRM e registro de qualidade','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u11-l02','u11',2,'Indicadores e melhoria contínua','', '') on conflict(id) do update set title=excluded.title;

insert into public.modules(id,course_id,sort_order,title,goal) values('u12','sdr-pratica-v1',12,'Desafio final: SDR preparada','Integre pesquisa, conversa, qualificação, ética e passagem de bastão.') on conflict(id) do update set title=excluded.title,goal=excluded.goal;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l00','u12',0,'Caso integrado: pesquisar e abrir','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l01','u12',1,'Caso integrado: descobrir e encaminhar','', '') on conflict(id) do update set title=excluded.title;

insert into public.lessons(id,module_id,sort_order,title,explanation,example) values('u12-l02','u12',2,'Caso integrado: objeção e fechamento do ciclo','', '') on conflict(id) do update set title=excluded.title;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-0','Consultoria Financeira Empresarial e Contabilidade','https://everestcontabilidade.com/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-1','Contabilidade em Salvador para todo Brasil — Nossas soluções','https://everestcontabilidade.com/nossas-solucoes-contabilidade-em-salvador/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-2','Especialidades: Saúde','https://everestcontabilidade.com/contabilidade-para-saude/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-3','Especialidades: Advogados','https://everestcontabilidade.com/contabilidade-para-advogados/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-4','Especialidades: Construção Civil','https://everestcontabilidade.com/contabilidade-para-construcao-civil/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-5','Autônomos e MEI','https://everestcontabilidade.com/contabilidade-profissional-liberal/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-6','Spaced Practice','https://www.cmu.edu/teaching/resources/instructionalstrategies/activelearningstrategies/spacedopractice/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-7','Retrieval Practice for Improved Learning','https://www.cmu.edu/teaching/resources/instructionalstrategies/activelearningstrategies/retrievalpractice/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-8','Inscrever Entidade no Cadastro Nacional de Pessoas Jurídicas (CNPJ)','https://www.gov.br/pt-br/servicos/inscrever-no-cnpj','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-9','CNAE — Busca online da CONCLA','https://cnae.ibge.gov.br/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-10','Perguntas e Respostas do Simples Nacional','https://www8.receita.fazenda.gov.br/SimplesNacional/Arquivos/manual/PerguntaoSN.pdf','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-11','Opção pelo Simples Nacional e pelo regime regular de IBS/CBS em 2026','https://www.gov.br/receitafederal/pt-br/assuntos/noticias/2026/agosto/prazo-para-solicitacao-pelo-simples-nacional-sera-em-setembro-de-2026','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-12','Normas Simplificadas para PMEs','https://cfc.org.br/tecnica/normas-brasileiras-de-contabilidade/normas-simplificadas-para-pmes/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-13','O que é fluxo de caixa e como aplicá-lo no seu negócio','https://meuatendimento.sebrae.com.br/sites/PortalSebrae/artigos/fluxo-de-caixa-o-que-e-e-como-implantar%2Cb29e438af1c92410VgnVCM100000b272010aRCRD','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-14','Perguntas Frequentes da Nota Fiscal Eletrônica','https://www.nfe.fazenda.gov.br/portal/perguntasFrequentes.aspx','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-15','Manual de Orientação do FGTS Digital — versão 1.70','https://www.gov.br/trabalho-e-emprego/pt-br/servicos/empregador/fgtsdigital/manual-e-documentacao-tecnica/manual-de-orientacao-do-fgts-digital-versao-1-70-12-06-2026.pdf','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-16','Lei nº 13.709/2018 — Lei Geral de Proteção de Dados Pessoais','https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-17','Guia Orientativo — Hipóteses Legais: Legítimo Interesse','https://www.gov.br/anpd/pt-br/centrais-de-conteudo/materiais-educativos-e-publicacoes/guia_orientativo_hipoteses_legais_tratamento_de_dados_pessoais_legitimo_interesse','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-18','Direitos dos titulares de dados pessoais','https://www.gov.br/anpd/pt-br/assuntos/titular-de-dados','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-19','Pré-vendas: o que é e quais são as responsabilidades','https://www.rdstation.com/blog/vendas/pre-vendas/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-20','Qualificação de Leads: critérios, metodologias e prática','https://www.rdstation.com/blog/vendas/qualificacao-de-leads/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-21','What is a sales pipeline?','https://www.salesforce.com/eu/sales/pipeline/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-22','Sales Stage Analysis Dashboard','https://help.salesforce.com/s/articleView?id=sales.stage_analysis_overview.htm&language=en_US&type=5','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-23','BANT vs. MEDDIC: Comparing Sales Methodologies','https://www.salesforce.com/blog/sales/bant-vs-meddic/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-24','The SPIN Methodology','https://www.huthwaiteinternational.com/spin-methodology','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-25','Abordagem de vendas: perguntas e boas práticas','https://www.rdstation.com/blog/vendas/abordagem-de-vendas/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-26','Como contornar objeções de vendas?','https://www.rdstation.com/blog/vendas/contornar-objecoes-de-vendas/','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

insert into public.knowledge_sources(id,title,url,checked_on,topics) values('everest-27','Objection handling: 44 common sales objections & how to respond','https://blog.hubspot.com/sales/handling-common-sales-objections','2026-12-01','undefined') on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;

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
