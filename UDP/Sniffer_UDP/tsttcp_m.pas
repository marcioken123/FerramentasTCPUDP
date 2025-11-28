unit tsttcp_m;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, MyDlls_DX, ExtCtrls, IdBaseComponent,
  IdComponent, IdUDPBase, IdUDPServer, IdUDPClient, IdSocketHandle,
  IdGlobal;

type
  TfrmPrincipal = class(TForm)
    Panel1: TPanel;
    pnlInBuf: TPanel;
    pnlClearInBuf: TPanel;
    Button2: TButton;
    Splitter1: TSplitter;
    pnlStatus: TPanel;
    pnlClearStatus: TPanel;
    Button3: TButton;
    lblRecebimento: TLabel;
    lblStatus: TLabel;
    InbufMemo: TMemo;
    ClientStatusMemo: TMemo;
    lblServer: TLabel;
    btnOpenserver: TButton;
    btnCloseserver: TButton;
    lblClient: TLabel;
    btnOpenclient: TButton;
    btnCloseclient: TButton;
    edPortServer: TEdit;
    lblAdressClient: TLabel;
    edAdressClient: TEdit;
    lblPortclient: TLabel;
    edPortClient: TEdit;
    Button6: TButton;
    sdgSalvaDados: TSaveDialog;
    rgConvert: TRadioGroup;
    ServerUDP: TIdUDPServer;
    lblAdressServer: TLabel;
    edAdressServer: TEdit;
    lblPortserver: TLabel;
    Label1: TLabel;
    UDPClient: TIdUDPClient;
    Timer1: TTimer;
    ServerStatusMemo: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure btnOpenserverClick(Sender: TObject);
    procedure btnCloseserverClick(Sender: TObject);
    procedure btnOpenclientClick(Sender: TObject);
    procedure btnCloseclientClick(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure ServerUDPAfterBind(Sender: TObject);
    procedure ServerUDPBeforeBind(AHandle: TIdSocketHandle);
    procedure ServerUDPStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure ServerUDPUDPException(AThread: TIdUDPListenerThread; ABinding: TIdSocketHandle; const AMessage: string; const AExceptionClass: TClass);
    procedure ServerUDPUDPRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
    procedure UDPClientConnected(Sender: TObject);
    procedure UDPClientDisconnected(Sender: TObject);
    procedure UDPClientStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure Timer1Timer(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    { Private declarations }
    function Converte_caracteres(s: String) : String;
  public
    { Public declarations }
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.DFM}

function TfrmPrincipal.Converte_caracteres(s: String) : String;
var
  i : integer;
begin
  Result := '';
  if s  <> '' then
  begin
    for i := 1 to length(s) do
    begin
      case rgConvert.ItemIndex of
        0 : Result := Result + '<' + IntToHex(Ord(s[i]),2) + 'h>';
        1 : Result := Result + '<' + IntToStr(Ord(s[i])) + 'd>';
        2 : begin
              case s[i] of
                ' '..'~' : Result := Result + s[i];
                else       Result := Result + '<' + IntToHex(Ord(s[i]),2) + 'h>'
              end;
            end;
        3 : begin
              case s[i] of
                ' '..'~' : Result := Result + s[i];
                else       Result := Result + '<' + IntToStr(Ord(s[i])) + 'd>'
              end;
            end;
        4 : begin
              case s[i] of
                ' '..'~' : Result := Result + '/' + s[i] + '\ ';
                else       Result := Result + IntToHex(Ord(s[i]),2) + ' '
              end;
            end;
      end; //case
    end; //for do

    case rgConvert.ItemIndex of
      4 : Result := ReplaceAll(Result, '\ /', '');
    end;
  end;
end;


procedure TfrmPrincipal.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetAppIniFileName);
  try
    edAdressServer.Text    := arq.ReadString ('Settings', 'AdressServer'     , '' );
    edPortServer  .Text    := arq.ReadString ('Settings', 'PortServer'       , '' );
    edAdressClient.Text    := arq.ReadString ('Settings', 'AdressClient'     , '' );
    edPortClient  .Text    := arq.ReadString ('Settings', 'PortClient'       , '' );
    pnlInBuf      .Height  := arq.ReadInteger('Position', 'pnlInBufHeight'   , 100);
  finally
    arq.Free;
  end;  { try .. finally }
  LoadPosition(frmPrincipal);
  InBufMemo.Clear;
  ServerStatusMemo.Clear;
  ClientStatusMemo.Clear;
