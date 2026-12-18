--
-- PostgreSQL database dump
--

\restrict c81gboATL6q9vuMIM4qH1YHEcDTgeVs7d4TIbwv9KDyILgMke6Wvhze72t8TDN9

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
-- Name: silver; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA silver;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: aca_fiscal_data; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.aca_fiscal_data (
    uniq uuid,
    cashcode smallint,
    checknum integer,
    tr_date date,
    tr_time time without time zone,
    fsum numeric(13,2),
    fsign text,
    fnfd integer,
    fshift smallint,
    fnum smallint,
    fnserial text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acc_receipts; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acc_receipts (
    uniq uuid NOT NULL,
    tr_type text,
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
    date_end date,
    time_end time without time zone,
    vbrate numeric(15,4),
    verate numeric(15,4),
    disc_perc numeric(15,4),
    disc_abs numeric(15,4),
    sumb numeric(15,4),
    sumn numeric(15,4),
    sume numeric(15,4),
    paytype boolean,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_avolta_club; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_avolta_club (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_coupons; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_coupons (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    coupon_code text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_credit_cards; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_credit_cards (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_kyfo; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_kyfo (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    kyfo_id text,
    kyfo_order text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_pax; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_pax (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    group_col text,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_promo_number; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_promo_number (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_sip; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_sip (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_uin; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_uin (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    position_tr integer,
    data_type text,
    data_value text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acdopdata_yandex; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acdopdata_yandex (
    uniq uuid,
    tr_date date,
    checknum integer,
    cashcode smallint,
    shift smallint,
    payment_type text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acl_logins; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acl_logins (
    uniq uuid NOT NULL,
    cashcode smallint,
    shift smallint,
    scode integer,
    sname text,
    opcode smallint,
    opdate timestamp with time zone,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acm_payments; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acm_payments (
    uniq uuid,
    checknum integer,
    cashcode smallint,
    shift smallint,
    fshift smallint,
    fserial text,
    tr_date date,
    tr_time time without time zone,
    opcode integer,
    op_type text,
    valcode integer,
    vc_type text,
    valtype integer,
    vt_type text,
    nrate numeric(13,4),
    vsum numeric(13,2),
    sumb numeric(13,2),
    sumn numeric(13,2),
    sume numeric(13,2),
    chr text,
    tr_position integer,
    sname text,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: acs_shifts; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.acs_shifts (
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
    receipts_qty integer,
    fshift smallint,
    fserial text,
    ectserial text,
    rssale numeric(15,4),
    rsback numeric(15,4),
    rsmin numeric(15,4),
    rsmout numeric(15,4),
    rcsale integer,
    rcback integer,
    rcmin integer,
    rcmout integer,
    fssale numeric(15,4),
    fsback numeric(15,4),
    fsmin numeric(15,4),
    fsmout numeric(15,4),
    fcsale integer,
    fcback integer,
    fcmin integer,
    fcmout integer,
    ftotal numeric(15,4),
    closeshift timestamp with time zone,
    ccsale numeric(15,4),
    ctsale numeric(15,4),
    cmsale numeric(15,4),
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: act_items; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.act_items (
    uniq uuid,
    checknum integer,
    scode integer,
    sname text,
    cashcode smallint,
    shift smallint,
    fshift smallint,
    fserial text,
    tr_date date,
    tr_time time without time zone,
    opcode smallint,
    op_type text,
    pricetypename text,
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
    tr_position integer,
    server text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: reference_promo_id; Type: TABLE; Schema: silver; Owner: -
--

CREATE TABLE silver.reference_promo_id (
    promo_id text,
    description text,
    flag_shop text,
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: idx_acc_receipts_cashcode; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acc_receipts_cashcode ON silver.acc_receipts USING btree (cashcode);


--
-- Name: idx_acc_receipts_date_beg; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acc_receipts_date_beg ON silver.acc_receipts USING btree (date_beg);


--
-- Name: idx_acc_receipts_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acc_receipts_uniq ON silver.acc_receipts USING btree (uniq);


--
-- Name: idx_acdopdata_avolta_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_avolta_uniq ON silver.acdopdata_avolta_club USING btree (uniq);


--
-- Name: idx_acdopdata_coupons_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_coupons_uniq ON silver.acdopdata_coupons USING btree (uniq);


--
-- Name: idx_acdopdata_kyfo_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_kyfo_uniq ON silver.acdopdata_kyfo USING btree (uniq);


--
-- Name: idx_acdopdata_promo_uniq_position; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_promo_uniq_position ON silver.acdopdata_promo_number USING btree (uniq, position_tr);


--
-- Name: idx_acdopdata_sip_uniq_position; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_sip_uniq_position ON silver.acdopdata_sip USING btree (uniq, position_tr);


--
-- Name: idx_acdopdata_uin_uniq_position; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_uin_uniq_position ON silver.acdopdata_uin USING btree (uniq, position_tr);


--
-- Name: idx_acdopdata_yandex_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acdopdata_yandex_uniq ON silver.acdopdata_yandex USING btree (uniq);


--
-- Name: idx_acm_payments_cashcode_fshift; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acm_payments_cashcode_fshift ON silver.acm_payments USING btree (cashcode, fshift);


--
-- Name: idx_acm_payments_chr; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acm_payments_chr ON silver.acm_payments USING btree (chr) WHERE (chr = 'YP'::text);


--
-- Name: idx_acm_payments_opcode_valcode; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acm_payments_opcode_valcode ON silver.acm_payments USING btree (opcode, valcode);


--
-- Name: idx_acm_payments_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acm_payments_uniq ON silver.acm_payments USING btree (uniq);


--
-- Name: idx_acs_shifts_cashcode_fshift; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_acs_shifts_cashcode_fshift ON silver.acs_shifts USING btree (cashcode, fshift);


--
-- Name: idx_act_items_cashcode_fshift; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_act_items_cashcode_fshift ON silver.act_items USING btree (cashcode, fshift);


--
-- Name: idx_act_items_opcode; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_act_items_opcode ON silver.act_items USING btree (opcode);


--
-- Name: idx_act_items_tr_date; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_act_items_tr_date ON silver.act_items USING btree (tr_date);


--
-- Name: idx_act_items_uniq; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_act_items_uniq ON silver.act_items USING btree (uniq);


--
-- Name: idx_act_items_uniq_position; Type: INDEX; Schema: silver; Owner: -
--

CREATE INDEX idx_act_items_uniq_position ON silver.act_items USING btree (uniq, tr_position);


--
-- PostgreSQL database dump complete
--

\unrestrict c81gboATL6q9vuMIM4qH1YHEcDTgeVs7d4TIbwv9KDyILgMke6Wvhze72t8TDN9

