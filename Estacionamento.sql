
create database estacionamento;
use estacionamento;

create table tb_cliente (
    id_cliente int auto_increment primary key,
    nm_cliente varchar(100) not null,
    nm_cpf_cnpj varchar(18) not null unique,
    nr_telefone varchar(20),
    nm_email varchar(100),
    nm_endereco varchar(200),
    nr_endereco int,
    tipo_cliente enum('regular', 'juridico', 'avulso') not null
);

create table tb_convenio (
    id_convenio int auto_increment primary key,
    nm_empresa varchar(100) not null,
    nr_desconto decimal(5,2) not null
);

create table tb_evento (
    id_evento int auto_increment primary key,
    nm_evento varchar(100) not null,
    dt_inicio date not null,
    dt_fim date not null,
    qt_vagas int not null,
    vl_total decimal(10,2) not null
);

create table tb_vaga (
    id_vaga int auto_increment primary key,
    nr_vaga int not null unique,
    vl_diurno decimal(10,2) not null,
    vl_pernoite decimal(10,2) not null,
    status enum('disponivel', 'ocupada', 'manutencao') not null
);

create table tb_contrato (
    id_contrato int auto_increment primary key,
    fk_id_cliente int not null,
    dt_inicio date not null,
    dt_fim date not null,
    qt_vagas int not null,
    forma_pagamento enum('avista', 'parcelado') not null,
    tipo_contrato enum('regular', 'juridico', 'temporario') not null,
    foreign key (fk_id_cliente) references tb_cliente(id_cliente)
);

create table tb_contrato_vaga (
    id_contrato_vaga int auto_increment primary key,
    fk_id_contrato int not null,
    fk_id_vaga int not null,
    dt_inicio date not null,
    dt_fim date not null,
    periodo enum('diurno', 'pernoite') not null,
    foreign key (fk_id_contrato) references tb_contrato(id_contrato),
    foreign key (fk_id_vaga) references tb_vaga(id_vaga)
);

create table tb_cliente_convenio (
    id_cliente_convenio int auto_increment primary key,
    fk_id_cliente int not null,
    fk_id_convenio int not null,
    dt_cadastro date not null,
    foreign key (fk_id_cliente) references tb_cliente(id_cliente),
    foreign key (fk_id_convenio) references tb_convenio(id_convenio)
);

create table tb_mensalidade (
    id_mensalidade int auto_increment primary key,
    fk_id_contrato int not null,
    dt_vencimento date not null,
    vl_mensalidade decimal(10,2) not null,
    dt_pagamento date,
    status enum('pendente', 'pago') not null,
    foreign key (fk_id_contrato) references tb_contrato(id_contrato),
    unique (fk_id_contrato, dt_vencimento)
);

create table tb_locacao (
    id_locacao int auto_increment primary key,
    fk_id_cliente int not null,
    fk_id_vaga int not null,
    fk_id_evento int,
    hr_entrada datetime not null,
    hr_saida datetime,
    periodo enum('diurno', 'pernoite') not null,
    vl_desconto decimal(5,2) default 0,
    foreign key (fk_id_cliente) references tb_cliente(id_cliente),
    foreign key (fk_id_vaga) references tb_vaga(id_vaga),
    foreign key (fk_id_evento) references tb_evento(id_evento)
);

create table tb_historico_precos (
    id_historico int auto_increment primary key,
    fk_id_vaga int not null,
    dt_alteracao datetime not null,
    nr_preco_antigo decimal(10,2) not null,
    nr_preco_novo decimal(10,2) not null,
    nm_usuario varchar(100) not null,
    foreign key (fk_id_vaga) references tb_vaga(id_vaga)
);

create table tb_contratos_finalizados (
    id_contrato_finalizado int auto_increment primary key,
    id_contrato int not null,
    id_cliente int not null,
    dt_inicio date not null,
    dt_fim date not null,
    qt_vagas int not null,
    forma_pagamento enum('avista', 'parcelado') not null,
    vl_total decimal(10,2) not null,
    dt_encerramento datetime not null
);
