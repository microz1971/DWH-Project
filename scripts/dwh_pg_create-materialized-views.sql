/****** Объект:  View gold.v_report_sip ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_sip AS
WITH MainData AS
         (SELECT S.tr_date
               , L.company
               , L.location_name
               , L.store_name
               , MAX(M.name)                                            AS assistant
               , CASE WHEN I.opcode = '50' THEN I.sumn ELSE -I.sumn END AS sales
               , C.COEFFICIENT
               , C.PERCENT
          FROM silver.acdopdata_sip S
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(S.cashcode::text, 3)::int
                   LEFT JOIN bronze.mol_users M ON M.LOGIN = S.data_value AND M.flag_shop =
                                                                              CASE
                                                                                  WHEN S.SERVER = 'DC1-SRV-KC01'
                                                                                      THEN 'RUDF'
                                                                                  WHEN S.SERVER = 'DC1-SRV-KC03'
                                                                                      THEN 'KZDF'
                                                                                  ELSE 'RUDP'
                                                                                  END
                   LEFT JOIN silver.act_items I ON I.tr_position = S.position_tr AND I.uniq = S.uniq
                   LEFT JOIN bronze.reference_sip_coefficient C ON C.STORE_NAME = L.store_name
          GROUP BY S.tr_date, L.company, L.location_name, L.store_name, I.opcode
                 , I.sumn, C.coefficient, C.percent)
SELECT tr_date,
       company,
       location_name,
       store_name             AS STORE,
       assistant,
       SUM(sales)             AS SALES,
       (SUM(sales) * percent) AS SIP,
       coefficient
FROM MainData M
GROUP BY tr_date,
         company,
         location_name,
         store_name,
         assistant,
         coefficient,
         percent
;
CREATE uniqUE INDEX idx_report_sip_uniq
    ON gold.v_report_sip (tr_date,company,location_name,store,assistant,coefficient)
;
/****** Объект:  View gold.v_dash_sip ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_sip AS
SELECT CONCAT(TO_CHAR(tr_date, 'Month'), ' ', EXTRACT(YEAR from tr_date)) AS PERIOD,
       company,
       CAST(AVG(SIP) as numeric(10, 2))                                   AS AVG_SIP
FROM gold.v_report_sip
GROUP BY CONCAT(TO_CHAR(tr_date, 'Month'), ' ', EXTRACT(YEAR from tr_date)),
         company
;
CREATE uniqUE INDEX idx_dash_sip_uniq
    ON gold.v_dash_sip (company, period)
;
/****** Объект:  View gold.v_dash_promos ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_promos AS
WITH PromoData AS
         (
             -- Агрегируем промо-номера один раз на uniq + POSITION
             SELECT uniq,
                    position_tr,
                    MAX(CASE WHEN data_type = 'PROMODISC' THEN data_value END) AS promo_disc_number
             FROM silver.acdopdata_promo_number
             GROUP BY uniq, position_tr),

     AvoltaAgg AS
         (
             -- Агрегируем AvoltaClub один раз на уровень чека
             SELECT uniq,
                    cashcode,
                    checknum,
                    MAX(CASE WHEN data_type = 'NDISC' THEN data_value END)  AS avolta_level,
                    MAX(CASE WHEN data_type = 'LCUSID' THEN data_value END) AS avolta_id
             FROM silver.acdopdata_avolta_club
             GROUP BY uniq, cashcode, checknum),

     CouponAgg AS
         (
             -- Агрегируем купоны один раз на уровень чека
             SELECT uniq,
                    cashcode,
                    checknum,
                    MAX(CASE
                            WHEN coupon_code = '741123369986' THEN 'Сотрудники и Экипаж 20%'
                            WHEN coupon_code = '741123369987' THEN 'Руководители подразделений 25%'
                            WHEN coupon_code = '741123369988' THEN 'Руководители структур 30%'
                            WHEN coupon_code = '741123369989' THEN 'Акционеры и партнёры 50%'
                            WHEN coupon_code = '0242' THEN 'VIP 15% VKO DP'
                            WHEN coupon_code = '10999' THEN 'VIP АэроРегион 15%'
                            WHEN coupon_code = '741123369990' THEN 'Предзаказ 10%'
                            WHEN coupon_code = '0241' THEN 'Регстаэр ВИП 15% VKO Pilot Shop'
                            WHEN coupon_code = '6051' THEN 'Регстаэр ВИП 20%'
                            WHEN coupon_code = '0217' THEN 'Регстаэр ВИП 25% VKO Pilot Shop'
                            WHEN coupon_code = '6054' THEN 'Регстаэр ВИП 30%'
                            WHEN coupon_code IN ('150200', '150300', '150333', '150400', '150222')
                                THEN 'Регстаэр ВИП 50% VKO T3'
                        END)                                                         AS discount_cards,
                    MAX(CASE WHEN coupon_code LIKE '999%' THEN coupon_code END)      AS vip_voucher,
                    MAX(CASE WHEN coupon_code LIKE 'FANDS%' THEN 'FUN AND SUN' END) AS partner_voucher
             FROM silver.acdopdata_coupons
             GROUP BY uniq, cashcode, checknum),

     ExchangeRates AS
         (SELECT tr_date,
                 MAX(CASE WHEN valcode = 3 THEN nrate END) AS nrate_eur,
                 MAX(CASE WHEN valcode = 5 THEN nrate END) AS nrate_rub,
                 server
          FROM silver.acm_payments
          GROUP BY tr_date, server),

     BaseData AS
         (SELECT ACT.server,
                 ACT.uniq,
                 ACT.cashcode,
                 ACT.sname,
                 ACT.checknum,
                 ACT.shift,
                 ACT.tr_date,
                 TO_CHAR(ACT.tr_time, 'HH24:MI:SS') AS TR_TIME,
                 ACT.name,
                 ACT.code,
                 ACT.bquant,
                 ACT.price,
                 ACT.sumi,
                 ACT.disc_abs,
                 ACT.disc_perc,
                 ACT.sumb,
                 ACT.tr_position,
                 PN.description,
                 AA.avolta_level,
                 AA.avolta_id,
                 CA.discount_cards,
                 CA.vip_voucher,
                 CA.partner_voucher
          FROM silver.act_items ACT
                   LEFT JOIN PromoData PD
                             ON PD.uniq = ACT.uniq AND PD.position_tr = ACT.tr_position
                   LEFT JOIN silver.reference_promo_id PN
                             ON PN.promo_id = PD.promo_disc_number
                                 AND PN.flag_shop = CASE
                                                        WHEN ACT.cashcode::text LIKE '1%' THEN 'RUDP'
                                                        WHEN ACT.cashcode::text LIKE '28%' THEN 'KZDF'
                                                        ELSE 'RUDF'
                                     END
                   LEFT JOIN AvoltaAgg AA
                             ON AA.uniq = ACT.uniq
                                 AND AA.cashcode = ACT.cashcode
                                 AND AA.checknum = ACT.checknum
                   LEFT JOIN CouponAgg CA
                             ON CA.uniq = ACT.uniq
                                 AND CA.cashcode = ACT.cashcode
                                 AND CA.checknum = ACT.checknum
          WHERE (ACT.disc_perc > 0 OR ACT.disc_abs > 0)
            AND ACT.name NOT LIKE '%Товар упакован в cейф-пакет%'
            AND ACT.opcode = 50
            AND PN.description <> 'Скидка на сейф-пакет'),

     Final AS
         (SELECT EXTRACT(YEAR FROM BD.tr_date)                               AS YEAR,
                 'Q' || EXTRACT(QUARTER FROM BD.tr_date)                     AS QUARTER,
                 TO_CHAR(BD.tr_date, 'FMMonth')                              AS MONTH,
                 EXTRACT(WEEK FROM BD.tr_date)                               AS WEEK,
                 L.company                                                   AS COMPANY,
                 L.duty                                                      AS DUTY,
                 L.location_name                                             AS LOCATION,
                 L.store_name                                                AS STORE,
                 BD.tr_date                                                  AS TR_DATE,
                 BD.SERVER,

                 -- Конвертация через CROSS APPLY для упрощения
                 CAST(SUM(BD.PRICE * CONV.PriceFactor) AS numeric(10, 2))    AS SUM_Price_RUB,
                 CAST(SUM(BD.DISC_ABS * CONV.PriceFactor) AS numeric(10, 2)) AS SUM_Discount_RUB,
                 CAST(SUM(BD.SUMB * CONV.PriceFactor) AS numeric(10, 2))     AS SUM_Final_Price_RUB,
                 COUNT(CASE WHEN BD.DISCOUNT_CARDS IS NOT NULL THEN 1 END)   AS QTY_Discount_Cards,
                 CAST(COALESCE(SUM(CASE WHEN BD.DISCOUNT_CARDS IS NOT NULL THEN BD.DISC_ABS * CONV.PriceFactor END),
                               0) AS numeric(10, 2))                         AS SUM_Discount_Cards_RUB,
                 COUNT(CASE WHEN BD.AVOLTA_LEVEL IS NOT NULL THEN 1 END)     AS QTY_Avolta,
                 CAST(COALESCE(SUM(CASE WHEN BD.AVOLTA_LEVEL IS NOT NULL THEN BD.DISC_ABS * CONV.PriceFactor END),
                               0) AS numeric(10, 2))                         AS SUM_Avolta_RUB,
                 COUNT(CASE WHEN BD.VIP_VOUCHER IS NOT NULL THEN 1 END)      AS QTY_VIP_Vouchers,
                 CAST(COALESCE(SUM(CASE WHEN BD.VIP_VOUCHER IS NOT NULL THEN BD.DISC_ABS * CONV.PriceFactor END),
                               0) AS numeric(10, 2))                         AS SUM_VIP_Voucher_RUB,
                 COUNT(CASE WHEN BD.PARTNER_VOUCHER IS NOT NULL THEN 1 END)  AS QTY_Partner_Voucher,
                 CAST(COALESCE(SUM(CASE WHEN BD.PARTNER_VOUCHER IS NOT NULL THEN BD.DISC_ABS * CONV.PriceFactor END),
                               0) AS numeric(10, 2))                         AS SUM_Partner_Voucher_RUB
          FROM BaseData BD
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(BD.CASHcode::text, 3)::int
                   LEFT JOIN ExchangeRates ER ON ER.tr_date = BD.tr_date AND ER.SERVER = BD.SERVER
                   LEFT JOIN LATERAL (
              -- Вычисляем коэффициент конвертации один раз
              SELECT CASE
                         WHEN BD.SERVER = 'DC1-SRV-KC01' THEN COALESCE(ER.NRATE_EUR, 1)
                         WHEN BD.SERVER = 'DC1-SRV-KC03'
                             THEN COALESCE(ER.NRATE_EUR, 1) / NULLIF(COALESCE(ER.NRATE_RUB, 1), 0)
                         ELSE 1
                         END AS PriceFactor
              ) CONV ON TRUE
          GROUP BY L.company,
                   L.duty,
                   L.location_name,
                   L.store_name,
                   BD.tr_date,
                   BD.server)
SELECT *,
       (SUM_Discount_RUB - SUM_Discount_Cards_RUB - SUM_Avolta_RUB - SUM_VIP_Voucher_RUB -
        SUM_Partner_Voucher_RUB) AS SUM_PROMO_RUB
FROM Final
;
CREATE uniqUE INDEX idx_dash_promos_uniq ON gold.v_dash_promos (Company, Duty, LOCATION, STORE, TR_DATE, server)
;
/****** Объект:  View gold.v_dash_ptw_currency_companies_ru ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_ptw_currency_companies_ru AS
WITH InitialCalculation AS (
    SELECT P.vc_type,
           L.company,
           SUM(P.sumn)   AS val_sum,
           COUNT(P.sumn) AS val_count
    FROM silver.acm_payments P
             LEFT JOIN bronze.reference_locations L
                       ON L.store_code = LEFT(P.cashcode::text, 3)::int
    WHERE P.cashcode::text NOT LIKE '28%'
    GROUP BY P.vc_type, L.company
)
SELECT company                                                              AS company,
       vc_type                                                              AS currency,
       val_sum                                                              AS sum_by_curr_type,
       val_count                                                            AS qty_by_curr_type,
       ROUND(((val_sum::double precision / SUM(val_sum) OVER()) * 100)::numeric, 2)     AS share_sum_by_curr_type,
       ROUND(((val_count::double precision / SUM(val_count) OVER()) * 100)::numeric, 2) AS share_usage_by_curr_type
FROM InitialCalculation
;
CREATE uniqUE INDEX idx_dash_ptw_currency_companies_ru_uniq
    ON gold.v_dash_ptw_currency_companies_ru (company, currency)
;
/****** Объект:  View gold.v_dash_ptw_currency_month_dynamic_kz ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_ptw_currency_month_dynamic_kz AS
WITH InitialCalculation AS
         (SELECT vc_type
               , DATE_TRUNC('month', tr_date) AS DATE
               , SUM(sumn)                    AS VAL_SUM
               , COUNT(sumn)                  AS VAL_COUNT
          FROM silver.acm_payments
          WHERE cashcode::text LIKE '28%'
          GROUP BY vc_type, DATE_TRUNC('month', tr_date))
SELECT DATE                                                                              AS MONTH,
       VC_TYPE                                                                           AS CURRENCY,
       VAL_SUM                                                                           AS SUM_BY_CURR_TYPE,
       VAL_COUNT                                                                         AS QTY_BY_CURR_TYPE,
       ROUND(((val_sum::double precision / SUM(val_sum) OVER ()) * 100)::numeric, 2)     AS share_sum_by_curr_type,
       ROUND(((val_count::double precision / SUM(val_count) OVER ()) * 100)::numeric, 2) AS share_usage_by_curr_type
FROM InitialCalculation
;
CREATE uniqUE INDEX idx_dash_ptw_currency_month_dynamic_kz_uniq
    ON gold.v_dash_ptw_currency_month_dynamic_kz (currency, month)
;
/****** Объект:  View gold.v_dash_ptw_currency_month_dynamic_ru ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_ptw_currency_month_dynamic_ru AS
WITH InitialCalculation AS
         (SELECT vc_type
               , DATE_TRUNC('month', tr_date) AS DATE
               , SUM(sumn)                    AS VAL_SUM
               , COUNT(sumn)                  AS VAL_COUNT
          FROM silver.acm_payments
          WHERE cashcode::text NOT LIKE '28%'
          GROUP BY vc_type, DATE_TRUNC('month', tr_date)
         )
SELECT DATE    AS MONTH,
       VC_TYPE AS CURRENCY,
       VAL_SUM AS SUM_BY_CURR_TYPE,
       VAL_COUNT AS QTY_BY_CURR_TYPE,
       ROUND(((val_sum::double precision / SUM(val_sum) OVER ()) * 100)::numeric, 2)     AS share_sum_by_curr_type,
       ROUND(((val_count::double precision / SUM(val_count) OVER ()) * 100)::numeric, 2) AS share_usage_by_curr_type
FROM InitialCalculation
;
CREATE uniqUE INDEX idx_dash_ptw_currency_month_dynamic_ru_uniq
    ON gold.v_dash_ptw_currency_month_dynamic_ru (currency, month)
;
/****** Объект:  View gold.v_dash_ptw_currency_usage_kz ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_ptw_currency_usage_kz AS
WITH InitialCalculation AS
         (SELECT vc_type
               , SUM(sumn)   AS val_sum
               , COUNT(sumn) AS val_count
          FROM silver.acm_payments
          WHERE cashcode::text LIKE '28%'
          GROUP BY vc_type)
SELECT vc_type                                                                           AS CURR_TYPE,
       val_sum                                                                           AS SUM_BY_CURR_TYPE,
       val_count                                                                         AS QTY_BY_CURR_TYPE,
       SUM(VAL_SUM) OVER ()                                                              AS TOTAL_IN_KZT,
       SUM(VAL_COUNT) OVER ()                                                            AS TOTAL_QTY,
       ROUND(((val_sum::double precision / SUM(val_sum) OVER ()) * 100)::numeric, 2)     AS share_sum_by_curr_type,
       ROUND(((val_count::double precision / SUM(val_count) OVER ()) * 100)::numeric, 2) AS share_usage_by_curr_type
FROM InitialCalculation;
CREATE uniqUE INDEX idx_dash_ptw_currency_usage_kz_uniq
    ON gold.v_dash_ptw_currency_usage_kz (CURR_TYPE)
;
/****** Объект:  View gold.v_dash_ptw_currency_usage_ru ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_ptw_currency_usage_ru AS
WITH InitialCalculation AS
         (SELECT vc_type
               , SUM(sumn)   AS val_sum
               , COUNT(sumn) AS val_count
          FROM silver.acm_payments
          WHERE cashcode::text NOT LIKE '28%'
          GROUP BY vc_type)
SELECT vc_type                                                                           AS CURR_TYPE,
       val_sum                                                                           AS SUM_BY_CURR_TYPE,
       val_count                                                                         AS QTY_BY_CURR_TYPE,
       SUM(VAL_SUM) OVER ()                                                              AS TOTAL_IN_RUB,
       SUM(VAL_COUNT) OVER ()                                                            AS TOTAL_QTY,
       ROUND(((val_sum::double precision / SUM(val_sum) OVER ()) * 100)::numeric, 2)     AS share_sum_by_curr_type,
       ROUND(((val_count::double precision / SUM(val_count) OVER ()) * 100)::numeric, 2) AS share_usage_by_curr_type
FROM InitialCalculation;
CREATE uniqUE INDEX idx_dash_ptw_currency_usage_ru_uniq
    ON gold.v_dash_ptw_currency_usage_ru (CURR_TYPE)
;
/****** Объект:  View gold.v_dash_yandex ***DONE***/
CREATE MATERIALIZED VIEW gold.v_dash_yandex AS
WITH yandex_main AS (
    SELECT
        EXTRACT(YEAR FROM M.tr_date) AS year,
        'Q' || EXTRACT(QUARTER FROM M.tr_date) AS quarter,
        TO_CHAR(M.tr_date, 'FMMonth') AS month,
        EXTRACT(WEEK FROM M.tr_date) AS week,
        EXTRACT(DAY FROM M.tr_date) AS day,
        M.*,
        COALESCE(Y.payment_type, 'СБП') AS value
    FROM silver.acm_payments M
             LEFT JOIN silver.acdopdata_yandex Y ON Y.uniq = M.uniq
    WHERE M.chr = 'YP'
),
     Final AS
         (
             SELECT
                 L.location_name,
                 YEAR,
                 QUARTER,
                 MONTH,
                 WEEK,
                 DAY,
                 COALESCE(SUM(CASE WHEN opcode = 70 THEN sumn END), 0) AS SALES,
                 COALESCE(SUM(CASE WHEN opcode = 74 THEN sumn END), 0) AS REFUNDS,
                 COALESCE(SUM(CASE WHEN opcode = 70 THEN 1 END), 0) AS qty_sales,
                 COALESCE(SUM(CASE WHEN opcode = 74 THEN 1 END), 0) AS qty_refunds,
                 COALESCE(SUM(CASE WHEN opcode = 70 AND value = 'ЯНДЕКС СПЛИТ'THEN sumn END), 0) AS SALES_SPLIT,
                 COALESCE(SUM(CASE WHEN opcode = 70 AND value = 'ЯНДЕКС СПЛИТ'THEN 1 END), 0) AS qty_sales_SPLIT,
                 COALESCE(SUM(CASE WHEN opcode = 74 AND value = 'ЯНДЕКС СПЛИТ' THEN sumn END), 0) AS REFUNDS_SPLIT,
                 COALESCE(SUM(CASE WHEN opcode = 74 AND value = 'ЯНДЕКС СПЛИТ' THEN 1 END), 0) AS qty_refunds_SPLIT,
                 COALESCE(SUM(CASE
                                  WHEN opcode = 70 THEN sumn
                                  WHEN opcode = 74 THEN -sumn
                                  ELSE 0
                     END), 0) AS REVENUE,
                 COALESCE(SUM(CASE
                                  WHEN opcode = 70 THEN 1
                                  WHEN opcode = 74 THEN -1
                                  ELSE 0
                     END), 0) AS QTY_REVENUE,
                 COALESCE(SUM(CASE
                                  WHEN opcode = 70 AND value = 'ЯНДЕКС СПЛИТ' THEN sumn
                                  WHEN opcode = 74 AND value = 'ЯНДЕКС СПЛИТ'  THEN -sumn
                                  ELSE 0
                     END), 0) AS REVENUE_SPLIT,
                 COALESCE(SUM(CASE
                                  WHEN opcode = 70 AND value = 'ЯНДЕКС СПЛИТ' THEN 1
                                  WHEN opcode = 74 AND value = 'ЯНДЕКС СПЛИТ' THEN -1
                                  ELSE 0
                     END), 0) AS QTY_REVENUE_SPLIT,

                 COALESCE(CAST(SUM(CASE WHEN value = 'ЯНДЕКС СПЛИТ' AND opcode = 70 THEN sumn * 0.043 END) as numeric(10,2)), 0) AS SPLIT_COMMISSION,
                 COALESCE(CAST(SUM(CASE WHEN value = 'СБП' AND opcode = 70 THEN sumn * 0.004 END) as numeric(10,2)), 0) AS FSP_COMMISSION
             FROM
                 yandex_main M
                     LEFT JOIN bronze.reference_locations L on L.store_code = LEFT(M.CASHcode::text, 3)::int
             GROUP BY
                 L.location_name, YEAR,QUARTER,MONTH,WEEK,DAY
         )
