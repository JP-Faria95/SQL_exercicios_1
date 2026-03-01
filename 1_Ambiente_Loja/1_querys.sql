-- 1 Listar todos os pedidos contendo ID do pedido, Nome do Cliente, Data do Pedido e Status --
-- Ordene do pedido mais recente para o mais antigo --
select a.id_pedido, b.nome as nome_cliente, a.data_pedido, a.status
from PEDIDOS a
inner join CLIENTES b
    on a.id_cliente = b.id_cliente
order by data_pedido desc;

-- 2 Listar todos os pedidos com status FECHADO realizados por clientes da cidade de São Paulo --
select a.nome as nome_cliente, b.id_pedido, b.data_pedido
from CLIENTES a
inner join PEDIDOS b on a.id_cliente = b.id_cliente
and b.status = 'FECHADO' and a.cidade = 'São Paulo';

-- 3 Para todos os itens de cada pedido, mostrar as informações, independente do status --
select a.id_pedido, b.nome as nome_produto, a.quantidade, a.preco_unitario, (a.quantidade*a.preco_unitario) as valor_total, c.status
from ITENS_PEDIDO a
inner join PRODUTOS b on a.id_produto = b.id_produto
inner join PEDIDOS c on a.id_pedido = c.id_pedido;

-- 4 Listar o valor total de cada pedido, independente do status --
select id_pedido, sum(quantidade*preco_unitario) as valor_total 
from ITENS_PEDIDO
group by id_pedido;

-- 5 Listar os pedidos cujo valor total seja maior que 5.000 R$, independente do status --
select id_pedido, sum(quantidade*preco_unitario) as valor_total 
from ITENS_PEDIDO
group by id_pedido
having sum(quantidade*preco_unitario) > 5000;

-- 6 Listar quanto cada cliente já gastou na plataforma, considerando pedidos com status Fechado --
select a.nome as nome_cliente, sum(c.quantidade*c.preco_unitario) as valor_total
from CLIENTES a
inner join PEDIDOS b on a.id_cliente = b.id_cliente
inner join ITENS_PEDIDO c on b.id_pedido = c.id_pedido
where b.status = 'FECHADO'
group by a.id_cliente,nome;

-- 7 Listar quantos pedidos cada cliente já fez, independente do status --
select a.nome as nome_cliente, count(b.id_pedido) as pedidos
from CLIENTES a
inner join PEDIDOS b on a.id_cliente = b.id_cliente
group by a.id_cliente,a.nome;

-- 8 Listar quantos pedidos cada cliente já fez, mesmo que nunca tenha pedido nada e independente do status --
select a.nome as nome_cliente, count(b.id_pedido) as pedidos
from CLIENTES a
left join PEDIDOS b on a.id_cliente = b.id_cliente
group by a.id_cliente, a.nome;

-- 9 Listar somente as categorias de produtos que já foram vendidadas --
select distinct a.categoria
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido and c.status = 'FECHADO';

-- 10 Listar produtos e a quantidade vendida dos que atualmente estão inativos --
select a.nome as nome_produto, sum(b.quantidade)
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido and c.status = 'FECHADO'
where a.ativo = 'N'
group by b.id_produto,a.nome;

-- 11 Listar produtos e a quantidade vendida para todos os pedidos com status Fechados --
select a.nome as nome_produto, sum(b.quantidade)
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido and c.status = 'FECHADO'
group by a.id_produto, a.nome;

-- 12 Listar pedidos que não possuem itens associados a ele --
select a.id_pedido, a.data_pedido
from PEDIDOS a
left join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
where b.id_pedido is null;

-- 13 Listar os produtos inativos que já tiveram vendas --
select a.nome as nome_produto
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido
where a.ativo = 'N' and c.status = 'FECHADO';

-- 14 Listar para cada pedido, a quantidade total de itens -- 
select a.id_pedido, sum(b.quantidade) as total_itens
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
group by a.id_pedido;

-- 15 Listar todos os produtos que nunca aparecem em pedidos FECHADOS --
select a.*
from PRODUTOS a
where not exists
    (select 1
     from PEDIDOS b
     inner join ITENS_PEDIDO c
        on b.id_pedido = c.id_pedido
     where b.status = 'FECHADO' and a.id_produto = c.id_produto);
    
