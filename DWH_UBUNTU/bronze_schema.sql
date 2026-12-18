--
-- PostgreSQL database dump
--

\restrict niKvtDdd3hPgO66b4S4XfhU9fjgGyPdMrhii30IDS1naIakuESLg1tzm0fRsARs

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: bronze; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA bronze;


--
-- Name: usp_deleteperiod(date, date); Type: PROCEDURE; Schema: bronze; Owner: -
--

CREATE PROCEDURE bronze.usp_deleteperiod(IN p_date_from date, IN p_date_to date)
    LANGUAGE plpgsql
    AS $$
BEGIN
    DELETE FROM bronze.acm_payments WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.aca_fiscal_data WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acl_logins WHERE opdate >= p_date_from AND opdate < p_date_to;
    DELETE FROM bronze.act_items WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acc_receipts WHERE date_beg >= p_date_from AND date_beg < p_date_to;
    DELETE FROM bronze.acs_shifts WHERE dt_beg >= p_date_from AND dt_beg < p_date_to;
    DELETE FROM bronze.acdopdata_yandex WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_avolta_club WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_credit_cards WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_coupons WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_pax WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_promo_number WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_sip WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_uin WHERE tr_date >= p_date_from AND tr_date < p_date_to;
    DELETE FROM bronze.acdopdata_kyfo WHERE tr_date >= p_date_from AND tr_date < p_date_to;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: aca_fiscal_data; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.aca_fiscal_data (
    uniq uuid,
    cashcode smallint,
    checknum integer,
    tr_date timestamp with time zone,
    tr_time timestamp with time zone,
    fsum numeric(13,2),
    fsign text,
    fnfd integer,
    fshift smallint,
    fnum smallint,
    fnserial text,
    nosenddoctr_date date,
    nosenddoctr_time time without time zone,
    ofddocnos smallint,
    ckkmerr smallint,
    cpaperr smallint
);


--
-- Name: acc_receipts; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acc_receipts (
    uniq uuid NOT NULL,
    checknum integer,
    scode integer,
    cashcode smallint,
    shift smallint,
    fshift smallint,
    fserial text,
    ectserial text,
    ectcheck integer,
    date_beg date,
    time_beg time without time zone,
    dt_beg timestamp with time zone,
    date_end date,
    time_end time without time zone,
    dt_end timestamp with time zone,
    vbrate numeric(15,4),
    verate numeric(15,4),
    disc_perc numeric(15,4),
    disc_abs numeric(15,4),
    sumb numeric(15,4),
    sumn numeric(15,4),
    sume numeric(15,4),
    paytype boolean,
    dopdata text
);


