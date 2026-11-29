# Projeto Marco — Gestão de Motores Industriais

Projeto acadêmico de Banco de Dados desenvolvido em PostgreSQL para organizar o acompanhamento de motores elétricos industriais.

## Apresentação

Falhas em motores podem interromper a produção e gerar despesas com reparos e substituições. O acompanhamento desses equipamentos depende de registros de utilização, ocorrências, intervenções e custos.

O Sistema de Gerenciamento de Motores Industriais (SGMI) centraliza essas informações em um banco de dados relacional. Seu objetivo é apoiar o planejamento das manutenções, facilitar a identificação de falhas recorrentes e permitir a consulta dos gastos de cada motor.

## Funcionalidades

- Cadastro de motores e funcionários.
- Registro semanal de partidas e horas de funcionamento.
- Registro de falhas, gravidade e data de resolução.
- Controle de manutenções preventivas, corretivas e preditivas.
- Planos de manutenção com periodicidade em dias e acompanhamento dos vencimentos.
- Registro de gastos por motor e geração automática do gasto de manutenção concluída.
- Atualização automática da situação dos motores.
- Logs automáticos de inclusão de funcionários e motores.
- Consultas de histórico, utilização, falhas, despesas e medições pendentes.

A implementação é realizada por scripts SQL, com tabelas, restrições, índices, views, funções, procedures e triggers. A interação com o banco ocorre pelo `psql` ou por um editor SQL, como o pgAdmin.

## Organização do repositório

```text
gestao-motores-industriais/
├── README.md
├── .gitignore
├── docs/
│   ├── modelo_conceitual.png
│   ├── modelo_conceitual.svg
│   ├── modelo_logico.png
│   └── modelo_logico.svg
└── sql/
    ├── 00_database.sql
    ├── 01_ddl.sql
    ├── 02_dml.sql
    ├── 03_views.sql
    ├── 04_functions.sql
    ├── 05_procedures.sql
    ├── 06_triggers.sql
    ├── 07_consultas.sql
    └── instalar.sql
```

| Arquivo | Finalidade |
|---|---|
| [00_database.sql](sql/00_database.sql) | Criação do banco `gestao_motores` |
| [01_ddl.sql](sql/01_ddl.sql) | Definição das tabelas, chaves, restrições e índices |
| [02_dml.sql](sql/02_dml.sql) | Carga de dados fictícios e exemplos de manipulação |
| [03_views.sql](sql/03_views.sql) | Visões para acompanhamento e consulta |
| [04_functions.sql](sql/04_functions.sql) | Cálculo de indicadores, risco e planejamento |
| [05_procedures.sql](sql/05_procedures.sql) | Operações de manutenção, falhas e cadastro de funcionário |
| [06_triggers.sql](sql/06_triggers.sql) | Automações de logs, situação dos motores, gastos e validações |
| [07_consultas.sql](sql/07_consultas.sql) | Consultas para demonstração dos resultados |
| [instalar.sql](sql/instalar.sql) | Execução dos scripts de instalação na ordem de dependência |

## Modelagem de dados

O motor é a entidade central do projeto. A ele estão relacionados os planos, as manutenções, as medições semanais, as falhas e os gastos. Cada manutenção possui um funcionário responsável e um tipo de intervenção.

O banco contém 11 tabelas:

| Tabela | Informações armazenadas |
|---|---|
| `funcionarios` | Nome, matrícula, cargo e situação do funcionário |
| `motores` | Código, modelo, setor, potência, instalação e situação do motor |
| `tipos_manutencao` | Classificação das intervenções |
| `planos_manutencao` | Motor, tipo, primeiro vencimento e intervalo entre intervenções |
| `manutencoes` | Responsável, tipo, período, descrição, custo e plano vinculado, quando houver |
| `partidas_semanais` | Quantidade de partidas por motor e semana |
| `tempo_funcionamento` | Horas de funcionamento por motor e semana |
| `registro_falhas` | Ocorrência, descrição, gravidade e resolução das falhas |
| `gastos_motores` | Despesas por categoria e vínculo com manutenção, quando houver |
| `log_cadastro_funcionarios` | Histórico de inclusão de funcionários |
| `log_cadastro_motores` | Histórico de inclusão de motores |

### Modelo conceitual

[Visualizar em SVG](docs/modelo_conceitual.svg)

![Modelo conceitual](docs/modelo_conceitual.png)

### Modelo lógico

[Visualizar em SVG](docs/modelo_logico.svg)

![Modelo lógico](docs/modelo_logico.png)

## Execução

O ambiente requer PostgreSQL em execução, o cliente `psql` disponível no terminal e um usuário com permissão para criar o banco. A instalação foi validada em PostgreSQL 19.

Os comandos abaixo são executados a partir da raiz do repositório, considerando uma conexão local com o usuário `postgres`:

```powershell
psql -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f sql/00_database.sql
psql -h localhost -U postgres -d gestao_motores -f sql/instalar.sql
psql -h localhost -U postgres -d gestao_motores -v ON_ERROR_STOP=1 -f sql/07_consultas.sql
```

`00_database.sql` cria o banco uma única vez. O instalador requer um banco vazio e executa a criação dos objetos e a carga inicial em uma transação. Ele não realiza migração de bancos existentes nem deve ser reaplicado sobre a mesma instalação.

No pgAdmin ou em outro editor SQL, a ordem de execução dentro do banco `gestao_motores` é:

```text
01_ddl.sql → 04_functions.sql → 03_views.sql → 05_procedures.sql
→ 06_triggers.sql → 02_dml.sql → 07_consultas.sql
```