-- 16 Listar o pedido mais antigo cadastrado no sistema --
select *
from PEDIDOS
order by data_pedido asc
fetch first 1 row only;

-- 17 Listar os produtos ativos que estejam em pedidos com status Fechados --
select a.nome as nome_produto, sum(b.quantidade) as unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido
where c.status = 'FECHADO'
    and a.ativo = 'S'
group by b.id_produto, a.nome;

-- 18 Listar os produtos que foram vendidos em mais de um pedido --
select a.nome as nome_produto, a.id_produto, count(b.id_pedido) as total_pedidos
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
group by a.nome, a.id_produto
having count(b.id_pedido) > = 2;

-- 19 Listar todos os produtos com o numero de pedidos em que ele aparece, mesmo os nunca comprados --
select a.nome as nome_produto, count(distinct b.id_pedido) as total_pedidos
from PRODUTOS a
left join ITENS_PEDIDO b on a.id_produto = b.id_produto
group by a.nome
order by total_pedidos desc;

-- 20 Listar todos os pedidos que tenham quantidade de itens maior que a média dos pedidos com status Fechado --
select a.id_pedido, sum(b.quantidade) as total_itens
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
where a.status = 'FECHADO'
group by a.id_pedido
having sum(b.quantidade) > (select round(avg(total_itens),2) 
                            from (select sum(c.quantidade) as total_itens
                                  from ITENS_PEDIDO c
                                  inner join PEDIDOS d on c.id_pedido = d.id_pedido
                                  where d.status = 'FECHADO'
                                  group by c.id_pedido));
                                  
-- 21 Listar produtos que nunca foram vendidos --
select a.nome as nome_produto
from PRODUTOS a
where not exists
    (select 1
     from ITENS_PEDIDO b
     where b.id_produto = a.id_produto);
     
-- 22 Listar os pedidos Fechados que tenham 2 ou mais itens --
select a.id_pedido, sum(b.quantidade) as total_itens
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
where a.status = 'FECHADO'
group by a.id_pedido
having sum(b.quantidade) >= 2;

-- 23 Listar para cada pedido Fechado, a quantidade de itens e quantidade de produtos --
select a.id_pedido, sum(b.quantidade) as total_itens, count(distinct b.id_produto) as total_produtos
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
where a.status = 'FECHADO'
group by a.id_pedido;

-- 24 Listar os produtos que estão em pedidos Abertos mas não estão em pedidos Fechados --
select distinct a.*
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido
where c.status = 'ABERTO'
    and not exists (select 1
                    FROM ITENS_PEDIDO d
                    inner join PEDIDOS e on d.id_pedido = e.id_pedido
                    where e.status = 'FECHADO' and a.id_produto = d.id_produto);
                    
-- 25 Listar os pedidos que tem número de unidades maior que a média de unidades por pedido, independente do status --
select a.id_pedido,a.status,count(b.quantidade) as total_itens
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
group by a.id_pedido,a.status
having count(b.quantidade) > (select round((sum(c.quantidade))/(count(distinct c.id_pedido)),2) from itens_pedido c);

-- 26 Listar os produtos com status ativos que estejam em pedidos Fechados mas não em Abertos --
select a.nome as nome_produto, a.categoria, b.id_pedido
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido
where a.ativo = 'S' and c.status = 'FECHADO'
    and not exists (select 1 from ITENS_PEDIDO d
                    inner join PEDIDOS e on d.id_pedido = e.id_pedido
                    where e.status = 'ABERTO' and d.id_produto = a.id_produto);
                    
-- 27 Listar os pedidos Fechados com apenas um produto comprado --
select a.id_pedido, a.data_pedido, count(distinct b.id_produto) as total_produtos, sum(b.quantidade) as total_itens
from PEDIDOS a
inner join ITENS_PEDIDO b on a.id_pedido = b.id_pedido
where a.status = 'FECHADO'
group by a.id_pedido,a.data_pedido
having count(distinct b.id_produto) = 1;

-- 28 Listar para cada produto, o total de unidades vendidas e a média de unidades vendidas por pedido --
select a.id_produto,a.nome as nome_produto,sum(b.quantidade) as total_unidades_vendidas,round((sum(b.quantidade)/count(distinct id_pedido)),2) as media_unidades_por_pedido
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
group by a.id_produto,a.nome
order by a.id_produto;

