
delimiter $$

create procedure sp_vagas_disponiveis(
    in p_data date,
    in p_periodo varchar(20)
)
begin
    select v.id_vaga, v.nr_vaga, v.vl_diurno, v.vl_pernoite
    from tb_vaga v
    where v.status <> 'manutencao'
    and not exists (
        select 1
        from tb_contrato_vaga cv
        where cv.fk_id_vaga = v.id_vaga
        and cv.periodo = p_periodo
        and cv.dt_inicio <= p_data
        and cv.dt_fim >= p_data
    )
    and not exists (
        select 1
        from tb_locacao l
        where l.fk_id_vaga = v.id_vaga
        and l.periodo = p_periodo
        and date(l.hr_entrada) <= p_data
        and (l.hr_saida is null or date(l.hr_saida) >= p_data)
    );
end$$


create procedure sp_gerar_mensalidades(
    in p_id_contrato int
)
begin
    declare v_inicio date;
    declare v_fim date;
    declare v_vencimento date;
    declare v_valor decimal(10,2);
    declare v_meses int;
    declare v_forma varchar(20);

    select dt_inicio, dt_fim, forma_pagamento
    into v_inicio, v_fim, v_forma
    from tb_contrato
    where id_contrato = p_id_contrato;

    select coalesce(sum(
        case
            when cv.periodo = 'diurno' then v.vl_diurno
            else v.vl_pernoite
        end
    ), 0)
    into v_valor
    from tb_contrato_vaga cv
    inner join tb_vaga v on cv.fk_id_vaga = v.id_vaga
    where cv.fk_id_contrato = p_id_contrato;

    set v_meses = timestampdiff(month, v_inicio, v_fim) + 1;

    if v_forma = 'avista' then

        insert into tb_mensalidade
        (fk_id_contrato, dt_vencimento, vl_mensalidade, dt_pagamento, status)
        values
        (p_id_contrato, v_inicio, v_valor * v_meses, curdate(), 'pago');

    else

        set v_vencimento = v_inicio;

        while v_vencimento <= v_fim do

            insert into tb_mensalidade
            (fk_id_contrato, dt_vencimento, vl_mensalidade, dt_pagamento, status)
            values
            (p_id_contrato, v_vencimento, v_valor, null, 'pendente');

            set v_vencimento = date_add(v_vencimento, interval 1 month);

        end while;

    end if;
end$$


create procedure sp_proxima_vaga(
    in p_entrada datetime,
    in p_saida datetime,
    in p_periodo varchar(20)
)
begin
    select v.id_vaga, v.nr_vaga
    from tb_vaga v
    where v.status <> 'manutencao'
    and not exists (
        select 1
        from tb_contrato_vaga cv
        where cv.fk_id_vaga = v.id_vaga
        and cv.periodo = p_periodo
        and cv.dt_inicio <= date(p_saida)
        and cv.dt_fim >= date(p_entrada)
    )
    and not exists (
        select 1
        from tb_locacao l
        where l.fk_id_vaga = v.id_vaga
        and l.periodo = p_periodo
        and l.hr_entrada < p_saida
        and (l.hr_saida is null or l.hr_saida > p_entrada)
    )
    order by v.nr_vaga
    limit 1;
end$$


create procedure sp_valores_mensais(
    in p_mes int,
    in p_ano int
)
begin
    select
        coalesce(sum(case when status = 'pago' then vl_mensalidade else 0 end), 0) as total_recebido,
        coalesce(sum(case when status = 'pendente' then vl_mensalidade else 0 end), 0) as total_a_receber
    from tb_mensalidade
    where month(dt_vencimento) = p_mes
    and year(dt_vencimento) = p_ano;
end$$


create procedure sp_inadimplentes()
begin
    drop temporary table if exists tb_inadimplentes;

    create temporary table tb_inadimplentes (
        id_cliente int,
        nm_cliente varchar(100),
        nm_cpf_cnpj varchar(18),
        nr_telefone varchar(20),
        nm_email varchar(100),
        nm_endereco varchar(200),
        nr_endereco int,
        dt_vencimento date,
        vl_mensalidade decimal(10,2)
    );

    insert into tb_inadimplentes
    select
        c.id_cliente,
        c.nm_cliente,
        c.nm_cpf_cnpj,
        c.nr_telefone,
        c.nm_email,
        c.nm_endereco,
        c.nr_endereco,
        m.dt_vencimento,
        m.vl_mensalidade
    from tb_cliente c
    inner join tb_contrato ct on c.id_cliente = ct.fk_id_cliente
    inner join tb_mensalidade m on ct.id_contrato = m.fk_id_contrato
    where m.status = 'pendente'
    and month(m.dt_vencimento) = month(date_sub(curdate(), interval 1 month))
    and year(m.dt_vencimento) = year(date_sub(curdate(), interval 1 month));

    select * from tb_inadimplentes;
end$$


create procedure sp_arquivar_contratos()
begin
    create temporary table tmp_contratos_finalizar as
    select
        c.id_contrato,
        c.fk_id_cliente,
        c.dt_inicio,
        c.dt_fim,
        c.qt_vagas,
        c.forma_pagamento,
        coalesce(m.valor_total, 0) as valor_total
    from tb_contrato c
    inner join (
        select fk_id_contrato, sum(vl_mensalidade) as valor_total
        from tb_mensalidade
        group by fk_id_contrato
    ) m on c.id_contrato = m.fk_id_contrato
    where c.dt_fim < curdate()
    and exists (
        select 1
        from tb_mensalidade x
        where x.fk_id_contrato = c.id_contrato
    )
    and not exists (
        select 1
        from tb_mensalidade x
        where x.fk_id_contrato = c.id_contrato
        and x.status <> 'pago'
    );

    insert into tb_contratos_finalizados
    (id_contrato, id_cliente, dt_inicio, dt_fim, qt_vagas, forma_pagamento, vl_total, dt_encerramento)
    select
        id_contrato,
        fk_id_cliente,
        dt_inicio,
        dt_fim,
        qt_vagas,
        forma_pagamento,
        valor_total,
        now()
    from tmp_contratos_finalizar;

    delete from tb_contrato_vaga
    where fk_id_contrato in (
        select id_contrato from tmp_contratos_finalizar
    );

    delete from tb_mensalidade
    where fk_id_contrato in (
        select id_contrato from tmp_contratos_finalizar
    );

    delete from tb_contrato
    where id_contrato in (
        select id_contrato from tmp_contratos_finalizar
    );

    drop temporary table tmp_contratos_finalizar;
end$$

delimiter ;

call sp_vagas_disponiveis('2026-12-20', 'diurno');
call sp_gerar_mensalidades(1);
call sp_proxima_vaga('2026-12-20 08:00:00', '2026-12-20 18:00:00', 'diurno');
call sp_valores_mensais(12, 2026);
call sp_inadimplentes();
call sp_arquivar_contratos();