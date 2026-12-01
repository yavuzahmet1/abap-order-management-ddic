@EndUserText.label : 'Customer Orders Table'
@AbapCatalog.enhancementCategory : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #ALLOWED
define table zorder_01 {
  key client        : abap.clnt;
  key order_id      : zde_order_id;
  @AbapCatalog.foreignKey.keyType : #NON_KEY
  @AbapCatalog.foreignKey.screenCheck : true
  customer_id       : zde_customer_id
    with foreign key zcustomer_01
      where client = zorder_01.client
        and customer_id = zorder_01.customer_id;
  order_date        : abap.dats;
  @Semantics.amount.currencyCode : 'zorder_01.currency_code'
  total_amount      : abap.curr(15,2);
  currency_code     : abap.cuky;
  status            : zde_order_status;

}