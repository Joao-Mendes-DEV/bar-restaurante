# Modelo de dados — MVP

> Construído na Aula 6 (entidades) e Aula 7 (relacionamentos).

## Conceitos

- **Entidade**: uma "coisa" que o sistema guarda e que tem informações próprias → vira **tabela** (a ficha).
- **Atributo**: uma informação sobre a entidade → vira **coluna** (uma linha da ficha).
- **id**: número único de cada registro (o "RG" da linha).
- **Relacionamento 1:N** ("um para muitos"): ex. UMA comanda tem VÁRIOS itens; cada item pertence a UMA comanda.
- **Chave estrangeira** (*foreign key*): coluna que guarda o id de outra tabela. **Regra de ouro: o lado "N" guarda o id do lado "1".**
- **Relatórios não são tabelas**: são calculados a partir das vendas com SQL (`SUM`, `GROUP BY`).
- **Produto ≠ Item**: o *produto* está no cardápio (aparece em várias comandas); o *item* é aquele pedido específico ("2x Cerveja bem gelada da mesa 3") e pertence a uma comanda só.

## Entidades

| Entidade | O que é | Atributos (primeira versão) |
|---|---|---|
| **Produto** | Item do cardápio | nome, preço, categoria, setor (cozinha / churrasqueira / drinks), ativo |
| **Mesa** | Mesa física | número |
| **Comanda** | Conta aberta (da mesa ou individual) | mesa_id, nome do cliente (se individual), aberta/fechada, cobrar 10%?, aberta em, fechada em |
| **Item da comanda** | Cada linha pedida | comanda_id, produto_id, quantidade, preço unitário, observação, cancelado?, cancelado por |
| **Pagamento** | Cada pagamento de uma comanda | comanda_id, forma (dinheiro / pix / cartão / fiado), valor, troco, cliente_id (só no fiado) |
| **Cliente** | Quem pendura a conta (fiado) | nome (único; sem telefone, por decisão do dono) |
| **Funcionário** | Quem usa o sistema | nome, função (caixa / dono), senha |

## Relacionamentos

| Lado "1" | | Lado "N" | Chave estrangeira (fica no lado N) |
|---|---|---|---|
| Mesa | tem várias | Comandas | `comanda.mesa_id` |
| Comanda | tem vários | Itens | `item_comanda.comanda_id` |
| Comanda | tem vários | Pagamentos | `pagamento.comanda_id` |
| Produto | aparece em vários | Itens | `item_comanda.produto_id` |
| Cliente | tem vários | Pagamentos fiado | `pagamento.cliente_id` |
| Funcionário | cancela vários | Itens | `item_comanda.cancelado_por` |

## Diagrama

```mermaid
erDiagram
    MESA ||--o{ COMANDA : "tem"
    COMANDA ||--o{ ITEM_COMANDA : "tem"
    COMANDA ||--o{ PAGAMENTO : "tem"
    PRODUTO ||--o{ ITEM_COMANDA : "aparece em"
    FUNCIONARIO ||--o{ ITEM_COMANDA : "cancela"
    CLIENTE ||--o{ PAGAMENTO : "pendura (fiado)"
```

*Como ler:* `||` = "um", `o{` = "vários (ou nenhum)". Ex.: `MESA ||--o{ COMANDA` = uma mesa tem várias comandas.

## Pontos em aberto (próxima aula)

- ~~Onde guardar a ligação do **fiado** com o **cliente**?~~ Respondido na Aula 12: no **pagamento** (`cliente_id`), e não na comanda, porque numa mesma comanda alguém pode pendurar só uma parte. Comanda por pessoa na mesma mesa já funciona (`mesa_id` + `nome_cliente`).
- ~~Por que o item guarda o **preço unitário**?~~ Respondido na Aula 10: preço congelado no momento do pedido; mudar o preço do produto não altera contas antigas.
