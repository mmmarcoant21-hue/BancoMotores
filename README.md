# SGMI — Sistema de Gerenciamento de Motores Industriais

Projeto acadêmico de Banco de Dados | PostgreSQL | Autor: Marco

## 1. Objetivo

Armazenar e consultar dados de motores de uma empresa industrial para apoiar o acompanhamento de falhas, manutenção, utilização e gastos. O projeto não possui interface gráfica: toda a demonstração acontece por SQL. Os dados são fictícios; as regras de risco são exemplos acadêmicos, não critérios de segurança ou diagnóstico de equipamentos reais.

## 2. Requisitos atendidos

| Requisito | Arquivo |
|---|---|
| Modelo lógico | `docs/modelo_logico.png` / `.svg` |
| Modelo físico | `docs/modelo_fisico.png` / `.svg` e `sql/01_ddl.sql` |
| DDL | `sql/01_ddl.sql` |
| DML | `sql/02_dml.sql` |
| Views | `sql/03_views.sql` |
| Functions | `sql/04_functions.sql` |
| Stored procedures | `sql/05_procedures.sql` |
| Triggers | `sql/06_triggers.sql` |
| Consultas | `sql/07_consultas.sql` |
| Testes | `testes/` |
| Entrega Git | Publicar esta pasta em um repositório próprio (ver seção 7) |

## 3. Como executar no VS Code (Windows)

1. Instale PostgreSQL 14 ou superior, incluindo as ferramentas de linha de comando (`psql`). Anote a senha escolhida para o usuário `postgres`.
2. Extraia o ZIP e abra a pasta `gestao-motores-industriais` no VS Code.
3. Abra Terminal > New Terminal. Execute `psql --version`. Se não encontrar o comando, adicione a pasta `bin` da instalação do PostgreSQL ao PATH ou utilize o caminho completo até `psql.exe` (ex.: `& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' --version` no PowerShell; ajuste a versão).
4. Com o serviço PostgreSQL em execução, digite os comandos abaixo a partir da raiz do projeto. Informe a senha quando solicitada; altere o usuário/porta se necessário.

```powershell
psql -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f sql/00_database.sql
psql -h localhost -U postgres -d gestao_motores -f sql/instalar.sql
psql -h localhost -U postgres -d gestao_motores -v ON_ERROR_STOP=1 -f sql/07_consultas.sql
psql -h localhost -U postgres -d gestao_motores -f testes/executar_testes.sql
```

A instalação usa uma transação e requer um banco vazio. Não execute a carga inicial novamente no mesmo banco. A criação do banco é feita uma única vez. Os testes executam alterações temporárias e usam `ROLLBACK`; sequências de IDs podem avançar mesmo com rollback, o que é normal.

### Alternativa: pgAdmin ou extensão SQL do VS Code

Conecte ao banco `postgres`, execute `00_database.sql` sozinho (sem transação), depois abra uma nova conexão no banco `gestao_motores`. Execute cada arquivo nesta ordem: `01_ddl`, `03_views`, `04_functions`, `05_procedures`, `06_triggers`, `02_dml`, `07_consultas`. A carga vem depois dos triggers para gerar os gastos e status automaticamente. Os arquivos mestres usam metacomandos do `psql`, que não devem ser executados no editor SQL comum. Para rodar os testes individualmente nesse editor, remova apenas a linha `\set ON_ERROR_STOP on` e execute cada arquivo completo.

## 4. Organização do repositório

```text
gestao-motores-industriais/
├── README.md
├── .gitignore
├── docs/
│   ├── descricao_projeto.md
│   ├── modelo_logico.png / .svg / .dot
│   ├── modelo_fisico.png / .svg / .dot
│   └── roteiro_apresentacao.md
├── sql/
│   ├── 00_database.sql
│   ├── 01_ddl.sql
│   ├── 02_dml.sql
│   ├── 03_views.sql
│   ├── 04_functions.sql
│   ├── 05_procedures.sql
│   ├── 06_triggers.sql
│   ├── 07_consultas.sql
│   └── instalar.sql
└── testes/
    ├── executar_testes.sql
    ├── teste_functions.sql
    ├── teste_procedures.sql
    └── teste_triggers.sql
```

## 5. Exemplos de consultas

```sql
SELECT * FROM vw_status_motores ORDER BY codigo;
SELECT * FROM vw_gastos_por_motor ORDER BY gasto_total DESC;
SELECT codigo, fn_avaliar_risco_motor(id, DATE '2026-11-22') AS risco FROM motores;
```

Resultados esperados a partir da carga inicial (valores calculados dos dados fictícios):

| Motor | Status | Partidas | Horas | Falhas | Gastos (R$) | Risco em 22/11/2026 |
|---|---|---:|---:|---:|---:|---|
| M-001 | COM_FALHA | 172 | 300 | 3 | 1400 | ALTO |
| M-002 | OPERACIONAL | 71 | 247 | 1 | 350 | MEDIO |
| M-003 | OPERACIONAL | 32 | 182 | 0 | 260 | BAIXO |
| M-004 | EM_MANUTENCAO | 97 | 273 | 1 | 150 | MEDIO |

## 6. Regras e limitações

- Cada motor tem no máximo uma medição de partidas e uma de horas por semana (iniciada na segunda-feira).
- O status é derivado de manutenções e falhas abertas: manutenção aberta tem prioridade sobre falha aberta; sem ambas, o status é operacional.
- O custo de uma manutenção concluída é replicado em um único gasto automático; não some a coluna de custo das manutenções ao total de gastos, pois isso contaria a mesma despesa duas vezes. Despesas independentes não devem repetir custos já incluídos em manutenção.
- As funções de total agregam todo o histórico; a função de risco usa a data informada e regras de demonstração. A análise semanal não comprova causalidade entre partidas e falhas.
- O projeto é didático, destinado à execução local e demonstrações sequenciais. Não implementa permissões granulares, auditoria, bloqueios de concorrência, nem proteção contra alterações diretas de campos derivados; use as procedures e não altere diretamente status/gastos gerados.
- Excluir uma manutenção exclui o gasto associado; em produção seria preferível manter histórico com auditoria ou estorno.

## 7. Entrega no GitHub

Crie um repositório vazio no GitHub (sem README inicial), abra o terminal na pasta do projeto e execute:

```bash
git init
git add .
git commit -m "Projeto PostgreSQL de gestao de motores industriais"
git branch -M main
git remote add origin https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git
git push -u origin main
```

Substitua a URL pelo endereço real e faça a autenticação solicitada pelo Git. Se for a primeira configuração do Git, configure `user.name` e `user.email` antes do commit. Confira se todos os arquivos aparecem no GitHub e entregue o link no SUAP. Não publique senhas ou credenciais.

## 8. Validação

Os testes automatizados incluídos verificam funções, procedures, triggers e restrições. Os resultados acima são esperados, não um registro de execução: o ambiente de geração não possui servidor PostgreSQL instalado. Execute os comandos da seção 3 e confirme as mensagens `OK` antes da entrega.
