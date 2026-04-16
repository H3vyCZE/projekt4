
-- Vytvoření primární tabulky pro projekt
CREATE TABLE t_jakub_havel_project_sql_primary_final AS
WITH mzdy AS (
    SELECT 
        cp.payroll_year AS rok,
        cpib.name AS nazev_odvetvi,
        AVG(cp.value) AS prumerna_mzda
    FROM czechia_payroll cp
    JOIN czechia_payroll_industry_branch cpib
        ON cp.industry_branch_code = cpib.code
    WHERE cp.value_type_code = 5958 
      AND cp.calculation_code = 200
      AND cp.value IS NOT NULL
    GROUP BY 
        cp.payroll_year, 
        cpib.name
),
ceny AS (
    SELECT 
        EXTRACT(YEAR FROM cp.date_from) AS rok,
        cpc.name AS nazev_potraviny,
        AVG(cp.value) AS prumerna_cena,
        cpc.price_value,
        cpc.price_unit
    FROM czechia_price cp
    JOIN czechia_price_category cpc
        ON cp.category_code = cpc.code
    GROUP BY 
        rok, 
        cpc.name,
        cpc.price_value,
        cpc.price_unit
)
SELECT 
    m.rok,
    m.nazev_odvetvi,
    m.prumerna_mzda,
    c.nazev_potraviny,
    c.prumerna_cena,
    c.price_value,
    c.price_unit
FROM mzdy m
JOIN ceny c 
    ON m.rok = c.rok;







-- Vytvoření sekundární tabulky s HDP, GINI a populací
CREATE TABLE t_jakub_havel_project_sql_secondary_final AS
SELECT 
    e.country,
    e.year,
    e.gdp,
    e.gini,
    e.population
FROM economies e
JOIN countries c 
    ON e.country = c.country
WHERE c.continent = 'Europe'
  AND e.year BETWEEN 2006 AND 2018;





-- Otázka č. 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
WITH porovnani_mezd AS (
    SELECT DISTINCT
        nazev_odvetvi,
        rok,
        prumerna_mzda,
        LAG(prumerna_mzda) OVER (PARTITION BY nazev_odvetvi ORDER BY rok) AS mzda_predchozi_rok
    FROM t_jakub_havel_project_sql_primary_final
)
SELECT *
FROM porovnani_mezd
WHERE prumerna_mzda < mzda_predchozi_rok;






-- Otázka č. 2: Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období?
SELECT 
    rok,
    nazev_potraviny,
    ROUND(AVG(prumerna_mzda)::numeric) AS prumerna_mzda_celkem,
    ROUND(AVG(prumerna_cena)::numeric, 2) AS cena_za_kus,
    FLOOR(AVG(prumerna_mzda) / AVG(prumerna_cena)) AS kolik_si_koupim_kusu
FROM t_jakub_havel_project_sql_primary_final
WHERE rok IN (2006, 2018)
  AND nazev_potraviny IN ('Mléko polotučné pasterované', 'Chléb konzumní kmínový')
GROUP BY 
    rok, 
    nazev_potraviny
ORDER BY 
    nazev_potraviny, 
    rok;








-- Otázka č. 3: Která kategorie potravin zdražuje nejpomaleji?
WITH ceny_potravin AS (
    SELECT DISTINCT
        rok,
        nazev_potraviny,
        prumerna_cena
    FROM t_jakub_havel_project_sql_primary_final
),
ceny_s_lonskem AS (
    SELECT
        nazev_potraviny,
        rok,
        prumerna_cena,
        LAG(prumerna_cena) OVER (PARTITION BY nazev_potraviny ORDER BY rok) AS lonska_cena
    FROM ceny_potravin
),
vypocet_procent AS (
    SELECT
        nazev_potraviny,
        rok,
        ROUND(((prumerna_cena - lonska_cena) / lonska_cena * 100)::numeric, 2) AS mezirocni_rust_procenta
    FROM ceny_s_lonskem
    WHERE lonska_cena IS NOT NULL
)
SELECT
    nazev_potraviny,
    ROUND(AVG(mezirocni_rust_procenta)::numeric, 2) AS prumerny_mezirocni_narust
FROM vypocet_procent
GROUP BY nazev_potraviny
ORDER BY prumerny_mezirocni_narust ASC;





-- Otázka č. 4: Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd?
WITH rocni_prumery AS (
    SELECT
        rok,
        AVG(prumerna_mzda) AS prumerna_mzda_celkem,
        AVG(prumerna_cena) AS prumerna_cena_celkem
    FROM t_jakub_havel_project_sql_primary_final
    GROUP BY rok
),
s_lonskem AS (
    SELECT
        rok,
        prumerna_mzda_celkem,
        LAG(prumerna_mzda_celkem) OVER (ORDER BY rok) AS lonska_mzda,
        prumerna_cena_celkem,
        LAG(prumerna_cena_celkem) OVER (ORDER BY rok) AS lonska_cena
    FROM rocni_prumery
),
procenta AS (
    SELECT
        rok,
        ROUND(((prumerna_mzda_celkem - lonska_mzda) / lonska_mzda * 100)::numeric, 2) AS rust_mezd_procenta,
        ROUND(((prumerna_cena_celkem - lonska_cena) / lonska_cena * 100)::numeric, 2) AS rust_cen_procenta
    FROM s_lonskem
    WHERE lonska_mzda IS NOT NULL
)
SELECT
    rok,
    rust_mezd_procenta,
    rust_cen_procenta,
    (rust_cen_procenta - rust_mezd_procenta) AS rozdil_procent
FROM procenta
ORDER BY rozdil_procent DESC;







-- Otázka č. 5: Má výška HDP vliv na změny ve mzdách a cenách potravin?
WITH rocni_prumery AS (
    SELECT
        rok,
        AVG(prumerna_mzda) AS prumerna_mzda_celkem,
        AVG(prumerna_cena) AS prumerna_cena_celkem
    FROM t_jakub_havel_project_sql_primary_final
    GROUP BY rok
),
s_lonskem AS (
    SELECT
        rok,
        prumerna_mzda_celkem,
        LAG(prumerna_mzda_celkem) OVER (ORDER BY rok) AS lonska_mzda,
        prumerna_cena_celkem,
        LAG(prumerna_cena_celkem) OVER (ORDER BY rok) AS lonska_cena
    FROM rocni_prumery
),
procenta_mzdy_ceny AS (
    SELECT
        rok,
        ROUND(((prumerna_mzda_celkem - lonska_mzda) / lonska_mzda * 100)::numeric, 2) AS rust_mezd,
        ROUND(((prumerna_cena_celkem - lonska_cena) / lonska_cena * 100)::numeric, 2) AS rust_cen
    FROM s_lonskem
    WHERE lonska_mzda IS NOT NULL
),
rust_hdp AS (
    SELECT 
        year AS rok,
        ROUND(((gdp - LAG(gdp) OVER (ORDER BY year)) / LAG(gdp) OVER (ORDER BY year) * 100)::numeric, 2) AS rust_hdp
    FROM t_jakub_havel_project_sql_secondary_final
    WHERE country = 'Czech Republic'
)
SELECT 
    p.rok,
    h.rust_hdp,
    p.rust_mezd,
    p.rust_cen
FROM procenta_mzdy_ceny p
JOIN rust_hdp h ON p.rok = h.rok
ORDER BY p.rok;







