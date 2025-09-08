# Análise Multidimensional de Dados (OLAP)

**Estudantes:** Arthur Henrique Tscha Vieira e Rafael Rodrigues Ferreira de Andrade

### Arquivos Principais

- `schema_olap.sql` - Script completo de criação do banco de dados e todas as queries
- `queries_olap.sql` - Queries analíticas separadas para execução individual

## Esquema do Banco de Dados

### Tabelas Dimensão

1. **Estudante** (estudanteID, nome, curso)
2. **Instrutor** (instrutorID, curso)
3. **Aula** (aulaID, Instituicao, cidade, estado)

### Tabela Fato

- **Aulas_assistidas** (estudanteID, instrutorID, aulaID, notas)

## Queries Analíticas Implementadas

### a) Alunos em SC com instrutor diferente do curso

Encontra todos os alunos que tiveram aulas em Santa Catarina com instrutor que não pertence ao curso do aluno e obtiveram pontuação acima de 70 pontos.

### b) Médias por aluno e instrutor em Joinville

Calcula pontuações médias agrupadas por aluno e instrutor para cursos ministrados em Joinville.

### c) ROLLUP por instrutor

Aplica ROLLUP a partir do resultado da query b, agrupando apenas por instrutor.

### d) Média por curso do estudante

Calcula a média de pontuação por curso do estudante.

### e) DRILL DOWN por curso

Detalha o resultado da query d, agrupando por curso do instrutor e curso do estudante.

### f) WITH ROLLUP para granularidades geográficas

Aplica ROLLUP nos atributos da tabela Aula (estado, cidade, instituição) para obter médias em diferentes níveis geográficos.

### g) CUBE alternativo

Implementa funcionalidade similar ao CUBE usando UNION e ROLLUP, já que MySQL não suporta CUBE nativamente.

## Como Executar

1. Execute o script `schema_olap.sql` para criar o banco de dados e inserir os dados de exemplo
2. Execute as queries individuais do arquivo `queries_olap.sql` conforme necessário
