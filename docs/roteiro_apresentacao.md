# Roteiro de apresentação

1. Apresente o problema: informações dispersas dificultam acompanhar funcionamento, falhas e despesas dos motores.
2. Mostre o [modelo de dados](modelo_dados.md) e destaque as medições semanais, o histórico de intervenções e os planos recorrentes.
3. Execute `sql/07_consultas.sql`. Na agenda de 22/11/2026, mostre uma tarefa atrasada, uma vencendo no dia, uma próxima e outra em dia.
4. Mostre `vw_status_motores`: o motor M-004 tem falha e manutenção abertas; a manutenção tem prioridade no status.
5. Demonstre o bloco transacional do README: abra um serviço planejado, conclua e consulte a nova data. O custo entra uma única vez em `gastos_motores`; a falha aberta continua existindo até ser resolvida explicitamente.
6. Mostre `vw_medicoes_pendentes` e explique a diferença entre ausência de registro e zero informado. A amostra não contém todas as semanas desde a instalação.
7. Execute `testes/executar_testes.sql` pelo psql e mostre as mensagens `OK` e o `ROLLBACK`.
8. Explique as limitações: regras acadêmicas de risco, planejamento por dias corridos e ausência de sensores, auditoria e permissões granulares.
