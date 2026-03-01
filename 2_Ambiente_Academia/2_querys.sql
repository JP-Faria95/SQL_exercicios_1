-- 1 Listar todos os alunos que possuem matrícula ativa --
select id_aluno, nome 
from ALUNOS
where id_aluno in (
    select id_aluno
    from MATRICULAS
    where status = 'ATIVA'
);

-- 2 Listar os alunos que não possuem matricula cadastrada --
select id_aluno, nome
from ALUNOS
where id_aluno not in (
    select a.id_aluno
    from MATRICULAS a
    inner join ALUNOS b on b.id_aluno = a.id_aluno
)
order by id_aluno;

-- 3 Listar os instrutores que já aplicaram no minimo 1 treino --
select a.id_instrutor, a.nome
from INSTRUTORES a
where exists (
    select 1
    from TREINOS b
    where a.id_instrutor = b.id_instrutor
)
order by a.id_instrutor;

-- 4 Listar os instrutores que nunca aplicaram treinos --
select a.id_instrutor, a.nome
from INSTRUTORES a
where not exists (
    select 1
    from TREINOS b
    where a.id_instrutor = b.id_instrutor
)
order by a.id_instrutor;

-- 5 Listar os alunos que já registraram treinos para a modalidade musculação --
select id_aluno, nome as nome_aluno
from ALUNOS
where id_aluno in (
    select distinct a.id_aluno
    from ALUNOS a
    inner join TREINOS b on b.id_aluno = a.id_aluno
    inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
    where c.nome = 'Musculação'
)
order by id_aluno;

-- 6 Listar os alunos que nunca registraram treinos para a modalidade Crossfit --
select id_aluno, nome as nome_aluno
from ALUNOS
where id_aluno not in (
    select distinct a.id_aluno
    from TREINOS a
    inner join MODALIDADES b on b.id_modalidade = a.id_modalidade
    where b.nome = 'Crossfit'
)
order by id_aluno;

-- 7 Listar as modalidades que possuem ao menos 1 treino já registrado por algum aluno --
select id_modalidade, nome as nome_modalidade
from MODALIDADES 
where id_modalidade in (
    select id_modalidade
    from TREINOS 
    group by id_modalidade
    having count(*) > 1
)
order by id_modalidade;

select a.id_modalidade, a.nome as nome_modalidade
from MODALIDADES a
where exists (
    select 1
    from TREINOS b
    where b.id_modalidade = a.id_modalidade
    group by b.id_modalidade
    having count(*) > 1
);

-- 8 Listar as modalidades que nunca tiveram treinos registrados --
select a.id_modalidade, a.nome as nome_modalidade
from MODALIDADES a
where not exists (
    select 1
    from TREINOS b
    where b.id_modalidade = a.id_modalidade
    group by b.id_modalidade
    having count(*) > 1
);

-- 9 Listar os alunos com mais de 5 treinos registrados --
select id_aluno, nome as nome_aluno
from ALUNOS 
where id_aluno in (
    select id_aluno
    from TREINOS
    group by id_aluno
    having count(*) > 5
)
order by id_aluno;

select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists (
    select 1
    from TREINOS b
    where b.id_aluno = a.id_aluno
    group by b.id_aluno
    having count(*) > 5
)
order by a.id_aluno;

-- 10 Listar os alunos que fizeram mais treinos que a média geral de treinos por aluno --
select id_aluno, nome as nome_aluno
from ALUNOS
where id_aluno in (
    select id_aluno
    from TREINOS
    group by id_aluno
    having count(*) > (select avg(total_treinos)
                       from (select count(*) as total_treinos
                             from TREINOS
                             group by id_aluno))
)
order by id_aluno;

-- 11 Listar os instrutores que aplicaram treinos em todas as modalidades que são ativas e já tiveram ao menos um treino registrado --
select a.id_instrutor, a.nome as nome_instrutor
from INSTRUTORES a
where not exists (
    select 1
    from MODALIDADES b
    where b.ativa = 'S'
    and not exists (
        select 1
        from TREINOS c
        where c.id_modalidade = b.id_modalidade
        and c.id_instrutor = a.id_instrutor
    )
);

