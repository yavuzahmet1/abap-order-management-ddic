REPORT z_populate_customers.

DATA lt_customers TYPE STANDARD TABLE OF zcustomer_01 WITH EMPTY KEY.

lt_customers = VALUE #(
  ( customer_id = '000001' customer_name = 'Anadolu Packaging Ltd.'  city = 'Istanbul' created_on = sy-datum status = 'A' )
  ( customer_id = '000002' customer_name = 'Marmara Logistics A.S.'  city = 'Kocaeli'  created_on = sy-datum status = 'A' )
  ( customer_id = '000003' customer_name = 'Ege Industrial Supply'   city = 'Izmir'    created_on = sy-datum status = 'I' )
  ( customer_id = '000004' customer_name = 'Bursa Otomotiv Sanayi'   city = 'Bursa'    created_on = sy-datum status = 'A' )
  ( customer_id = '000005' customer_name = 'Ankara Tech Solutions'   city = 'Ankara'   created_on = sy-datum status = 'I' )
).

MODIFY zcustomer_01 FROM TABLE @lt_customers.
IF sy-subrc = 0.
  COMMIT WORK.
  cl_demo_output=>display(
    EXPORTING
      data = lt_customers
      name = 'Sample Customers Populated'
  ).
ENDIF.