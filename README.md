# Delivery Express - Sistema de Delivery de Comida

## Descrição
Aplicação de delivery de comida que conecta clientes, restaurantes, itens do cardápio, pedidos e avaliações.

## Autores
- Seu Nome Aqui

## Tecnologias Utilizadas
- MySQL 8.0+
- MySQL Workbench
- Git e GitHub

## Modelo de Dados

### Entidades Principais
- **usuarios**: Clientes cadastrados na plataforma.
- **restaurantes**: Estabelecimentos parceiros com taxa e tempo médio de entrega.
- **produtos**: Itens do cardápio de cada restaurante.
- **pedidos**: Compras realizadas por um cliente em um restaurante.
- **itens_pedido**: Tabela associativa (N:M) que liga pedidos e produtos.
- **avaliacoes**: Notas e comentários sobre pedidos entregues.

### Relacionamentos
- **usuarios** -> **pedidos** (1:N): Um cliente faz vários pedidos.
- **restaurantes** -> **produtos** (1:N): Um restaurante oferece vários produtos.
- **restaurantes** -> **pedidos** (1:N): Um restaurante recebe vários pedidos.
- **pedidos** <-> **produtos** (N:M via **itens_pedido**): Um pedido tem vários produtos e um produto aparece em vários pedidos.
- **pedidos** -> **avaliacoes** (1:1): Cada pedido entregue pode receber uma avaliação.

## Decisões de Design
- **Normalização (3FN):** A tabela `itens_pedido` guarda a quantidade e o `preco_unitario` do momento da compra.
- **Integridade e Segurança:** Uso de `NOT NULL`, `UNIQUE`, `CHECK`, `DEFAULT`, chaves estrangeiras e armazenamento de senha em hash (`SHA2`/`bcrypt` em produção).
