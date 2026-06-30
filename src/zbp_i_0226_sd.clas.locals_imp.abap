CLASS lhc_CostCenter DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR CostCenter RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR CostCenter RESULT result.
    METHODS downloadTemplate FOR MODIFY
      IMPORTING keys FOR ACTION CostCenter~downloadTemplate.
    METHODS uploadExcel FOR MODIFY
      IMPORTING keys FOR ACTION CostCenter~uploadExcel.

ENDCLASS.

CLASS lhc_CostCenter IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD downloadTemplate.
  ENDMETHOD.

  METHOD uploadExcel.
    DATA lt_excel        TYPE STANDARD TABLE OF zbp_i_0226_sd=>gty_excel.
    DATA lt_data_create  TYPE TABLE FOR CREATE zi_0226_sd.
    DATA lv_file_content TYPE xstring.

    DATA lt_excel_temp   TYPE TABLE OF zi_0226_sd.
    DATA lt_data_key     TYPE TABLE FOR READ IMPORT zi_0226_sd.
    TYPES tt_filter TYPE SORTED TABLE OF zi_0226_sd WITH UNIQUE DEFAULT KEY.

    lv_file_content = keys[ 1 ]-%param-fileContent.

    DATA(lo_document) = xco_cp_xlsx=>document->for_file_content( lv_file_content   )->read_access( ).

    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1  ).

    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->from_row(
                              xco_cp_xlsx=>coordinate->for_numeric_value( 2 )  )->get_pattern( ).

    lo_worksheet->select( o_sel_pattern )->row_stream(
    )->operation->write_to( REF #( lt_excel ) )->set_value_transformation(
                                                  xco_cp_xlsx_read_access=>value_transformation->string_value )->execute( ).

    lt_excel_temp = CORRESPONDING #( lt_excel MAPPING Costcenter = costcenter
                                                      CostcenterType = costcentertype
                                                      CostctrHierGrp = costcentergrp
                                                      CompCode = companycode
                                                      ValidFrom = validto
                                                      Name = name
                                                      PersonInCharge = personresp
                                                      ProfitCtr = profitcenter ).

    SELECT * FROM zi_0226_sd
      FOR ALL ENTRIES IN
    @lt_excel_temp
      WHERE Costcenter     = @lt_excel_temp-Costcenter
        AND CostctrHierGrp = @lt_excel_temp-CostctrHierGrp
      INTO TABLE @DATA(lt_existing).

    IF lt_existing IS NOT INITIAL.

      DATA(lt_filter_old) = VALUE tt_filter( FOR wa_old IN lt_existing
                                             ( Costcenter     = wa_old-Costcenter
                                               CostctrHierGrp = wa_old-CostctrHierGrp ) ).

      lt_data_key = CORRESPONDING #( lt_filter_old ).

      MODIFY ENTITIES OF zi_0226_sd IN LOCAL MODE
             ENTITY CostCenter
             UPDATE FROM VALUE #( FOR wa_key IN lt_data_key
                                  FOR wa_modify IN lt_excel_temp
                                  WHERE ( Costcenter = wa_key-Costcenter AND CostctrHierGrp = wa_key-CostctrHierGrp )
                                  ( %tky                    = wa_key-%tky
                                    ValidFrom               = wa_modify-ValidFrom
                                    CompCode                = wa_modify-CompCode
                                    CostcenterType          = wa_modify-CostcenterType
                                    Name                    = wa_modify-Name
                                    ProfitCtr               = wa_modify-ProfitCtr
                                    PersonInCharge          = wa_modify-PersonInCharge
                                    %control-ValidFrom      = if_abap_behv=>mk-on
                                    %control-CompCode       = if_abap_behv=>mk-on
                                    %control-Costcenter     = if_abap_behv=>mk-on
                                    %control-CostcenterType = if_abap_behv=>mk-on
                                    %control-Name           = if_abap_behv=>mk-on
                                    %control-ProfitCtr      = if_abap_behv=>mk-on
                                    %control-PersonInCharge = if_abap_behv=>mk-on ) )
                     " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(lt_mapped_upd)
             " TODO: variable is assigned but never used (ABAP cleaner)
             REPORTED DATA(lt_reported_up)
             " TODO: variable is assigned but never used (ABAP cleaner)
             FAILED DATA(lt_failed_upd).

      DATA(lt_create) = FILTER tt_filter( lt_excel_temp EXCEPT IN lt_filter_old
                                           WHERE     Costcenter     = Costcenter
                                                 AND CostctrHierGrp = CostctrHierGrp ).

      IF lt_create IS NOT INITIAL.

        lt_excel = CORRESPONDING #( lt_create MAPPING costcenter = Costcenter
                                                      costcentertype = CostcenterType
                                                      costcentergrp = CostctrHierGrp
                                                      companycode = CompCode
                                                      validfrom = ValidFrom
                                                      validto = ValidTo
                                                      Name = Name
                                                      personresp = PersonInCharge
                                                      profitcenter = ProfitCtr ).

      ENDIF.

    ENDIF.

    IF lines( lt_existing ) <> lines( lt_excel ).

      lt_data_create = VALUE #( FOR wa IN lt_excel INDEX INTO lv_index
                                ( %cid     = |CID_{ lv_index }|
                                  %data    = VALUE #( Costcenter     = wa-costcenter
                                                      CostctrHierGrp = wa-costcentergrp
                                                      ValidTo        = wa-validto
                                                      ValidFrom      = wa-validfrom
                                                      CompCode       = wa-companycode
                                                      CostcenterType = wa-costcentertype
                                                      Name           = wa-name
                                                      PersonInCharge = wa-personresp
                                                      ProfitCtr      = wa-profitcenter )
                                  %control = VALUE #( Costcenter     = if_abap_behv=>mk-on
                                                      CostctrHierGrp = if_abap_behv=>mk-on
                                                      ValidTo        = if_abap_behv=>mk-on
                                                      ValidFrom      = if_abap_behv=>mk-on
                                                      CompCode       = if_abap_behv=>mk-on
                                                      CostcenterType = if_abap_behv=>mk-on
                                                      Name           = if_abap_behv=>mk-on
                                                      PersonInCharge = if_abap_behv=>mk-on
                                                      ProfitCtr      = if_abap_behv=>mk-on )      ) ).

      MODIFY ENTITIES OF zi_0226_sd IN LOCAL MODE
             ENTITY CostCenter
             CREATE FIELDS ( Costcenter CostctrHierGrp ValidTo ValidFrom CostcenterType CompCode Name PersonInCharge ProfitCtr )
             WITH lt_data_create
             " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(lt_mapped)
             " TODO: variable is assigned but never used (ABAP cleaner)
             REPORTED DATA(lt_reported)
             " TODO: variable is assigned but never used (ABAP cleaner)
             FAILED DATA(lt_failed).

    ENDIF.
  ENDMETHOD.
ENDCLASS.
