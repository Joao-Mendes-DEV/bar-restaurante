# Sistema para Bar e Restaurante — Requisitos

> Documento vivo: vamos atualizando conforme conversamos com o dono do bar.

## Decisões já tomadas

| Decisão | Escolha | Por quê |
|---|---|---|
| Tipo de sistema | **Web app** (navegador), depois PWA | O cardápio por QR code precisa abrir no navegador; um sistema só serve celular, PC e tablet |
| Tecnologias | **Node.js + Express + PostgreSQL** | Mesma base do Weirdos Treasure: reforça o que já foi aprendido |
| Objetivo | Portfólio **e** possível uso real | Um bar de verdade (dono é amigo) ajuda a levantar requisitos reais |
| Funções do início (MVP) | Comandas e pedidos, cardápio digital, caixa e relatórios | Núcleo do dia a dia de um bar |

## Como o bar funciona hoje (processo atual / *as-is*)

Levantado pelo João, que trabalhou no bar:

1. O cliente chama o garçom
2. O garçom anota o pedido **no papel**
3. O garçom **leva o papel até o caixa**
4. O caixa **digita o pedido no programa**
5. O garçom entrega o pedido ao cliente

**Gargalos identificados:**
- O garçom sai da área das mesas a cada pedido → mesas ficam sem atendimento
- O pedido é registrado **duas vezes** (papel + caixa) → risco de erro (letra ilegível, item esquecido)
- O caixa vira digitador → fila no caixa nos horários de pico

**Proposta (processo futuro / *to-be*):** o garçom lança o pedido no celular na própria mesa; o pedido aparece na hora para a cozinha/bar e para o caixa.
➡️ **Resposta do dono (premissa):** por enquanto **continua tudo pelo caixa** (mais controle). A proposta foi para a **fase 3**.

## Respostas do dono (premissas)

> Respondidas pelo João "como se fosse o dono", para estudo. **Confirmar com o dono de verdade** ao apresentar o projeto.

| Tema | Resposta |
|---|---|
| Comanda | **Os dois:** normalmente por mesa, mas dá para abrir comanda individual |
| QR code | **Só mostra o cardápio** (sem pedido e sem botão de chamar garçom) |
| Quem lança pedidos | **O caixa** (garçom anota no papel, como hoje) |
| Preparo | 3 setores: **cozinha, churrasqueira e drinks**. Quem avisa o setor é o caixa |
| Taxa de serviço | **10%, opcional** (o cliente pode recusar). A conta mostra **os dois totais**, sem e com 10%, e o caixa registra a escolha do cliente. Os totais são calculados na hora, não guardados. |
| Pagamento | **Dinheiro** (com troco), **Pix**, **cartão**, e dá para **dividir** em várias formas |
| Conta pendurada (fiado) | Amigos do dono penduram a conta → precisa de uma **aba separada** com quem deve e quanto |
| Acesso | **O caixa pode cancelar** itens, mas fica registrado quem cancelou |
| Relatórios | Total do dia, **mais vendidos**, **por forma de pagamento**, **horário de pico**, **cancelamentos** |
| Cardápio | **Preço fixo**; detalhes vão como observação ("sem cebola", "ao ponto") |
| Nota fiscal | **Fora do escopo.** O sistema não emite nota fiscal (confirmar com o dono se o programa atual emite) |

## Escopo: MVP e fases

**MVP** (Produto Mínimo Viável) = a menor versão que já resolve o problema principal e pode ser usada de verdade. O resto fica no **backlog** (lista do que fazer depois).

### Fase 1: MVP (o dia a dia do caixa)
- Cadastro do cardápio (produtos, preço, categoria, **setor de preparo**)
- Cardápio digital por **QR code** (só visualização)
- Abrir comanda **por mesa** ou **individual**
- Lançar itens com observação; **cancelar** item (registra quem cancelou)
- Fechar a conta: taxa de **10% opcional**, pagamento **dividido** (dinheiro com troco, Pix, cartão, **fiado**)
- Aba de **contas penduradas** (quem deve, quanto, registrar pagamento)
- **Relatórios** do dia: total, mais vendidos, por forma de pagamento, horário de pico, cancelamentos
- Login de usuários (caixa / dono)