--
-- Name: acdopdata_avolta_club; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_avolta_club (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_coupons; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_coupons (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_credit_cards; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_credit_cards (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_kyfo; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_kyfo (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    kyfo_id text,
    kyfo_order text
);


--
-- Name: acdopdata_pax; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_pax (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_promo_number; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_promo_number (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_sip; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_sip (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_uin; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_uin (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    group_col text,
    dop_data text,
    dop_value text
);


--
-- Name: acdopdata_yandex; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acdopdata_yandex (
    uniq uuid,
    tr_date timestamp with time zone,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    dop_data text,
    dop_value text
);


--
-- Name: acl_logins; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acl_logins (
    uniq uuid NOT NULL,
    cashcode smallint,
    shift smallint,
    scode integer,
    sname text,
    opcode smallint,
    opdate timestamp with time zone
);


--
-- Name: acm_payments; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acm_payments (
    uniq uuid,
    checknum integer,
    cashcode smallint,
    shift smallint,
    fshift smallint,
    fserial text,
    tr_date timestamp with time zone,
    tr_time timestamp with time zone,
    dt timestamp with time zone,
    opcode integer,
    valcode integer,
    valtype integer,
    nrate numeric(13,4),
    vsum numeric(13,2),
    sumb numeric(13,2),
    sumn numeric(13,2),
    sume numeric(13,2),
    dopdata text,
    chr text,
    tr_position integer,
    sname text
);


--
-- Name: acs_shifts; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.acs_shifts (
    uniq uuid NOT NULL,
    cashcode smallint,
    storeid smallint,
    shift smallint,
    scode integer,
    db date,
    tb time without time zone,
    dt_beg timestamp with time zone,
    de date,
    te time without time zone,
    dt_end timestamp with time zone,
    checknum1 integer,
    checknum2 integer,
    fshift smallint,
    fserial text,
    ectserial text,
    rssale numeric(15,4),
    rssalevoid numeric(15,4),
    rsback numeric(15,4),
    rsbackvoid numeric(15,4),
    rsmin numeric(15,4),
    rsminvoid numeric(15,4),
    rsmout numeric(15,4),
    rsmoutvoid numeric(15,4),
    rsmincass numeric(15,4),
    rsmincassvoid numeric(15,4),
    rcsale integer,
    rcsalevoid integer,
    rcback integer,
    rcbackvoid integer,
    rcmin integer,
    rcminvoid integer,
    rcmout integer,
    rcmoutvoid integer,
    rcmincass integer,
    rcmincassvoid integer,
    fssale numeric(15,4),
    fssalevoid numeric(15,4),
    fsback numeric(15,4),
    fsbackvoid numeric(15,4),
    fsmin numeric(15,4),
    fsminvoid numeric(15,4),
    fsmout numeric(15,4),
    fsmoutvoid numeric(15,4),
    fcsale integer,
    fcsalevoid integer,
    fcback integer,
    fcbackvoid integer,
    fcmin integer,
    fcminvoid integer,
    fcmout integer,
    fcmoutvoid integer,
    ftotal numeric(15,4),
    closeshift timestamp with time zone,
    ccsale numeric(15,4),
    ctsale numeric(15,4),
    cmsale numeric(15,4),
    dopdata text
);


--
-- Name: act_items; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.act_items (
    uniq uuid,
    checknum integer,
    scode integer,
    cashcode smallint,
    shift smallint,
    fshift smallint,
    fserial text,
    tr_date date,
    tr_time time without time zone,
    dt timestamp with time zone,
    opcode smallint,
    bcode text,
    name text,
    bquant numeric(15,4),
    code integer,
    price numeric(15,4),
    disc_perc numeric(15,4),
    disc_abs numeric(15,4),
    sumi numeric(15,4),
    sumb numeric(15,4),
    sumn numeric(15,4),
    sume numeric(15,4),
    vatrate1 numeric(15,4),
    vatsum1 numeric(15,4),
    dopdata text,
    sname text,
    pricetypename text,
    tr_position integer
);


--
-- Name: etl_dash_logins; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.etl_dash_logins (
    login_id integer NOT NULL,
    user_name character varying(100) NOT NULL,
    full_name text NOT NULL,
    role character varying(20) NOT NULL,
    allowed_locations text,
    last_login time with time zone NOT NULL,
    company character varying(100),
    allowed_pages text
);


--
-- Name: dash_logins_login_id_seq; Type: SEQUENCE; Schema: bronze; Owner: -
--

CREATE SEQUENCE bronze.dash_logins_login_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dash_logins_login_id_seq; Type: SEQUENCE OWNED BY; Schema: bronze; Owner: -
--

ALTER SEQUENCE bronze.dash_logins_login_id_seq OWNED BY bronze.etl_dash_logins.login_id;


--
-- Name: etl_execution_log; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.etl_execution_log (
    logid bigint NOT NULL,
    rundate date NOT NULL,
    datefrom date,
    dateto date,
    status text NOT NULL,
    startedat timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    finishedat timestamp without time zone,
    durationsec integer,
    bronzerows bigint,
    silverrows bigint,
    errormessage text
);


--
-- Name: etl_execution_log_logid_seq; Type: SEQUENCE; Schema: bronze; Owner: -
--

ALTER TABLE bronze.etl_execution_log ALTER COLUMN logid ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME bronze.etl_execution_log_logid_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: etl_refresh_tokens; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.etl_refresh_tokens (
    id bigint NOT NULL,
    token_hash text NOT NULL,
    username text NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    revoked boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: etl_refresh_tokens_id_seq; Type: SEQUENCE; Schema: bronze; Owner: -
--

ALTER TABLE bronze.etl_refresh_tokens ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME bronze.etl_refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: etl_servers; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.etl_servers (
    server_name character varying(50) NOT NULL,
    connection_string text NOT NULL,
    is_active boolean,
    home_country character varying(2),
    airport_list text,
    cis_list text
);


--
-- Name: mol_users; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.mol_users (
    code integer,
    login text,
    name text,
    flag_shop text
);


--
-- Name: reference_airlines; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_airlines (
    code text NOT NULL,
    company text NOT NULL
);


--
-- Name: reference_iata_codes; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_iata_codes (
    iata_code text NOT NULL,
    city text,
    country_code text,
    country_name text,
    duty text
);


--
-- Name: reference_item_category; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_item_category (
    item_code text NOT NULL,
    item_name text,
    brand text,
    category_root text,
    subcategory_l1 text,
    subcategory_l2 text,
    subcategory_l3 text,
    subcategory_l4 text
);


--
-- Name: reference_locations; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_locations (
    location_name text NOT NULL,
    company text NOT NULL,
    duty text NOT NULL,
    store_code integer NOT NULL,
    store_name text NOT NULL,
    iata text,
    city text,
    recipients text,
    recipients_cards text,
    store_type character(1) DEFAULT 'D'::bpchar
);


--
-- Name: reference_promo_id; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_promo_id (
    promo_id text,
    description text,
    flag_shop text
);


--
-- Name: reference_sip_coefficient; Type: TABLE; Schema: bronze; Owner: -
--

CREATE TABLE bronze.reference_sip_coefficient (
    store_code integer NOT NULL,
    store_name text NOT NULL,
    coefficient numeric(15,4),
    percent numeric GENERATED ALWAYS AS ((coefficient / (100)::numeric)) STORED
);


--
-- Name: etl_dash_logins login_id; Type: DEFAULT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.etl_dash_logins ALTER COLUMN login_id SET DEFAULT nextval('bronze.dash_logins_login_id_seq'::regclass);


--
-- Name: etl_dash_logins dash_logins_pkey; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.etl_dash_logins
    ADD CONSTRAINT dash_logins_pkey PRIMARY KEY (login_id);


--
-- Name: etl_refresh_tokens etl_refresh_tokens_pkey; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.etl_refresh_tokens
    ADD CONSTRAINT etl_refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: etl_servers etl_servers_pkey; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.etl_servers
    ADD CONSTRAINT etl_servers_pkey PRIMARY KEY (server_name);


--
-- Name: reference_airlines pk_reference_airlines; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.reference_airlines
    ADD CONSTRAINT pk_reference_airlines PRIMARY KEY (code);


--
-- Name: reference_iata_codes pk_reference_iata_codes; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.reference_iata_codes
    ADD CONSTRAINT pk_reference_iata_codes PRIMARY KEY (iata_code);


--
-- Name: reference_item_category pk_reference_item_category; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.reference_item_category
    ADD CONSTRAINT pk_reference_item_category PRIMARY KEY (item_code);


--
-- Name: reference_locations pk_reference_locations; Type: CONSTRAINT; Schema: bronze; Owner: -
--

ALTER TABLE ONLY bronze.reference_locations
    ADD CONSTRAINT pk_reference_locations PRIMARY KEY (store_code);


--
-- Name: idx_ref_locations_store_code; Type: INDEX; Schema: bronze; Owner: -
--

CREATE INDEX idx_ref_locations_store_code ON bronze.reference_locations USING btree (store_code);


--
-- Name: idx_refresh_tokens_token_hash; Type: INDEX; Schema: bronze; Owner: -
--

CREATE UNIQUE INDEX idx_refresh_tokens_token_hash ON bronze.etl_refresh_tokens USING btree (token_hash);


--
-- PostgreSQL database dump complete
--

\unrestrict niKvtDdd3hPgO66b4S4XfhU9fjgGyPdMrhii30IDS1naIakuESLg1tzm0fRsARs