select a.id_instrutor, a.nome as nome_instrutor
from INSTRUTORES a
inner join TREINOS b on b.id_instrutor = a.id_instrutor
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where c.ativa = 'S'
group by a.id_instrutor, a.nome
having count(distinct b.id_modalidade) = (select count(distinct d.id_modalidade)
                                          from TREINOS d
                                          inner join MODALIDADES e on e.id_modalidade = d.id_modalidade
                                          where e.ativa = 'S');

-- 12 Listar os alunos que treinaram apenas em uma modalidade --
select a.id_aluno, a.nome as nome_aluno, c.nome as modalidade
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where a.id_aluno in (
    select id_aluno
    from TREINOS
    group by id_aluno
    having count(distinct id_modalidade) = 1
)
group by a.id_aluno,a.nome,c.nome
order by a.id_aluno;

-- 13 Listar os alunos que treinaram apenas uma modalidade mas em mais de 1 treino --
select a.id_aluno, a.nome as nome_aluno, b.id_modalidade, c.nome as nome_modalidade, count(b.id_treino) as total_treinos
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where exists (select 1
              from TREINOS d
              where d.id_aluno = a.id_aluno
              group by d.id_aluno
              having count(distinct d.id_modalidade) = 1 and count(d.id_treino) > 1)
group by a.id_aluno,a.nome,b.id_modalidade, c.nome
order by a.id_aluno;

-- 14 Listar os alunos que treinaram apenas uma modalidade e esta modalidade já foi aplicada por pelo menos 3 instrutores diferentes em qualquer treino de qualquer aluno --
select a.id_aluno, a.nome as nome_aluno, b.id_modalidade, c.nome as nome_modalidade
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where exists (select 1
              from TREINOS d
              where d.id_aluno = a.id_aluno
              group by d.id_aluno
              having count(distinct d.id_modalidade) = 1)
  and exists (select 1
              from TREINOS e
              where e.id_modalidade = b.id_modalidade
              group by e.id_modalidade
              having count(distinct e.id_instrutor) >= 3)
group by a.id_aluno,a.nome,b.id_modalidade,c.nome
order by a.id_aluno;

-- 15 Listar os alunos com matrícula ativa mas que nunca registraram treinos --
select a.id_aluno, a.nome as nome_aluno, b.id_matricula, b.data_inicio
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
left join TREINOS c on c.id_aluno = a.id_aluno
where c.id_aluno is null
and b.status = 'ATIVA'
order by a.id_aluno;

-- 16 Listar as modalidades cujo gasto calórico médio seja maior que o gasto calórico geral em todos os treinos --
select a.id_modalidade, a.nome as modalidade, sum(b.calorias) as gasto_calorico_total, round((sum(b.calorias)/count(*)),2) as media_gasto_calorico
from MODALIDADES a
inner join TREINOS b on b.id_modalidade = a.id_modalidade
group by a.id_modalidade, a.nome
having (sum(b.calorias)/count(*)) > (select sum(calorias)/count(*)
                                     from TREINOS)
order by media_gasto_calorico desc;

select a.id_modalidade, a.nome as modalidade, round(avg(b.calorias),2) as media_gasto_calorico
from MODALIDADES a
inner join TREINOS b on b.id_modalidade = a.id_modalidade
group by a.id_modalidade, a.nome
having avg(b.calorias) > (select avg(calorias) from TREINOS)
order by media_gasto_calorico desc;

-- 17 Listar a modalidade e respectivo treino que tiveram gasto calórico inferior à média geral de gasto calórico de todos os treinos --
select a.id_treino, a.id_modalidade, b.nome as modalidade, a.calorias as gasto_calorico
from TREINOS a
inner join MODALIDADES b on b.id_modalidade = a.id_modalidade
where a.calorias < (select avg(calorias) from treinos)
order by a.calorias, a.id_treino;

-- 18 Listar os alunos que já registraram treinos com qualquer instrutor de ID ímpar --
select a.id_aluno, a.id_modalidade, b.nome as modalidade, a.id_instrutor, c.nome as instrutor
from TREINOS a
inner join MODALIDADES b on b.id_modalidade = a.id_modalidade
inner join INSTRUTORES c on c.id_instrutor = a.id_instrutor
where exists (select 1
              from TREINOS d
              where d.id_aluno = a.id_aluno
              and mod(d.id_instrutor,2) != 0)
order by a.id_aluno,a.id_modalidade,a.id_instrutor;

-- 19 Listar alunos que foram cadastrados mas não estão com matriculas --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
left join MATRICULAS b on b.id_aluno = a.id_aluno
where b.id_aluno is null;