### Fase 2 (backlog)
- **Estoque** com baixa automática a cada venda
- **Consumo dos funcionários** (o que garçons comem/bebem: sai do estoque, mas não é venda)

### Fase 3 (backlog)
- Telas de preparo (cozinha, churrasqueira, drinks) recebendo pedidos automaticamente
- Garçom lançando pedido pelo celular
- Botão de chamar o garçom pelo QR code

### Fora do escopo
- Emissão de **nota fiscal** (NFC-e)

## Histórias de usuário

Formato: **Como** [quem], **eu quero** [fazer algo], **para** [motivo].

### Cliente
- Como cliente, eu quero fazer um pedido, para começar a me divertir *(ver pergunta 1: pede sozinho ou só vê o cardápio?)*

- Como cliente, eu quero chamar o garçom pelo celular (QR code), para não ficar acenando. *(nova, veio do processo atual)*

### Garçom
Versão original (descreve o processo de hoje):
- ~~Como garçom, eu quero ser chamado pelo cliente para anotar o pedido e levar para o caixa.~~
- ~~Como garçom, eu quero que o caixa passe o pedido para o programa e eu entregue o pedido para o cliente.~~

Versão para o sistema novo:
- Como garçom, eu quero lançar o pedido no celular direto na mesa, para não precisar ir até o caixa e não ter erro de digitação.
- Como garçom, eu quero ser avisado quando o pedido ficar pronto na cozinha/bar, para entregar rápido.

### Caixa
- Como caixa, eu quero fechar a comanda da mesa 3, para poder fazer a cobrança do cliente.
- Como caixa, ao lançar um fiado, eu quero que o sistema avise se já existe um cliente com esse nome e mostre quanto ele deve (ex.: "Já existe João com R$ 52 em aberto. É o mesmo?"), para não pendurar na conta da pessoa errada. Se não for o mesmo, cadastro com outro nome (ex.: "João do Posto"). *(Aula 12: cliente só tem nome, e o nome é único no banco)*

### Dono do bar
- Como dono do bar, eu quero acessar o histórico, para saber tudo o que foi vendido hoje.

## Perguntas para o dono do bar

Regras de negócio: quem decide é o dono, não o programador. *(As respostas provisórias estão em "Respostas do dono (premissas)" acima; ainda falta confirmar com ele: 7 quantos garçons, 11 internet, 13 celulares, 14 nota fiscal.)*

1. **Pedido pelo cliente:** o cliente pode pedir sozinho pelo QR code ou só ver o cardápio e chamar o garçom?
2. **Comanda:** a comanda é por **mesa** ou por **pessoa** (cartão/comanda individual)? Dá para dividir a conta?
3. **Taxa de serviço:** cobra 10%? É opcional para o cliente?
4. **Pagamento:** quais formas aceita (dinheiro, Pix, débito, crédito)? Pode pagar uma parte em cada forma?
5. **Cozinha e bar:** os pedidos vão para lugares diferentes (bebida para o bar, comida para a cozinha)?
6. **Cardápio:** quantos itens, mais ou menos? Tem itens com opções (ponto da carne, tamanho, adicionais)? Algum item acaba e precisa sair do cardápio na hora?
7. **Quem usa:** quantos garçons? Cada um tem login próprio? O dono quer saber quem vendeu o quê?
8. **Cancelamento:** quem pode cancelar um item já lançado? Precisa de senha do gerente?
9. **Relatórios:** além do total do dia, o que ele mais quer saber (item mais vendido, horário de pico, venda por garçom)?
10. **Hoje:** como funciona hoje (papel, outro sistema)? O que mais dá problema?
11. **Internet:** o bar tem Wi-Fi estável? *(o sistema web precisa de internet)*
12. **Fluxo do pedido:** hoje o garçom anota no papel e o caixa digita. Ele topa o garçom lançar direto pelo celular? Ou prefere que tudo continue passando pelo caixa (por controle)?
13. **Celulares:** os garçons usariam o próprio celular ou o bar compraria aparelhos?
14. **Programa atual:** qual programa o caixa usa hoje? O novo substituiria ele ou funcionaria junto? *(ex.: se ele emite nota fiscal, isso é um ponto importante)*
