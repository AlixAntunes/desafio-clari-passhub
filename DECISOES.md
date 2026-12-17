# Radar de Passagens - Desafio Clari x PassHub

## Introdução

### Sobre a PassHub

A PassHub é uma plataforma voltada para agências de viagem, que possibilita a busca, comparação e compra/reserva de passagens aéreas, transporte, hospedagem, seguros e cotações, além do cálculo de comissões e de uma conta digital para os vendedores. Os preços das passagens aéreas mudam constantemente devido à precificação dinâmica (oferta e demanda, concorrência e sazonalidade), o que dificulta saber se um valor está bom ou caro. É nesse ponto que o radar atua: ajudar a identificar quando uma passagem está com um bom preço.

## Quem é o usuário?

A empresa trabalha diretamente com agências de viagem. `O sistema pode ser usado pelo agente de viagens para guiar a venda, ou pelo viajante, para que saiba quando procurar uma agência de viagens.`

## Prioridades

Priorizei a regra de negócio "preço mais baixo que a média", mesmo que na elicitação de requisitos tenha reunido outras informações sobre o que o usuário considera um "bom preço". Isso porque dependeria de outras variáveis, outras fontes de dados e uma estrutura mais complexa de tabelas. Priorizei o funcionamento de acordo com o briefing.

## Regra de negócio

### Como funciona

Para fins de viabilidade do projeto, utilizei como critério de "bom preço" apenas parâmetros matemáticos presentes nos dados fornecidos.

- **Bom preço:** todo preço abaixo da média dos 15 dias seguintes e dos 15 dias anteriores à data atual (janela de 30 dias), para uma determinada rota.
- **Sem porcentagem:** defini "todo aquele abaixo da média" e não uma porcentagem (como os 10% do exemplo), pois uma parcela dos usuários já considera um bom preço só por estar abaixo da média.
- **Janela de datas:** uma view temporária (`precos_rotas`) junta as tabelas `precos` e `voos` e já limita os dados a essa janela.
- **Comparação:** sobre essa janela, para a rota (`:fk_cod_rota`) e a data (`:data_voo`) consultadas, a consulta retorna o menor preço, a média, o voo mais barato do dia e a tendência. O menor preço da data consultada é comparado com a média da janela:

```sql
CASE
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) < AVG(preco) THEN 'caindo'
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) > AVG(preco) THEN 'subindo'
  WHEN MIN(CASE WHEN data_voo = :data_voo THEN preco END) = AVG(preco) THEN 'estavel'
  ELSE 'sem voo hoje'
END
```

Preço abaixo da média resulta em `caindo` (bom preço), acima resulta em `subindo`, igual resulta em `estavel`, e a ausência de voo na data resulta em `sem voo hoje`.

### Elicitação de requisitos e parâmetros não aplicados

Para definir o que é um "bom preço", utilizei duas técnicas de elicitação:

- **Entrevista:** como não tenho acesso a agentes de viagem, entrevistei apenas usuários finais (viajantes). Isso não permite uma análise completa, mas dá uma ideia do pensamento dos usuários.
- **Análise documental:** observei posts e respostas de usuários do Reddit em comunidades de viagem.

Os resultados mostraram que, para o usuário, "bom preço" pode significar:

- menor do que a média para aquela rota;
- menor do que o orçamento pessoal;
- menor preço encontrado;
- menor preço considerando custos adicionais (bagagem e transporte até o aeroporto);
- melhor custo-benefício, considerando conforto e horários de saída/chegada.

Apenas o primeiro critério foi aplicado. Os demais dependeriam de outras variáveis, outras fontes de dados e uma estrutura mais complexa de tabelas, o que fugiria do briefing e da viabilidade do projeto.

## Tabelas e dados

### Tabelas e relacionamentos

As tabelas são divididas para evitar a redundância de dados:

- **`rotas`:** guarda `origem` e `destino`. A chave primária é composta (`origem`, `destino`), uma chave natural.
- **`voos`:** guarda o número do voo (chave primária), a companhia e a rota do voo (chave estrangeira para `rotas`). Uma mesma rota pode estar presente em vários voos.
- **`precos`:** entidade fraca, pois depende de uma data. Guarda o voo (chave estrangeira para `voos`), a data e o preço, com chave primária composta (voo, data).

Os relacionamentos seguem a ordem `rotas` ← `voos` ← `precos`: `voos` aponta para `rotas`, e `precos` aponta para `voos`.

### O arquivo .csv e a carga dos dados

O arquivo `precos-ficticios.csv` reúne em uma única tabela as informações que no banco ficam separadas. Ele tem cabeçalho, separador por vírgula e as colunas `data` (AAAA-MM-DD), `origem`, `destino`, `companhia`, `numero_voo` e `preco` (com centavos), com uma linha por voo em cada data.

A carga é feita no `sqlite3`, na ordem das chaves estrangeiras (`rotas`, `voos` e `precos`):

```sql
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
```

### Tabela `temp`

Como o CSV junta em cada linha dados de rota, voo e preço, e o banco os separa em três tabelas, a tabela `temp` serve de área de passagem: ela tem o mesmo formato do CSV, recebe o `.import` e, a partir dela, os dados são distribuídos para `rotas`, `voos` e `precos`. Depois da carga, ela é removida com `DROP TABLE`. No `voos`, o `GROUP BY numero_voo` garante uma única linha por voo.

### Coluna `pk_cod_rota`

