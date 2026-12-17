-- junta as tabelas preco e voo
CREATE VIEW precos_rotas AS
SELECT p.fk_numero_voo, p.data_voo, p.preco, v.fk_cod_rota
FROM precos p
JOIN voos v ON v.pk_numero_voo = p.fk_numero_voo
WHERE p.data_voo BETWEEN DATE('now', 'localtime', '-15 days') AND DATE('now', 'localtime', '+15 days');

-- seleciona primeiro a rota desejada, depois procura o menor valor para essa rota
SELECT fk_numero_voo, data_voo, preco
FROM precos_rotas
WHERE fk_cod_rota = :fk_cod_rota
  AND preco < (
      SELECT AVG(preco)
      FROM precos_rotas
      WHERE fk_cod_rota = :fk_cod_rota
  );

-- Seleciona o menor preco
SELECT MIN(preco) FROM precos_rotas WHERE fk_cod_rota = :fk_cod_rota;

-- Seleciona a media de precos para uma determinada rota
SELECT AVG(preco) FROM precos_rotas WHERE fk_cod_rota = :fk_cod_rota;

DROP VIEW precos_rotas;