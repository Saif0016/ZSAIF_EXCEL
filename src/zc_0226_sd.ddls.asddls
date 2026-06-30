@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Cost Center Consumption'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZC_0226_SD
  provider contract transactional_query
  as projection on ZI_0226_SD

{
  key Costcenter,
  key CostctrHierGrp,
      ValidTo,
      ValidFrom,
      CostcenterType,
      CompCode,
      ProfitCtr,
      PersonInCharge,
      Name,
      LocalCreatedBy,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
