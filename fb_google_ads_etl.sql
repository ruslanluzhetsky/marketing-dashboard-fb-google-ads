/*
  Temporary function to decode URL-encoded strings (e.g., summer%20sale -> summer sale).
  Exists only within the current SQL session (pg_temp schema).
*/
CREATE OR REPLACE FUNCTION pg_temp.decode_url_part(p varchar)
RETURNS varchar AS
$$
-- Convert the assembled hex string to bytes (bytea) and decode as UTF-8 text
SELECT convert_from(
        CAST(
          E'\\x' ||
          string_agg(
            CASE
              -- Encode a regular single character to hex
              WHEN length(r.m[1]) = 1
                THEN encode(convert_to(r.m[1], 'SQL_ASCII'), 'hex')
              -- For a URL-encoded sequence (%XX), extract only the two hex digits after %
              ELSE substring(r.m[1] from 2 for 2)
            END,
            ''
          ) AS bytea
        ),
        'UTF8'
      )
FROM regexp_matches(
      -- Replace "+" with spaces and split the string into %XX sequences or individual characters
      replace($1, '+', ' '),
      '%[0-9a-f][0-9a-f]|.',
      'gi'
    ) AS r(m);
$$ LANGUAGE SQL IMMUTABLE STRICT;

/* 1. Combine Facebook Ads and Google Ads data into a unified structure */
WITH all_ads_data AS (
    SELECT
        fabd.ad_date,
        fabd.url_parameters,
        'facebook' AS source,
        fc.campaign_name,
        fa.adset_name,
        COALESCE(fabd.spend, 0) AS spend,
        COALESCE(fabd.impressions, 0) AS impressions,
        COALESCE(fabd.reach, 0) AS reach,
        COALESCE(fabd.clicks, 0) AS clicks,
        COALESCE(fabd.leads, 0) AS leads,
        COALESCE(fabd.value, 0) AS value
    FROM facebook_ads_basic_daily AS fabd
    LEFT JOIN facebook_campaign AS fc
        ON fabd.campaign_id = fc.campaign_id
    LEFT JOIN facebook_adset AS fa
        ON fabd.adset_id = fa.adset_id

    UNION ALL

    SELECT
        ad_date,
        url_parameters,
        'google' AS source,
        campaign_name,
        adset_name,
        COALESCE(spend, 0) AS spend,
        COALESCE(impressions, 0) AS impressions,
        COALESCE(reach, 0) AS reach,
        COALESCE(clicks, 0) AS clicks,
        COALESCE(leads, 0) AS leads,
        COALESCE(value, 0) AS value
    FROM google_ads_basic_daily
),

/* 2. Extract, normalize, and decode utm_campaign */
prepared_data AS (
    SELECT
        ad_date,
        source,
        campaign_name,
        adset_name,
        CASE
            WHEN LOWER(substring(url_parameters FROM 'utm_campaign=([^&]+)')) IS NULL
              OR LOWER(substring(url_parameters FROM 'utm_campaign=([^&]+)')) = 'nan'
                THEN NULL
            ELSE pg_temp.decode_url_part(
                LOWER(substring(url_parameters FROM 'utm_campaign=([^&]+)'))
            )
        END AS utm_campaign,
        spend,
        impressions,
        reach,
        clicks,
        leads,
        value
    FROM all_ads_data
)

/* 3. Final aggregation for export to CSV / Tableau */
SELECT
    ad_date,
    source,
    campaign_name,
    adset_name,
    utm_campaign,
    SUM(spend) AS total_spend,
    SUM(impressions) AS total_impressions,
    SUM(reach) AS total_reach,
    SUM(clicks) AS total_clicks,
    SUM(leads) AS total_leads,
    SUM(value) AS total_value
FROM prepared_data
GROUP BY
    ad_date,
    source,
    campaign_name,
    adset_name,
    utm_campaign;
