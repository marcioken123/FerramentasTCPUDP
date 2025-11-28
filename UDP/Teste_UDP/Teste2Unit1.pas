unit Teste2Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, IdUDPServer, IdBaseComponent, IdComponent, IdUDPBase,
  IdUDPClient, StdCtrls, IdSocketHandle, Buttons, DB;

type
  TForm1 = class(TForm)
    btnOpenclient: TBitBtn;
    IdUDPClient1: TIdUDPClient;
    IdUDPServer1: TIdUDPServer;
    btnCloseclient: TBitBtn;
    btnEnviar: TBitBtn;
    btnOpenserver: TBitBtn;
    btnCloseserver: TBitBtn;
    grpServer: TGroupBox;
    edIPserver: TEdit;
    lblIPserver: TLabel;
    lblPortaserver: TLabel;
    edPortserver: TEdit;
    grpClient: TGroupBox;
    lblIPclient: TLabel;
    lblPortclient: TLabel;
    edIPclient: TEdit;
    edPortclient: TEdit;
    edDados: TEdit;
    memoDadosrecebidos: TMemo;
    lblDadosrecebidos: TLabel;
    procedure IdUDPServer1UDPRead(Sender: TObject; AData: TStream;
      ABinding: TIdSocketHandle);
    procedure btnOpenclientClick(Sender: TObject);
    procedure btnCloseclientClick(Sender: TObject);
    procedure btnOpenserverClick(Sender: TObject);
    procedure btnCloseserverClick(Sender: TObject);
    procedure btnEnviarClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.IdUDPServer1UDPRead(Sender: TObject; AData: TStream;
  ABinding: TIdSocketHandle);
var
  Str : String;
begin
  SetLength(Str, AData.Size);
  AData.Read(Pointer(Str)^, AData.Size);
  memoDadosrecebidos.lines.Add(Str);
end;


procedure TForm1.btnOpenclientClick(Sender: TObject);
begin
  if not IdUDPClient1.Active Then
  begin
    if (edIPclient.Text = '') or (edPortclient.Text = '') Then
    begin
      Application.MessageBox('Informe o IP Adress e a porta do cliente.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      IdUDPClient1.Host := edIPclient.Text;
      IdUDPClient1.Port := StrToIntDef(edPortclient.Text, 0);
    end;
  end
  else
  begin
    Application.MessageBox('Client já está ativo.', 'Informação', MB_ICONINFORMATION);
  end;
end;


procedure TForm1.btnCloseclientClick(Sender: TObject);
begin
  IdUDPClient1.Active := False;
  IdUDPClient1.Host := '';
  IdUDPClient1.Port := 0;
end;


procedure TForm1.btnOpenserverClick(Sender: TObject);
begin
  if not IdUDPServer1.Active Then
  begin
    if (edIPserver.Text = '') or (edPortserver.Text = '') Then
    begin
      Application.MessageBox('Informe o IP Adress e a porta do servidor.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      Try
        IdUDPServer1.Bindings.Clear;
        IdUDPServer1.Bindings.DefaultPort := strtoint(edPortserver.Text);
        IdUDPServer1.Bindings.Add.IP      := edIPserver.Text;
        IdUDPServer1.Active := True;
        IdUDPServer1.BroadcastEnabled := True;
      Except
        Application.MessageBox('Não foi possível conectar.', 'Informação', MB_ICONINFORMATION)
      end;
    end;
  end
  else
  begin
    Application.MessageBox('Server já está ativo.', 'Informação', MB_ICONINFORMATION);
  end;
end;


procedure TForm1.btnCloseserverClick(Sender: TObject);
begin
  IdUDPServer1.Active := False;
end;


procedure TForm1.btnEnviarClick(Sender: TObject);
begin
{  if IdUDPServer1.Active Then
  begin
    if (edIPserver.Text = '') or (edPortserver.Text = '') Then
      Application.MessageBox('Informe o IP Adress e a porta do servidor.', 'Informação', MB_ICONINFORMATION)
    else
      IdUDPServer1.Send(edIPclient.Text,strtoint(edPortclient.Text),edDados.Text);
  end;}

  if (edDados.Text = '') or (IdUDPClient1.Host = '') or (IdUDPClient1.Port = 0) Then
  begin
    Application.MessageBox('Client não está ativo e/ou não foram digitados os dados a serem enviados.', 'Informação', MB_ICONINFORMATION)
  end
  else
    Try
      IdUDPClient1.Send(edDados.Text);
    Except
      Application.MessageBox('Não foi possível conectar ao Server.', 'Informação', MB_ICONINFORMATION)
    end;
end;


end.
