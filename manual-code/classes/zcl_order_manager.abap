CLASS zcl_order_manager DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_customer_summary,
             customer_id   TYPE zde_customer_id,
             customer_name TYPE zde_customer_name,
             city          TYPE zcustomer_01-city,
             currency_code TYPE zorder_01-currency_code,
             order_count   TYPE i,
             total_spent   TYPE zorder_01-total_amount,
           END OF ty_customer_summary,
           tt_customer_summary TYPE STANDARD TABLE OF ty_customer_summary WITH EMPTY KEY.

    METHODS get_orders
      IMPORTING
        iv_status        TYPE zde_order_status OPTIONAL
      RETURNING
        VALUE(rt_orders) TYPE ztt_customer_order.

    METHODS get_customer_summary
      RETURNING
        VALUE(rt_summary) TYPE tt_customer_summary.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_order_manager IMPLEMENTATION.

  METHOD get_orders.
    DATA lr_status TYPE RANGE OF zde_order_status.

    IF iv_status IS NOT INITIAL.
      lr_status = VALUE #( ( sign = 'I' option = 'EQ' low = iv_status ) ).
    ENDIF.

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
      WHERE o~status IN @lr_status
      ORDER BY o~order_id
      INTO CORRESPONDING FIELDS OF TABLE @rt_orders.
  ENDMETHOD.

  METHOD get_customer_summary.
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
      INTO CORRESPONDING FIELDS OF TABLE @rt_summary.
  ENDMETHOD.

ENDCLASS.