end;


procedure TfrmPrincipal.FormResize(Sender: TObject);
begin
  ServerStatusMemo.Width := (pnlStatus.ClientWidth - pnlClearStatus.Width) div 2;
end;

procedure TfrmPrincipal.UDPClientConnected(Sender: TObject);
begin
  ClientStatusMemo.Lines.Add('Event OnConnected');
end;


procedure TfrmPrincipal.UDPClientDisconnected(Sender: TObject);
begin
  ClientStatusMemo.Lines.Add('Event OnDisconnected');
end;


procedure TfrmPrincipal.UDPClientStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s : string;
begin
  case AStatus of
    hsResolving     : s := 'hsResolving    ';
    hsConnecting    : s := 'hsConnecting   ';
    hsConnected     : s := 'hsConnected    ';
    hsDisconnecting : s := 'hsDisconnecting';
    hsDisconnected  : s := 'hsDisconnected ';
    hsStatusText    : s := 'hsStatusText   ';
    ftpTransfer     : s := 'ftpTransfer    ';
    ftpReady        : s := 'ftpReady       ';
    ftpAborted      : s := 'ftpAborted     ';
  end;
  ClientStatusMemo.Lines.Add('Event OnStatus = ' + AStatusText + ' (' + s + ')');
end;


procedure TfrmPrincipal.FormClose(Sender: TObject; var Action: TCloseAction);
var
  arq : TIniFile;
begin
  ServerUDP.Active := false;
  UDPClient.Disconnect;

  arq := TIniFile.Create(GetAppIniFileName);
  try
    arq.WriteString ('Settings', 'AdressServer'     , edAdressServer.Text   );
    arq.WriteString ('Settings', 'PortServer'       , edPortServer.Text     );
    arq.WriteString ('Settings', 'AdressClient'     , edAdressClient.Text   );
    arq.WriteString ('Settings', 'PortClient'       , edPortClient.Text     );
    arq.WriteInteger('Position', 'pnlInBufHeight'   , pnlInBuf .Height      );
  finally
    arq.Free;
  end;  { try .. finally }
  SavePosition(frmPrincipal);
end;


procedure TfrmPrincipal.Button2Click(Sender: TObject);
begin
  InBufMemo.Clear;
end;


procedure TfrmPrincipal.Button3Click(Sender: TObject);
begin
  ServerStatusMemo.Clear;
  ClientStatusMemo.Clear;
end;