select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where not exists (
    select 1
    from MATRICULAS b
    inner join ALUNOS c on c.id_aluno = a.id_aluno
    where b.id_aluno = a.id_aluno
);

-- 20 Listar todos os planos que foram contratados pelos alunos --
select a.id_plano, a.nome_plano
from PLANOS a
where a.id_plano in (
    select b.id_plano
    from PLANOS b
    inner join MATRICULAS c on c.id_plano = b.id_plano
    group by b.id_plano
)
order by a.id_plano;

-- 21 Listar alunos que fizeram treinos em todas as modalidades ativas --
-- NÃO EXISTE MODALIDAED ATIVA NA QUAL O ALUNO NÃO TENHA REGISTRADO TREINOS --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where not exists (
    select 1
    from MODALIDADES b
    where b.ativa = 'S'
    and not exists (
        select 1
        from TREINOS c
        where c.id_aluno = a.id_aluno
        and c.id_modalidade = b.id_modalidade
    )
);


-- 22 Listar alunos no qual todas as modalidades treinadas por ele são somente modalidades ativas --
-- NÃO HÁ MODALIDADES INATIVAS NAS QUAIS O ALUNO TENHA REGISTRADO TREINO -- 
select a.id_aluno, a.nome as nome_aluno
FROM ALUNOS a
where not exists (
    select 1
    from MODALIDADES b
    where b.ativa = 'N'
    and exists (select 1
                from TREINOS c
                where c.id_aluno = a.id_aluno
                and c.id_modalidade = b.id_modalidade)
)
order by a.id_aluno;

-- 23 Planos que possuem pelo menos uma matrícula ativa e nenhum pagamento pendente --
-- NÃO EXISTEM PAGAMENTOS PENDENTES EM MATRICULAS ATIVAS PARA OS PLANOS -- 
select a.id_plano, a.nome_plano
from PLANOS a
where exists (
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'ATIVA')
and not exists (
    select 1
    from PAGAMENTOS c
    inner join MATRICULAS d on d.id_matricula = c.id_matricula
    where d.id_plano = a.id_plano 
    and c.status = 'PENDENTE'
);

-- 24 Alunos que registraram mais de 1 treino no mesmo dia --
select a.id_aluno, a.nome as nome_aluno, trunc(b.data_treino) as data_treino, count(*) as total_treinos
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
group by a.id_aluno, a.nome,trunc(b.data_treino)
having count(*) > 1
order by a.id_aluno;

-- 25 Listar alunos que tem matricula ativa mas nunca registraram treinos --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists (
    select 1
    from MATRICULAS b
    where b.id_aluno = a.id_aluno
    and b.status = 'ATIVA')
and not exists (
    select 1
    from TREINOS c
    where c.id_aluno = a.id_aluno
    group by c.id_aluno
    having count(*) > 0);
    
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists (
    select 1
    from MATRICULAS b
    where b.id_aluno = a.id_aluno
    and b.status = 'ATIVA'
    and not exists (
        select 1
        from TREINOS c
        where c.id_aluno = a.id_aluno
        group by c.id_aluno
        having count(*) > 0));

-- 26 Listar os planos no qual todas as matrículas realizadas já fizeram ao menos um pagamento --
-- NÃO EXISTEM MATRICULAS REALIZAS QUE NÃO REGISTRARAM UM PAGAMENTO PARA O PLANO --
select a.id_plano, a.nome_plano
from PLANOS a
where not exists (
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and not exists (
        select 1
        from PAGAMENTOS c
        where c.id_matricula = b.id_matricula
    )
)
order by a.id_plano;

-- 27 Listar as modalidades ativas que nunca tiveram treinos registrados por alunos com matriculas ativas --
-- NÃO EXISTEM ALUNOS COM MATRICULAS ATIVAS QUE REGISTRARAM TREINOS PARA A MODALIDADE -- 
select a.id_modalidade, a.nome as modalidade
from MODALIDADES a
where a.ativa = 'S'
and not exists (
    select 1
    from TREINOS b
    where b.id_modalidade = a.id_modalidade
    and exists (
        select 1
        from ALUNOS c
        inner join MATRICULAS d on d.id_aluno = c.id_aluno
        where c.id_aluno = b.id_aluno
        and d.status = 'ATIVA'
    )
);

