# Analýza mezd a cen potravin v ČR (SQL Projekt)

**Autor:** Jakub Havel  
**Projekt:** První projekt v rámci datové akademie Engeto

## Úvod
Cílem tohoto projektu bylo analyzovat dostupná data o průměrných hrubých mzdách a cenách základních potravin v České republice a zjistit, jak se vyvíjela kupní síla obyvatel. Dále projekt zkoumá případný vliv makroekonomických ukazatelů (HDP) na tyto změny.

Analýza probíhala ve srovnatelném období, pro které byla k dispozici kompletní data jak pro mzdy, tak pro ceny potravin, tedy v letech **2006 až 2018**.

## Datové podklady
Pro účely analýzy byly pomocí SQL vytvořeny dvě souhrnné tabulky:
1. **`t_jakub_havel_project_sql_primary_final`**: Propojuje data o mzdách v jednotlivých odvětvích s cenami konkrétních potravin v daných letech.
2. **`t_jakub_havel_project_sql_secondary_final`**: Obsahuje dodatečná makroekonomická data (HDP, GINI koeficient, populace) pro evropské státy ve stejném časovém období.

---

## Výzkumné otázky a závěry

### 1. Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
**Odpověď:** Ne, mzdy nerostou nepřetržitě ve všech odvětvích. Z dat vyplývá, že existují konkrétní roky a odvětví, kdy průměrná mzda meziročně klesla. K těmto propadům docházelo napříč různými odvětvími nejčastěji v obdobích ekonomického útlumu (např. kolem let 2009–2010 nebo v roce 2013).

### 2. Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?
**Odpověď:** Kupní síla obyvatel se u těchto dvou základních potravin zvýšila. Průměrné mzdy rostly rychleji než ceny těchto komodit:
* **Chléb konzumní kmínový:** V roce 2006 bylo možné si za průměrnou mzdu koupit **1 312 kg**, zatímco v roce 2018 už **1 365 kg**.
* **Mléko polotučné pasterované:** V roce 2006 bylo možné pořídit **1 465 litrů**, v roce 2018 to bylo již **1 689 litrů**.

### 3. Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší procentuální meziroční nárůst)?
**Odpověď:** Zcela nejpomaleji zdražoval **Cukr krystalový**, který dokonce v průměru zlevňoval. Jeho průměrný meziroční procentuální nárůst za sledované období činil **-1,92 %**.

### 4. Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?
**Odpověď:** Ne, ve sledovaném období neexistuje žádný rok, kde by byl rozdíl vyšší než 10 %. Největší "nůžky" se rozevřely v roce **2013**, kdy ceny potravin meziročně stouply o 5,1 %, zatímco průměrné mzdy klesly o -1,56 %. Rozdíl v neprospěch spotřebitele tak činil **6,66 procentního bodu**.

### 5. Má výška HDP vliv na změny ve mzdách a cenách potravin?
**Odpověď:** Ano, makroekonomický vývoj (HDP) má prokazatelný vliv, i když reakce nejsou vždy zcela okamžité a symetrické.
* Nejvýrazněji se vliv projevil během ekonomické krize v roce **2009**, kdy výrazný propad HDP České republiky (-4,66 %) doprovázel okamžitý plošný pokles cen potravin (-6,41 %) a zpomalení růstu mezd. 
* Naopak v obdobích silného ekonomického oživení a růstu (např. **2015–2017**) je vidět, že mzdy postupně zrychlují svůj růst, načež s mírným zpožděním reagují i ceny potravin výraznějším zdražováním (např. v roce 2017 stouply o 9,63 %).

## Nástroje
* Databáze: PostgreSQL / DBeaver
* Okenní funkce (LAG), CTE (Common Table Expressions), JOIN
