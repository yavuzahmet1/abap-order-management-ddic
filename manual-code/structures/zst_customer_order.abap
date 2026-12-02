@EndUserText.label : 'Customer Order Detail Structure'
@AbapCatalog.enhancementCategory : #NOT_EXTENSIBLE
define structure zst_customer_order {
  order_id      : zde_order_id;
  customer_id   : zde_customer_id;
  customer_name : zde_customer_name;
  city          : abap.char(30);
  order_date    : abap.dats;
  @Semantics.amount.currencyCode : 'zst_customer_order.currency_code'
  total_amount  : abap.curr(15,2);
  currency_code : abap.cuky;
  status        : zde_order_status;

}