-- 28 Listar os planos que possuem pelo menos uma matrícula com status 'Encerrada' e nenhuma com status 'Inativa'
-- Não existem matriculas inativas para o plano, mas existem matriculas encerradas --
select a.id_plano, a.nome_plano
from PLANOS a
where not exists (
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'INATIVA'
)
and exists (
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'ENCERRADA')
order by a.id_plano;

select a.id_plano, a.nome_plano
from PLANOS a
inner join MATRICULAS b on b.id_plano = a.id_plano
group by a.id_plano, a.nome_plano
having sum(case when b.status = 'INATIVA' then 1 else 0 end) = 0
and sum(case when b.status = 'ENCERRADA' then 1 else 0 end) >= 1
order by a.id_plano;

-- 29 Instrutores que nunca orientaram treinos para alunos com matriculas que não Ativas -- 
-- Não existem matriculas inativas ou encerradas em que o instrutor tenha orientado algum treino --
select a.id_instrutor, a.nome as nome_instrutor
from INSTRUTORES a
where not exists (
    select 1
    from MATRICULAS b
    where (b.status = 'INATIVA'
    or b.status = 'ENCERRADA')
    and exists (
        select 1
        from TREINOS c
        inner join ALUNOS d on d.id_aluno = c.id_aluno
        where c.id_instrutor = a.id_instrutor
        and d.id_aluno = b.id_aluno)
)
order by a.id_instrutor;

select a.id_instrutor, a.nome as nome_instrutor
from INSTRUTORES a
inner join TREINOS b on b.id_instrutor = a.id_instrutor
inner join ALUNOS c on c.id_aluno = b.id_aluno
inner join MATRICULAS d on d.id_aluno = c.id_aluno
group by a.id_instrutor, a.nome
having sum(case when d.status = 'INATIVA' then 1 else 0 end) = 0
and sum(case when d.status = 'ENCERRADA' then 1 else 0 end) = 0
order by a.id_instrutor;

-- 30 Alunos que tem treinos em pelo menos 1 modalidade ativa e 1 inativa --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists(
    select 1
    from TREINOS b
    inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
    where c.ativa = 'S'
    and b.id_aluno = a.id_aluno)
and exists (
    select 1
    from TREINOS b
    inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
    where c.ativa = 'N'
    and b.id_aluno = a.id_aluno)
order by a.id_aluno;

select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
group by a.id_aluno, a.nome
having sum(case when c.ativa = 'S' then 1 else 0 end) > 0
and sum(case when c.ativa = 'N' then 1 else 0 end) > 0
order by a.id_aluno;

-- 31 Listar os alunos com matricula ativa, com pelo menos um pagamento e nenhum pagamento com valor zero --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
where b.status = 'ATIVA'
and exists(
    select 1
    from PAGAMENTOS c
    where c.id_matricula = b.id_matricula
    and not exists (
        select 1
        from PAGAMENTOS d
        where d.id_matricula = b.id_matricula
        and d.valor = 0));
    
-- 32 Listar os planos que possuem alguma matricula com status ATIVA e nenhum pagamento registrado para essas matriculas --
select a.id_plano, a.nome_plano
from PLANOS a
where exists(
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'ATIVA')
and not exists(
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'ATIVA'
    and exists(
        select 1
        from PAGAMENTOS c
        where c.id_matricula = b.id_matricula))
order by a.id_plano;

-- 33 Listar as modalidades ativas sem treinos registrados por alunos com matriculas ativas -- 
select a.id_modalidade, a.nome as nome_modalidade
from MODALIDADES a
where a.ativa = 'S'
and not exists(
    select 1
    from TREINOS b
    inner join ALUNOS c on c.id_aluno = b.id_aluno
    inner join MATRICULAS d on d.id_aluno = c.id_aluno
    where b.id_modalidade = a.id_modalidade
    and d.status = 'ATIVA'
);

-- 34 Listar alunos com mais de 1 treino porém sempre com o mesmo instrutor --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists(
    select 1
    from TREINOS b
    where b.id_aluno = a.id_aluno
    group by b.id_aluno
    having count(*) > 1
    and count(distinct b.id_instrutor) = 1);

