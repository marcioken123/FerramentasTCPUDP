unit tsttcp_m;

{$J+}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, MyDlls_DX, ExtCtrls;

type
  TForm1 = class(TForm)
    ServerSocket: TServerSocket;
    Panel1: TPanel;
    Label2: TLabel;
    ServiceEdit: TEdit;
    Label3: TLabel;
    PortEdit: TEdit;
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
    rbCodigoASCII: TRadioButton;
    rbCaracteresLegiveis: TRadioButton;
    chkProcessarProtocoloCompleto: TCheckBox;
    rbNenhum: TRadioButton;
    procedure OpenBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure WriteBtnClick(Sender: TObject);
    procedure Label5DblClick(Sender: TObject);
    procedure ServerSocketAccept(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketClientConnect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketClientDisconnect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketClientError(Sender: TObject;
      Socket: TCustomWinSocket; ErrorEvent: TErrorEvent;
      var ErrorCode: Integer);
    procedure ServerSocketClientRead(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketClientWrite(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketGetSocket(Sender: TObject; Socket: NativeInt;
      var ClientSocket: TServerClientWinSocket);
    procedure ServerSocketGetThread(Sender: TObject;
      ClientSocket: TServerClientWinSocket;
      var SocketThread: TServerClientThread);
    procedure ServerSocketListen(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ServerSocketThreadEnd(Sender: TObject;
      Thread: TServerClientThread);
    procedure ServerSocketThreadStart(Sender: TObject;
      Thread: TServerClientThread);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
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
  if ServerSocket.Active then
    Application.MessageBox('Socket já está ativo.', 'Erro', MB_ICONWARNING)
  else
  begin
    ServerSocket.Service := ServiceEdit.Text;
    ServerSocket.Port    := strtoint(PortEdit.Text);
    ServerSocket.Open;
  end;  { else }
end;

procedure TForm1.CloseBtnClick(Sender: TObject);
begin
  ServerSocket.Close;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetApplicationPath + '\AspTcpIp.Ini');
  try
    ServiceEdit.Text := arq.ReadString ('Settings', 'Service'        , '' );
    PortEdit.Text    := arq.ReadString ('Settings', 'Port'           , '' );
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
  arq := TIniFile.Create(GetApplicationPath + '\AspTcpIp.Ini');
  try
    arq.WriteString('Settings', 'Service', ServiceEdit.Text);
    arq.WriteString('Settings', 'Port', PortEdit.Text);

    arq.WriteInteger('Position', 'pnlOutBufHeight', pnlOutBuf.Height);
    arq.WriteInteger('Position', 'pnlInBufHeight' , pnlInBuf .Height);
  finally
    arq.Free;
  end;  { try .. finally }
  SavePosition(Form1);
end;

procedure TForm1.WriteBtnClick(Sender: TObject);
var
  S         : string;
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

  for i := 0 to ServerSocket.Socket.ActiveConnections - 1 do
    ServerSocket.Socket.Connections[i].sendText(s);
end;

procedure TForm1.Label5DblClick(Sender: TObject);
var
  s : string;
begin
  s := 'monitor.txt';
  if InputQuery('Salvar como', 'Salvar Inbufer como:', s) then
    InbufMemo.Lines.SaveToFile(GetApplicationPath + '\' + s);
end;

procedure TForm1.ServerSocketAccept(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Accept: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientConnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('ClientConnect: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientDisconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('ClientDisconnect: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientError(Sender: TObject;
  Socket: TCustomWinSocket; ErrorEvent: TErrorEvent;
  var ErrorCode: Integer);
begin
  StatusMemo.Lines.Add('ClientError - Erro: ' + inttostr(ErrorCode) + ' - IP: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientRead(Sender: TObject; Socket: TCustomWinSocket);
const
  ApenasContarTempo = true;
  STX               = #2;
  ETX               = #3;

  ReceivingProtocol : boolean = false;
  Protocol          : string = '';
  IniTime           : TDateTime = 0;
var
  I           : Word;
  S, aux      : AnsiString;
  Ret         : integer;
  ElapsedTime : TDateTime;

  function ConverteASCII (s : string) : string;
  var
    i : integer;
  begin
    Result := '';
    for i := 1 to length(s) do
      if (rbCodigoASCII.Checked) and ((s[i] < ' ') or (s[i] > '~')) then
      begin
        if DecRadio.Checked then
          Result := Result + '<' + IntToStr(Ord(s[i])) + 'd>'
        else
          Result := Result + '<' + IntToHex(Ord(s[i]),2) + 'h>'
      end
      else
         Result := Result + s[i];
  end;

begin
  StatusMemo.Lines.Add('ClientRead: ' + Socket.RemoteAddress);
  S := Socket.ReceiveText;

  aux := '';
  for i := 1 to length(s) do
  begin
    if chkProcessarProtocoloCompleto.Checked then
    begin
      if S[I] = STX then
      begin
        IniTime           := now;
        ReceivingProtocol := True;
        Protocol          := '';
      end
      else if S[I] = ETX then
      begin
        ElapsedTime := now - IniTime;
        StatusMemo.Lines.Add('ElapsedTime = ' + FormatDateTime('hh:nn:ss,zzz', ElapsedTime));

        ReceivingProtocol := false;
        aux := STX + Protocol + ETX;
        Protocol := '';
      end
      else if ReceivingProtocol then
        Protocol := Protocol + S[I];
    end
    else
      aux := aux + s[i];
  end; { for }

  if (aux <> '') and (not rbNenhum.Checked) then
    InBufMemo.Text := InBufMemo.Text + ConverteASCII(aux);
end;

procedure TForm1.ServerSocketClientWrite(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('ClientWrite: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketGetSocket(Sender: TObject; Socket: NativeInt;
  var ClientSocket: TServerClientWinSocket);
begin
  StatusMemo.Lines.Add('GetSocket');
end;

procedure TForm1.ServerSocketGetThread(Sender: TObject;
  ClientSocket: TServerClientWinSocket;
  var SocketThread: TServerClientThread);
begin
  StatusMemo.Lines.Add('GetThread: ' + ClientSocket.RemoteAddress);
end;

procedure TForm1.ServerSocketListen(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Listen: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketThreadEnd(Sender: TObject;
  Thread: TServerClientThread);
begin
  StatusMemo.Lines.Add('ThreadEnd: ' + Thread.ClientSocket.RemoteAddress);
end;

procedure TForm1.ServerSocketThreadStart(Sender: TObject;
  Thread: TServerClientThread);
begin
  StatusMemo.Lines.Add('ThreadStart: ' + Thread.ClientSocket.RemoteAddress);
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

end.