A chave primária de `rotas` é composta (`origem`, `destino`). Para que `voos` possa referenciar a rota com uma única coluna, criei `pk_cod_rota`, uma coluna gerada (`GENERATED ALWAYS ... STORED`) que concatena origem e destino (por exemplo, `GRU-GIG`) e tem restrição `UNIQUE`. Uma chave estrangeira só precisa apontar para uma coluna única, e não necessariamente para a chave primária. Por ser gerada, ela nunca fica inconsistente com `origem` e `destino`, e o mesmo código serve para filtrar as consultas por rota.

## Funcionalidades extras

### Qual seria a funcionalidade extra mais útil?

Colocar o preço da passagem em conjunto com o preço da bagagem, visto que é algo que influencia muito o valor total hoje em dia. Muitas companhias oferecem valores de passagem excelentes e apenas uma mochila como bagagem, sendo que a bagagem extra eleva consideravelmente o custo total da viagem.
Entretanto, considerando o prazo para o fim do desafio, a funcionalidade adicionada foi um filtro por orçamento, outra demanda explicitada na elicitação de requisitos.

### Funcionalidade implementada: filtro por orçamento

Na tela, o usuário informa o orçamento máximo em um campo número. A lista de preços passa a mostrar apenas os voos da rota escolhida com valor igual ou menor ao orçamento, e é atualizada a cada alteração do campo ou da rota. Com o campo vazio, nenhum preço é filtrado. A classificação "bom preço" ou "caro" continua sendo feita pela comparação com a média da rota, independentemente do orçamento.

Escolhi essa funcionalidade por três motivos:

- **Veio dos usuários:** na elicitação de requisitos, tanto nas entrevistas quanto no Reddit, apareceu a ideia de que um bom preço é aquele que cabe no orçamento pessoal.
- **É simples:** usa apenas o preço, que já está nos dados, sem exigir novas tabelas, colunas ou fontes de dados, ao contrário da bagagem.
- **Preserva a regra de negócio:** o filtro apenas restringe o que é exibido, sem alterar o critério de "abaixo da média".

### Outras funcionalidades

#### Resolvendo falhas

Assim, é interessante construir uma aba de feedback, escrita de forma que o usuário se sinta abraçado e confortável em compartilhar sua experiência, com perguntas guiadas sobre o problema. Nela, o usuário descreverá o problema, anexando links e imagens caso necessário, ajudando a comprovar a situação.
Caso seja comprovada a falha no sistema, podem ser fornecidas recompensas (como descontos ou indenização da diferença entre a passagem dita como "bom preço" e a com realmente o melhor preço), a fim de fidelizar o cliente.

## Uso da IA

Utilizei o tutor da Clari, DeepSeek para dúvidas rápidas, como explicações breves de comandos (devido à sua velocidade de resposta superior) e Claude para dúvidas mais complexas, como o funcionamento de funções e estrutura de consultas SQL.

Discordei do tutor da Clari durante o checkpoint 6 (Banco de Dados e Carga dos Dados). Na minha primeira entrega, o feedback havia dito para eu colocar todos os dados do .csv na tabela "preços", o que requeriria a criação de novas colunas e iria favorecer a redundância de dados, indo contra a estrutura de tabelas que havíamos construído até aqui. Ao argumentar contra, a IA concordou e me orientou ao tipo de informações que a tabela `precos` realmente precisaria guardar para ligar o preço ao voo e data corretos.

Como as minhas anotações e decisões estavam documentadas nas etapas anteriores, utilizei o Claude para organizar e concatenar as ideias para este arquivo.

Prompt utilizado para a construção deste arquivo:

<instructions>
Atue como um revisor e desenvolvedor de textos de documentação para GitHub. 
Crie o arquivo "DECISOES.md", utilizando a seguinte estrutura de tópicos com conteúdo indicado.
</instructions>

<context>
Desenvolvimento de arquivo de documentação (explicando o código e suas decisões) para um sistema de Radar de Passagens aéreas. Esse sistema faz parte de um desafio técnico advindo da parceria das empresas Clari, de ensino, e PassHub, de viagens.
</context>

<input>
# Título (Radar de Passagens - Desafio Clari x PassHub)
## Introdução
### Sobre a PassHub
- FONTE: "Checkpoint_1.md"
Resumo entre 2-3 linhas sobre quem é a PassHub e o mercado de passagens aéreas, justificando a sua atuação
## Quem é o usuário?
- FONTE: "Checkpoint_2.md"; Transcrição do item "### O usuário final"
## Prioridades
- FONTE: "outros.md"
## Regra de negócio
- FONTE: "Checkpoint_7.md" e "Checkpoint_2.md";
1. Explicação sobre a regra de negócio: Resumo suscinto, com todas as informações necessárias para o entendimento da regra de negócio; apresentação do trecho da consulta `CASE` até `END`, que mostra a regra de negócio aplicada.
2. Descrição breve do processo de elicitação de requisitos e explicação do por quê outros parâmetros de seleção e busca não foram aplicados.
## Tabelas e dados
- FONTE: "Checkpoint_4.md"
Descrição das tabelas e seus relacionamentos
- FONTE: "Checkpoint_6.md"
Descrição do arquivo .csv e seu carregamento na tabela
- Explicação breve sobre a criação da tabela "temp"
- Explicação breve sobre a decisão de fazer a coluna "pk_cod_rota¨, que concatena os valores de origem e destino
## Funcionalidades extras
## Qual seria a funcionalidade extra mais útil?
- FONTE: "outros.md"; transcrição
## Outras funcionalidades
- FONTE:"outras_funcionalidades.md"; 
- Apenas o item "Resolvendo falhas"

## Uso da IA
- FONTE: "outros.md"; transcrição
</input>

<output_format>
  - Arquivo de saída: DECISOES.md
  - Tom: manter o tom dos arquivos-fonte
</output_format>