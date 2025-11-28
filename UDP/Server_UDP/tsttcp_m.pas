unit tsttcp_m;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, ExtCtrls, IdBaseComponent, MyDlls_DX,
  IdComponent, IdUDPBase, IdUDPServer, IdSocketHandle, IdGlobal;

type
  TForm1 = class(TForm)
    Panel1: TPanel;
    Label2: TLabel;
    ServiceEdit: TEdit;
    Label3: TLabel;
    edPortEdit: TEdit;
    OpenBtn: TButton;
    CloseBtn: TButton;
    pnlOutBuf: TPanel;
    Splitter2: TSplitter;
    pnlClearOutBuf: TPanel;
    Button1: TButton;
    pnlInBuf: TPanel;
    pnlClearInBuf: TPanel;
    Button2: TButton;
    Splitter1: TSplitter;
    pnlStatus: TPanel;
    pnlClearStatus: TPanel;
    Button3: TButton;
    lblEnvio: TLabel;
    lblRecebimento: TLabel;
    lblStatus: TLabel;
    OutBufMemo: TMemo;
    InbufMemo: TMemo;
    StatusMemo: TMemo;
    HexRadio: TRadioButton;
    DecRadio: TRadioButton;
    WriteBtn: TButton;
    ServerUDP: TIdUDPServer;
    Label1: TLabel;
    procedure OpenBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure WriteBtnClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure ServerUDPUDPRead(AThread: TIdUDPListenerThread;
      const AData: TIdBytes; ABinding: TIdSocketHandle);
    procedure ServerUDPAfterBind(Sender: TObject);
    procedure ServerUDPBeforeBind(AHandle: TIdSocketHandle);
    procedure ServerUDPStatus(ASender: TObject; const AStatus: TIdStatus;
      const AStatusText: string);
    procedure ServerUDPUDPException(AThread: TIdUDPListenerThread;
      ABinding: TIdSocketHandle; const AMessage: string;
      const AExceptionClass: TClass);
    procedure lblRecebimentoDblClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.DFM}

procedure TForm1.OpenBtnClick(Sender: TObject);
begin
  if not ServerUDP.Active Then
  begin
    if (ServiceEdit.Text = '') or (edPortEdit.Text = '') Then
    begin
      Application.MessageBox('Informe o IP Adress a porta do servidor e a porta de envio.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      Try
        ServerUDP.Bindings.Clear;
        ServerUDP.Bindings.DefaultPort := strtoint(edPortEdit.Text);
        ServerUDP.Bindings.Add.IP      := ServiceEdit.Text;
        ServerUDP.Active := True;
        ServerUDP.BroadcastEnabled := True;

        if ServerUDP.Active then
          StatusMemo.Lines.Add('Socket ativo.')
        else
          StatusMemo.Lines.Add('Socket NÃO ativo.')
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

procedure TForm1.CloseBtnClick(Sender: TObject);
begin
  ServerUDP.Active := False;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetApplicationPath + '\AspUdpServer.Ini');
  try
    ServiceEdit.Text := arq.ReadString ('Settings', 'Service'  , '' );
    edPortEdit.Text  := arq.ReadString ('Settings', 'Port'     , '' );
    pnlOutBuf.Height := arq.ReadInteger('Position', 'pnlOutBufHeight', 100);
    pnlInBuf .Height := arq.ReadInteger('Position', 'pnlInBufHeight' , 100);
  finally
    arq.Free;
  end;  { try .. finally }
  LoadPosition(Form1);
  OutBufMemo.Clear;
  InBufMemo.Clear;
  StatusMemo.Clear;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetApplicationPath + '\AspUdpServer.Ini');
  try
    arq.WriteString('Settings', 'Service'  , ServiceEdit.Text);
    arq.WriteString('Settings', 'Port'     , edPortEdit.Text   );
    arq.WriteInteger('Position', 'pnlOutBufHeight', pnlOutBuf.Height);
    arq.WriteInteger('Position', 'pnlInBufHeight' , pnlInBuf .Height);
  finally
    arq.Free;
  end;  { try .. finally }
  SavePosition(Form1);
end;

procedure TForm1.WriteBtnClick(Sender: TObject);
var
  S: string;
  aux, aux2 : string;
  i : integer;
  texting : boolean;
begin
  aux := OutBufMemo.Text;
  aux2 := '';
  s := '';
  texting := false;
  if aux <> '' then
  begin
    for i := 1 to length(aux) do
    begin
      if texting then
      begin
        if aux[i] = '\' then
          texting := false
        else
          s := s + aux[i];
      end
      else
      begin
        case aux[i] of
          '0'..'9', 'a'..'f', 'A'..'F' : aux2 := aux2 + aux[i];
          ' ', ';', ',' : begin
                            if aux2 <> '' then
                            begin
                              if DecRadio.Checked then
                                s := s + chr(strtoint(aux2))
                              else
                                s := s + chr(strtoint('$'+aux2));
                            end;
                            aux2 := '';
                          end;
          '/' : texting := true;
          '\' : texting := false;
        end;  { case }
      end;  { else }
    end;  { for i }
    if ((not texting) and (aux2 <> '')) then
    begin
      if DecRadio.Checked then
        s := s + chr(strtoint(aux2))
      else
        s := s + chr(strtoint('$'+aux2));
    end;
  end;  { if aux }

  for i := 0 to ServerUDP.Bindings.Count - 1 do
    ServerUDP.Send (ServerUDP.Bindings.Items[i].PeerIP,ServerUDP.Bindings.Items[i].PeerPort,s);
end;

procedure TForm1.lblRecebimentoDblClick(Sender: TObject);
var
  s : string;
begin
  s := 'monitor.txt';
  if InputQuery('Salvar como', 'Salvar Inbufer como:', s) then
    InbufMemo.Lines.SaveToFile(GetApplicationPath + '\' + s);
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  OutbufMemo.Clear;
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  InBufMemo.Clear;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  StatusMemo.Clear;
end;

procedure TForm1.ServerUDPAfterBind(Sender: TObject);
begin
  StatusMemo.Lines.Add('Event OnAfterBind');
end;

procedure TForm1.ServerUDPBeforeBind(AHandle: TIdSocketHandle);
begin
  StatusMemo.Lines.Add('Event OnBeforeBind');
end;

procedure TForm1.ServerUDPStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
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
  StatusMemo.Lines.Add('Event OnStatus = ' + AStatusText + ' (' + s + ')');
end;

procedure TForm1.ServerUDPUDPException(AThread: TIdUDPListenerThread;
  ABinding: TIdSocketHandle; const AMessage: string;
  const AExceptionClass: TClass);
begin
  StatusMemo.Lines.Add('Event OnUdpException = ' + AMessage + ' (' + AExceptionClass.ClassName + ')');
end;

procedure TForm1.ServerUDPUDPRead (AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
var
  i      : integer;
  s, aux : string;
begin
  StatusMemo.Lines.Add('ClientRead: ' + ABinding.PeerIP);
  try
    s := BytesToString(AData);
    aux := '';
    if s  <> '' then
    begin
      for i := 1 to length(s) do
      begin
        case s[i] of
           ' '..'~' : aux := aux + s[i];
           else
           begin
             if DecRadio.Checked then
               aux := aux + '<' + IntToStr(Ord(s[i])) + 'd>'
             else
               aux := aux + '<' + IntToHex(Ord(s[i]),2) + 'h>'
           end;
        end; //case
      end; //for do
    end;
    InBufMemo.Text := InBufMemo.Text + aux;
  except
    StatusMemo.Lines.Add('Erro na procedure de leitura.');
  end;
end;

end.