O arquivo `00_database.sql` é executado antes, conectado ao banco `postgres` e fora de uma transação. O arquivo `instalar.sql` utiliza metacomandos exclusivos do `psql`.

## Consultas principais

```sql
-- Situação dos motores e quantidade de ocorrências abertas.
SELECT * FROM vw_status_motores ORDER BY codigo;

-- Despesas acumuladas por motor.
SELECT * FROM vw_gastos_por_motor ORDER BY gasto_total DESC;

-- Partidas, horas de funcionamento e falhas registradas.
SELECT * FROM vw_indicadores_operacionais ORDER BY codigo;

-- Agenda de manutenção na data de referência da demonstração.
SELECT * FROM fn_planejamento_manutencao(DATE '2026-11-22')
ORDER BY proxima_data, codigo;

-- Agenda de manutenção na data atual do banco.
SELECT * FROM vw_planejamento_manutencao ORDER BY proxima_data, codigo;

-- Semanas encerradas com medições incompletas.
SELECT * FROM vw_medicoes_pendentes ORDER BY semana_inicio DESC, codigo;

-- Histórico de inclusão dos cadastros.
SELECT * FROM log_cadastro_funcionarios ORDER BY data_cadastro DESC, id DESC;
SELECT * FROM log_cadastro_motores ORDER BY data_cadastro DESC, id DESC;
```

## Regras de negócio e automações

### Funcionamento e falhas

Cada motor admite um registro de partidas e um registro de horas por semana, identificada pela segunda-feira de início. A quantidade de partidas deve ser não negativa e as horas devem estar entre 0 e 168. A consulta de pendências considera as semanas encerradas desde a semana de instalação, incluindo a primeira semana parcial. Um registro com valor zero é diferente de uma medição ausente.

As falhas possuem gravidade baixa, média ou alta. A resolução não pode ser anterior à ocorrência. Os triggers atualizam o status do motor conforme as seguintes prioridades:

| Condição | Status |
|---|---|
| Possui manutenção aberta | `EM_MANUTENCAO` |
| Possui falha aberta e nenhuma manutenção aberta | `COM_FALHA` |
| Não possui manutenção ou falha aberta | `OPERACIONAL` |

Concluir uma manutenção não resolve automaticamente uma falha. A resolução é registrada separadamente.

### Manutenção e planejamento

As procedures de abertura de manutenção exigem um funcionário ativo. A execução planejada também exige um plano ativo. Cada plano admite várias intervenções no histórico, com apenas uma aberta por vez. O vínculo composto impede associar uma manutenção a um plano de outro motor ou tipo.

A próxima data corresponde à conclusão vinculada mais recente mais o intervalo do plano. Sem conclusão, vale o primeiro vencimento. Intervenções avulsas não renovam planos.

A agenda apresenta as situações `EM_EXECUCAO`, `ATRASADA`, `VENCE_HOJE`, `PROXIMOS_7_DIAS` e `EM_DIA`, nessa ordem de prioridade. Planos inativos são omitidos. A função aceita uma data de referência para consultar os eventos até o fim desse dia, usando o cadastro e a ativação atuais dos planos.

### Gastos

A conclusão de uma manutenção gera um único lançamento em `gastos_motores`. Alterações posteriores sincronizam seu valor, data e descrição. A reabertura remove o lançamento gerado e a exclusão da manutenção também exclui o gasto vinculado.

O total de despesas é obtido pela tabela de gastos. Somar esse total ao custo das manutenções contaria a mesma despesa duas vezes. Energia, peças e outros gastos independentes são lançados separadamente, sem repetir custos já incluídos em uma manutenção.

### Logs de cadastro

Cada inclusão em `funcionarios` ou `motores` gera automaticamente um log com o ID original, data e horário com fuso, usuário da conexão PostgreSQL e cópia dos dados em JSONB.

Os logs não possuem chave estrangeira para o cadastro de origem, preservando o histórico após sua exclusão. Atualizações e exclusões do cadastro não geram novos logs. Se a transação de inclusão for revertida, seu log também é revertido.

## Dados de demonstração

A carga inicial contém quatro motores e medições referentes a três semanas de novembro de 2026. Os indicadores acumulados são:

| Motor | Status | Partidas | Horas | Falhas | Gastos (R$) |
|---|---|---:|---:|---:|---:|
| M-001 | COM_FALHA | 172 | 300 | 3 | 1.400,00 |
| M-002 | OPERACIONAL | 71 | 247 | 1 | 350,00 |
| M-003 | OPERACIONAL | 32 | 182 | 0 | 260,00 |
| M-004 | EM_MANUTENCAO | 97 | 273 | 1 | 150,00 |

Na agenda de 22/11/2026, o plano do M-001 está atrasado em dois dias, o do M-004 vence no próprio dia, o do M-003 vence em 25/11 e o do M-002 vence em 12/12. A revisão da esteira, concluída em 12/11, renova seu plano por 30 dias.

O cadastro temporário usado no exemplo de `INSERT`, `UPDATE` e `DELETE` é removido da tabela de funcionários, mas seu log de inclusão permanece. As semanas anteriores à amostra também aparecem na consulta de medições pendentes, pois não possuem registros.

## Escopo

O projeto é destinado à demonstração acadêmica de um banco de dados relacional, com dados fictícios e execução local. O planejamento usa dias corridos. A classificação de risco é uma regra didática baseada na gravidade e na frequência das falhas, sem constituir diagnóstico técnico de equipamentos.

O sistema não inclui interface gráfica, coleta de sensores, previsão estatística de falhas ou planejamento por horímetro. Os logs registram inclusões e não constituem uma auditoria completa. Permissões granulares, proteção dos logs contra edição manual e controle de concorrência dos status derivados não fazem parte da implementação atual.
