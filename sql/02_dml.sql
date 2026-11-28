-- Dados fictícios para demonstração.
INSERT INTO funcionarios(nome,matricula,cargo) VALUES
('Ana Ribeiro','F001','Tecnica de manutencao'),('Bruno Costa','F002','Eletricista'),('Carla Lima','F003','Engenheira de automacao');
INSERT INTO motores(codigo,modelo,setor,potencia_kw,data_instalacao) VALUES
('M-001','Motor A','Prensa',15,'2023-03-10'),('M-002','Motor B','Esteira',7.5,'2024-05-20'),
('M-003','Motor C','Ventilacao',5.5,'2024-07-01'),('M-004','Motor D','Bombeamento',11,'2025-01-15');
INSERT INTO tipos_manutencao(nome,descricao) VALUES
('Preventiva','Intervencao planejada'),('Corretiva','Correcao de falha'),('Preditiva','Acompanhamento de condicao');
INSERT INTO partidas_semanais(motor_id,semana_inicio,quantidade) VALUES
(1,'2026-11-02',42),(1,'2026-11-09',60),(1,'2026-11-16',70),
(2,'2026-11-02',22),(2,'2026-11-09',25),(2,'2026-11-16',24),
(3,'2026-11-02',10),(3,'2026-11-09',12),(3,'2026-11-16',10),
(4,'2026-11-02',30),(4,'2026-11-09',35),(4,'2026-11-16',32);
INSERT INTO tempo_funcionamento(motor_id,semana_inicio,horas) VALUES
(1,'2026-11-02',90),(1,'2026-11-09',100),(1,'2026-11-16',110),
(2,'2026-11-02',80),(2,'2026-11-09',82),(2,'2026-11-16',85),
(3,'2026-11-02',60),(3,'2026-11-09',60),(3,'2026-11-16',62),
(4,'2026-11-02',95),(4,'2026-11-09',90),(4,'2026-11-16',88);
INSERT INTO registro_falhas(motor_id,data_falha,descricao,gravidade,data_resolucao) VALUES
(1,'2026-11-03 08:00','Vibracao acima do habitual','MEDIA','2026-11-03 14:00'),
(1,'2026-11-11 09:00','Ruido anormal','MEDIA','2026-11-11 15:00'),
(1,'2026-11-18 10:00','Parada inesperada','ALTA',NULL),
(2,'2026-11-10 08:00','Alarme operacional','BAIXA','2026-11-10 10:00'),
(4,'2026-11-19 09:00','Oscilacao de desempenho','MEDIA',NULL);
INSERT INTO manutencoes(motor_id,funcionario_id,tipo_id,data_inicio,data_fim,descricao,custo) VALUES
(1,1,2,'2026-11-03 09:00','2026-11-03 14:00','Inspecao e reparo',450),
(1,2,2,'2026-11-11 10:00','2026-11-11 15:00','Revisao do conjunto',750),
(2,1,1,'2026-11-12 08:00','2026-11-12 11:00','Revisao programada',250),
(3,3,3,'2026-11-13 08:00','2026-11-13 10:00','Avaliacao de condicao',180),
(4,2,2,'2026-11-19 10:00',NULL,'Diagnostico em andamento',0);
-- Planos recorrentes para a demonstração da agenda.
INSERT INTO planos_manutencao(motor_id,tipo_id,descricao,primeira_data,intervalo_dias) VALUES
(1,1,'Inspecao preventiva da prensa','2026-11-20',30),
(2,1,'Revisao preventiva da esteira','2026-11-12',30),
(3,3,'Acompanhamento de vibracao','2026-11-25',15),
(4,1,'Inspecao preventiva da bomba','2026-11-22',30);
-- A revisão concluída atende ao plano da esteira; próxima data: 12/12/2026.
UPDATE manutencoes SET plano_id=2 WHERE id=3;

-- Gastos com manutenção são gerados pelo trigger; aqui entram despesas independentes.
INSERT INTO gastos_motores(motor_id,data_gasto,categoria,descricao,valor) VALUES
(1,'2026-11-20','ENERGIA','Rateio demonstrativo de energia',200),
(2,'2026-11-20','ENERGIA','Rateio demonstrativo de energia',100),
(3,'2026-11-20','ENERGIA','Rateio demonstrativo de energia',80),
(4,'2026-11-20','PECAS','Material de estoque nao vinculado a manutencao',150);
-- Exemplos de UPDATE e DELETE sem afetar os dados finais.
INSERT INTO funcionarios(nome,matricula,cargo) VALUES ('Cadastro temporario','TMP','Auxiliar');
UPDATE funcionarios SET ativo=false WHERE matricula='TMP';
DELETE FROM funcionarios WHERE matricula='TMP';
