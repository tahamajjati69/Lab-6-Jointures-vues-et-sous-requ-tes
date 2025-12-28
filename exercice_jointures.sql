-- =====================================================
-- Base : universite
-- Sujet : Jointures, vues et CTE
-- =====================================================

USE universite;

-- =====================================================
-- INNER JOIN
-- Pour chaque examen : étudiant, cours, date et score
-- =====================================================
SELECT 
    et.nom AS etudiant,
    c.titre AS cours,
    ex.date_examen,
    ex.score
FROM examen ex
INNER JOIN inscription i ON ex.inscription_id = i.id
INNER JOIN etudiant et ON i.etudiant_id = et.id
INNER JOIN enseignement ens ON i.enseignement_id = ens.id
INNER JOIN cours c ON ens.cours_id = c.id;

-- =====================================================
-- LEFT JOIN
-- Tous les étudiants + nombre total d'examens (0 si aucun)
-- =====================================================
SELECT 
    et.id,
    et.nom,
    COUNT(ex.id) AS total_examens
FROM etudiant et
LEFT JOIN inscription i ON i.etudiant_id = et.id
LEFT JOIN examen ex ON ex.inscription_id = i.id
GROUP BY et.id, et.nom;

-- =====================================================
-- RIGHT JOIN
-- Tous les cours + nombre d'étudiants inscrits (0 si aucun)
-- =====================================================
SELECT 
    c.id,
    c.titre,
    COUNT(DISTINCT i.etudiant_id) AS nb_etudiants
FROM inscription i
RIGHT JOIN enseignement ens ON i.enseignement_id = ens.id
RIGHT JOIN cours c ON ens.cours_id = c.id
GROUP BY c.id, c.titre;

-- =====================================================
-- CROSS JOIN
-- Toutes les paires Étudiant–Professeur (limité à 20)
-- Cette opération est coûteuse car elle génère
-- un produit cartésien (N x M lignes)
-- =====================================================
SELECT 
    et.nom AS etudiant,
    p.nom AS professeur
FROM etudiant et
CROSS JOIN professeur p
LIMIT 20;

-- =====================================================
-- Création de la vue vue_performances
-- Moyenne des scores par étudiant
-- Inclut les étudiants sans examen
-- =====================================================
CREATE OR REPLACE VIEW vue_performances AS
SELECT 
    et.id AS etudiant_id,
    et.nom,
    AVG(ex.score) AS moyenne_score
FROM etudiant et
LEFT JOIN inscription i ON i.etudiant_id = et.id
LEFT JOIN examen ex ON ex.inscription_id = i.id
GROUP BY et.id, et.nom;

-- =====================================================
-- CTE : top_cours
-- Sélection des 3 cours avec la meilleure moyenne de score
-- =====================================================
WITH top_cours AS (
    SELECT 
        c.id,
        c.titre,
        c.credits,
        AVG(ex.score) AS moyenne_score
    FROM cours c
    JOIN enseignement ens ON ens.cours_id = c.id
    JOIN inscription i ON i.enseignement_id = ens.id
    JOIN examen ex ON ex.inscription_id = i.id
    GROUP BY c.id, c.titre, c.credits
    ORDER BY moyenne_score DESC
    LIMIT 3
)
SELECT 
    titre,
    credits,
    moyenne_score
FROM top_cours;