-- 35 Listar os alunos que possuem: matrícula ativa, pagamentos e treinos que não em modalidades inativas --
select a.id_aluno, a.nome as nome_aluno
from ALUNOS a
where exists(
    select 1
    from MATRICULAS b
    inner join PAGAMENTOS c on c.id_matricula = b.id_matricula
    inner join TREINOS d on d.id_aluno = a.id_aluno
    where b.id_aluno = a.id_aluno
    and b.status = 'ATIVA'
    and not exists(
        select 1
        from TREINOS d
        inner join MODALIDADES e on e.id_modalidade = d.id_modalidade
        where d.id_aluno = a.id_aluno
        and e.ativa = 'N')
)
order by a.id_aluno;

-- 36 Listar os alunos com matricula ativa em um plano que somente ele está matriculado --
select a.id_aluno, a.nome as nome_aluno, b.id_matricula, b.id_plano, c.nome_plano
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
inner join PLANOS c on c.id_plano = b.id_plano
where exists(
    select 1
    from MATRICULAS d
    where d.id_aluno = a.id_aluno
    and d.status = 'ATIVA'
    and not exists(
        select 1
        from MATRICULAS e
        where e.id_plano = d.id_plano
        and e.id_aluno != a.id_aluno))
order by a.id_aluno;

-- 37 Listar os planos no qual todas as matriculas são ativas e havendo 2 ou mais pagamentos para esse plano, que não diferem entre si --
select a.id_plano, a.nome_plano
from PLANOS a
where exists(
    select 1
    from MATRICULAS b
    inner join PAGAMENTOS c on c.id_matricula = b.id_matricula
    where b.id_plano = a.id_plano
    and b.status = 'ATIVA'
    and not exists(
        select 1
        from MATRICULAS d
        where d.id_plano = a.id_plano
        and d.status = 'INATIVA'
    )
    group by b.id_plano
    having count(b.id_plano) > 1
)
and not exists(
    select 1
    from PAGAMENTOS e
    inner join MATRICULAS f on f.id_matricula = e.id_matricula
    where f.id_plano = a.id_plano
    and exists(
        select 1
        from PAGAMENTOS g
        inner join MATRICULAS h on h.id_matricula = g.id_matricula
        where h.id_plano = f.id_plano
        and g.valor != e.valor))
order by a.id_plano;

-- 38 Listar alunos e treinos que registraram treinos somente para uma modalidade em mais de um treino --
select a.id_aluno, a.nome as nome_aluno, b.id_treino, b.id_modalidade, c.nome as modalidade
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where exists(
    select 1
    from TREINOS d
    where d.id_aluno = a.id_aluno
    and d.id_modalidade = b.id_modalidade
    and not exists(
        select 1
        from TREINOS e
        where e.id_aluno = a.id_aluno
        and e.id_modalidade != d.id_modalidade
    )
    group by d.id_aluno
    having count(distinct d.id_modalidade) = 1
    and count(*) > 1
)
order by a.id_aluno, b.id_treino;

-- 39 Listar os instrutores que ministraram treinos sempre na mesma modalidade -- 
select a.id_instrutor, a.nome as nome_instrutor, b.id_modalidade
from INSTRUTORES a
inner join TREINOS b on b.id_instrutor = a.id_instrutor
where not exists(
    select 1
    from TREINOS c
    where c.id_instrutor = a.id_instrutor
    and c.id_modalidade != b.id_modalidade
)
group by a.id_instrutor, a.nome, b.id_modalidade
order by a.id_instrutor;

-- 40 Listar os planos em que todas as matriculas são ativas e todos os matriculados já realizaram treinos --
select a.id_plano, a.nome_plano
from PLANOS a
where not exists(
    select 1
    from MATRICULAS b
    where b.id_plano = a.id_plano
    and b.status = 'INATIVA'
)
and not exists(
    select 1
    from MATRICULAS c
    inner join ALUNOS d on d.id_aluno = c.id_aluno
    left join TREINOS e on e.id_aluno = d.id_aluno
    where c.id_plano = a.id_plano
    and e.id_aluno is null
)
order by a.id_plano;

-- 41 Listar as modalidades que sempre foram ministradas pelo mesmo instrutor -- 
select a.id_modalidade, a.nome as modalidade
from MODALIDADES a
where exists(
    select 1
    from TREINOS b
    where b.id_modalidade = a.id_modalidade
    and not exists(
        select 1
        from TREINOS c
        where c.id_modalidade = a.id_modalidade
        and c.id_instrutor != b.id_instrutor
    ));
    