-- 29 Listar os produtos que possuem total de unidades vendidas maior que a média de unidades vendidas por produto --
select a.id_produto, a.nome as nome_produto, sum(b.quantidade) as total_unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
group by a.id_produto, a.nome
having sum(b.quantidade) > (select round(sum(c.quantidade)/count(distinct c.id_produto),2) from itens_pedido c);

-- 30 Listar todos os produtos vendidos em todos os pedidos Fechados --
select a.id_produto, a.nome as nome_produto
from PRODUTOS a
inner join ITENS_PEDIDO b on a.id_produto = b.id_produto
inner join PEDIDOS c on b.id_pedido = c.id_pedido
where c.status = 'FECHADO'
group by a.id_produto, a.nome;

-- 31 Listar os pedidos Fechados cujo total de unidades vendidas seja maior que o total do pedido mais antigo --
select a.id_pedido,sum(b.quantidade) as total_unidades
from pedidos a
inner join itens_pedido b on a.id_pedido = b.id_pedido
where a.status = 'FECHADO'
group by a.id_pedido,a.data_pedido
having sum(b.quantidade) > (select sum(c.quantidade)
                            from itens_pedido c
                            inner join pedidos d on d.id_pedido = c.id_pedido
                            group by d.id_pedido,d.data_pedido
                            fetch first 1 row only);
                            
-- 32 Listar os produtos cujo total de unidades vendidas em pedidos com qualquer status seja maior que o total de unidades vendidas para o produto mais vendido em pedidos com status ABERTO --
select a.id_produto, a.nome as nome_produto, sum(b.quantidade) as total_unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
inner join PEDIDOS c on c.id_pedido = b.id_pedido
group by a.id_produto, a.nome
having sum(b.quantidade) > (select max(sum(d.quantidade))
                            from ITENS_PEDIDO d
                            inner join PEDIDOS e on e.id_pedido = d.id_pedido
                            where e.status = 'ABERTO'
                            group by d.id_produto)
order by total_unidades_vendidas desc;

-- 33 Listar pedidos fechados que possuem pelo menos 1 produto inativo --
select distinct a.id_pedido, a.data_pedido
from PEDIDOS a
inner join ITENS_PEDIDO b on b.id_pedido = a.id_pedido
inner join PRODUTOS c on c.id_produto = b.id_produto
where a.status = 'FECHADO' and c.ativo = 'N'
order by a.id_pedido;

-- 34 Listar não apenas os pedidos fechados que possuem pelo menos 1 produto inativo, mas também a quantidade deles --
select distinct a.id_pedido, a.data_pedido, (select count(distinct d.id_produto)
                                             from ITENS_PEDIDO d
                                             inner join PRODUTOS e on e.id_produto = d.id_produto
                                             where e.ativo = 'N' and d.id_pedido = a.id_pedido
                                             group by a.id_pedido) as produtos_inativos
from PEDIDOS a
inner join ITENS_PEDIDO b on b.id_pedido = a.id_pedido
inner join PRODUTOS c on c.id_produto = b.id_produto
where a.status = 'FECHADO' and c.ativo = 'N'
order by a.id_pedido;

-- 35 Listar os produtos que foram vendidos somente em 1 pedido e com quantidade vendida maior que 5 unidades --
select a.id_produto, a.nome as nome_produto, count(b.id_produto) as total_pedidos,
      (select c.id_pedido from itens_pedido c where c.id_produto = a.id_produto) as id_pedido,
      sum(b.quantidade) as unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome
having count(b.id_produto) = 1 and sum(b.quantidade) > 5;

-- 36 Listar os pedidos com maior total de unidades vendidas, podendo haver empate --
select id_pedido, sum(quantidade) as total_unidades
from ITENS_PEDIDO
group by id_pedido
having sum(quantidade) = (select sum(quantidade)
                          from ITENS_PEDIDO
                          group by id_pedido
                          order by sum(quantidade) desc
                          fetch first 1 row only);

