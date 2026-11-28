# Projeto Marco — Gestão de motores industriais

O SGMI centraliza informações que ajudam uma empresa a acompanhar seus motores elétricos e organizar intervenções antes que ocorram novas falhas. A implementação é um banco PostgreSQL demonstrado por scripts SQL.

Cada motor possui identificação, setor, potência e data de instalação. As partidas e as horas de funcionamento são registradas semanalmente. Falhas recebem gravidade e datas de ocorrência e resolução. As manutenções registram responsável, tipo, período, descrição e custo; a conclusão gera uma despesa automaticamente, sem duplicação ao atualizar o serviço.

Os planos recorrentes acrescentam primeiro vencimento e intervalo em dias para cada motor e tipo de manutenção. Uma execução vinculada renova o vencimento quando é concluída. A agenda permite identificar atrasos e organizar as intervenções dos próximos sete dias. Uma manutenção corretiva avulsa não substitui uma revisão planejada.

As consultas mostram situação operacional, histórico de falhas, horas acumuladas, gastos e cobertura das medições. A ausência de dados é mostrada como pendência, em vez de ser interpretada como funcionamento zero. O indicador de risco já existente classifica ocorrências por uma regra didática de gravidade e frequência em 30 dias.

O banco apoia decisões de planejamento; não mede sensores em tempo real nem diagnostica equipamentos. Sua estrutura é destinada a um projeto acadêmico, com execução local sequencial. Auditoria, permissões por usuário e controle de concorrência dos status derivados exigiriam trabalho adicional para uso em produção.