procedure TfrmPrincipal.btnOpenserverClick(Sender: TObject);
begin
  if (not ServerUDP.Active) Then
  begin
    if (edAdressServer.Text = '') or (edPortServer.Text = '') Then
    begin
      Application.MessageBox('Informe IP Adress e Porta.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      Try
        ServerUDP.Bindings.Clear;
        ServerUDP.Bindings.DefaultPort := strtoint(edPortServer.Text);
        ServerUDP.Bindings.Add.IP      := edAdressServer.Text;
        ServerUDP.Active               := True;
        ServerUDP.BroadcastEnabled     := true;

        if ServerUDP.Active then
          ServerStatusMemo.Lines.Add('Socket ativo.')
        else
          ServerStatusMemo.Lines.Add('Socket NÃO ativo.')
     Except
        Application.MessageBox('Não foi possível conectar Server.', 'Informação', MB_ICONINFORMATION);
      end;
    end;
  end
  else
  begin
    Application.MessageBox('Server já está ativo.', 'Informação', MB_ICONINFORMATION);
  end;
end;


procedure TfrmPrincipal.btnCloseserverClick(Sender: TObject);
begin
  ServerUDP.Active := False;

  if ServerUDP.Active then
    ServerStatusMemo.Lines.Add('Socket ativo.')
  else
    ServerStatusMemo.Lines.Add('Socket NÃO ativo.')
end;


procedure TfrmPrincipal.btnOpenclientClick(Sender: TObject);
begin
  if not UDPClient.Active Then
  begin
    if (edAdressClient.Text = '') or (edPortClient.Text = '') Then
    begin
      Application.MessageBox('Informe IP Adress e Porta.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      Try
        UDPClient.Host := edAdressClient.Text;
        UDPClient.Port := strtoint(edPortClient.Text);
        UDPClient.BroadcastEnabled := true;
        UDPClient.Active := True;
        UDPClient.Connect;

        if UDPClient.Active then
          ClientStatusMemo.Lines.Add('Socket ativo')
        else
          ClientStatusMemo.Lines.Add('Socket NÃO ativo')
      Except
        Application.MessageBox('Não foi possível conectar.', 'Informação', MB_ICONINFORMATION)
      end;
    end;
  end
  else
  begin
    Application.MessageBox('Cliente já está ativo.', 'Informação', MB_ICONINFORMATION);
  end;
end;


procedure TfrmPrincipal.btnCloseclientClick(Sender: TObject);
begin
  UDPClient.Active := False;
  UDPClient.Disconnect;

  if UDPClient.Connected then
    ClientStatusMemo.Lines.Add('Socket conectado')
  else
    ClientStatusMemo.Lines.Add('Socket NÃO conectado')
end;


procedure TfrmPrincipal.Button6Click(Sender: TObject);
begin
  if sdgSalvaDados.Execute Then
    InbufMemo.Lines.SaveToFile(sdgSalvaDados.FileName);
end;


procedure TfrmPrincipal.ServerUDPAfterBind(Sender: TObject);
begin
  ServerStatusMemo.Lines.Add('Event OnAfterBind');
end;


procedure TfrmPrincipal.ServerUDPBeforeBind(AHandle: TIdSocketHandle);
begin
  ServerStatusMemo.Lines.Add('Event OnBeforeBind');
end;


procedure TfrmPrincipal.ServerUDPStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s : string;
begin
  case AStatus of
    hsResolving     : s := 'hsResolving    ';
    hsConnecting    : s := 'hsConnecting   ';
    hsConnected     : s := 'hsConnected    ';
    hsDisconnecting : s := 'hsDisconnecting';
    hsDisconnected  : s := 'hsDisconnected ';
    hsStatusText    : s := 'hsStatusText   ';
    ftpTransfer     : s := 'ftpTransfer    ';
    ftpReady        : s := 'ftpReady       ';
    ftpAborted      : s := 'ftpAborted     ';
  end;
  ServerStatusMemo.Lines.Add('Event OnStatus = ' + AStatusText + ' (' + s + ')');
end;


procedure TfrmPrincipal.ServerUDPUDPException(AThread: TIdUDPListenerThread; ABinding: TIdSocketHandle; const AMessage: string; const AExceptionClass: TClass);
begin
  ServerStatusMemo.Lines.Add('Event OnUdpException = ' + AMessage + ' (' + AExceptionClass.ClassName + ')');
end;


procedure TfrmPrincipal.ServerUDPUDPRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
var
  s : String ;
begin
  ServerStatusMemo.Lines.Add('ClientRead: ' + ABinding.PeerIP);
  try
    s := BytesToString(AData);
    InBufMemo.lines.add('');
    InBufMemo.lines.add('=================== ' + FormatDateTime('hh:nn:ss,zzz', now) + ' - CLI => SRV');
    InBufMemo.lines.add(Converte_caracteres(s));
//    UDPClient.Send(s);
    UDPClient.SendBuffer(AData);
  except
    ServerStatusMemo.Lines.Add('Erro na procedure de leitura.');
  end;
end;


procedure TfrmPrincipal.Timer1Timer(Sender: TObject);
var
  i : integer;
  s : string;
begin
  if not UDPClient.Connected then
    Exit;

  s := UDPClient.ReceiveString (1);
  if s <> '' then
  begin
    ClientStatusMemo.Lines.Add('Read');
    InBufMemo.lines.add('');
    InBufMemo.lines.add('=================== ' + FormatDateTime('hh:nn:ss,zzz', now) + ' - SRV => CLI');
    InBufMemo.lines.add(Converte_caracteres(s));

    for i := 0 to ServerUDP.Bindings.Count - 1 do
      ServerUDP.Send (ServerUDP.Bindings.Items[i].PeerIP,ServerUDP.Bindings.Items[i].PeerPort,s);
  end;
end;


end.
