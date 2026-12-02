REPORT z_order_report.

DATA lt_orders TYPE STANDARD TABLE OF zorder_01 WITH EMPTY KEY.

" 1. ZORDER_01 tablosuna örnek sipariş kayıtlarını yaz
lt_orders = VALUE #(
  ( order_id = '10000001' customer_id = '000001' order_date = sy-datum total_amount = '12500.50' currency_code = 'TRY' status = 'C' )
  ( order_id = '10000002' customer_id = '000001' order_date = sy-datum total_amount = '4800.00'  currency_code = 'TRY' status = 'P' )
  ( order_id = '10000003' customer_id = '000002' order_date = sy-datum total_amount = '3200.75'  currency_code = 'EUR' status = 'N' )
  ( order_id = '10000004' customer_id = '000004' order_date = sy-datum total_amount = '9750.00'  currency_code = 'TRY' status = 'C' )
).

MODIFY zorder_01 FROM TABLE @lt_orders.
IF sy-subrc = 0.
  COMMIT WORK.
ENDIF.

" 2. INNER JOIN: Yalnızca siparişi olan müşterilerin detay listesi
SELECT o~order_id,
       o~customer_id,
       c~customer_name,
       c~city,
       o~order_date,
       o~total_amount,
       o~currency_code,
       o~status
  FROM zorder_01 AS o
  INNER JOIN zcustomer_01 AS c
    ON o~customer_id = c~customer_id
  ORDER BY o~order_id
  INTO TABLE @DATA(lt_report).

" 3. LEFT OUTER JOIN + GROUP BY: Siparişi olmayanlar dahil tüm müşterilerin özeti
SELECT c~customer_id,
       c~customer_name,
       c~city,
       o~currency_code,
       COUNT( DISTINCT o~order_id ) AS order_count,
       SUM( o~total_amount ) AS total_spent
  FROM zcustomer_01 AS c
  LEFT OUTER JOIN zorder_01 AS o
    ON c~customer_id = o~customer_id
  GROUP BY c~customer_id,
           c~customer_name,
           c~city,
           o~currency_code
  ORDER BY c~customer_id
  INTO TABLE @DATA(lt_summary).

cl_demo_output=>write(
  EXPORTING
    data = lt_report
    name = '1. Active Orders Detail (INNER JOIN)'
).

cl_demo_output=>display(
  EXPORTING
    data = lt_summary
    name = '2. Customer Order Summary (LEFT OUTER JOIN + GROUP BY)'
).