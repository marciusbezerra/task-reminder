object fmTaskStart: TfmTaskStart
  Left = 723
  Top = 326
  Width = 385
  Height = 260
  Caption = 'fmTaskStart'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  WindowState = wsMinimized
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object mnOpcoes: TPopupMenu
    Left = 176
    Top = 120
    object mnLembretes: TMenuItem
      Caption = 'Lembretes...'
      OnClick = mnLembretesClick
    end
    object mnFinalizar: TMenuItem
      Caption = 'Finalizar'
      OnClick = mnFinalizarClick
    end
  end
  object cds: TClientDataSet
    Aggregates = <>
    Params = <>
    AfterInsert = cdsAfterInsert
    AfterPost = cdsAfterPost
    AfterDelete = cdsAfterDelete
    Left = 64
    Top = 160
    object cdsDataHoraCadastro: TDateTimeField
      DisplayLabel = 'Inclus'#227'o'
      FieldName = 'DataHoraCadastro'
      EditMask = '!99/99/00 !90:00;1; '
    end
    object cdsDataHoraAlerta: TDateTimeField
      DisplayLabel = 'Alerta'
      FieldName = 'DataHoraAlerta'
      EditMask = '!99/99/00 !90:00;1; '
    end
    object cdsMensagem: TStringField
      FieldName = 'Mensagem'
      Size = 255
    end
    object cdsFeito: TBooleanField
      FieldName = 'Feito'
    end
    object cdsTaskId: TAutoIncField
      DisplayLabel = 'Id'
      FieldName = 'TaskId'
    end
  end
end
