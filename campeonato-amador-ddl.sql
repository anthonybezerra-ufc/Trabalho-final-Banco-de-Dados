BEGIN;

CREATE TABLE TREINADOR (
    cpf_treinador CHAR(11) NOT NULL,
    nome VARCHAR(45) NOT NULL,
    data_nascimento DATE NOT NULL,
    nacionalidade VARCHAR(30) NOT NULL,
	CONSTRAINT pk_treinador
    	PRIMARY KEY (cpf_treinador)
);

CREATE TABLE CLUBE (
    cnpj_clube CHAR(14) NOT NULL,
    nome VARCHAR(45) NOT NULL,
    data_fundacao DATE NOT NULL,
    localizacao VARCHAR(40) NOT NULL,
    cpf_treinador_fk CHAR(11),
	CONSTRAINT pk_clube
    	PRIMARY KEY (cnpj_clube),
    CONSTRAINT fk_treinador_clube 
		FOREIGN KEY (cpf_treinador_fk) 
        REFERENCES TREINADOR (cpf_treinador)
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE TABLE POSICAO (
    id_posicao INT NOT NULL,
    nome VARCHAR(20) NOT NULL,
	CONSTRAINT pk_posicao
		PRIMARY KEY(id_posicao)
);

CREATE TABLE JOGADOR (
    cpf_jogador CHAR(11) NOT NULL,
    nome VARCHAR(45) NOT NULL,
    data_nascimento DATE NOT NULL,
    nacionalidade VARCHAR(30) NOT NULL,
    id_posicao_fk INT NOT NULL,
    cnpj_clube_fk CHAR(14) NOT NULL,
    CONSTRAINT pk_jogador 
		PRIMARY KEY (cpf_jogador),
    CONSTRAINT fk_jogador_posicao 
		FOREIGN KEY (id_posicao_fk) 
		REFERENCES POSICAO(id_posicao),
    CONSTRAINT fk_jogador_clube 
		FOREIGN KEY (cnpj_clube_fk) 
		REFERENCES CLUBE(cnpj_clube)
);

CREATE TABLE ARBITRO (
    cpf_arbitro CHAR(11) NOT NULL,
    nome VARCHAR(45) NOT NULL,
    data_registro DATE NOT NULL,
	CONSTRAINT pk_arbitro
    	PRIMARY KEY (cpf_arbitro)
);

CREATE TABLE ESTADIO (
    id_estadio INT NOT NULL,
    nome VARCHAR(45) NOT NULL,
    endereco VARCHAR(45) NOT NULL,
    capacidade INT NOT NULL,
	CONSTRAINT chk_capacidade_estadio
		CHECK (capacidade > 0),
	CONSTRAINT pk_estadio
    	PRIMARY KEY (id_estadio)
);

CREATE TABLE PARTIDA (
    id_partida INT NOT NULL,
    data_hora TIMESTAMP NOT NULL,
    cnpj_clube_mandante_fk CHAR(14) NOT NULL,
    cnpj_clube_visitante_fk CHAR(14) NOT NULL,
    id_estadio_fk INT NOT NULL,
    cpf_arbitro_fk CHAR(11) NOT NULL,
    gols_mandante INT DEFAULT 0,
    gols_visitante INT DEFAULT 0,
	CONSTRAINT chk_gols_mandante
	    CHECK (gols_mandante >= 0),
	CONSTRAINT chk_gols_visitante
	    CHECK (gols_visitante >= 0),
	CONSTRAINT chk_clubes_diferentes
		CHECK (
			cnpj_clube_mandante_fk <> cnpj_clube_visitante_fk
		),
	CONSTRAINT pk_partida
		PRIMARY KEY(id_partida),
	CONSTRAINT fk_partida_clube_mandante
    	FOREIGN KEY (cnpj_clube_mandante_fk) 
		REFERENCES CLUBE(cnpj_clube),
	CONSTRAINT fk_partida_clube_visitante
    	FOREIGN KEY (cnpj_clube_visitante_fk) 
		REFERENCES CLUBE(cnpj_clube),
	CONSTRAINT fk_partida_estadio
    	FOREIGN KEY (id_estadio_fk)	
		REFERENCES ESTADIO(id_estadio),
	CONSTRAINT fk_partida_arbitro
    	FOREIGN KEY (cpf_arbitro_fk) 
		REFERENCES ARBITRO(cpf_arbitro)
);

CREATE TABLE CAMPEONATO(
    id_campeonato INT NOT NULL,
    nome VARCHAR(25) NOT NULL,
    edicao INT NOT NULL,
    formato VARCHAR(35) NOT NULL,
	CONSTRAINT chk_edicao_valida
		CHECK (edicao > 0),
	CONSTRAINT pk_campeonato
		PRIMARY KEY(id_campeonato)
);

CREATE TABLE CLUBE_CAMPEONATO(
    cnpj_clube_fk CHAR(14) NOT NULL,
    id_campeonato_fk INT NOT NULL,
	CONSTRAINT pk_clube_campeonato
    	PRIMARY KEY (cnpj_clube_fk, id_campeonato_fk),
	CONSTRAINT fk_clube_campeonato_clube
    	FOREIGN KEY (cnpj_clube_fk)
		REFERENCES CLUBE(cnpj_clube),
	CONSTRAINT fk_clube_campeonato_campeonato
    	FOREIGN KEY (id_campeonato_fk)
		REFERENCES CAMPEONATO(id_campeonato)
);

CREATE TABLE GOL(
    id_gol INT NOT NULL,
    id_partida_fk INT NOT NULL,
    cpf_jogador_marcador_fk CHAR(11) NOT NULL,
    cpf_jogador_assistencia_fk CHAR(11),
    minuto INT NOT NULL,
    tipo VARCHAR(25) NOT NULL,
	CONSTRAINT chk_tipo_gol
		CHECK (
			tipo IN (
				'Normal', 'Penalti', 'Contra', 'Falta'
			)
		),
	CONSTRAINT chk_minuto_gol
		CHECK (minuto BETWEEN 0 AND 130),
	CONSTRAINT pk_gol
		PRIMARY KEY(id_gol),
	CONSTRAINT fk_gol_partida
    	FOREIGN KEY (id_partida_fk) 
		REFERENCES PARTIDA(id_partida),
	CONSTRAINT fk_gol_marcador
    	FOREIGN KEY (cpf_jogador_marcador_fk) 
		REFERENCES JOGADOR(cpf_jogador),
	CONSTRAINT fk_gol_assistencia
    	FOREIGN KEY (cpf_jogador_assistencia_fk) 
		REFERENCES JOGADOR(cpf_jogador)
);

CREATE TABLE PATROCINADOR(
    cnpj_patrocinador CHAR(14) NOT NULL,
    nome VARCHAR (40) NOT NULL,
	CONSTRAINT pk_patrocinador
		PRIMARY KEY(cnpj_patrocinador)
);

CREATE TABLE PATROCINADOR_CLUBE (
    id_patrocinador_clube INT NOT NULL,
    cnpj_clube_fk CHAR(14) NOT NULL,
    cnpj_patrocinador_fk CHAR(14) NOT NULL,
    inicio_contrato DATE NOT NULL,
    fim_contrato DATE NOT NULL,
	CONSTRAINT chk_datas_contrato
		CHECK (fim_contrato >= inicio_contrato),
	CONSTRAINT pk_patrocinador_clube
		PRIMARY KEY(id_patrocinador_clube),
	CONSTRAINT fk_patrocinador_clube_clube
    	FOREIGN KEY (cnpj_clube_fk) 
		REFERENCES CLUBE(cnpj_clube),
	CONSTRAINT fk_patrocinador_clube_patrocinador
    	FOREIGN KEY (cnpj_patrocinador_fk) 
		REFERENCES PATROCINADOR(cnpj_patrocinador)
);

CREATE TABLE CARTAO (
    id_cartao INT NOT NULL,
    id_partida_fk INT NOT NULL,
    cpf_jogador_fk CHAR(11) NOT NULL,
    tipo VARCHAR(10) NOT NULL,
    minuto INT NOT NULL,
	CONSTRAINT chk_minuto_cartao
		CHECK (minuto BETWEEN 0 AND 130),
    CONSTRAINT chk_tipo_cartao 
		CHECK (tipo IN ('Amarelo', 'Vermelho')),
	CONSTRAINT pk_cartao
		PRIMARY KEY(id_cartao),
    CONSTRAINT fk_cartao_partida 
		FOREIGN KEY (id_partida_fk) 
		REFERENCES PARTIDA(id_partida),
    CONSTRAINT fk_cartao_jogador 
		FOREIGN KEY (cpf_jogador_fk) 
		REFERENCES JOGADOR(cpf_jogador)
);

CREATE TABLE SUMULA (
    id_sumula INT NOT NULL,
    id_partida_fk INT NOT NULL,
    cpf_arbitro_fk CHAR(11) NOT NULL,
    status VARCHAR(20) NOT NULL,
    observacao TEXT,
    data_emissao DATE NOT NULL,
    CONSTRAINT chk_status_sumula
		CHECK (status IN ('Pendente', 'Emitida', 'Finalizada')),
    CONSTRAINT pk_sumula
		PRIMARY KEY(id_sumula),
	CONSTRAINT fk_sumula_partida
		FOREIGN KEY (id_partida_fk) 
		REFERENCES PARTIDA(id_partida),
    CONSTRAINT fk_sumula_arbitro 
		FOREIGN KEY (cpf_arbitro_fk) 
		REFERENCES ARBITRO(cpf_arbitro)
);

CREATE TABLE ESCALACAO_PARTIDA (
    id_partida_fk INT NOT NULL,
    cpf_jogador_fk CHAR(11) NOT NULL,
    cnpj_clube_fk CHAR(14) NOT NULL,
    condicao VARCHAR(10) NOT NULL,
    suspenso BOOLEAN DEFAULT FALSE,
	CONSTRAINT pk_escalacao_partida
    	PRIMARY KEY (id_partida_fk, cpf_jogador_fk),
    CONSTRAINT chk_condicao_jogador 
    	CHECK (condicao IN ('Titular', 'Reserva')),
    CONSTRAINT fk_escalacao_partida 
    	FOREIGN KEY (id_partida_fk) 
		REFERENCES PARTIDA(id_partida),
    CONSTRAINT fk_escalacao_jogador 
    	FOREIGN KEY (cpf_jogador_fk) 
		REFERENCES JOGADOR(cpf_jogador),
    CONSTRAINT fk_escalacao_clube 
    	FOREIGN KEY (cnpj_clube_fk)
		REFERENCES CLUBE(cnpj_clube)
);

COMMIT;