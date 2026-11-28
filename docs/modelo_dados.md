# Modelo de dados

O diagrama mostra as entidades e cardinalidades. O esquema físico completo, com tipos, índices e restrições, está em [01_ddl.sql](../sql/01_ddl.sql).

```mermaid
erDiagram
    motores ||--o{ planos_manutencao : possui
    tipos_manutencao ||--o{ planos_manutencao : classifica
    planos_manutencao o|--o{ manutencoes : programa
    motores ||--o{ manutencoes : recebe
    funcionarios ||--o{ manutencoes : executa
    tipos_manutencao ||--o{ manutencoes : classifica
    motores ||--o{ registro_falhas : apresenta
    motores ||--o{ partidas_semanais : registra
    motores ||--o{ tempo_funcionamento : registra
    motores ||--o{ gastos_motores : acumula
    manutencoes o|--o| gastos_motores : gera
    motores {
        integer id PK
        varchar codigo UK
        varchar modelo
        varchar setor
        numeric potencia_kw
        date data_instalacao
        varchar status
    }
    planos_manutencao {
        integer id PK
        integer motor_id FK
        integer tipo_id FK
        text descricao
        date primeira_data
        integer intervalo_dias
        boolean ativo
    }
    manutencoes {
        integer id PK
        integer motor_id FK
        integer funcionario_id FK
        integer tipo_id FK
        integer plano_id FK
        timestamp data_inicio
        timestamp data_fim
        numeric custo
    }
    registro_falhas {
        integer id PK
        integer motor_id FK
        timestamp data_falha
        varchar gravidade
        timestamp data_resolucao
    }
    partidas_semanais {
        integer id PK
        integer motor_id FK
        date semana_inicio
        integer quantidade
    }
    tempo_funcionamento {
        integer id PK
        integer motor_id FK
        date semana_inicio
        numeric horas
    }
    gastos_motores {
        integer id PK
        integer motor_id FK
        integer manutencao_id FK
        date data_gasto
        varchar categoria
        numeric valor
    }
    funcionarios {
        integer id PK
        varchar nome
        varchar matricula UK
        boolean ativo
    }
    tipos_manutencao {
        integer id PK
        varchar nome UK
    }
```

`manutencoes.plano_id` é opcional. O vínculo composto `(plano_id, motor_id, tipo_id)` garante a compatibilidade com o plano. Um índice único parcial impede dois serviços abertos no mesmo plano. O gasto vinculado é único por manutenção e usa chave composta para pertencer ao mesmo motor.

As medições possuem unicidade por motor e segunda-feira de início da semana. Falhas e manutenções preservam seu histórico em tabelas próprias. As views agregam cada histórico antes de combinar os resultados, evitando multiplicar horas ou custos por junções entre tabelas de eventos.
