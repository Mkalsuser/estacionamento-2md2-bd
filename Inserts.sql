
use estacionamento;

insert into tb_cliente (nm_cliente, nm_cpf_cnpj, nr_telefone, nm_email, nm_endereco, nr_endereco, tipo_cliente) values
('joao silva', '12345678901', '13987654321', 'joao@email.com', 'rua a', 100, 'regular'),
('maria santos', '23456789012', '13987654322', 'maria@email.com', 'rua b', 200, 'regular'),
('empresa alfa', '12345678000199', '13987654323', 'contato@alfa.com', 'avenida c', 300, 'juridico'),
('pedro oliveira', '34567890123', '13987654324', 'pedro@email.com', 'rua d', 400, 'avulso'),
('ana costa', '45678901234', '13987654325', 'ana@email.com', 'rua e', 500, 'avulso');

insert into tb_convenio (nm_empresa, nr_desconto) values
('empresa beta', 10.00),
('empresa gama', 15.00);

insert into tb_evento (nm_evento, dt_inicio, dt_fim, qt_vagas, vl_total) values
('show de musica', '2026-12-10', '2026-12-10', 20, 500.00),
('feira de tecnologia', '2026-12-15', '2026-12-17', 30, 900.00);

insert into tb_vaga (nr_vaga, vl_diurno, vl_pernoite, status) values
(1, 20.00, 30.00, 'disponivel'),
(2, 20.00, 30.00, 'disponivel'),
(3, 25.00, 35.00, 'disponivel'),
(4, 25.00, 35.00, 'disponivel'),
(5, 30.00, 40.00, 'disponivel'),
(6, 30.00, 40.00, 'disponivel'),
(7, 35.00, 45.00, 'disponivel'),
(8, 35.00, 45.00, 'disponivel');

insert into tb_contrato (fk_id_cliente, dt_inicio, dt_fim, qt_vagas, forma_pagamento, tipo_contrato) values
(1, '2026-12-01', '2027-05-31', 1, 'parcelado', 'regular'),
(2, '2026-12-01', '2027-05-31', 1, 'avista', 'regular'),
(3, '2026-12-01', '2027-11-30', 2, 'parcelado', 'juridico');

insert into tb_contrato_vaga (fk_id_contrato, fk_id_vaga, dt_inicio, dt_fim, periodo) values
(1, 1, '2026-12-01', '2027-05-31', 'diurno'),
(2, 2, '2026-12-01', '2027-05-31', 'pernoite'),
(3, 3, '2026-12-01', '2027-11-30', 'diurno'),
(3, 4, '2026-12-01', '2027-11-30', 'pernoite');

insert into tb_cliente_convenio (fk_id_cliente, fk_id_convenio, dt_cadastro) values
(4, 1, '2026-12-01'),
(5, 2, '2026-12-01');

insert into tb_mensalidade (fk_id_contrato, dt_vencimento, vl_mensalidade, dt_pagamento, status) values
(1, '2026-12-10', 600.00, null, 'pendente'),
(1, '2027-01-10', 600.00, null, 'pendente'),
(2, '2026-12-10', 900.00, '2026-12-05', 'pago'),
(3, '2026-12-10', 1500.00, null, 'pendente');

insert into tb_locacao (fk_id_cliente, fk_id_vaga, fk_id_evento, hr_entrada, hr_saida, periodo, vl_desconto) values
(4, 5, null, '2026-12-05 08:00:00', '2026-12-05 18:00:00', 'diurno', 0.00),
(5, 6, null, '2026-12-05 19:00:00', '2026-12-06 07:00:00', 'pernoite', 15.00),
(4, 7, 1, '2026-12-10 08:00:00', '2026-12-10 20:00:00', 'diurno', 10.00);

insert into tb_historico_precos (fk_id_vaga, dt_alteracao, nr_preco_antigo, nr_preco_novo, nm_usuario) values
(1, '2026-12-01 10:00:00', 18.00, 20.00, 'root'),
(2, '2026-12-02 11:00:00', 25.00, 30.00, 'root');

insert into tb_contratos_finalizados (id_contrato, id_cliente, dt_inicio, dt_fim, qt_vagas, forma_pagamento, vl_total, dt_encerramento) values
(10, 1, '2026-01-01', '2026-06-30', 1, 'avista', 1200.00, '2026-07-01 10:00:00');

select * from tb_cliente;
select * from tb_vaga;
select * from tb_contrato;
select * from tb_mensalidade;
