const select = document.getElementById("rota");

fetch("data/rotas.json")
  .then(resp => resp.json())
  .then(rotas => {
    rotas.forEach(r => {
      const opt = document.createElement("option");
      opt.value = r.cod;
      opt.textContent = r.nome;
      select.appendChild(opt);
    });
  });

const preco = document.getElementById("precos");
let medias = [];

fetch("data/medias.json")
  .then(resp => resp.json())
  .then(m => {
    medias = m;
  });

select.addEventListener("change", (e) => {
    preco.innerHTML = "";
    fetch("data/precos.json")
    .then(resp => resp.json())
    .then(precos => {
        precos.forEach(p => {
            if(p.rota == select.value) {
                const linha = document.createElement("p");
                const media = medias.find(item => item.cod == p.rota).media;
                const tendencia = (p.preco < media)? "bom preço" : "caro";
                linha.textContent = `${p.rota} ${p.voo} ${p.data} ${p.preco} ${tendencia}`;
                preco.appendChild(linha);
            }
        });
    });
})

