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

    METHODS create_order
      IMPORTING
        is_order TYPE zorder_01
      RAISING
        zcx_order_error.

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

  METHOD create_order.
    " 1. Zorunlu alan kontrolü
    IF is_order-order_id IS INITIAL OR is_order-customer_id IS INITIAL.
      RAISE EXCEPTION TYPE zcx_order_error
        EXPORTING
          iv_text = 'Order ID and Customer ID are mandatory.'.
    ENDIF.

    " 2. Tutar kontrolü
    IF is_order-total_amount <= 0.
      RAISE EXCEPTION TYPE zcx_order_error
        EXPORTING
          iv_text = 'Order total amount must be greater than zero.'.
    ENDIF.

    " 3. Müşteri varlık ve aktiflik (status = 'A') kontrolü
    SELECT SINGLE status
      FROM zcustomer_01
      WHERE customer_id = @is_order-customer_id
      INTO @DATA(lv_cust_status).

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_order_error
        EXPORTING
          iv_text = |Customer { is_order-customer_id } does not exist.|.
    ENDIF.

    IF lv_cust_status <> 'A'.
      RAISE EXCEPTION TYPE zcx_order_error
        EXPORTING
          iv_text = |Cannot create order: Customer { is_order-customer_id } is inactive.|.
    ENDIF.

    " 4. Veritabanına kayıt ekleme
    INSERT zorder_01 FROM @is_order.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_order_error
        EXPORTING
          iv_text = |Order { is_order-order_id } already exists.|.
    ENDIF.

    COMMIT WORK AND WAIT.
  ENDMETHOD.

ENDCLASS.