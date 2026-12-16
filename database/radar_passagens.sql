PRAGMA foreign_keys = ON;

CREATE TABLE rotas (
    origem  VARCHAR(3) NOT NULL,
    destino VARCHAR(3) NOT NULL,
    pk_cod_rota VARCHAR(7) GENERATED ALWAYS AS (CONCAT(origem, '-', destino)) STORED,
    PRIMARY KEY (origem, destino),
    UNIQUE (pk_cod_rota)
);

CREATE TABLE voos (
    pk_numero_voo  VARCHAR(6) NOT NULL PRIMARY KEY,
    fk_cod_rota VARCHAR(7),
    companhia VARCHAR(12) NOT NULL,
    FOREIGN KEY (fk_cod_rota) REFERENCES rotas(pk_cod_rota)
);

CREATE TABLE precos (
    fk_numero_voo VARCHAR(6) NOT NULL,
    data_voo DATE NOT NULL,
    preco INT NOT NULL,
    FOREIGN KEY (fk_numero_voo) REFERENCES voos(pk_numero_voo),
    PRIMARY KEY (fk_numero_voo, data_voo)
);