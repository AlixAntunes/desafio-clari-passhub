CREATE TABLE rotas (
    origem  VARCHAR(3) NOT NULL,
    destino VARCHAR(3) NOT NULL,
    PRIMARY KEY (origem, destino)
);

CREATE TABLE voos (
    numero_voo  VARCHAR(6) NOT NULL PRIMARY KEY,
    origem  VARCHAR(3) NOT NULL,
    destino VARCHAR(3) NOT NULL,
    FOREIGN KEY (origem, destino) REFERENCES rotas (origem, destino)
);

CREATE TABLE precos (
    numero_voo VARCHAR(6) NOT NULL,
    data DATETIME NOT NULL,
    preco INT NOT NULL,
    FOREIGN KEY (numero_voo) REFERENCES voos(numero_voo),
    PRIMARY KEY (numero_voo, data)
);