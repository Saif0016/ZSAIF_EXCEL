@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Cost Center root View'

@Metadata.ignorePropagatedAnnotations: true

define root view entity ZI_0226_SD
  as select from zt0226_sd

{
  key costcenter            as Costcenter,
  key costctr_hier_grp      as CostctrHierGrp,
      valid_to              as ValidTo,

      valid_from            as ValidFrom,
      costcenter_type       as CostcenterType,
      comp_code             as CompCode,
      profit_ctr            as ProfitCtr,
      person_in_charge      as PersonInCharge,
      name                  as Name,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
