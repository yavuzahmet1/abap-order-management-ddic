@EndUserText.label : 'Customer Master Table'
@AbapCatalog.enhancementCategory : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #ALLOWED
define table zcustomer_01 {
  key client    : abap.clnt;
  key customer_id : zde_customer_id;
  customer_name : zde_customer_name;
  city          : abap.char(30);
  created_on    : abap.dats;
  status        : zde_customer_status;

}