{{config(materialized='ephemeral')}}

SELECT *
FROM {{ ref('price_log') }}
WHERE CAST(loaded_at AS DATE)
      <= CAST('{{ var("as_of", run_started_at.strftime("%Y-%m-%d")) }}' AS DATE)
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY product_id ORDER BY loaded_at DESC
) = 1