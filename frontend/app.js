const s_rota = document.getElementById("rota");

fetch("data/rotas.json")
  .then(resp => resp.json())
  .then(rotas => {
    rotas.forEach(r => {
      const opt = document.createElement("option");
      opt.value = r.cod;
      opt.textContent = r.nome;
      s_rota.appendChild(opt);
    });
  });

const preco = document.getElementById("precos");
let medias = [];

fetch("data/medias.json")
  .then(resp => resp.json())
  .then(m => {
    medias = m;
  });

const s_orcamento = document.getElementById("orcamento");

function mostrar() {
    const limite = s_orcamento.value === "" ? Infinity : Number(s_orcamento.value);

    fetch("data/precos.json")
    .then(resp => resp.json())
    .then(precos => {
        preco.innerHTML = "";
        precos = precos.filter(p => p.preco <= limite)
        if(precos.length == 0) {
          preco.innerHTML = "<p>Nenhum voo encontrado.</p>";
          return;
        }
        const tabela = document.createElement("table");
        tabela.innerHTML = `<thead>
                              <tr>
                                  <th>Rota</th>
                                  <th>Voo</th>
                                  <th>Data</th>
                                  <th>Preço</th>
                                  <th>Tendência</th>
                              </tr>
                           </thead>`;
        preco.appendChild(tabela);

        const body = document.createElement("tbody");

        precos.forEach(p => {
            if (p.rota == s_rota.value) {
              const linha = document.createElement("tr");
              const media = medias.find(item => item.cod == p.rota).media;
              const tendencia = (p.preco < media) ? "bom preço" : "caro";
              linha.innerHTML = ` <td>${p.rota}</td>
                                  <td>${p.voo}</td>
                                  <td>${p.data}</td>
                                  <td>R$ ${p.preco.toFixed(2)}</td>
                                  <td style="color: ${tendencia == "bom preço" ? "green" : "red"};">${tendencia}</td>`;             
              body.appendChild(linha);                                    
            }
            tabela.appendChild(body);
            preco.appendChild(tabela);
        });
    });
}
s_rota.addEventListener("change", mostrar);
s_orcamento.addEventListener("input", mostrar);
