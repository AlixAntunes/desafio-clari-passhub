PRAGMA foreign_keys = ON;

CREATE TABLE temp (
    data        TEXT,
    origem      TEXT,
    destino     TEXT,
    companhia   TEXT,
    numero_voo  TEXT,
    preco       REAL
);

.mode csv
.import --skip 1 precos-ficticios.csv temp

INSERT INTO rotas (origem, destino)
SELECT DISTINCT origem, destino FROM temp;

INSERT INTO voos (pk_numero_voo, fk_cod_rota, companhia)
SELECT numero_voo, MIN(origem || '-' || destino), MIN(companhia)
FROM temp
GROUP BY numero_voo;

INSERT INTO precos (fk_numero_voo, data_voo, preco)
SELECT numero_voo, data, preco FROM temp;

DROP TABLE temp;