--
-- PostgreSQL database dump
--

\restrict QK3d73a84OzVUtGOhJRhCVKYHIPDLsb46emvdpWrbbhabQcbqITN9U7TgqbzVPY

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
-- Name: gold; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA gold;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: chart_cot_sales_and_refunds_shop_month; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_cot_sales_and_refunds_shop_month (
    company text,
    duty text,
    store_name text,
    op_type text,
    date_month date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_cot_sales_and_refunds_shop_week; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_cot_sales_and_refunds_shop_week (
    company text,
    duty text,
    store_name text,
    op_type text,
    week_number integer,
    date_week date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_cot_sales_and_refunds_shop_year; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_cot_sales_and_refunds_shop_year (
    company text,
    duty text,
    store_name text,
    op_type text,
    date_year date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_ptw_currency_companies_ru; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_ptw_currency_companies_ru (
    company text,
    currency text,
    sum_by_currency_type numeric(15,2),
    qty_by_currency_type integer,
    share_sum_by_currency_type numeric(15,2),
    share_usage_by_currency_type numeric(15,2)
);


--
-- Name: chart_ptw_currency_month_dynamic_kz; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_ptw_currency_month_dynamic_kz (
    date_month date,
    currency text,
    sum_by_currency_type numeric(15,2),
    qty_by_currency_type integer,
    share_sum_by_currency_type numeric(15,2),
    share_usage_by_currency_type numeric(15,2)
);


--
-- Name: chart_ptw_currency_month_dynamic_ru; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_ptw_currency_month_dynamic_ru (
    date_month date,
    currency text,
    sum_by_currency_type numeric(15,2),
    qty_by_currency_type integer,
    share_sum_by_currency_type numeric(15,2),
    share_usage_by_currency_type numeric(15,2)
);


--
-- Name: chart_ptw_currency_usage_kz; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_ptw_currency_usage_kz (
    curr_type text,
    sum_by_currency_type numeric(15,2),
    qty_by_currency_type integer,
    total_in_kzt numeric(15,2),
    total_qty bigint,
    share_sum_by_currency_type numeric(15,2),
    share_usage_by_currency_type numeric(15,2)
);


--
-- Name: chart_ptw_currency_usage_ru; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_ptw_currency_usage_ru (
    curr_type text,
    sum_by_currency_type numeric(15,2),
    qty_by_currency_type integer,
    total_in_rub numeric(15,2),
    total_qty bigint,
    share_sum_by_currency_type numeric(15,2),
    share_usage_by_currency_type numeric(15,2)
);


--
-- Name: chart_sales_and_refunds_month; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_month (
    company text,
    duty text,
    op_type text,
    date_month date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_sales_and_refunds_pos_month; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_pos_month (
    company text,
    duty text,
    store_name text,
    cashcode integer,
    op_type text,
    date_month date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_sales_and_refunds_pos_week; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_pos_week (
    company text,
    duty text,
    store_name text,
    cashcode integer,
    op_type text,
    week_number integer,
    date_week date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_sales_and_refunds_pos_year; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_pos_year (
    company text,
    duty text,
    store_name text,
    cashcode integer,
    op_type text,
    date_year date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_sales_and_refunds_week; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_week (
    company text,
    duty text,
    op_type text,
    week_number integer,
    date_week date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_sales_and_refunds_year; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_sales_and_refunds_year (
    company text,
    duty text,
    op_type text,
    date_year date,
    sum_national_currency numeric(15,2),
    qty_receipts bigint
);


--
-- Name: chart_tr_avg_bill; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_tr_avg_bill (
    company text,
    duty text,
    tr_date date,
    pricetypename text,
    avg_receipt numeric(15,4)
);


--
-- Name: chart_tr_refunds; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.chart_tr_refunds (
    company text,
    duty text,
    sales_qty bigint,
    refunds_qty bigint,
    refunds_share_in_company_pct numeric(15,4)
);


--
-- Name: dash_discounts; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.dash_discounts (
    tr_year integer,
    tr_quarter integer,
    tr_month text,
    tr_week integer,
    company text,
    duty text,
    location text,
    store text,
    tr_date date,
    price_rub numeric(15,4),
    discount_rub numeric(15,4),
    total_rub numeric(15,4),
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: dash_promotions; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.dash_promotions (
    date_year integer,
    date_quarter text,
    date_month text,
    date_week integer,
    company text,
    duty text,
    location_name text,
    store_name text,
    tr_date date,
    sum_price_rub numeric(15,2),
    sum_discount_rub numeric(15,2),
    sum_final_price_rub numeric(15,2),
    qty_discount_cards bigint,
    sum_discount_cards_rub numeric(15,2),
    qty_avolta bigint,
    sum_avolta_rub numeric(15,2),
    qty_vip_vouchers bigint,
    sum_vip_voucher_rub numeric(15,2),
    qty_partner_voucher bigint,
    sum_partner_voucher_rub numeric(15,2),
    sum_promo_rub numeric(15,2)
);


--
-- Name: dash_sip; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.dash_sip (
    tr_period text,
    company text,
    avg_sip numeric(10,2)
);


--
-- Name: dash_yandex; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.dash_yandex (
    location_name text,
    date_year integer,
    date_quarter text,
    date_month text,
    date_week integer,
    date_day integer,
    sales_yandex_fsp numeric(15,2),
    refunds_yandex_fsp numeric(15,2),
    qty_sales_yandex_fsp bigint,
    qty_refunds_yandex_fsp bigint,
    sales_yandex_split numeric(15,2),
    refunds_yandex_split numeric(15,2),
    qty_sales_yandex_split bigint,
    qty_refunds_yandex_split bigint,
    sales_yandex_cpqr numeric(15,2),
    qty_sales_yandex_cpqr bigint,
    refunds_yandex_cpqr numeric(15,2),
    qty_refunds_yandex_cpqr bigint,
    revenue_yandex_fsp numeric(15,2),
    qty_revenue_yandex_fsp bigint,
    revenue_yandex_split numeric(15,2),
    qty_revenue_yandex_split bigint,
    revenue_yandex_cpqr numeric(15,2),
    qty_revenue_yandex_cpqr bigint,
    average_sum_yandex_fsp numeric(15,2),
    average_sum_yandex_split numeric(15,2),
    average_sum_yandex_cpqr numeric(15,2),
    yandex_split_commission numeric(15,2),
    yandex_fsp_commission numeric(15,2),
    yandex_cpqr_commission numeric(15,2)
);


--
-- Name: history_dash; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.history_dash (
    city text,
    pricetypename text,
    qty_receipts bigint,
    total_in_national_curr numeric(15,2)
);


--
-- Name: history_table; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.history_table (
    tr_date date,
    city text,
    pricetypename text,
    qty_receipts bigint,
    qty_items bigint,
    total_in_national_curr numeric(14,2)
);


--
-- Name: operative_money_flow_kz; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.operative_money_flow_kz (
    id integer NOT NULL,
    location text,
    store text,
    pos_number text,
    shift_number integer,
    shift_part text,
    shift_date date,
    eur_loan numeric(15,4),
    eur_sales numeric(15,4),
    eur_refund numeric(15,4),
    eur_pickup numeric(15,4),
    usd_loan numeric(15,4),
    usd_sales numeric(15,4),
    usd_refund numeric(15,4),
    usd_pickup numeric(15,4),
    kzt_loan numeric(15,4),
    kzt_sales numeric(15,4),
    kzt_refund numeric(15,4),
    kzt_pickup numeric(15,4),
    rub_loan numeric(15,4),
    rub_sales numeric(15,4),
    rub_refund numeric(15,4),
    rub_pickup numeric(15,4),
    cny_loan numeric(15,4),
    cny_sales numeric(15,4),
    cny_refund numeric(15,4),
    cny_pickup numeric(15,4),
    cards_sales numeric(15,4),
    cards_refund numeric(15,4),
    off_cards_sales numeric(15,4),
    off_cards_refund numeric(15,4),
    dwh_create_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: operative_money_flow_kz_id_seq; Type: SEQUENCE; Schema: gold; Owner: -
--

ALTER TABLE gold.operative_money_flow_kz ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME gold.operative_money_flow_kz_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: report_abc; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_abc (
    company text,
    abc_group text,
    category_root text,
    revenue_rub numeric(15,4),
    share_in_company_pct numeric(15,4),
    cumulative_pct numeric(15,4)
);


--
-- Name: report_abc_paretto; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_abc_paretto (
    company text,
    abc_group text,
    sales_qty_categories bigint,
    pct_category numeric(15,4),
    revenue_by_group numeric(15,4),
    pct_revenue numeric(15,4)
);


--
-- Name: report_cashiers; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_cashiers (
    company text,
    location_name text,
    cashier_name text,
    tr_date date,
    sales_qty integer,
    refunds_qty integer,
    total_sales_rub numeric(15,4),
    total_refunds_rub numeric(15,4)
);


--
-- Name: report_categories; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_categories (
    company text,
    location_name text,
    store_name text,
    tr_date date,
    category_name text,
    qty integer,
    total_rub numeric(15,4)
);


--
-- Name: report_destinations; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_destinations (
    city text,
    tr_date date,
    direction text,
    pricetypename text,
    departure_code text,
    departure_city text,
    departure_country text,
    arrival_code text,
    arrival_city text,
    arrival_country text,
    receipts_qty integer,
    total_rub numeric(15,4)
);


--
-- Name: report_discount_cards; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_discount_cards (
    location_name text,
    date_period text,
    store_name text,
    cashcode integer,
    cashier text,
    discount_card text,
    checknum integer,
    tr_date date,
    tr_time time without time zone,
    item_name text,
    qty integer,
    item_price numeric(15,2),
    price_after_discount numeric(15,2),
    discount_amount numeric(15,2),
    price_after_discount_nc numeric(15,2)
);


--
-- Name: report_items; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_items (
    company text,
    location_name text,
    store_name text,
    tr_date date,
    tr_time time without time zone,
    op_type text,
    pricetypename text,
    checknum integer,
    cashcode integer,
    sname text,
    item_name text,
    item_code integer,
    bquant integer,
    item_price numeric(15,2),
    disc_abs numeric(15,2),
    pct_discount numeric(15,2),
    sumi numeric(15,2),
    vat_rate integer,
    vat_sum numeric(15,2),
    sip_number text,
    sip_name text
);


--
-- Name: report_kyfo; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_kyfo (
    company text,
    duty text,
    location_name text,
    store_name text,
    tr_date date,
    op_type text,
    cashcode integer,
    checknum integer,
    shift integer,
    paid_by_kyfo numeric(15,2),
    sumn numeric(15,2),
    kyfo_shares_in_receipt numeric(15,2),
    kyfo_id text,
    kyfo_order text
);


--
-- Name: report_promotions; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_promotions (
    company text,
    duty text,
    location_name text,
    store_name text,
    cashcode smallint,
    sname text,
    discount_cards text,
    checknum integer,
    tr_date date,
    tr_time time without time zone,
    item_name text,
    item_code text,
    bquant integer,
    price numeric(15,2),
    sumi numeric(15,2),
    disc_abs numeric(15,2),
    sumn numeric(15,2),
    description text,
    avolta_level text,
    avolta_id text,
    vip_voucher text,
    partner_voucher text
);


--
-- Name: report_safe_bags; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_safe_bags (
    company text,
    location_name text,
    store_name text,
    tr_date date,
    tr_time time without time zone,
    op_type text,
    pricetypename text,
    checknum integer,
    cashcode integer,
    item_name text,
    item_code integer,
    bquant integer,
    item_price numeric(15,2),
    sumi numeric(15,2),
    vat_rate integer,
    vat_sum numeric(15,2)
);


--
-- Name: report_sales_velocity; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_sales_velocity (
    company text,
    item_code integer,
    item_name text,
    sales_qty integer,
    revenue_rub numeric(15,4),
    active_days bigint,
    avg_sales_velocity_days numeric(15,4),
    velocity_rank integer
);


--
-- Name: report_sco; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_sco (
    company text,
    location_name text,
    store_name text,
    pos_sum numeric(15,2),
    sco_sum numeric(15,2),
    share_pct_sco numeric(15,2)
);


--
-- Name: report_shifts; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_shifts (
    company text,
    location_name text,
    cashcode integer,
    ect_serial text,
    fr_serial text,
    fshift smallint,
    first_cashier text,
    last_cashier text,
    shift_started_at text,
    shift_ended_at text,
    total_revenue numeric(15,2),
    revenue_cash numeric(15,2),
    revenue_cards numeric(15,2),
    vat_22 numeric(15,2),
    vat_10 numeric(15,2),
    vat_20 numeric(15,2),
    vat_5 numeric(15,2),
    vat_7 numeric(15,2),
    sales_qty integer,
    refunds_qty integer,
    refunds_cash numeric(15,2),
    refunds_cards numeric(15,2),
    shift integer
);


--
-- Name: report_sip; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_sip (
    tr_date date,
    company text,
    location_name text,
    store_name text,
    assistant text,
    sales numeric(15,2),
    sip numeric(15,2),
    coefficient numeric(15,4)
);


--
-- Name: report_top_items; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_top_items (
    company text,
    item_code integer,
    item_name text,
    category_name text,
    revenue_rub numeric(15,4),
    sales_qty integer,
    avg_price_rub numeric(15,4),
    item_rank_group integer,
    item_rank_company integer,
    pct_revenue_share numeric(15,4)
);


--
-- Name: report_uin; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_uin (
    op_type text,
    item_code integer,
    item_name text,
    data_value text,
    shift integer,
    checknum integer,
    company text,
    duty text,
    location_name text,
    store_name text,
    cashcode integer,
    fserial text,
    ectserial text,
    tr_date date,
    tr_time time without time zone,
    price numeric(15,2),
    sumb numeric(15,2)
);


--
-- Name: report_yandex; Type: TABLE; Schema: gold; Owner: -
--

CREATE TABLE gold.report_yandex (
    tr_date date,
    tr_type text,
    payment_type text,
    company text,
    duty text,
    location_name text,
    store_name text,
    checknum integer,
    cashcode integer,
    shift integer,
    sumn numeric(15,2),
    sname text
);


--
-- Name: operative_money_flow_kz pk_operative_money_flow_kz; Type: CONSTRAINT; Schema: gold; Owner: -
--

ALTER TABLE ONLY gold.operative_money_flow_kz
    ADD CONSTRAINT pk_operative_money_flow_kz PRIMARY KEY (id);


--
-- Name: idx_cashiers_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_cashiers_aggregation ON gold.report_cashiers USING btree (tr_date, company, location_name, cashier_name) INCLUDE (sales_qty, refunds_qty, total_sales_rub, total_refunds_rub);


--
-- Name: idx_cashiers_date_hierarchy; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_cashiers_date_hierarchy ON gold.report_cashiers USING btree (tr_date, company, location_name, cashier_name);


--
-- Name: idx_cashiers_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_cashiers_location ON gold.report_cashiers USING btree (location_name, tr_date);


--
-- Name: idx_cashiers_name_date; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_cashiers_name_date ON gold.report_cashiers USING btree (cashier_name, tr_date);


--
-- Name: idx_categories_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_categories_aggregation ON gold.report_categories USING btree (tr_date, company, location_name, store_name, category_name) INCLUDE (qty, total_rub);


--
-- Name: idx_categories_date_hierarchy; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_categories_date_hierarchy ON gold.report_categories USING btree (tr_date, company, location_name, store_name, category_name);


--
-- Name: idx_categories_name_date; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_categories_name_date ON gold.report_categories USING btree (category_name, tr_date);


--
-- Name: idx_categories_store; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_categories_store ON gold.report_categories USING btree (store_name, tr_date);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_month_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_month_company ON gold.chart_cot_sales_and_refunds_shop_month USING btree (company, duty, store_name, date_month);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_month_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_month_optype ON gold.chart_cot_sales_and_refunds_shop_month USING btree (op_type, company, duty);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_week_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_week_company ON gold.chart_cot_sales_and_refunds_shop_week USING btree (company, duty, store_name, date_week);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_week_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_week_optype ON gold.chart_cot_sales_and_refunds_shop_week USING btree (op_type, company, duty);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_week_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_cot_sales_and_refunds_shop_week_uniq ON gold.chart_cot_sales_and_refunds_shop_week USING btree (company, duty, store_name, op_type, date_week);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_year_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_year_company ON gold.chart_cot_sales_and_refunds_shop_year USING btree (company, duty, store_name, date_year);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_year_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_cot_sales_and_refunds_shop_year_optype ON gold.chart_cot_sales_and_refunds_shop_year USING btree (op_type, company, duty);


--
-- Name: idx_chart_cot_sales_and_refunds_shop_year_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_cot_sales_and_refunds_shop_year_uniq ON gold.chart_cot_sales_and_refunds_shop_year USING btree (company, duty, store_name, op_type, date_year);


--
-- Name: idx_chart_ptw_currency_companies_ru_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_ptw_currency_companies_ru_company ON gold.chart_ptw_currency_companies_ru USING btree (company, currency);


--
-- Name: idx_chart_ptw_currency_companies_ru_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_ptw_currency_companies_ru_uniq ON gold.chart_ptw_currency_companies_ru USING btree (company, currency);


--
-- Name: idx_chart_ptw_currency_month_dynamic_kz_currency; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_ptw_currency_month_dynamic_kz_currency ON gold.chart_ptw_currency_month_dynamic_kz USING btree (date_month, currency);


--
-- Name: idx_chart_ptw_currency_month_dynamic_kz_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_ptw_currency_month_dynamic_kz_uniq ON gold.chart_ptw_currency_month_dynamic_kz USING btree (currency, date_month);


--
-- Name: idx_chart_ptw_currency_month_dynamic_ru_currency; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_ptw_currency_month_dynamic_ru_currency ON gold.chart_ptw_currency_month_dynamic_ru USING btree (date_month, currency);


--
-- Name: idx_chart_ptw_currency_month_dynamic_ru_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_ptw_currency_month_dynamic_ru_uniq ON gold.chart_ptw_currency_month_dynamic_ru USING btree (currency, date_month);


--
-- Name: idx_chart_ptw_currency_usage_kz_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_ptw_currency_usage_kz_uniq ON gold.chart_ptw_currency_usage_kz USING btree (curr_type);


--
-- Name: idx_chart_ptw_currency_usage_ru_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_ptw_currency_usage_ru_uniq ON gold.chart_ptw_currency_usage_ru USING btree (curr_type);


--
-- Name: idx_chart_sales_and_refunds_month_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_month_company ON gold.chart_sales_and_refunds_month USING btree (company, duty, date_month);


--
-- Name: idx_chart_sales_and_refunds_month_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_month_optype ON gold.chart_sales_and_refunds_month USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_month_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_month_uniq ON gold.chart_sales_and_refunds_month USING btree (company, duty, op_type, date_month);


--
-- Name: idx_chart_sales_and_refunds_pos_month_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_month_company ON gold.chart_sales_and_refunds_pos_month USING btree (company, duty, store_name, date_month);


--
-- Name: idx_chart_sales_and_refunds_pos_month_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_month_optype ON gold.chart_sales_and_refunds_pos_month USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_pos_month_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_pos_month_uniq ON gold.chart_sales_and_refunds_pos_month USING btree (company, duty, store_name, cashcode, op_type, date_month);


--
-- Name: idx_chart_sales_and_refunds_pos_week_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_week_company ON gold.chart_sales_and_refunds_pos_week USING btree (company, duty, store_name, date_week);


--
-- Name: idx_chart_sales_and_refunds_pos_week_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_week_optype ON gold.chart_sales_and_refunds_pos_week USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_pos_week_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_pos_week_uniq ON gold.chart_sales_and_refunds_pos_week USING btree (company, duty, store_name, cashcode, op_type, date_week);


--
-- Name: idx_chart_sales_and_refunds_pos_year_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_year_company ON gold.chart_sales_and_refunds_pos_year USING btree (company, duty, store_name, date_year);


--
-- Name: idx_chart_sales_and_refunds_pos_year_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_pos_year_optype ON gold.chart_sales_and_refunds_pos_year USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_pos_year_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_pos_year_uniq ON gold.chart_sales_and_refunds_pos_year USING btree (company, duty, store_name, cashcode, op_type, date_year);


--
-- Name: idx_chart_sales_and_refunds_week_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_week_company ON gold.chart_sales_and_refunds_week USING btree (company, duty, date_week);


--
-- Name: idx_chart_sales_and_refunds_week_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_week_optype ON gold.chart_sales_and_refunds_week USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_week_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_week_uniq ON gold.chart_sales_and_refunds_week USING btree (company, duty, op_type, date_week);


--
-- Name: idx_chart_sales_and_refunds_year_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_year_company ON gold.chart_sales_and_refunds_year USING btree (company, duty, date_year);


--
-- Name: idx_chart_sales_and_refunds_year_optype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_sales_and_refunds_year_optype ON gold.chart_sales_and_refunds_year USING btree (op_type, company, duty);


--
-- Name: idx_chart_sales_and_refunds_year_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_sales_and_refunds_year_uniq ON gold.chart_sales_and_refunds_year USING btree (company, duty, op_type, date_year);


--
-- Name: idx_chart_tr_avg_bill_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_tr_avg_bill_company ON gold.chart_tr_avg_bill USING btree (company, duty, tr_date);


--
-- Name: idx_chart_tr_avg_bill_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_chart_tr_avg_bill_uniq ON gold.chart_tr_avg_bill USING btree (company, duty, tr_date, pricetypename);


--
-- Name: idx_chart_tr_refunds_company; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_chart_tr_refunds_company ON gold.chart_tr_refunds USING btree (company, duty);


--
-- Name: idx_dash_sip_company_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_dash_sip_company_location ON gold.dash_sip USING btree (tr_period, company);


--
-- Name: idx_dash_sip_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_dash_sip_uniq ON gold.dash_sip USING btree (company, tr_period);


--
-- Name: idx_dash_yandex_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_dash_yandex_uniq ON gold.dash_yandex USING btree (location_name, date_year, date_quarter, date_month, date_week, date_day);


--
-- Name: idx_destinations_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_aggregation ON gold.report_destinations USING btree (tr_date, city, direction, departure_city, arrival_city) INCLUDE (receipts_qty, total_rub, pricetypename);


--
-- Name: idx_destinations_arrival_city; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_arrival_city ON gold.report_destinations USING btree (arrival_city, tr_date);


--
-- Name: idx_destinations_arrival_code; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_arrival_code ON gold.report_destinations USING btree (arrival_code);


--
-- Name: idx_destinations_arrival_country; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_arrival_country ON gold.report_destinations USING btree (arrival_country, tr_date);


--
-- Name: idx_destinations_date_city_direction; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_date_city_direction ON gold.report_destinations USING btree (tr_date, city, direction, pricetypename);


--
-- Name: idx_destinations_departure_city; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_departure_city ON gold.report_destinations USING btree (departure_city, tr_date);


--
-- Name: idx_destinations_departure_code; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_departure_code ON gold.report_destinations USING btree (departure_code);


--
-- Name: idx_destinations_departure_country; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_destinations_departure_country ON gold.report_destinations USING btree (departure_country, tr_date);


--
-- Name: idx_history_dash_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_history_dash_uniq ON gold.history_dash USING btree (city, pricetypename);


--
-- Name: idx_history_table_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_history_table_uniq ON gold.history_table USING btree (city, pricetypename, tr_date);


--
-- Name: idx_items_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_aggregation ON gold.report_items USING btree (tr_date, company, location_name, store_name, item_code) INCLUDE (sumi, bquant, item_price, disc_abs, pct_discount, vat_sum);


--
-- Name: idx_items_code; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_code ON gold.report_items USING btree (item_code);


--
-- Name: idx_items_date_hierarchy; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_date_hierarchy ON gold.report_items USING btree (tr_date, company, location_name, store_name, op_type);


--
-- Name: idx_items_name_trgm; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_name_trgm ON gold.report_items USING gin (item_name public.gin_trgm_ops);


--
-- Name: idx_items_op_type; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_op_type ON gold.report_items USING btree (op_type, tr_date);


--
-- Name: idx_items_pricetype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_pricetype ON gold.report_items USING btree (pricetypename, tr_date);


--
-- Name: idx_items_sip; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_items_sip ON gold.report_items USING btree (sip_number, tr_date) WHERE ((sip_number IS NOT NULL) AND (sip_number <> ''::text));


--
-- Name: idx_pa_report_abc_pareto_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_pa_report_abc_pareto_uniq ON gold.report_abc_paretto USING btree (company, abc_group);


--
-- Name: idx_pa_report_abc_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_pa_report_abc_uniq ON gold.report_abc USING btree (company, abc_group, category_root);


--
-- Name: idx_pa_report_top20scu_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_pa_report_top20scu_uniq ON gold.report_top_items USING btree (company, item_code, item_name, category_name);


--
-- Name: idx_promos_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_aggregation ON gold.report_promotions USING btree (tr_date, company, location_name, store_name) INCLUDE (sumn, sumi, bquant, price, disc_abs);


--
-- Name: idx_promos_avolta; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_avolta ON gold.report_promotions USING btree (avolta_level, avolta_id, tr_date) WHERE (avolta_level IS NOT NULL);


--
-- Name: idx_promos_cash_check; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_cash_check ON gold.report_discount_cards USING btree (cashcode, checknum);


--
-- Name: idx_promos_cashier; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_cashier ON gold.report_discount_cards USING btree (cashier);


--
-- Name: idx_promos_date_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_date_location ON gold.report_discount_cards USING btree (tr_date, location_name);


--
-- Name: idx_promos_date_store; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_date_store ON gold.report_discount_cards USING btree (tr_date, store_name);


--
-- Name: idx_promos_discount_card; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_discount_card ON gold.report_discount_cards USING btree (discount_card);


--
-- Name: idx_promos_discount_cards; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_discount_cards ON gold.report_promotions USING btree (discount_cards, tr_date);


--
-- Name: idx_promos_partner_voucher; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_partner_voucher ON gold.report_promotions USING btree (partner_voucher, tr_date) WHERE ((partner_voucher IS NOT NULL) AND (partner_voucher <> ''::text));


--
-- Name: idx_promos_tr_date; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_tr_date ON gold.report_discount_cards USING btree (tr_date);


--
-- Name: idx_promos_tr_date_brin; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_tr_date_brin ON gold.report_discount_cards USING brin (tr_date) WITH (pages_per_range='32');


--
-- Name: idx_promos_vip_voucher; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_promos_vip_voucher ON gold.report_promotions USING btree (vip_voucher, tr_date) WHERE ((vip_voucher IS NOT NULL) AND (vip_voucher <> ''::text));


--
-- Name: idx_report_cashiers_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_report_cashiers_uniq ON gold.report_cashiers USING btree (company, location_name, cashier_name, tr_date);


--
-- Name: idx_report_kyfo; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_kyfo ON gold.report_kyfo USING btree (tr_date, company, location_name, store_name);


--
-- Name: idx_report_safe_bags_cash_check; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_safe_bags_cash_check ON gold.report_safe_bags USING btree (cashcode, checknum);


--
-- Name: idx_report_safe_bags_date_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_safe_bags_date_location ON gold.report_safe_bags USING btree (tr_date, location_name);


--
-- Name: idx_report_safe_bags_date_store; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_safe_bags_date_store ON gold.report_safe_bags USING btree (tr_date, store_name);


--
-- Name: idx_report_safe_bags_tr_date; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_safe_bags_tr_date ON gold.report_safe_bags USING btree (tr_date);


--
-- Name: idx_report_safe_bags_tr_date_brin; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_safe_bags_tr_date_brin ON gold.report_safe_bags USING brin (tr_date) WITH (pages_per_range='32');


--
-- Name: idx_report_sco_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_report_sco_uniq ON gold.report_sco USING btree (company, location_name, store_name);


--
-- Name: idx_report_shifts_dates; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_report_shifts_dates ON gold.report_shifts USING btree (company, location_name, shift_started_at);


--
-- Name: idx_report_shifts_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_report_shifts_uniq ON gold.report_shifts USING btree (cashcode, shift, fshift);


--
-- Name: idx_report_sip_uniq; Type: INDEX; Schema: gold; Owner: -
--

CREATE UNIQUE INDEX idx_report_sip_uniq ON gold.report_sip USING btree (tr_date, company, location_name, store_name, assistant, coefficient);


--
-- Name: idx_sales_velocity_code; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_sales_velocity_code ON gold.report_sales_velocity USING btree (item_code);


--
-- Name: idx_sales_velocity_rank; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_sales_velocity_rank ON gold.report_sales_velocity USING btree (company, velocity_rank);


--
-- Name: idx_schart_tr_avg_bill_pricetype; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_schart_tr_avg_bill_pricetype ON gold.chart_tr_avg_bill USING btree (tr_date, pricetypename, company, duty);


--
-- Name: idx_sip_company_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_sip_company_location ON gold.report_sip USING btree (tr_date, company, location_name);


--
-- Name: idx_sip_date_assistant; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_sip_date_assistant ON gold.report_sip USING btree (tr_date, assistant);


--
-- Name: idx_sip_store; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_sip_store ON gold.report_sip USING btree (tr_date, store_name);


--
-- Name: idx_top_items_aggregation; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_top_items_aggregation ON gold.report_top_items USING btree (company, item_rank_company) INCLUDE (item_name, category_name, revenue_rub, sales_qty, avg_price_rub, pct_revenue_share);


--
-- Name: idx_top_items_category_rank; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_top_items_category_rank ON gold.report_top_items USING btree (category_name, item_rank_company);


--
-- Name: idx_top_items_code; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_top_items_code ON gold.report_top_items USING btree (item_code);


--
-- Name: idx_top_items_company_rank; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_top_items_company_rank ON gold.report_top_items USING btree (company, item_rank_company);


--
-- Name: idx_top_items_rank_filter; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_top_items_rank_filter ON gold.report_top_items USING btree (item_rank_company) WHERE (item_rank_company <= 20);


--
-- Name: idx_uin_company_location; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_uin_company_location ON gold.report_uin USING btree (tr_date, company);


--
-- Name: idx_uin_date_payment; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_uin_date_payment ON gold.report_uin USING btree (tr_date, op_type);


--
-- Name: idx_yandex_checknum; Type: INDEX; Schema: gold; Owner: -
--

CREATE INDEX idx_yandex_checknum ON gold.report_yandex USING btree (checknum);


--
-- PostgreSQL database dump complete
--

\unrestrict QK3d73a84OzVUtGOhJRhCVKYHIPDLsb46emvdpWrbbhabQcbqITN9U7TgqbzVPY

