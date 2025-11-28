object Form1: TForm1
  Left = 310
  Top = 195
  Width = 473
  Height = 252
  Caption = 'Client/Server - UDP'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object lblDadosrecebidos: TLabel
    Left = 10
    Top = 152
    Width = 88
    Height = 13
    Caption = 'Dados Recebidos:'
  end
  object btnOpenclient: TBitBtn
    Left = 256
    Top = 8
    Width = 97
    Height = 25
    Caption = 'Open Client'
    TabOrder = 0
    OnClick = btnOpenclientClick
  end
  object btnCloseclient: TBitBtn
    Left = 360
    Top = 8
    Width = 97
    Height = 25
    Caption = 'Close Client'
    TabOrder = 1
    OnClick = btnCloseclientClick
  end
  object btnEnviar: TBitBtn
    Left = 384
    Top = 120
    Width = 73
    Height = 25
    Caption = 'Enviar'
    TabOrder = 2
    OnClick = btnEnviarClick
  end
  object btnOpenserver: TBitBtn
    Left = 8
    Top = 8
    Width = 97
    Height = 25
    Caption = 'Open Server'
    TabOrder = 3
    OnClick = btnOpenserverClick
  end
  object btnCloseserver: TBitBtn
    Left = 112
    Top = 8
    Width = 97
    Height = 25
    Caption = 'Close Server'
    TabOrder = 4
    OnClick = btnCloseserverClick
  end
  object grpServer: TGroupBox
    Left = 8
    Top = 40
    Width = 201
    Height = 73
    Caption = 'Server'
    TabOrder = 5
    object lblIPserver: TLabel
      Left = 24
      Top = 23
      Width = 10
      Height = 13
      Caption = 'IP'
    end
    object lblPortaserver: TLabel
      Left = 8
      Top = 48
      Width = 25
      Height = 13
      Caption = 'Porta'
    end
    object edIPserver: TEdit
      Left = 39
      Top = 19
      Width = 154
      Height = 21
      TabOrder = 0
      Text = '192.168.0.10'
    end
    object edPortserver: TEdit
      Left = 39
      Top = 44
      Width = 65
      Height = 21
      TabOrder = 1
      Text = '3001'
    end
  end
  object grpClient: TGroupBox
    Left = 256
    Top = 40
    Width = 201
    Height = 73
    Caption = 'Client'
    TabOrder = 6
    object lblIPclient: TLabel
      Left = 24
      Top = 23
      Width = 10
      Height = 13
      Caption = 'IP'
    end
    object lblPortclient: TLabel
      Left = 8
      Top = 48
      Width = 25
      Height = 13
      Caption = 'Porta'
    end
    object edIPclient: TEdit
      Left = 39
      Top = 19
      Width = 154
      Height = 21
      TabOrder = 0
      Text = '192.168.0.10'
    end
    object edPortclient: TEdit
      Left = 39
      Top = 44
      Width = 65
      Height = 21
      TabOrder = 1
      Text = '3001'
    end
  end
  object edDados: TEdit
    Left = 8
    Top = 123
    Width = 369
    Height = 21
    TabOrder = 7
  end
  object memoDadosrecebidos: TMemo
    Left = 8
    Top = 168
    Width = 449
    Height = 49
    TabOrder = 8
  end
  object IdUDPClient1: TIdUDPClient
    Port = 0
    ReceiveTimeout = 0
    Left = 432
  end
  object IdUDPServer1: TIdUDPServer
    Bindings = <>
    DefaultPort = 3001
    OnUDPRead = IdUDPServer1UDPRead
  end
end
