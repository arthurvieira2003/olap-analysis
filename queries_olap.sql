-- =============================================
-- QUERIES ANALÍTICAS/DIMENSIONAIS - OLAP
-- =============================================

-- Query a: Alunos que tiveram aulas em Santa Catarina com instrutor 
-- que não pertence ao curso do aluno e obtiveram pontuação acima de 70
SELECT 
    e.nome AS nome_aluno,
    a.Instituicao AS universidade,
    aa.notas AS pontuação
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
JOIN Aula a ON aa.aulaID = a.aulaID
WHERE a.estado = 'SC'
  AND e.curso != i.curso
  AND aa.notas > 70
ORDER BY aa.notas DESC;

-- =============================================

-- Query b: Pontuações médias agrupadas por aluno e instrutor 
-- para cursos ministrados em Joinville
SELECT 
    e.nome AS nome_aluno,
    i.curso AS curso_instrutor,
    AVG(aa.notas) AS media_pontuacao
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
JOIN Aula a ON aa.aulaID = a.aulaID
WHERE a.cidade = 'Joinville'
GROUP BY e.estudanteID, e.nome, i.instrutorID, i.curso
ORDER BY e.nome, i.curso;

-- =============================================

-- Query c: ROLLUP a partir do resultado da query b, 
-- agrupando apenas por instrutor
SELECT 
    i.curso AS curso_instrutor,
    AVG(aa.notas) AS media_pontuacao
FROM Aulas_assistidas aa
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
JOIN Aula a ON aa.aulaID = a.aulaID
WHERE a.cidade = 'Joinville'
GROUP BY i.instrutorID, i.curso WITH ROLLUP;

-- =============================================

-- Query d: Média de pontuação por curso do estudante
SELECT 
    e.curso AS curso_estudante,
    AVG(aa.notas) AS media_pontuacao
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
GROUP BY e.curso
ORDER BY media_pontuacao DESC;

-- =============================================

-- Query e: DRILL DOWN - agrupar por curso do instrutor e curso do estudante
-- (baseado na query d)
SELECT 
    e.curso AS curso_estudante,
    i.curso AS curso_instrutor,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
GROUP BY e.curso, i.curso
ORDER BY e.curso, i.curso;

-- =============================================

-- Query f: WITH ROLLUP nos atributos da tabela Aula para obter
-- pontuações médias para granularidades geográficas
SELECT 
    a.estado,
    a.cidade,
    a.Instituicao,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Aula a ON aa.aulaID = a.aulaID
GROUP BY a.estado, a.cidade, a.Instituicao WITH ROLLUP
ORDER BY a.estado, a.cidade, a.Instituicao;

-- =============================================

-- Query g: CUBE alternativo usando UNION e ROLLUP
-- (MySQL não suporta CUBE nativamente)

-- CUBE alternativo: todas as combinações de agrupamento
SELECT 
    e.curso AS curso_estudante,
    i.curso AS curso_instrutor,
    a.estado,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
JOIN Aula a ON aa.aulaID = a.aulaID
GROUP BY e.curso, i.curso, a.estado

UNION ALL

-- Agrupamento por curso do estudante e estado
SELECT 
    e.curso AS curso_estudante,
    'TODOS' AS curso_instrutor,
    a.estado,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
JOIN Aula a ON aa.aulaID = a.aulaID
GROUP BY e.curso, a.estado

UNION ALL

-- Agrupamento por curso do instrutor e estado
SELECT 
    'TODOS' AS curso_estudante,
    i.curso AS curso_instrutor,
    a.estado,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Instrutor i ON aa.instrutorID = i.instrutorID
JOIN Aula a ON aa.aulaID = a.aulaID
GROUP BY i.curso, a.estado

UNION ALL

-- Agrupamento apenas por estado
SELECT 
    'TODOS' AS curso_estudante,
    'TODOS' AS curso_instrutor,
    a.estado,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa
JOIN Aula a ON aa.aulaID = a.aulaID
GROUP BY a.estado

UNION ALL

-- Total geral
SELECT 
    'TODOS' AS curso_estudante,
    'TODOS' AS curso_instrutor,
    'TODOS' AS estado,
    AVG(aa.notas) AS media_pontuacao,
    COUNT(*) AS total_aulas
FROM Aulas_assistidas aa

ORDER BY curso_estudante, curso_instrutor, estado;
