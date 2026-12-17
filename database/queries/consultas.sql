-- junta as tabelas preco e voo
CREATE VIEW precos_rotas AS
SELECT p.fk_numero_voo, p.data_voo, p.preco, v.fk_cod_rota
FROM precos p
JOIN voos v ON v.pk_numero_voo = p.fk_numero_voo
WHERE p.data_voo BETWEEN DATE('now', 'localtime', '-15 days') AND DATE('now', 'localtime', '+15 days');

-- Seleciona o menor preco, a media de precos para uma determinada rota em determinada data e se o preco esta caindo, subindo ou estavel
SELECT MIN(preco) AS menor_preco,
       AVG(preco) AS media_preco,
       (SELECT fk_numero_voo
        FROM precos_rotas
        WHERE fk_cod_rota = :fk_cod_rota
          AND data_voo = :data_voo
        ORDER BY preco
        LIMIT 1) AS voo_mais_barato_hoje,
       MIN(CASE WHEN data_voo = :data_voo THEN preco END) AS preco_hoje,
CASE
  -- devolve o menor (MIN()) preco (preco) para a data selecionada (:data_voo) e diz se esta caindo//subindo//estavel//nao existe
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) < AVG(preco) THEN 'caindo' 
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) > AVG(preco) THEN 'subindo'
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) = AVG(preco) THEN 'estavel'
  ELSE 'sem voo hoje'
END AS tendencia
FROM precos_rotas
WHERE fk_cod_rota = :fk_cod_rota;

DROP VIEW precos_rotas;