-- 37 Listar os produtos ativos com total de unidades vendidades menor que a média de unidades vendidas dos produtos ativos --
select a.id_produto, a.nome as nome_produto, nvl(sum(b.quantidade),0) as total_unidades_vendidas
from PRODUTOS a
left join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome
having sum(b.quantidade) < (select (sum(c.quantidade)/count(distinct d.id_produto))
                            from ITENS_PEDIDO c
                            right join PRODUTOS d on d.id_produto = c.id_produto
                            where d.ativo = 'S')
order by a.id_produto;

-- 38 Lista pedidos fechados que possuem todos os itens com status Ativo --
select distinct a.id_pedido, a.data_pedido
from PEDIDOS a
inner join ITENS_PEDIDO b on b.id_pedido = a.id_pedido
inner join PRODUTOS c on c.id_produto = b.id_produto
where a.status = 'FECHADO' and not exists (select 1
                                           from ITENS_PEDIDO d
                                           inner join PRODUTOS e on e.id_produto = d.id_produto
                                           where e.ativo = 'N' and d.id_pedido = a.id_pedido)
order by a.id_pedido;

-- 39 Listar para cada pedido, o total de unidades e o porcentual desse total em relação ao total de unidades vendidas --
select a.id_pedido, sum(a.quantidade) as total_unidades, round(sum(a.quantidade)*100/(select sum(b.quantidade) from itens_pedido b),2) as porcentual_equivalente 
from ITENS_PEDIDO a
group by a.id_pedido;

-- 40 Listar os produtos com total de unidades vendidas maior que a média de unidades vendidas dos pedidos em que ele aparece --
select a.id_produto, sum(a.quantidade) as total_unidades
from ITENS_PEDIDO a
group by a.id_produto
having sum(a.quantidade) > (select avg(c.total_unidade_do_pedido)
                            from ITENS_PEDIDO b
                            inner join (select id_pedido, sum(quantidade) as total_unidade_do_pedido
                                        from ITENS_PEDIDO
                                        group by id_pedido) c
                                on c.id_pedido = b.id_pedido
                            where b.id_produto = a.id_produto
                            group by b.id_produto)
order by a.id_produto;

-- 41 Listar os produtos cuja frequencia de pedidos seja maior que a média de frequência de todos os produtos, considerando produtos ativos --
select a.id_produto, a.nome as nome_produto, count(distinct b.id_pedido) as total_pedidos
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
where a.ativo = 'S'
group by a.id_produto, a.nome
having count(distinct b.id_pedido) > (select avg(c.pedidos)
                                      from (select count(distinct id_pedido) as pedidos
                                            from ITENS_PEDIDO 
                                            group by id_produto) c
                                      )
order by a.id_produto;

-- 42 Listar produtos e pedidos em que o total de unidades do produto seja maior que 30% da quantidade total de unidades vendidas pra esse produto --
select a.id_produto, a.nome as nome_produto, b.id_pedido, b.quantidade
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
where b.quantidade > (0.3 *  (select sum(c.quantidade)
                              from ITENS_PEDIDO c
                              where c.id_produto = a.id_produto
                              group by c.id_produto))
order by id_produto,id_pedido;

-- 43 Listar os produtos cuja média de unidades por pedido seja maior que a média de unidades por item (linha da tabela itens_pedido) --
select a.id_produto, a.nome as nome_produto, round(avg(b.quantidade),2) as media_unidades_por_pedido
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome
having avg(b.quantidade) > (select avg(quantidade)
                            from ITENS_PEDIDO)
order by id_produto;

-- 44 Listar os pedidos com pelo menos 10 unidades no total e que um dos produtos aparece no máximo em 3 pedidos no total --
select a.id_pedido, sum(a.quantidade) as total_unidade
from ITENS_PEDIDO a
where a.id_produto in  (select b.id_produto
                       from ITENS_PEDIDO b
                       group by b.id_produto
                       having count(distinct b.id_pedido) <= 3)
group by a.id_pedido
having sum(a.quantidade) >= 10;

-- 45 Listar os produtos ativos com total de unidades vendidas maior que pelo menos o total de unidades vendidas de pelo menos um produto inativo --
select a.id_produto, a.nome as nome_produto, sum(b.quantidade) as total_unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
where a.ativo = 'S'
group by a.id_produto, a.nome
having sum(b.quantidade) > any (select sum(a.quantidade)
                                from ITENS_PEDIDO a
                                inner join PRODUTOS b on b.id_produto = a.id_produto
                                where b.ativo = 'N'
                                group by a.id_produto)    