-- 42 Listar os instrutores na qual pelo menos uma das modalidades que ele ofereceu foram ministradas apenas por ele --
select a.id_instrutor, a.nome as nome_instrutor, b.id_modalidade, c.nome as modalidade
from INSTRUTORES a
inner join TREINOS b on b.id_instrutor = a.id_instrutor
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where exists(
    select 1
    from TREINOS d
    where d.id_instrutor = a.id_instrutor
    and d.id_modalidade = b.id_modalidade
    and not exists(
        select 1
        from TREINOS e
        where e.id_instrutor != d.id_instrutor
        and e.id_modalidade = d.id_modalidade))
group by a.id_instrutor, a.nome, b.id_modalidade, c.nome
order by a.id_instrutor;
        
-- 43 Listar os alunos e o valor do pagamento no qual o valor é unico dentre os pagamentos de outros alunos no mesmo plano --
select a.id_aluno, a.nome as nome_aluno, c.valor as valor_pagamento
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
inner join PAGAMENTOS c on c.id_matricula = b.id_matricula
where not exists(
    select 1
    from PAGAMENTOS d
    inner join MATRICULAS e on e.id_matricula = d.id_matricula
    where e.id_plano = b.id_plano
    and e.id_aluno != b.id_aluno
    and d.valor = c.valor)
order by a.id_aluno;
    
-- 44 Listar alunos que sempre pagaram o mesmo valor para a mesma matricula ao longo do tempo com pelo menos 2 pagamentos registrados --
-- NÃO EXISTE UMA MESMA MATRICULA DO ALUNO QUE TENHA VALORES DE PAGAMENTOS DIFERENTES --
select a.id_aluno, a.nome as nome_aluno, c.valor as valor_pago
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
inner join PAGAMENTOS c on c.id_matricula = b.id_matricula
where not exists(
    select 1
    from MATRICULAS d
    where d.id_aluno = a.id_aluno
    and exists(
        select 1
        from PAGAMENTOS e
        where e.id_matricula = d.id_matricula
        and exists(
            select 1
            from PAGAMENTOS f
            where f.id_matricula = e.id_matricula
            and f.valor != e.valor)))
and exists(
    select 1
    from PAGAMENTOS g
    where g.id_matricula = b.id_matricula
    group by g.id_matricula
    having count(*) > 1
)
group by a.id_aluno,a.nome,c.valor;

-- 45 Listar os alunos que são os unicos a registrarem treinos de uma modalidade em relação a outros alunos do mesmo plano --
-- NÃO EXISTE A MESMA MODALIDADE PARA TREINOS DE OUTROS ALUNOS NO MESMO PLANO --              
select a.id_aluno, a.nome as nome_aluno, b.id_modalidade, c.nome as modalidade, e.id_plano
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
inner join MATRICULAS d on d.id_aluno = a.id_aluno
inner join PLANOS e on e.id_plano = d.id_plano
where not exists(
    select 1
    from MATRICULAS e
    inner join TREINOS f on f.id_aluno = e.id_aluno
    where f.id_aluno != a.id_aluno
    and f.id_modalidade = b.id_modalidade
    and e.id_plano = e.id_plano)
order by a.id_aluno,b.id_modalidade,e.id_plano;

-- 46 Listar os alunos com matricula ativa que treinaram na última semana --
select a.id_aluno, a.nome as nome_aluno, b.id_treino, b.id_modalidade, c.nome as modalidade, b.data_treino
from ALUNOS a
inner join TREINOS b on b.id_aluno = a.id_aluno
inner join MODALIDADES c on c.id_modalidade = b.id_modalidade
where exists(
    select 1
    from MATRICULAS d
    where d.id_aluno = a.id_aluno
    and d.status = 'ATIVA'
    and exists(
        select 1
        from TREINOS e
        where e.id_aluno = b.id_aluno
        and e.id_treino = b.id_treino
        and trunc(e.data_treino) >= trunc(sysdate) - 7))
order by a.id_aluno,b.id_treino;
    
