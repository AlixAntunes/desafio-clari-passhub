CREATE TABLE rotas (
    cod_rota VARCHAR(7) PRIMARY KEY,
    origem  VARCHAR(3) NOT NULL,
    destino VARCHAR(3) NOT NULL,
    rota_id  TEXT GENERATED ALWAYS AS (origem || '-' || destino) STORED,
    PRIMARY KEY (rota_id),
    UNIQUE (origem, destino)
);

CREATE TABLE voos (
    numero_voo  VARCHAR(6) NOT NULL PRIMARY KEY,
    origem  VARCHAR(3) NOT NULL,
    destino VARCHAR(3) NOT NULL,
    FOREIGN KEY (cod_rota) REFERENCES rotas (cod_rota)
);

CREATE TABLE precos (
    numero_voo VARCHAR(6) NOT NULL,
    data DATETIME NOT NULL,
    preco INT NOT NULL,
    FOREIGN KEY (numero_voo) REFERENCES voos(numero_voo),
    PRIMARY KEY (numero_voo, data)
);