order by a.id_produto;

-- 46 Listar os pedidos que possuem exatamente 3 produtos e listar esses produtos --
select a.id_pedido, a.id_produto, b.nome as nome_produto
from ITENS_PEDIDO a
inner join PRODUTOS b on b.id_produto = a.id_produto
where id_pedido in (select id_pedido
                    from ITENS_PEDIDO
                    group by id_pedido
                    having count(distinct id_produto) = 3)
order by a.id_pedido, a.id_produto, b.nome;

-- 47 Listar os produtos ativos que nunca foram vendidos junto de produtos atualmente inativos --
select a.id_produto, a.nome as nome_produto
from PRODUTOS a
where not exists (
    select 1
    from ITENS_PEDIDO b
    inner join ITENS_PEDIDO c on c.id_pedido = b.id_pedido
    inner join PRODUTOS d on d.id_produto = c.id_produto
    where d.ativo = 'N' and b.id_produto = a.id_produto
)
order by a.id_produto;

-- 48 Listar os pedidos com total de unidades maior do que o maior total de unidades vendidas de um produto --
select id_pedido, sum(quantidade) as total_unidades
from ITENS_PEDIDO
group by id_pedido
having sum(quantidade) > (select sum(quantidade)
                            from ITENS_PEDIDO
                            group by id_produto
                            order by sum(quantidade) desc
                            fetch first 1 row only);
                            
-- 49 Listar os pedidos por ordem de preco total, criando uma coluna para o ranking --
select id_pedido, sum(preco_unitario * quantidade) as valor_total, row_number()over(order by sum(preco_unitario * quantidade)desc) as ranking
from ITENS_PEDIDO
group by id_pedido
order by valor_total desc, id_pedido;

-- 50 Listar os pedidos que todos os produtos são ativos e o total do pedido seja maior que a média geral do total por pedido --
select a.id_pedido, sum(a.quantidade * a.preco_unitario) as valor_total
from ITENS_PEDIDO a
inner join PRODUTOS b on b.id_produto = a.id_produto
where b.ativo = 'S'
group by a.id_pedido
having sum(a.quantidade * a.preco_unitario) > (select avg(total)
                                               from (select sum(quantidade * preco_unitario) as total
                                                     from itens_pedido
                                                     group by id_pedido))
order by a.id_pedido;

-- 51 Listar os produtos que possuem valor total vendido representando mais que 10% do valor total de todas as vendas --
select a.id_produto, a.nome as nome_produto, sum(quantidade * preco_unitario) as valor_total_vendido
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome
having sum(quantidade * preco_unitario) > 0.1 * (select sum(quantidade*preco_unitario)
                                                 from itens_pedido);

-- 52 Listar para cada produto, o valor total de vendas e a porcentagem que esse valor representa em relação ao valor total de vendas --
select a.id_produto, a.nome as nome_produto, sum(b.quantidade * b.preco_unitario) as valor_total, 
       round((sum(b.quantidade * b.preco_unitario) * 100 / (select sum(quantidade*preco_unitario) from itens_pedido)),2) as porcentual_total
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome;

-- 53 Listar os produtos que aparecem somente em pedidos com mais de 2 produtos -- 
select a.id_produto, a.nome as nome_produto
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
where not exists (
    select 1
    from itens_pedido c
    where c.id_produto = a.id_produto
        and c.id_pedido in (select d.id_pedido
                            from itens_pedido d
                            group by d.id_pedido
                            having count(distinct d.id_produto) <= 2)
)
order by a.id_produto;

-- 54 Listar os produtos que são o unico item de pelo menos um pedido fechado --
select a.id_produto, a.nome as nome_produto
from PRODUTOS a
where exists (select c.id_pedido
              from ITENS_PEDIDO c
              inner join PEDIDOS d on d.id_pedido = c.id_pedido
              where c.id_produto = a.id_produto
                and d.status = 'FECHADO'
                and c.id_pedido in (select id_pedido
                                    from itens_pedido
                                    group by id_pedido
                                    having count(distinct id_produto) = 1)
              )
