-- =============================================
-- SCRIPT DE CRIAÇÃO DO BANCO DE DADOS OLAP
-- Análise Multidimensional de Dados
-- =============================================

-- Criação do banco de dados
CREATE DATABASE IF NOT EXISTS olap_analysis;
USE olap_analysis;

-- =============================================
-- CRIAÇÃO DAS TABELAS DIMENSÃO
-- =============================================

-- Tabela dimensão Estudante
CREATE TABLE Estudante (
    estudanteID INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    curso VARCHAR(50) NOT NULL
);

-- Tabela dimensão Instrutor
CREATE TABLE Instrutor (
    instrutorID INT PRIMARY KEY AUTO_INCREMENT,
    curso VARCHAR(50) NOT NULL
);

-- Tabela dimensão Aula
CREATE TABLE Aula (
    aulaID INT PRIMARY KEY AUTO_INCREMENT,
    Instituicao VARCHAR(100) NOT NULL,
    cidade VARCHAR(50) NOT NULL,
    estado VARCHAR(2) NOT NULL
);

-- =============================================
-- CRIAÇÃO DA TABELA FATO
-- =============================================

-- Tabela fato Aulas_assistidas
CREATE TABLE Aulas_assistidas (
    estudanteID INT NOT NULL,
    instrutorID INT NOT NULL,
    aulaID INT NOT NULL,
    notas DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (estudanteID, instrutorID, aulaID),
    FOREIGN KEY (estudanteID) REFERENCES Estudante(estudanteID),
    FOREIGN KEY (instrutorID) REFERENCES Instrutor(instrutorID),
    FOREIGN KEY (aulaID) REFERENCES Aula(aulaID)
);

-- =============================================
-- INSERÇÃO DE DADOS DE EXEMPLO
-- =============================================

-- Inserindo dados na tabela Estudante
INSERT INTO Estudante (nome, curso) VALUES
('Ana Silva', 'Ciência da Computação'),
('Bruno Santos', 'Engenharia de Software'),
('Carlos Oliveira', 'Sistemas de Informação'),
('Diana Costa', 'Ciência da Computação'),
('Eduardo Lima', 'Engenharia de Software'),
('Fernanda Rocha', 'Sistemas de Informação'),
('Gabriel Alves', 'Ciência da Computação'),
('Helena Pereira', 'Engenharia de Software'),
('Igor Souza', 'Sistemas de Informação'),
('Julia Mendes', 'Ciência da Computação');

-- Inserindo dados na tabela Instrutor
INSERT INTO Instrutor (curso) VALUES
('Ciência da Computação'),
('Engenharia de Software'),
('Sistemas de Informação'),
('Matemática'),
('Física'),
('Estatística'),
('Banco de Dados'),
('Inteligência Artificial');

-- Inserindo dados na tabela Aula
INSERT INTO Aula (Instituicao, cidade, estado) VALUES
('UFSC', 'Florianópolis', 'SC'),
('UDESC', 'Joinville', 'SC'),
('UNIVALI', 'Itajaí', 'SC'),
('UFSC', 'Joinville', 'SC'),
('UNISUL', 'Tubarão', 'SC'),
('UFRJ', 'Rio de Janeiro', 'RJ'),
('USP', 'São Paulo', 'SP'),
('UNICAMP', 'Campinas', 'SP'),
('UFMG', 'Belo Horizonte', 'MG'),
('UFRGS', 'Porto Alegre', 'RS');

-- Inserindo dados na tabela fato Aulas_assistidas
INSERT INTO Aulas_assistidas (estudanteID, instrutorID, aulaID, notas) VALUES
-- Aulas em Santa Catarina
(1, 2, 1, 85.5),  -- Ana (CC) com instrutor Eng Software em UFSC Florianópolis
(1, 4, 2, 78.0),  -- Ana (CC) com instrutor Matemática em UDESC Joinville
(2, 1, 1, 92.0),  -- Bruno (Eng Software) com instrutor CC em UFSC Florianópolis
(2, 3, 2, 88.5),  -- Bruno (Eng Software) com instrutor SI em UDESC Joinville
(3, 1, 1, 75.0),  -- Carlos (SI) com instrutor CC em UFSC Florianópolis
(3, 2, 2, 82.0),  -- Carlos (SI) com instrutor Eng Software em UDESC Joinville
(4, 5, 3, 90.0),  -- Diana (CC) com instrutor Física em UNIVALI Itajaí
(4, 6, 4, 85.5),  -- Diana (CC) com instrutor Estatística em UFSC Joinville
(5, 2, 2, 88.0),  -- Eduardo (Eng Software) com instrutor Eng Software em UDESC Joinville
(5, 7, 3, 76.5),  -- Eduardo (Eng Software) com instrutor BD em UNIVALI Itajaí
(6, 3, 2, 91.0),  -- Fernanda (SI) com instrutor SI em UDESC Joinville
(6, 8, 4, 87.0),  -- Fernanda (SI) com instrutor IA em UFSC Joinville
(7, 1, 1, 83.5),  -- Gabriel (CC) com instrutor CC em UFSC Florianópolis
(7, 4, 2, 79.0),  -- Gabriel (CC) com instrutor Matemática em UDESC Joinville
(8, 2, 2, 86.0),  -- Helena (Eng Software) com instrutor Eng Software em UDESC Joinville
(8, 5, 3, 88.5),  -- Helena (Eng Software) com instrutor Física em UNIVALI Itajaí
(9, 3, 2, 84.0),  -- Igor (SI) com instrutor SI em UDESC Joinville
(9, 6, 4, 82.5),  -- Igor (SI) com instrutor Estatística em UFSC Joinville
(10, 1, 1, 89.0), -- Julia (CC) com instrutor CC em UFSC Florianópolis
(10, 7, 2, 77.0), -- Julia (CC) com instrutor BD em UDESC Joinville

-- Aulas fora de Santa Catarina (para diversificar os dados)
(1, 1, 6, 80.0),  -- Ana (CC) com instrutor CC em UFRJ Rio de Janeiro
(2, 2, 7, 85.0),  -- Bruno (Eng Software) com instrutor Eng Software em USP São Paulo
(3, 3, 8, 78.0),  -- Carlos (SI) com instrutor SI em UNICAMP Campinas
(4, 4, 9, 90.0),  -- Diana (CC) com instrutor Matemática em UFMG Belo Horizonte
(5, 5, 10, 87.0); -- Eduardo (Eng Software) com instrutor Física em UFRGS Porto Alegre

-- =============================================
-- QUERIES ANALÍTICAS/DIMENSIONAIS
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

-- Query d: Média de pontuação por curso do estudante
SELECT 
    e.curso AS curso_estudante,
    AVG(aa.notas) AS media_pontuacao
FROM Aulas_assistidas aa
JOIN Estudante e ON aa.estudanteID = e.estudanteID
GROUP BY e.curso
ORDER BY media_pontuacao DESC;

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

-- Query g: CUBE ou alternativa com UNION e ROLLUP
-- Verificando se o SGBD suporta CUBE (MySQL não suporta nativamente)
-- Implementação alternativa usando UNION e ROLLUP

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