-- 47 Listar os alunos cujo valor total de pagamentos é único entre todos os totais de pagamentos dos outros alunos --
select a.id_aluno, a.nome as nome_aluno, sum(c.valor) as valor_pagamentos
from ALUNOS a
inner join MATRICULAS b on b.id_aluno = a.id_aluno
inner join PAGAMENTOS c on c.id_matricula = b.id_matricula
group by a.id_aluno, a.nome
having not exists(
    select 1
    from MATRICULAS d
    inner join PAGAMENTOS e on e.id_matricula = d.id_matricula
    where d.id_aluno != a.id_aluno
    group by d.id_aluno
    having sum(e.valor) = sum(c.valor)
)
order by a.id_aluno;

-- 48 Listar os planos cujo o número de treinos de cada aluno é igual entre eles, desde que o aluno já tenha realizado no mínimo 1 treino e que haja ao menos dois alunos -- 
-- PARA UM MESMO PLANO, NÃO EXISTEM ALUNOS DIFERENTES COM QUANTIDADES DIFERENTES DE TREINOS --
select a.id_plano, a.nome_plano
from PLANOS a
where exists(
    select 1
    from TREINOS b
    inner join MATRICULAS c on c.id_aluno = b.id_aluno
    where c.id_plano = a.id_plano
    group by b.id_aluno
    having count(b.id_aluno) > 1
)
and not exists(
    select 1
    from (
        select d.id_aluno, count(d.id_aluno) as total_treinos
        from TREINOS d
        inner join MATRICULAS e on e.id_aluno = d.id_aluno
        where e.id_plano = a.id_plano
        group by d.id_aluno) aluno1
    inner join (
        select f.id_aluno, count(f.id_aluno) as total_treinos
        from TREINOS f
        inner join MATRICULAS g on g.id_aluno = f.id_aluno
        where g.id_plano = a.id_plano
        group by f.id_aluno) aluno2
    on aluno1.id_aluno != aluno2.id_aluno
    and aluno1.total_treinos != aluno2.total_treinos);
    
-- 49 Listar os planos que possuem ao menos 5 alunos com quantidade total de treinos diferente e únicos entre si --
select sub2.id_plano, sub2.total_treinos
from (select sub.id_plano, sub.total_treinos, count(*) as alunos_com_total
      from (select a.id_plano, a.nome_plano, b.id_aluno, count(c.id_treino) as total_treinos
            from PLANOS a
            inner join MATRICULAS b on b.id_plano = a.id_plano
            inner join TREINOS c on c.id_aluno = b.id_aluno
            group by a.id_plano, a.nome_plano, b.id_aluno
            order by a.id_plano,count(c.id_treino)) sub
      group by sub.id_plano, sub.total_treinos
      having count(*) = 1
      order by sub.id_plano, sub.total_treinos) sub2
where exists(
    select 1
    from (select sub4.id_plano
          from (select sub3.id_plano, sub3.total_treinos, count(*) as alunos_com_total
                from (select d.id_plano, d.nome_plano, f.id_aluno, count(f.id_treino) as total_treinos
                      from PLANOS d
                      inner join MATRICULAS e on e.id_plano = d.id_plano
                      inner join TREINOS f on f.id_aluno = e.id_aluno
                      group by d.id_plano, d.nome_plano, f.id_aluno
                      order by d.id_plano,count(f.id_treino)) sub3
                group by sub3.id_plano, sub3.total_treinos
                having count(*) = 1
                order by sub3.id_plano, sub3.total_treinos) sub4
    where sub4.id_plano = sub2.id_plano
    group by sub4.id_plano
    having count(sub4.id_plano) >= 5));

-- 50 Listar os planos onde cada aluno tenha registrado a mesma quantidade de treinos para cada modalidade treinada --
select a.id_plano,a.nome_plano
from PLANOS a
where not exists(
    select 1
    from (select sub.id_plano, sub.id_aluno, max(sub.total_treinos_modalidade) as max_treinos_modalidade, min(sub.total_treinos_modalidade) as min_treinos_modalidade
          from (select b.id_plano, d.id_aluno, d.id_modalidade, count(d.id_modalidade) as total_treinos_modalidade
                from PLANOS b
                inner join MATRICULAS c on c.id_plano = b.id_plano
                inner join TREINOS d on d.id_aluno = c.id_aluno
                group by b.id_plano, d.id_aluno, d.id_modalidade) sub
          group by sub.id_plano, sub.id_aluno
          order by sub.id_plano, sub.id_aluno) sub2
    where sub2.id_plano = a.id_plano
    and sub2.max_treinos_modalidade != sub2.min_treinos_modalidade);