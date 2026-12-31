# Marketing Performance Dashboard: Facebook vs Google Ads (SQL + Tableau)

End-to-end marketing analytics project covering data exploration, ETL in SQL (DBeaver), and interactive dashboarding in Tableau Public. The dashboard compares paid media performance across Facebook Ads and Google Ads (Oct 2020 – Oct 2022) to track budget efficiency, identify high-cost campaigns, and analyze funnel conversions.

🔗 **[View Interactive Dashboard on Tableau Public](https://public.tableau.com/views/marketing_ads_dashboard_fb_google/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

![Dashboard Preview](dashboard_overview.png)

## 🎯 Business Goal
Combine raw daily advertising data from multiple platforms into a unified analytical dataset and provide stakeholders with an interactive tool to answer key marketing questions:
* How do Facebook Ads and Google Ads compare across key efficiency metrics?
* Is there a correlation between monthly ad spend and the number of leads generated?
* Which campaigns drive the best ROI and which consume budget inefficiently?

## 🛠 Tech Stack & Tools
* **SQL (PostgreSQL) & DBeaver:** Data exploration, multi-table `JOIN`s, `UNION`, URL decoding (`utm_campaign`), `COALESCE` for null handling, and metric aggregation.
* **Tableau Public:** Calculated fields, `FIXED` LOD expressions, dynamic parameters, dual-axis charts, scatter plots, and cross-filtering (`Filter Actions`).

## 🔄 Data Preparation (SQL)
The raw database contained four tables:
* Fact tables: `facebook_ads_basic_daily`, `google_ads_basic_daily`
* Dimension tables: `facebook_campaign`, `facebook_adset`

**Steps completed:**
1. Joined Facebook daily stats with campaign and adset lookup tables to replace technical IDs with readable business names (`campaign_name`, `adset_name`).
2. Added a `source` column (`Facebook` / `Google`) and combined both platforms using `UNION ALL`.
3. Decoded URL query parameters to extract clean `utm_campaign` values.
4. Handled missing numeric values with `COALESCE` and aggregated core metrics: `spend`, `clicks`, `impressions`, `reach`, `leads`, and `value`.

## 📊 Dashboard Features (Tableau Public)
* **KPI Summary Bar:** 9 core metrics — Spend, Impressions, Clicks, Leads, CTR, CPC, CPL, CPM, and ROMI.
* **Dynamic Parameter (`Select Metric`):** Defaulting to `CPL`, switches the displayed metric (`CTR`, `CPC`, `CPL`, `ROMI`, `Clicks to Leads Conversion`, `Reach to Leads Conversion`) across trend, ranking, and efficiency visuals.
* **Spend vs Leads Analysis:** Dual-axis monthly chart paired with a correlation value calculated via `FIXED` LOD expressions (`monthly_leads`, `monthly_spend`).
* **Metric Trend:** Time-series comparison of Facebook vs Google performance.
* **Campaign Ranking:** Bar chart sorted in descending order by the selected metric.
* **Campaign Efficiency Analysis:** Scatter plot mapping Spend vs Selected Metric (sized by Leads, colored by Source).
* **Cross-Filtering & Filters:** Interactive `Filter Action` linking the scatter plot to trend/spend charts by `campaign_name`, plus filters for Date (Month), Source, Campaign Name, Adset Name, and UTM Campaign.

## 📂 Repository Structure
* `fb_google_ads_etl.sql` — SQL query used to extract, clean, join, and aggregate data for Tableau.
* `dashboard_preview.png` — Screenshot of the published Tableau dashboard.