order by a.id_produto;

-- 55 Listar os produtos que são o unico item de pelo menos um pedido fechado, e listar esses pedidos --
select a.id_produto, a.nome as nome_produto, b.id_pedido
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
inner join PEDIDOS c on c.id_pedido = b.id_pedido
inner join (select id_pedido
            from ITENS_PEDIDO
            group by id_pedido
            having count(distinct id_produto) = 1) d on d.id_pedido = b.id_pedido
where c.status = 'FECHADO'
order by a.id_produto, b.id_pedido;

-- 56 Listar os pedidos com somente produtos ativos e cujo valor total seja maior que o maior valor total dos pedidos com pelo menos um produto inativo --
select a.id_pedido, sum(a.quantidade * a.preco_unitario) as valor_total_pedido
from ITENS_PEDIDO a
inner join PRODUTOS b on b.id_produto = a.id_produto
where a.id_pedido not in (
    select c.id_pedido
    from ITENS_PEDIDO c
    inner join PRODUTOS d on d.id_produto = c.id_produto
    where d.ativo = 'N')
group by a.id_pedido
having sum(a.quantidade * a.preco_unitario) > (select sum(a.quantidade * a.preco_unitario) as valor_total_pedido
                                              from ITENS_PEDIDO a
                                              inner join PRODUTOS b on b.id_produto = a.id_produto
                                              where b.ativo = 'N'
                                              group by a.id_pedido
                                              order by valor_total_pedido desc
                                              fetch first 1 row only)
order by a.id_pedido;

-- 57 Listar os produtos cujo total de unidades vendidas é maior que a soma dos dois produtos com menor total de unidades vendidas --
select a.id_produto, a.nome as nome_produto, sum(b.quantidade) as total_unidades_vendidas
from PRODUTOS a
inner join ITENS_PEDIDO b on b.id_produto = a.id_produto
group by a.id_produto, a.nome
having sum(b.quantidade) > (select sum(quantidade)
                            from itens_pedido
                            where id_produto in (select id_produto
                                                 from itens_pedido
                                                 group by id_produto
                                                 order by sum(quantidade)
                                                 fetch first 2 row only));
                            
-- 58 Listar os pedidos cujo os produtos aparecem em pelo menos 5 pedidos diferentes --
select a.id_pedido
from ITENS_PEDIDO a
where a.id_produto in (select id_produto
                       from ITENS_PEDIDO
                       group by id_produto
                       having count(distinct id_pedido) >= 5)
group by a.id_pedido
order by a.id_pedido;

-- 59 Listar os produtos que são o produto com menor quantidade dentro de um pedido --             
with 

totais_unidades as (
    select id_pedido, id_produto, sum(quantidade) as total_unidades
    from itens_pedido
    group by id_pedido, id_produto
),

maior_total_unidades as (
    select id_pedido, max(total_unidades) as maior_total_unidades
    from totais_unidades
    group by id_pedido
)

select a.id_pedido, a.id_produto, c.nome as nome_produto, a.total_unidades
from TOTAIS_UNIDADES a
inner join MAIOR_TOTAL_UNIDADES b on b.id_pedido = a.id_pedido
inner join PRODUTOS c on c.id_produto = a.id_produto
where a.total_unidades != b.maior_total_unidades
order by a.id_pedido;

-- 60 Liste os pedidos e produtos no qual os produtos são os com maior quantidade em TODOS os pedidos em que aparecem, excluindo pedidos com apenas 1 produto ou empates em quantidade de unidades --
select a.id_pedido, a.id_produto, b.nome as nome_produto, a.quantidade as total_unidades
from ITENS_PEDIDO a
inner join PRODUTOS b on b.id_produto = a.id_produto
where a.id_pedido in (select id_pedido
                      from ITENS_PEDIDO
                      group by id_pedido
                      having count(distinct id_produto) > 1)
    and not exists (
        select 1 
        from ITENS_PEDIDO c
        where c.id_produto = a.id_produto
            and exists (select d.quantidade
                        from ITENS_PEDIDO d
                        where d.id_pedido = c.id_pedido
                        and d.id_produto != c.id_produto
                        and d.quantidade >= c.quantidade)                       
    )
order by a.id_pedido;