SELECT
    location_name,
    YEAR,
    QUARTER,
    MONTH,
    WEEK,
    DAY,
    SALES,
    REFUNDS,
    qty_sales,
    qty_refunds,
    SALES_SPLIT,
    REFUNDS_SPLIT,
    qty_sales_SPLIT,
    qty_refunds_SPLIT,
    REVENUE,
    QTY_REVENUE,
    REVENUE_SPLIT,
    QTY_REVENUE_SPLIT,
    CASE
        WHEN REVENUE > 0 THEN COALESCE(CAST(REVENUE/NULLIF(QTY_REVENUE, 0) as numeric(10,2)), 0)
        ELSE 0
        END AS AVERAGE_SUM_FSP,
    CASE
        WHEN REVENUE_SPLIT > 0 THEN COALESCE(CAST(REVENUE_SPLIT/NULLIF(QTY_REVENUE_SPLIT, 0) as numeric(10,2)), 0)
        ELSE 0
        END AS AVERAGE_SUM_SPLIT,
    SPLIT_COMMISSION,
    FSP_COMMISSION
FROM
    Final
;
CREATE uniqUE INDEX idx_dash_yandex_uniq
    ON gold.v_dash_yandex (location_name, YEAR, QUARTER, MONTH, WEEK, DAY)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_months ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_months AS
