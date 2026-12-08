delimiter $$

create trigger tr_historico_precos
after update on tb_vaga
for each row
begin
    if old.vl_diurno <> new.vl_diurno then
        insert into tb_historico_precos
        (fk_id_vaga, dt_alteracao, nr_preco_antigo, nr_preco_novo, nm_usuario)
        values
        (old.id_vaga, now(), old.vl_diurno, new.vl_diurno, current_user());
    end if;

    if old.vl_pernoite <> new.vl_pernoite then
        insert into tb_historico_precos
        (fk_id_vaga, dt_alteracao, nr_preco_antigo, nr_preco_novo, nm_usuario)
        values
        (old.id_vaga, now(), old.vl_pernoite, new.vl_pernoite, current_user());
    end if;
end$$

delimiter ;