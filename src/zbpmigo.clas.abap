CLASS zbpmigo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS create.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zbpmigo IMPLEMENTATION.

  METHOD create.

    DATA: lv_po_number    TYPE string,
          lv_url          TYPE string,
          lo_http_client  TYPE REF TO if_http_client,
          lt_response     TYPE string,
          lv_status       TYPE i,
          ls_po_data      TYPE string, " Aqui será armazenado o JSON da PO
          lt_request_body TYPE string.

    " Número da ordem de compra (substituir pelo input real)
    lv_po_number = '4500001234'.

    " -------- 1. Buscar Dados da PO -------- "
    lv_url = |"/sap/opu/odata/sap/API_PURCHASEORDER_PROCESS_SRV/A_PurchaseOrder?$filter=PurchaseOrder eq "{ lv_po_number }" &$expand=to_PurchaseOrderItem"|.

    CALL METHOD cl_http_client=>create_by_url
      EXPORTING
        url    = lv_url
      IMPORTING
        client = lo_http_client
      EXCEPTIONS
        OTHERS = 1.

    IF sy-subrc <> 0.
      WRITE: 'Erro ao conectar na API de PO'.
      RETURN.
    ENDIF.

    lo_http_client->request->set_method( if_http_request=>co_request_method_get ).

    CALL METHOD lo_http_client->send
      EXCEPTIONS
        OTHERS = 1.

    CALL METHOD lo_http_client->receive
      EXCEPTIONS
        OTHERS = 1.

    IF sy-subrc = 0.
      lt_response = lo_http_client->response->get_cdata( ).
      lo_http_client->response->get_status( IMPORTING code = lv_status ).

      IF lv_status = 200.
        ls_po_data = lt_response. " Aqui os dados da PO são armazenados
      ELSE.
        WRITE: 'Erro ao buscar PO:', lt_response.
        RETURN.
      ENDIF.
    ENDIF.

    " -------- 2. Criar MIGO -------- "
    " Aqui você extrai os dados necessários da ls_po_data (JSON)
    " Exemplo: Material, Quantidade, Centro, Local de Estoque
    " Supondo que você extraia os valores corretamente, montamos o JSON da MIGO

    lt_request_body = | "GoodsMovementType": "101", "DocumentDate": "20250328", | &&
                    | "PostingDate": "20250328", "Material": "MAT001", | &&
                    | "Plant": "1000", "StorageLocation": "0001", | &&
                    | "Quantity": "10", "BaseUnit": "PC", | &&
                    | "ReferenceDocument": "{ lv_po_number }" |.


    " Criar cliente HTTP para API de movimentação de mercadorias
    lv_url = '/sap/opu/odata/sap/API_GOODS_MOVEMENT_SRV/A_GoodsMovementHeader'.

    CALL METHOD cl_http_client=>create_by_url
      EXPORTING
        url    = lv_url
      IMPORTING
        client = lo_http_client
      EXCEPTIONS
        OTHERS = 1.

    IF sy-subrc <> 0.
      WRITE: 'Erro ao conectar na API de MIGO'.
      RETURN.
    ENDIF.

    lo_http_client->request->set_method( if_http_request=>co_request_method_post ).
    lo_http_client->request->set_header_field( name  = 'Content-Type' value = 'application/json' ).
    lo_http_client->request->set_cdata( lt_request_body ).

    CALL METHOD lo_http_client->send
      EXCEPTIONS
        OTHERS = 1.

    CALL METHOD lo_http_client->receive
      EXCEPTIONS
        OTHERS = 1.

    IF sy-subrc = 0.
      lt_response = lo_http_client->response->get_cdata( ).
      lo_http_client->response->get_status( IMPORTING code = lv_status ).

      IF lv_status = 201.
        WRITE: 'MIGO criada com sucesso!'.
      ELSE.
        WRITE: 'Erro ao criar MIGO:', lt_response.
      ENDIF.
    ENDIF.

  ENDMETHOD.

ENDCLASS.