SELECT L.company
     , L.duty
     , R.tr_type
     , DATE_TRUNC('month', R.date_beg) AS period_month
     , SUM(R.sumn)                     AS sun_national_curr
     , COUNT(R.tr_type)                AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.company
       , L.duty
       , R.tr_type
       , DATE_TRUNC('month', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_months_uniq
    ON gold.v_graphs_cot_sales_and_refunds_months (company, duty, tr_type, period_month)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_pos_months ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_pos_months AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.cashcode
     , R.tr_type
     , DATE_TRUNC('month', R.date_beg) AS period_month
     , SUM(R.sumn)                     AS sun_national_curr
     , COUNT(R.tr_type)                AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.company
       , L.duty
       , L.store_name
       , R.cashcode
       , R.tr_type
       , DATE_TRUNC('month', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_pos_months_uniq
    ON gold.v_graphs_cot_sales_and_refunds_pos_months (company, duty, store_name, cashcode, tr_type, period_month)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_pos_weeks ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_pos_weeks AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.cashcode
     , R.tr_type
     , EXTRACT(WEEK FROM R.date_beg)  AS week_number
     , DATE_TRUNC('week', R.date_beg) AS period_week
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.company
       , L.duty
       , L.store_name
       , R.cashcode
       , R.tr_type
       , EXTRACT(WEEK FROM R.date_beg)
       , DATE_TRUNC('week', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_pos_weeks_uniq
    ON gold.v_graphs_cot_sales_and_refunds_pos_weeks (company, duty, store_name, cashcode, tr_type, period_week)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_pos_years ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_pos_years AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.cashcode
     , R.tr_type
     , DATE_TRUNC('year', R.date_beg) AS period_year
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.company
       , L.duty
       , L.store_name
       , R.cashcode
       , R.tr_type
       , DATE_TRUNC('year', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_pos_years_uniq
    ON gold.v_graphs_cot_sales_and_refunds_pos_years (company, duty, store_name, cashcode, tr_type, period_year)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_shops_months ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_shops_months AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.tr_type
     , DATE_TRUNC('month', R.date_beg) AS period_month
     , SUM(R.sumn)                     AS sun_national_curr
     , COUNT(R.tr_type)                AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.company
       , L.duty
       , L.store_name
       , R.tr_type
       , DATE_TRUNC('month', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_shops_months_uniq
    ON gold.v_graphs_cot_sales_and_refunds_shops_months (company, duty, store_name, tr_type, period_month)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_shops_weeks ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_shops_weeks AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.tr_type
     , EXTRACT(WEEK FROM R.date_beg)  AS week_number
     , DATE_TRUNC('week', R.date_beg) AS period_week
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.Company
       , L.Duty
       , L.store_name
       , R.tr_type
       , EXTRACT(WEEK FROM R.date_beg)
       , DATE_TRUNC('week', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_shops_weeks_uniq
    ON gold.v_graphs_cot_sales_and_refunds_shops_weeks (company, duty, store_name, tr_type, period_week)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_shops_years ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_shops_years AS
SELECT L.company
     , L.duty
     , L.store_name
     , R.tr_type
     , DATE_TRUNC('year', R.date_beg) AS period_year
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.Company
       , L.Duty
       , L.store_name
       , R.tr_type
       , DATE_TRUNC('year', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_shops_years_uniq
    ON gold.v_graphs_cot_sales_and_refunds_shops_years (company, duty, store_name, tr_type, period_year)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_weeks ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_weeks AS
SELECT L.company
     , L.duty
     , R.tr_type
     , EXTRACT(WEEK FROM R.date_beg)  AS week_number
     , DATE_TRUNC('week', R.date_beg) AS period_week
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.Company
       , L.Duty
       , R.tr_type
       , EXTRACT(WEEK FROM R.date_beg)
       , DATE_TRUNC('week', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_weeks_uniq
    ON gold.v_graphs_cot_sales_and_refunds_weeks (company, duty, tr_type, period_week)
;
/****** Объект:  View gold.v_graphs_cot_sales_and_refunds_years ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_cot_sales_and_refunds_years AS
SELECT L.company
     , L.duty
     , R.tr_type
     , DATE_TRUNC('year', R.date_beg) AS period_year
     , SUM(R.sumn)                    AS sun_national_curr
     , COUNT(R.tr_type)               AS qty_total_receipts
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
GROUP BY L.Company
       , L.Duty
       , R.tr_type
       , DATE_TRUNC('year', R.date_beg)
;
CREATE uniqUE INDEX idx_graphs_cot_sales_and_refunds_years_uniq
    ON gold.v_graphs_cot_sales_and_refunds_years (company, duty, tr_type, period_year)
;
/****** Объект:  View gold.v_graphs_tr_avg_bill ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_tr_avg_bill AS
WITH ItemData AS
         (SELECT L.company,
                 L.duty,
                 DATE_TRUNC('month', I.tr_date) AS datebeg,
                 I.pricetypename,
                 I.sumn,
                 I.uniq
          FROM silver.act_items I
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(I.cashcode::text, 3)::int
          WHERE I.op_type = 'Продажа')
SELECT I.company,
       I.duty,
       I.datebeg,
       I.pricetypename,
       CAST(AVG(I.sumn) as numeric(10, 2)) AS avg_receipt
FROM ItemData I
GROUP BY I.company, I.duty, I.datebeg, I.pricetypename
;
CREATE uniqUE INDEX idx_graphs_tr_avg_bill_uniq
    ON gold.v_graphs_tr_avg_bill (company, duty, datebeg, pricetypename)
;
/****** Объект:  View gold.v_graphs_tr_refunds ***DONE***/
CREATE MATERIALIZED VIEW gold.v_graphs_tr_refunds AS
WITH MainData AS
         (SELECT L.company,
                 L.duty,
                 SUM(CASE WHEN R.tr_type = 'Продажа' THEN 1 END) AS qty_sales,
                 SUM(CASE WHEN R.tr_type = 'Возврат' THEN 1 END) AS qty_refunds
          FROM silver.acc_receipts R
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
          GROUP BY L.company,
                   L.duty)
SELECT company,
       duty,
       qty_sales,
       qty_refunds,
       CAST((qty_refunds * 100.0 / qty_sales) as numeric(5, 2)) AS refunds_shares
FROM MainData
;
CREATE uniqUE INDEX idx_graphs_tr_refunds_uniq
    ON gold.v_graphs_tr_refunds (company, duty)
;
/****** Объект:  View gold.v_history_dash ***DONE***/
CREATE MATERIALIZED VIEW gold.v_history_dash AS
WITH AllCities AS
         (SELECT DISTINCT city
          FROM bronze.reference_locations
          WHERE city IS NOT NULL),
     AllPriceTypes AS
         (SELECT DISTINCT pricetypename
          FROM silver.act_items
          WHERE pricetypename IS NOT NULL),
-- Декартово произведение: все города × все типы цен
     AllCombinations AS
         (SELECT C.city, PT.pricetypename
          FROM AllCities C
                   CROSS JOIN AllPriceTypes PT),
-- Реальные данные
     ActualData AS
         (SELECT L.city,
                 I.pricetypename,
                 COUNT(DISTINCT I.uniq) AS qty_receipts,
                 SUM(I.sumn)            AS total_in_national_curr
          FROM silver.act_items I
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(I.CASHcode::text, 3)::int
          WHERE I.opcode = 50
          GROUP BY L.city, I.pricetypename)
SELECT AC.city,
       AC.pricetypename,
       COALESCE(AD.qty_receipts, 0)           AS qty_receipts,
       COALESCE(AD.total_in_national_curr, 0) AS total_in_national_curr
FROM AllCombinations AC
         LEFT JOIN ActualData AD
                   ON AD.city = AC.city
                       AND AD.pricetypename = AC.pricetypename
;
CREATE uniqUE INDEX idx_history_dash_uniq
    ON gold.v_history_dash (city, pricetypename)
;
/****** Объект:  View gold.v_history_table ***DONE***/
CREATE MATERIALIZED VIEW gold.v_history_table AS
WITH AllCities AS
         (SELECT DISTINCT city
          FROM bronze.reference_locations
          WHERE city IS NOT NULL),
     AllPriceTypes AS
         (SELECT DISTINCT pricetypename
          FROM silver.act_items
          WHERE pricetypename IS NOT NULL),
-- Декартово произведение: все города × все типы цен
     AllCombinations AS
         (SELECT C.city, PT.pricetypename
          FROM AllCities C
                   CROSS JOIN AllPriceTypes PT),
-- Реальные данные
     ActualData AS
         (SELECT I.tr_date,
                 L.city,
                 I.pricetypename,
                 COUNT(DISTINCT I.uniq) AS qty_receipts,
                 COUNT(I.code)          AS qty_items,
                 SUM(I.sumn)            AS total_in_national_curr
          FROM silver.act_items I
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(I.CASHcode::text, 3)::int
          WHERE I.OPcode = 50
          GROUP BY L.city, I.pricetypename, I.tr_date)
SELECT AD.tr_date,
       AC.city,
       AC.pricetypename,
       COALESCE(AD.qty_receipts, 0)           AS qty_receipts,
       COALESCE(AD.qty_items, 0)              AS qty_items,
       COALESCE(AD.total_in_national_curr, 0) AS total_in_national_curr
FROM AllCombinations AC
         LEFT JOIN ActualData AD
                   ON AD.city = AC.city
                       AND AD.pricetypename = AC.pricetypename
;
CREATE uniqUE INDEX idx_history_table_uniq
    ON gold.v_history_table (city, pricetypename, tr_date)
;
/****** Объект:  View gold.v_pa_report_abc ***DONE***/
CREATE MATERIALIZED VIEW gold.v_pa_report_abc AS
WITH ExchangeRate AS
         (
             -- 1. Средний курс для DCA (как в предыдущих запросах)
             SELECT AVG(P.nrate) AS AVG_RATE_KZT_TO_RUB
             FROM silver.acm_payments P
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.CASHcode::text, 3)::int
             WHERE L.company = 'DCA' AND P.valcode = 5
         ),
     CategorySales AS
         (
             -- 2. Считаем выручку по каждой категории (в рублях)
             SELECT
                 L.company,
                 C.category_root,
                 SUM(CASE
                         WHEN R.tr_type = 'Продажа' THEN
                             CASE WHEN L.company = 'DCA' THEN I.sumn / ER.AVG_RATE_KZT_TO_RUB ELSE I.sumn END
                         ELSE 0
                     END) AS revenue_rub
             FROM silver.acc_receipts R
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
                      LEFT JOIN silver.act_items I ON I.uniq = R.uniq
                      LEFT JOIN bronze.reference_item_category C ON C.item_code = I.code::text
                      CROSS JOIN ExchangeRate ER
             WHERE R.tr_type = 'Продажа'
               AND C.category_root IS NOT NULL
             GROUP BY L.company, C.category_root
         ),
     CumulativeData AS
         (
             -- 3. Магия ABC: считаем накопительный итог
             SELECT
                 company,
                 category_root,
                 revenue_rub,

                 -- Общая выручка компании (для расчёта процентов)
                 SUM(revenue_rub) OVER(PARTITION BY company) AS total_company_revenue,

                 -- Накопительная выручка (сортируем от самой прибыльной категории к наименьшей)
                 SUM(revenue_rub) OVER(
                     PARTITION BY company
                     ORDER BY revenue_rub DESC, category_root -- Вторичная сортировка для стабильности при равных суммах
                     ROWS UNBOUNDED PRECEDING
                     ) AS cumulative_revenue

             FROM CategorySales
         ),
     ABC_Classified AS
         (
             -- 4. Присваиваем класс A, B или C
             SELECT
                 company,
                 category_root,
                 CAST(revenue_rub as numeric(18,2)) AS revenue_rub,

                 -- Доля этой категории в выручке компании
                 CAST((revenue_rub * 100.0 / total_company_revenue) as numeric(5,2)) AS share_in_company_pct,

                 -- Накопительная доля (именно по ней определяем группу)
                 CAST((cumulative_revenue * 100.0 / total_company_revenue) as numeric(5,2)) AS cumulative_pct,

                 CASE
                     WHEN (cumulative_revenue * 100.0 / total_company_revenue) <= 80.0 THEN 'A'
                     WHEN (cumulative_revenue * 100.0 / total_company_revenue) <= 95.0 THEN 'B'
                     ELSE 'C'
                     END AS abc_group
             FROM CumulativeData
         )
-- 5. Финальный вывод (отсортирован по группе и выручке)
SELECT
    company,
    abc_group,
    category_root,
    revenue_rub,
    share_in_company_pct,
    cumulative_pct
FROM ABC_Classified
;
CREATE uniqUE INDEX idx_pa_report_abc_uniq
    ON gold.v_pa_report_abc (company, abc_group, category_root)
;
/****** Объект:  View gold.v_pa_report_abc_paretto ***DONE***/
CREATE MATERIALIZED VIEW gold.v_pa_report_abc_paretto AS

WITH ExchangeRate AS
         (
             -- 1. Средний курс для DCA (как в предыдущих запросах)
             SELECT AVG(P.nrate) AS avg_rate_kzt_to_rub
             FROM silver.acm_payments P
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.cashcode::text, 3)::int
             WHERE L.company = 'DCA'
               AND P.valcode = 5),
     CategorySales AS
         (
             -- 2. Считаем выручку по каждой категории (в рублях)
             SELECT L.company,
                    C.category_root,
                    SUM(CASE
                            WHEN R.tr_type = 'Продажа' THEN
                                CASE WHEN L.company = 'DCA' THEN I.sumn / ER.avg_rate_kzt_to_rub ELSE I.sumn END
                            ELSE 0
                        END) AS revenue_rub
             FROM silver.acc_receipts R
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.CASHcode::text, 3)::int
                      LEFT JOIN silver.act_items I ON I.uniq = R.uniq
                      LEFT JOIN bronze.reference_item_category C ON C.item_code = I.code::text
                      CROSS JOIN ExchangeRate ER
             WHERE R.tr_type = 'Продажа'
               AND C.category_root IS NOT NULL
             GROUP BY L.company, C.category_root),
     CumulativeData AS
         (
             -- 3. Магия ABC: считаем накопительный итог
             SELECT Company,
                    category_root,
                    revenue_rub,
                    -- Общая выручка компании (для расчёта процентов)
                    SUM(revenue_rub) OVER (PARTITION BY company) AS total_company_revenue,
                    -- Накопительная выручка (сортируем от самой прибыльной категории к наименее)
                    SUM(revenue_rub) OVER (
                        PARTITION BY company
                        ORDER BY revenue_rub DESC, category_root -- Вторичная сортировка для стабильности при равных суммах
                        ROWS UNBOUNDED PRECEDING
                        )                                        AS cumulative_revenue

             FROM CategorySales),
     ABC_Classified AS
         (
             -- 4. Присваиваем класс A, B или C
             SELECT company,
                    category_root,
                    CAST(revenue_rub as numeric(18, 2))                                         AS revenue_rub,
                    -- Доля этой категории в выручке компании
                    CAST((revenue_rub * 100.0 / total_company_revenue) as numeric(5, 2))        AS share_in_company_pct,
                    -- Накопительная доля (именно по ней определяем группу)
                    CAST((cumulative_revenue * 100.0 / total_company_revenue) as numeric(5, 2)) AS cumulative_pct,
                    CASE
                        WHEN (cumulative_revenue * 100.0 / total_company_revenue) <= 80.0 THEN 'A'
                        WHEN (cumulative_revenue * 100.0 / total_company_revenue) <= 95.0 THEN 'B'
                        ELSE 'C'
                        END                                                                     AS abc_group
             FROM CumulativeData),
     ABC_Summary AS (
         -- Берём результат предыдущего запроса
         SELECT Company,
                abc_group,
                COUNT(category_root) AS qty_categories,
                SUM(REVENUE_RUB)     AS total_revenue_group
         FROM ABC_Classified
         GROUP BY company, abc_group)
SELECT company,
       abc_group,
       qty_categories,
       CAST(qty_categories * 100.0 / SUM(qty_categories) OVER (PARTITION BY company) as numeric(5, 2))           AS pct_category,
       CAST(total_revenue_group as numeric(18, 2))                                                               AS revenue_by_group,
       CAST(total_revenue_group * 100.0 /
            SUM(total_revenue_group) OVER (PARTITION BY Company) as numeric(5, 2))                               AS pct_revenue
FROM ABC_Summary
;
CREATE uniqUE INDEX idx_pa_report_abc_pareto_uniq
    ON gold.v_pa_report_abc_paretto (company, abc_group)
;
/****** Объект:  View gold.v_pa_report_sales_velocity ***DONE***/
CREATE MATERIALIZED VIEW gold.v_pa_report_sales_velocity AS

WITH ExchangeRate AS
         (
             -- 1. Считаем средний курс для DCA (Тенге -> Рубли)
             SELECT AVG(P.nrate) AS AVG_RATE_KZT_TO_RUB
             FROM silver.acm_payments P
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.CASHcode::text, 3)::int
             WHERE L.company = 'DCA'
               AND P.valcode = 5 -- Код тенге
         ),
     SalesVelocity AS
         (
             -- 2. Считаем скорость и выручку, конвертируя DCA в рубли
             SELECT L.company,
                    I.code                                                         AS sku_code,
                    I.name                                                         AS sku_name,
                    -- Физические штуки (валюта не важна, но считаем честно)
                    SUM(CASE WHEN R.tr_type = 'Продажа' THEN I.bquant ELSE 0 END) AS total_qty_sold,
                    -- Дней, когда были продажи этого товара
                    COUNT(DISTINCT CAST(R.date_beg AS DATE))                       AS active_days,
                    -- Выручка в РУБЛЯХ (с конвертацией для DCA)
                    SUM(CASE
                            WHEN R.tr_type = 'Продажа' THEN
                                CASE
                                    WHEN L.company = 'DCA' THEN I.sumn / ER.avg_rate_kzt_to_rub
                                    ELSE I.sumn
                                    END
                            ELSE 0
                        END)                                                       AS revenue_rub
             FROM silver.acc_receipts R
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.cashcode::text, 3)::int
                      LEFT JOIN silver.act_items I ON I.uniq = R.uniq
                      CROSS JOIN ExchangeRate ER -- "Приклеиваем" курс ко всем строкам
             WHERE R.tr_type = 'Продажа'
               AND I.code IS NOT NULL
               AND I.code NOT IN
                   ('138994', '138996', '300042', '138995', '253261', '253260', '253262', '297961', '306432', '306431',
                    '306430', '239839',
                    '297962', '239838', '239837')
               AND R.date_beg >= CURRENT_DATE - INTERVAL '30 days'
             GROUP BY L.company,
                      I.code,
                      I.name)
-- 3. Финальный расчёт скорости и ранжирование
SELECT company,
       sku_code,
       sku_name,
       total_qty_sold,
       CAST(revenue_rub as numeric(18, 2))                                                                           AS revenue_rub,
       active_days,
       -- ГЛАВНАЯ МЕТРИКА: Средняя скорость продаж в день (штук)
       CAST((CAST(total_qty_sold AS DOUBLE PRECISION) / NULLIF(active_days, 0)) as numeric(10, 2))                   AS avg_sales_velocity_day,
       -- Ранг по скорости внутри компании (1 = самый быстро продаваемый)
       RANK()
       OVER (PARTITION BY company ORDER BY (CAST(total_qty_sold AS DOUBLE PRECISION) / NULLIF(active_days, 0)) DESC) AS velocity_rank --(1 = самый быстро продаваемый)
FROM SalesVelocity
WHERE active_days > 0 -- Убираем товары, которые ни разу не продавались за период
;
CREATE UNIQUE INDEX idx_sales_velocity_uniq ON gold.v_pa_report_sales_velocity (company, sku_code);
;
/****** Объект:  View gold.v_pa_rep_top20scu ***DONE***/
CREATE MATERIALIZED VIEW gold.v_pa_report_top20scu AS

WITH ExchangeRate AS
         (
             -- 1. Считаем средний курс для DCA (Тенге -> Рубли)
             SELECT AVG(P.nrate) AS avg_rate_kzt_to_rub
             FROM silver.acm_payments P
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.cashcode::text, 3)::int
             WHERE L.company = 'DCA'
               AND P.valcode = 5),
     SKUSales AS
         (
             -- 2. Агрегируем продажи, сразу конвертируя DCA в рубли
             SELECT L.company,
                    I.code                                                         AS sku_code,
                    I.name                                                         AS sku_name,
                    C.category_root                                                AS category_name,
                    -- Конвертация: если DCA, делим на курс (или умножай, если курс хранится как "рублей за 1 тенге")
                    SUM(CASE
                            WHEN R.tr_type = 'Продажа' THEN
                                CASE
                                    WHEN L.company = 'DCA' THEN I.sumn / ER.avg_rate_kzt_to_rub
                                    ELSE I.sumn
                                    END
                            ELSE 0
                        END)                                                       AS revenue_rub,
                    SUM(CASE WHEN R.tr_type = 'Продажа' THEN I.bquant ELSE 0 END) AS qty,
                    COUNT(DISTINCT R.uniq)                                         AS receipts_with_item
             FROM silver.acc_receipts R
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.cashcode::text, 3)::int
                      LEFT JOIN silver.act_items I ON I.uniq = R.uniq
                      LEFT JOIN bronze.reference_item_category C ON C.item_code = I.code::text
                      CROSS JOIN ExchangeRate ER -- "Приклеиваем" средний курс ко всем строкам
             WHERE R.tr_type = 'Продажа'
               AND I.code IS NOT NULL
               AND I.code NOT IN
                   ('138994', '138996', '300042', '138995', '253261', '253260', '253262', '297961', '306432', '306431',
                    '306430', '239839',
                    '297962', '239838', '239837')
             GROUP BY L.company,
                      C.category_root,
                      I.code,
                      I.name),
     RankedData AS
         (
             -- 3. Добавляем рейтинги уже на основе выручки в РУБЛЯХ
             SELECT company,
                    sku_code,
                    sku_name,
                    category_name,
                    revenue_rub,
                    qty,
                    receipts_with_item,
                    CASE WHEN QTY > 0 THEN revenue_rub / qty ELSE 0 END                           AS avg_price_rub,
                    -- 🏆 Рейтинг по всей группе компаний (теперь всё в одной валюте!)
                    RANK() OVER (ORDER BY revenue_rub DESC)                                       AS group_rank,
                    -- 🏆 Рейтинг внутри конкретной компании
                    RANK() OVER (PARTITION BY company ORDER BY revenue_rub DESC)                  AS company_rank,
                    -- 📊 Доля этого SKU в общей выручке компании (в рублях)
                    revenue_rub * 100.0 / NULLIF(SUM(revenue_rub) OVER (PARTITION BY company), 0) AS share_in_company
             FROM SKUSales)
-- 4. Финальная выборка
SELECT company,
       SKU_code,
       sku_name,
       category_name,
       CAST(revenue_rub as numeric(18, 2))     AS revenue_rub,
       qty,
       CAST(avg_price_rub as numeric(18, 2))   AS avg_price_rub,
       group_rank                              AS sku_rank_over_group,
       company_rank                            AS sku_rank_over_company,
       CAST(share_in_company as numeric(5, 2)) AS pct_revenue_share
FROM RankedData
WHERE
   -- Показываем товар, если он в ТОП-20 по ГРУППЕ или в ТОП-20 по своей КОМПАНИИ
    group_rank <= 20
   OR company_rank <= 20
;
CREATE UNIQUE INDEX idx_pa_report_top20scu_uniq ON gold.v_pa_report_top20scu (company, sku_code, sku_name, category_name);
;
/****** Объект:  View gold.v_report_cashiers ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_cashiers AS
SELECT L.company
     , L.location_name
     , U.name
     , R.date_beg
     , COUNT(CASE WHEN R.tr_type = 'Продажа' THEN R.checknum END)         AS qty_of_sales
     , COUNT(CASE WHEN R.tr_type != 'Продажа' THEN R.checknum END)        AS qty_of_refunds
     , COALESCE(SUM(CASE WHEN R.tr_type = 'Продажа' THEN R.sumn END), 0)  AS sum_of_sales_nc
     , COALESCE(SUM(CASE WHEN R.tr_type != 'Продажа' THEN R.sumn END), 0) AS sum_of_refunds_nc
FROM silver.acc_receipts R
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(R.cashcode::text, 3)::int
         INNER JOIN bronze.mol_users U ON U.code = R.scode
    AND U.flag_shop = CASE
                          WHEN R.cashcode::text like '1%' THEN 'RUDF'
                          WHEN R.cashcode::text like '28%' THEN 'KZDF'
                          ELSE 'RUDP'
        END
GROUP BY L.company, L.location_name, U.name, R.date_beg
;
CREATE UNIQUE INDEX idx_report_cashiers_uniq ON gold.v_report_cashiers (company, location_name, name, date_beg);
;
/****** Объект:  View gold.v_report_categories ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_categories AS
WITH ExchangeRates AS
         (SELECT tr_date,
                 MAX(CASE WHEN valcode = 3 THEN nrate END) AS nrate_eur,
                 MAX(CASE WHEN valcode = 5 THEN nrate END) AS nrate_rub,
                 server
          FROM silver.acm_payments
          GROUP BY tr_date, server),
     BaseData AS
         (SELECT L.company,
                 L.location_name,
                 L.store_name,
                 I.server,
                 I.tr_date,
                 COALESCE(CAST(C.category_root as text), 'Без Кода') AS category_name,
                 SUM(I.bquant)                                       AS qty,
                 SUM(I.sumi)                                         AS total
          FROM silver.act_items I
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(I.cashcode::text, 3)::int
                   LEFT JOIN bronze.reference_item_category C ON C.item_code = I.code::text
          WHERE I.name NOT LIKE '%cейф-пакет%'
            AND I.code NOT IN ('138996', '138994')
            AND I.OPcode = 50
          GROUP BY L.company,
                   L.location_name,
                   L.store_name,
                   I.server,
                   I.tr_date,
                   C.category_root)
SELECT BD.company,
       BD.location_name,
       BD.store_name,
       BD.tr_date,
       BD.category_name,
       BD.qty,
       CASE
           WHEN BD.server = 'DC1-SRV-KC01' THEN bd.total * er.nrate_eur
           WHEN BD.server = 'DC1-SRV-KC03' THEN bd.total * er.nrate_eur / er.nrate_rub
           ELSE BD.total END AS total_rub

FROM BaseData BD
         LEFT JOIN ExchangeRates ER ON ER.tr_date = BD.tr_date AND ER.server = BD.server
;
CREATE UNIQUE INDEX idx_report_categories_uniq ON gold.v_report_categories (company, location_name, store_name, tr_date, category_name);
;
/****** Объект:  View gold.v_report_destinations ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_destinations AS
SELECT city,
       tr_date,
       direction,
       price_type,
       departure_code,
       departure_city,
       departure_country,
       arrival_code,
       arrival_city,
       arrival_country,
       receipts_qty,
       total_rub
FROM gold.report_destinations
;
/****** Объект:  View gold.v_report_discount_cards ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_discount_cards AS
SELECT location
     , (TO_CHAR(date, 'Month') || ' ' || EXTRACT(YEAR FROM date)) AS period
     , store
     , cashcode
     , cashier
     , discount_card
     , checknum
     , date
     , time
     , item_name
     , qty
     , item_price
     , price_after_discount
     , discount_amount
     , total_in_nc
FROM gold.report_discounts
where discount_card != '-'
;
CREATE UNIQUE INDEX idx_report_discount_cards_uniq ON gold.v_report_discount_cards (location, store, cashcode, cashier,
                                                                                    discount_card, checknum, date, time,
                                                                                    item_name);
;

/****** Объект:  View gold.v_report_items ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_items AS

-- Сначала агрегируем SIP и MOL на уровень (uniq, position_tr)
WITH SipMol AS (SELECT DISTINCT ON (SIP.uniq, SIP.position_tr) SIP.uniq,
                                                               SIP.position_tr,
                                                               SIP.data_value AS sip_number,
                                                               MOL.name       AS sip_name
                FROM silver.acdopdata_sip SIP
                         LEFT JOIN bronze.mol_users MOL
                                   ON MOL.login = SIP.data_value
                                       AND MOL.flag_shop = CASE
                                                               WHEN SIP.cashcode::text LIKE '1%' THEN 'RUDP'
                                                               WHEN SIP.cashcode::text LIKE '28%' THEN 'KZDF'
                                                               ELSE 'RUDF'
                                           END
                ORDER BY SIP.uniq, SIP.position_tr, MOL.name -- берём первого MOL, если их несколько
)

SELECT L.company,
       L.location_name,
       L.store_name,
       I.tr_date,
       LEFT(I.tr_time::text, 8)     AS tr_time, -- ✅ tr_time может быть типом time
       I.op_type,
       I.pricetypename,
       I.checknum,
       I.cashcode,
       I.sname,
       I.name,
       I.code,
       I.bquant,
       I.price,
       I.disc_abs,
       CASE
           WHEN I.price <> 0
               THEN CAST((((I.price - I.sumi) / I.price) * 100) AS numeric(10, 2))
           ELSE 0
           END                      AS pct_discount,
       I.sumi,
       I.vatrate1,
       I.vatsum1,
       COALESCE(SM.sip_number, '-') AS sip_number,
       COALESCE(SM.sip_name, '-')   AS sip_name
FROM silver.act_items I
         LEFT JOIN bronze.reference_locations L
                   ON L.store_code = LEFT(I.cashcode::text, 3)::int
         LEFT JOIN SipMol SM
                   ON SM.uniq = I.uniq AND SM.position_tr = I.tr_position
WHERE I.name NOT LIKE '%cейф-пакет%';

-- Уникальный индекс по бизнес-ключу (без числовых полей!)
CREATE UNIQUE INDEX idx_report_items_uniq
    ON gold.v_report_items (
                            company, location_name, store_name,
                            tr_date, checknum, tr_time,
                            op_type, pricetypename, sname,
                            name, code
        );
/****** Объект:  View gold.v_report_kyfo ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_kyfo AS

    WITH MainData AS
         (SELECT P.uniq,
                 L.company,
                 L.duty,
                 L.location_name,
                 L.store_name,
                 P.tr_date,
                 LEFT(P.tr_time::text, 8)    AS time,
                 CASE
                     WHEN P.opcode = 70 THEN 'Продажа'
                     ELSE 'Возврат'
                     END                     AS type,
                 P.cashcode,
                 P.checknum,
                 P.SHIFT,
                 CASE
                     WHEN P.opcode = 70 THEN P.sumn
                     ELSE -P.sumn
                     END                     AS paid_by_kyfo,
                 R.sumn,
                 COALESCE(K.kyfo_id, '-')    AS kyfo_id,
                 COALESCE(K.kyfo_order, '-') AS kyfo_order
          FROM silver.acm_payments P
                   LEFT JOIN silver.acdopdata_kyfo K
                             ON K.uniq = P.uniq AND K.cashcode = P.cashcode AND K.checknum = P.checknum
                   LEFT JOIN silver.acc_receipts R
                             ON R.uniq = P.uniq AND R.cashcode = P.cashcode AND R.checknum = P.checknum
                   LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.cashcode::text, 3)::int
          WHERE P.valcode = 40)
SELECT company,
       duty,
       location_name,
       store_name,
       tr_date,
       time,
       type,
       cashcode,
       checknum,
       shift,
       paid_by_kyfo,
       sumn,
       CAST((CASE WHEN sumn <> 0 THEN (paid_by_kyfo / sumn) * 100 ELSE 0 END) as numeric(5, 2)) AS kyfo_shares_in_receipt,
       kyfo_id,
       kyfo_order
FROM MainData
;
CREATE UNIQUE INDEX idx_report_kyfo_uniq
    ON gold.v_report_kyfo (company, duty, location_name, store_name, tr_date, checknum, type, cashcode, shift)
;
/****** Объект:  View gold.v_report_promos ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_promos AS

WITH PromoData AS
         (
             -- Агрегируем промо-номера один раз на uniq + POSITION
             SELECT uniq,
                    position_tr,
                    MAX(CASE WHEN data_type = 'PROMODISC' THEN data_value END) AS promodiscnumber
             FROM silver.acdopdata_promo_number
             GROUP BY uniq, position_tr),
     AvoltaAgg AS
         (
             -- Агрегируем AvoltaClub один раз на уровень чека
             SELECT uniq,
                    cashcode,
                    checknum,
                    MAX(CASE WHEN data_type = 'NDISC' THEN data_value END)  AS avolta_level,
                    MAX(CASE WHEN data_type = 'LCUSID' THEN data_value END) AS avolta_id
             FROM silver.acdopdata_avolta_club
             GROUP BY uniq, cashcode, checknum),
     CouponAgg AS
         (
             -- Агрегируем купоны один раз на уровень чека
             SELECT uniq,
                    cashcode,
                    checknum,
                    MAX(CASE
                            WHEN coupon_code = '741123369986' THEN 'Сотрудники и Экипаж 20%'
                            WHEN coupon_code = '741123369987' THEN 'Руководители подразделений 25%'
                            WHEN coupon_code = '741123369988' THEN 'Руководители структур 30%'
                            WHEN coupon_code = '741123369989' THEN 'Акционеры и партнёры 50%'
                            WHEN coupon_code = '0242' THEN 'VIP 15% VKO DP'
                            WHEN coupon_code = '10999' THEN 'VIP АэроРегион 15%'
                            WHEN coupon_code = '741123369990' THEN 'Предзаказ 10%'
                            WHEN coupon_code = '0241' THEN 'Регстаэр ВИП 15% VKO Pilot Shop'
                            WHEN coupon_code = '6051' THEN 'Регстаэр ВИП 20%'
                            WHEN coupon_code = '0217' THEN 'Регстаэр ВИП 25% VKO Pilot Shop'
                            WHEN coupon_code = '6054' THEN 'Регстаэр ВИП 30%'
                            WHEN coupon_code IN ('150200', '150300', '150333', '150400', '150222')
                                THEN 'Регстаэр ВИП 50% VKO T3'
                        END)                                                        AS discount_cards,
                    MAX(CASE WHEN coupon_code LIKE '999%' THEN coupon_code END)     AS vip_voucher,
                    MAX(CASE WHEN coupon_code LIKE 'FANDS%' THEN 'FUN AND SUN' END) AS partner_voucher
             FROM silver.acdopdata_coupons
             GROUP BY uniq, cashcode, checknum),
     BaseData AS
         (SELECT ACT.uniq,
                 ACT.cashcode,
                 ACT.sname,
                 ACT.checknum,
                 ACT.shift,
                 ACT.tr_date,
                 LEFT(ACT.tr_time::text, 8) AS time,
                 ACT.name,
                 ACT.code,
                 ACT.bquant,
                 ACT.price,
                 ACT.sumi,
                 ACT.disc_abs,
                 ACT.disc_perc,
                 ACT.sumn,
                 ACT.tr_position,
                 PN.description,
                 AA.avolta_level,
                 AA.avolta_id,
                 CA.discount_cards,
                 CA.vip_voucher,
                 CA.partner_voucher
          FROM silver.act_items ACT
                   LEFT JOIN PromoData PD
                             ON PD.uniq = ACT.uniq AND PD.position_tr = ACT.tr_position
                   LEFT JOIN silver.reference_promo_id PN
                             ON PN.promo_id = PD.promodiscnumber
                                 AND PN.flag_shop = CASE
                                                        WHEN ACT.cashcode::text LIKE '1%' THEN 'RUDP'
                                                        WHEN ACT.cashcode::text LIKE '28%' THEN 'KZDF'
                                                        ELSE 'RUDF'
                                     END
                   LEFT JOIN AvoltaAgg AA
                             ON AA.uniq = ACT.uniq
                                 AND AA.cashcode = ACT.cashcode
                                 AND AA.checknum = ACT.checknum
                   LEFT JOIN CouponAgg CA
                             ON CA.uniq = ACT.uniq
                                 AND CA.cashcode = ACT.cashcode
                                 AND CA.checknum = ACT.checknum
          WHERE (ACT.disc_abs > 0 OR ACT.disc_perc > 0)
            AND ACT.name NOT LIKE '%Товар упакован в cейф-пакет%')

SELECT L.company,
       L.duty,
       L.location_name,
       L.store_name,
       BD.cashcode,
       BD.sname,
       COALESCE(BD.discount_cards, '-')  AS discount_cards,
       BD.checknum,
       BD.tr_date,
       BD.time,
       BD.name,
       BD.code,
       BD.bquant,
       BD.price,
       BD.sumi,
       BD.disc_abs,
       BD.sumn,
       BD.description,
       COALESCE(BD.avolta_level, '-')    AS avolta_level,
       COALESCE(BD.avolta_id, '-')       AS avolta_id,
       COALESCE(BD.vip_voucher, '-')     AS vip_voucher,
       COALESCE(BD.partner_voucher, '-') AS partner_voucher
FROM BaseData BD
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(BD.cashcode::text, 3)::int
WHERE BD.description <> 'Скидка на сейф-пакет'
;
CREATE UNIQUE INDEX idx_report_promos_uniq
    ON gold.v_report_promos (company, duty, location_name, store_name, tr_date, cashcode, checknum)
;
/****** Объект:  View gold.v_report_SCO ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_SCO AS
WITH CTE_Main AS
         (
             SELECT
                 L.company,
                 L.location_name,
                 L.store_name,
                 SUM(CASE WHEN S.cashcode::text NOT LIKE '___5_' AND S.cashcode::text NOT LIKE '28%' THEN S.sumn END) AS pos_sum,
                 SUM(CASE WHEN S.cashcode::text LIKE '___5_' THEN S.sumn END) AS sco_sum
             FROM silver.act_items S
                      LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(S.cashcode::text, 3)::int
             GROUP BY
                 L.company,
                 L.location_name,
                 L.store_name
             HAVING
                 SUM(CASE WHEN S.cashcode::text LIKE '___5_' THEN 1 ELSE 0 END) > 0
                AND SUM(CASE WHEN S.cashcode::text NOT LIKE '___5_' THEN 1 ELSE 0 END) > 0
         )
SELECT
    company,
    location_name,
    store_name,
    POS_SUM,
    SCO_SUM,
    CAST((SCO_SUM * 100.0 / NULLIF(POS_SUM + SCO_SUM, 0)) as numeric(10,2)) AS share_pct_sco
FROM
    CTE_Main
;
CREATE UNIQUE INDEX idx_report_SCO_uniq
    ON gold.v_report_SCO (company, location_name, store_name)
;
/****** Объект:  View gold.v_report_safe_bags ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_safe_bags AS
SELECT L.company,
       L.location_name,
       L.store_name,
       I.tr_date,
       LEFT(I.tr_time::text, 8) AS time,
       I.op_type,
       I.pricetypename,
       I.checknum,
       I.cashcode,
       I.name,
       I.code,
       I.bquant,
       I.price,
       I.sumi,
       I.vatrate1,
       I.vatsum1
FROM silver.act_items I
         LEFT JOIN bronze.reference_locations L
                   ON L.store_code = LEFT(I.cashcode::text, 3)::int
WHERE I.name LIKE '%cейф-пакет%'
;
CREATE UNIQUE INDEX idx_report_safe_bags_uniq
    ON gold.v_report_safe_bags (company, location_name, store_name, tr_date)
;
/****** Объект:  View gold.v_report_shifts ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_shifts AS

WITH BaseShifts AS (SELECT cashcode,
                           fshift,
                           db,
                           de,
                           fssale,
                           fsback,
                           fcsale,
                           fcback,
                           ectserial
                    FROM silver.acs_shifts),

-- Агрегаты по оплатам (только то, что требует SUM/MAX)
     ShiftOps AS (SELECT S.cashcode,
                         S.fshift,
                         SUM(CASE WHEN A.valcode = 1 AND A.opcode = 70 THEN A.sumn ELSE 0 END)  AS cash,
                         SUM(CASE WHEN A.valcode <> 1 AND A.opcode = 70 THEN A.sumn ELSE 0 END) AS cards,
                         SUM(CASE WHEN A.valcode = 1 AND A.opcode = 72 THEN A.sumn ELSE 0 END)  AS cashchange,
                         SUM(CASE WHEN A.valcode = 1 AND A.opcode = 74 THEN A.sumn ELSE 0 END)  AS cashrefund,
                         SUM(CASE WHEN A.valcode <> 1 AND A.opcode = 74 THEN A.sumn ELSE 0 END) AS cardrefund,
                         MAX(A.fserial)                                                         AS serial
                  FROM BaseShifts S
                           LEFT JOIN silver.acm_payments A
                                     ON A.cashcode = S.cashcode AND A.fshift = S.fshift
                  GROUP BY S.cashcode, S.fshift -- ✅ только ключи смены
     ),

-- Кассиры: первый и последний за смену в одном CTE
     CashierNames AS (SELECT S.cashcode,
                             S.fshift,
                             (SELECT A.sname
                              FROM silver.acm_payments A
                              WHERE A.cashcode = S.cashcode
                                AND A.fshift = S.fshift
                              ORDER BY CASE WHEN A.checknum = 1 THEN 0 ELSE 1 END, A.checknum
                              LIMIT 1) AS first_cashier,
                             (SELECT A.sname
                              FROM silver.acm_payments A
                              WHERE A.cashcode = S.cashcode
                                AND A.fshift = S.fshift
                              ORDER BY A.checknum DESC
                              LIMIT 1) AS last_cashier
                      FROM BaseShifts S),

-- НДС по позициям
     ShiftVAT AS (SELECT A.cashcode,
                         A.fshift,
                         SUM(CASE WHEN A.vatrate1 = 10 AND A.opcode = 50 THEN A.vatsum1 ELSE 0 END) AS vat10,
                         SUM(CASE WHEN A.vatrate1 = 22 AND A.opcode = 50 THEN A.vatsum1 ELSE 0 END) AS vat22,
                         SUM(CASE WHEN A.vatrate1 = 20 AND A.opcode = 50 THEN A.vatsum1 ELSE 0 END) AS vat20,
                         SUM(CASE WHEN A.vatrate1 = 5 AND A.opcode = 50 THEN A.vatsum1 ELSE 0 END)  AS vat5,
                         SUM(CASE WHEN A.vatrate1 = 7 AND A.opcode = 50 THEN A.vatsum1 ELSE 0 END)  AS vat7,
                         SUM(CASE WHEN A.vatrate1 = 10 AND A.opcode = 58 THEN A.vatsum1 ELSE 0 END) AS refvat10,
                         SUM(CASE WHEN A.vatrate1 = 22 AND A.opcode = 58 THEN A.vatsum1 ELSE 0 END) AS refvat22,
                         SUM(CASE WHEN A.vatrate1 = 20 AND A.opcode = 58 THEN A.vatsum1 ELSE 0 END) AS refvat20,
                         SUM(CASE WHEN A.vatrate1 = 5 AND A.opcode = 58 THEN A.vatsum1 ELSE 0 END)  AS refvat5,
                         SUM(CASE WHEN A.vatrate1 = 7 AND A.opcode = 58 THEN A.vatsum1 ELSE 0 END)  AS refvat7
                  FROM silver.act_items A
                           INNER JOIN BaseShifts S
                                      ON A.cashcode = S.cashcode AND A.fshift = S.fshift
                  GROUP BY A.cashcode, A.fshift)

-- Финальный SELECT: JOIN'им BaseShifts (числовые поля) + ShiftOps (агрегаты)
SELECT L.company,
       L.location_name,
       BS.cashcode,
       BS.ectserial,
       SO.serial,
       BS.fshift,
       CN.first_cashier,
       CN.last_cashier,
       TO_CHAR(BS.db, 'YYYY-MM-DD HH24:MI:SS')                         AS shift_started_at,
       TO_CHAR(BS.de, 'YYYY-MM-DD HH24:MI:SS')                         AS shift_ended_at,
       CAST(BS.fssale - BS.fsback AS numeric(10, 2))                   AS total_revenue,
       CAST(SO.cash - SO.cashchange - SO.cashrefund AS numeric(10, 2)) AS revenue_cash,
       CAST(SO.cards AS numeric(10, 2))                                AS revenue_cards,
       COALESCE(CAST(V.vat22 - V.refvat22 AS numeric(10, 2)), 0)       AS vat_22,
       COALESCE(CAST(V.vat10 - V.refvat10 AS numeric(10, 2)), 0)       AS vat_10,
       COALESCE(CAST(V.vat20 - V.refvat20 AS numeric(10, 2)), 0)       AS vat_20,
       COALESCE(CAST(V.vat5 - V.refvat5 AS numeric(10, 2)), 0)         AS vat_5,
       COALESCE(CAST(V.vat7 - V.refvat7 AS numeric(10, 2)), 0)         AS vat_7,
       BS.fcsale                                                       AS sales_qty,
       BS.fcback                                                       AS refunds_qty,
       CAST(SO.cashrefund AS numeric(10, 2))                           AS refunds_cash,
       CAST(SO.cardrefund AS numeric(10, 2))                           AS refunds_cards
FROM BaseShifts BS
         LEFT JOIN ShiftOps SO ON SO.cashcode = BS.cashcode AND SO.fshift = BS.fshift
         LEFT JOIN CashierNames CN ON CN.cashcode = BS.cashcode AND CN.fshift = BS.fshift
         LEFT JOIN ShiftVAT V ON V.cashcode = BS.cashcode AND V.fshift = BS.fshift
         LEFT JOIN bronze.reference_locations L
                   ON L.store_code = LEFT(BS.cashcode::text, 3)::int;

-- Уникальный индекс по бизнес-ключу смены
CREATE UNIQUE INDEX idx_report_shifts_uniq
    ON gold.v_report_shifts (cashcode, fshift);
/****** Объект:  View gold.v_report_uin ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_uin AS

WITH Fnserial_Cte AS
         (SELECT DISTINCT cashcode,
                          MAX(ectserial) AS ectserial
          FROM silver.acc_receipts
          WHERE ectserial != ''
          GROUP BY cashcode)

SELECT ACT.op_type,
       ACT.code,
       ACT.name,
       UIN.data_value,
       ACT.shift,
       ACT.checknum,
       L.company,
       L.duty,
       L.location_name,
       L.store_name,
       ACT.cashcode,
       ACT.fserial,
       CTE.ectserial,
       ACT.tr_date,
       LEFT(ACT.tr_time::text, 8) AS time,
       ACT.price,
       ACT.sumb
FROM silver.act_items ACT
         INNER JOIN silver.acdopdata_uin UIN ON UIN.uniq = ACT.uniq AND UIN.position_tr = ACT.tr_position
         LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(ACT.cashcode::text, 3)::int
         INNER JOIN Fnserial_Cte CTE ON CTE.cashcode = ACT.cashcode
;
CREATE UNIQUE INDEX idx_report_uin_uniq
    ON gold.v_report_uin (cashcode, shift, checknum)
;
/****** Объект:  View gold.v_report_yandex ***DONE***/
CREATE MATERIALIZED VIEW gold.v_report_yandex AS
SELECT
    P.tr_date,
    LEFT(P.tr_time::text, 8) AS time,
    CASE WHEN P.opcode = 70 THEN 'Продажа'
         ELSE 'Возврат'
        END AS tr_type,
        COALESCE(Y.payment_type, 'СБП') AS payment_type,
	L.company,
	L.duty,
	L.location_name,
	L.store_name,
	P.checknum,
	P.cashcode,
	P.sumn,
	P.sname
FROM
	silver.acm_payments P
LEFT JOIN silver.acdopdata_yandex Y ON Y.uniq = P.uniq
LEFT JOIN bronze.reference_locations L ON L.store_code = LEFT(P.cashcode::text, 3)::int
WHERE
	P.chr = 'YP'
;
CREATE UNIQUE INDEX idx_report_yandex_uniq
    ON gold.v_report_yandex (tr_date, cashcode, checknum)
;



