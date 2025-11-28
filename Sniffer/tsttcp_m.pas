unit tsttcp_m;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, MyDlls_DX, ExtCtrls;

type
  TForm1 = class(TForm)
    ServerSocket: TServerSocket;
    Panel1: TPanel;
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
    Client: TClientSocket;
    Label2: TLabel;
    OpenBtn: TButton;
    CloseBtn: TButton;
    Label5: TLabel;
    Button4: TButton;
    Button5: TButton;
    PortEdit: TEdit;
    Label4: TLabel;
    AdressEdit: TEdit;
    Label1: TLabel;
    PortClient: TEdit;
    Button6: TButton;
    sdgSalvaDados: TSaveDialog;
    rgConvert: TRadioGroup;
    Label3: TLabel;
    edDelay1: TEdit;
    edDelay2: TEdit;
    Label6: TLabel;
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
    procedure ClientConnect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientConnecting(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientDisconnect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientError(Sender: TObject; Socket: TCustomWinSocket;
      ErrorEvent: TErrorEvent; var ErrorCode: Integer);
    procedure ClientLookup(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientRead(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientWrite(Sender: TObject; Socket: TCustomWinSocket);
    procedure OpenBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure ServerSocketGetSocket(Sender: TObject; Socket: NativeInt;
      var ClientSocket: TServerClientWinSocket);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.DFM}

procedure TForm1.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetAppIniFileName);
  try
    PortEdit.Text    := arq.ReadString ('Settings', 'Port'           , '' );
    AdressEdit.Text  := arq.ReadString ('Settings', 'AdressClient'   , '' );
    PortClient.Text  := arq.ReadString ('Settings', 'PortClient'     , '' );
    edDelay1.Text    := arq.ReadString ('Settings', 'Delay1'         , '' );
    edDelay2.Text    := arq.ReadString ('Settings', 'Delay2'         , '' );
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
  arq := TIniFile.Create(GetAppIniFileName);
  try
    arq.WriteString ('Settings', 'Port'           , PortEdit.Text   );
    arq.WriteString ('Settings', 'AdressClient'   , AdressEdit.Text );
    arq.WriteString ('Settings', 'PortClient'     , PortClient.Text );
    arq.WriteInteger('Position', 'pnlOutBufHeight', pnlOutBuf.Height);
    arq.WriteInteger('Position', 'pnlInBufHeight' , pnlInBuf .Height);
    arq.WriteString ('Settings', 'Delay1'         , edDelay1.Text   );
    arq.WriteString ('Settings', 'Delay2'         , edDelay2.Text   );
  finally
    arq.Free;
  end;  { try .. finally }
  SavePosition(Form1);
end;

procedure TForm1.WriteBtnClick(Sender: TObject);
var
  S : AnsiString;
  aux, aux2 : AnsiString;
  i : integer;
  texting : boolean;
begin
  aux := AnsiString(OutBufMemo.Text);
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
                                s := s + AnsiChar(strtoint(String(aux2)))
                              else
                                s := s + AnsiChar(strtoint(String('$'+aux2)));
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
        s := s + AnsiChar(strtoint(String(aux2)))
      else
        s := s + AnsiChar(strtoint(String('$'+aux2)));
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
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' + 'Evento Servidor Accept: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientConnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ClientConnect: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientDisconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ClientDisconnect: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientError(Sender: TObject; Socket: TCustomWinSocket; ErrorEvent: TErrorEvent; var ErrorCode: Integer);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ClientError - Erro: ' + inttostr(ErrorCode) + ' - IP: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketClientRead(Sender: TObject; Socket: TCustomWinSocket);
const
  MensServ = 'RECEBIDO P/ SERVIDOR: ';
var
  i : integer;
  s, aux : AnsiString;
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ClientRead: ' + Socket.RemoteAddress);
  try
    s := Socket.ReceiveText;

    aux := '';
    if s  <> '' then
    begin
      for i := 1 to length(s) do
      begin
        case rgConvert.ItemIndex of
          0 : aux := aux + '<' + AnsiString(IntToHex(Ord(s[i]),2)) + 'h>';
          1 : aux := aux + '<' + AnsiString(IntToStr(Ord(s[i]))) + 'd>';
          2 : begin
                case s[i] of
                   ' '..'~' : aux := aux + s[i];
                   else       aux := aux + '<' + AnsiString(IntToHex(Ord(s[i]),2)) + 'h>'
                end;
              end;
          3 : begin
                case s[i] of
                   ' '..'~' : aux := aux + s[i];
                   else       aux := aux + '<' + AnsiString(IntToStr(Ord(s[i]))) + 'd>'
                end;
              end;
        end; //case
      end; //for do
    end;
    InBufMemo.lines.add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' + MensServ + string(aux));

    if StrToIntDef(edDelay1.Text, 0) > 0 then
    begin
      Delay(strtoint(edDelay1.Text));
      InBufMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' + 'Added delay ' + edDelay1.Text + ' ms');
    end;

    Client.Socket.SendText(s);
  except
    StatusMemo.Lines.Add('Erro na procedure de leitura.');
  end;
end;

procedure TForm1.ServerSocketClientWrite(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ClientWrite: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketGetSocket(Sender: TObject; Socket: NativeInt; var ClientSocket: TServerClientWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor GetSocket');
end;

procedure TForm1.ServerSocketGetThread(Sender: TObject;
  ClientSocket: TServerClientWinSocket;
  var SocketThread: TServerClientThread);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor GetThread: ' + ClientSocket.RemoteAddress);
end;

procedure TForm1.ServerSocketListen(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor Listen: ' + Socket.RemoteAddress);
end;

procedure TForm1.ServerSocketThreadEnd(Sender: TObject;
  Thread: TServerClientThread);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ThreadEnd: ' + Thread.ClientSocket.RemoteAddress);
end;

procedure TForm1.ServerSocketThreadStart(Sender: TObject;
  Thread: TServerClientThread);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Servidor ThreadStart: ' + Thread.ClientSocket.RemoteAddress);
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

procedure TForm1.ClientConnect(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Connect '+AdressEdit.Text+' na porta '+PortClient.Text);
end;

procedure TForm1.ClientConnecting(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Connecting '+AdressEdit.Text+' na porta '+PortClient.Text);
end;

procedure TForm1.ClientDisconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Disconnect');
end;

procedure TForm1.ClientError(Sender: TObject; Socket: TCustomWinSocket;
  ErrorEvent: TErrorEvent; var ErrorCode: Integer);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Erro: ' + inttostr(ErrorCode));
end;

procedure TForm1.ClientLookup(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Lookup '+AdressEdit.Text+' na porta '+PortClient.Text);
end;

procedure TForm1.ClientRead(Sender: TObject; Socket: TCustomWinSocket);
const
  MensCli = 'RECEBIDO P/ CLIENTE: ';
var
  i : integer;
  s, aux : AnsiString;
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Read');
  try
    s := Client.Socket.ReceiveText;
    aux := '';
    if s  <> '' then
    begin
      for i := 1 to length(s) do
      begin
        case rgConvert.ItemIndex of
          0 : aux := aux + '<' + AnsiString(IntToHex(Ord(s[i]),2)) + 'h>';
          1 : aux := aux + '<' + AnsiString(IntToStr(Ord(s[i]))) + 'd>';
          2 : begin
                case s[i] of
                   ' '..'~' : aux := aux + s[i];
                   else       aux := aux + '<' + AnsiString(IntToHex(Ord(s[i]),2)) + 'h>'
                end;
              end;
          3 : begin
                case s[i] of
                   ' '..'~' : aux := aux + s[i];
                   else       aux := aux + '<' + AnsiString(IntToStr(Ord(s[i]))) + 'd>'
                end;
              end;
        end; //case
      end; //for do
    end;
    InBufMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' + MensCli + String(aux));

    if StrToIntDef(edDelay2.Text, 0) > 0 then
    begin
      Delay(strtoint(edDelay2.Text));
      InBufMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' + 'Added delay ' + edDelay2.Text + ' ms');
    end;

    for i := 0 to ServerSocket.Socket.ActiveConnections - 1 do
      ServerSocket.Socket.Connections[i].sendText(s);
  except
    StatusMemo.Lines.Add('Erro na procedure de leitura.');
  end;
end;


procedure TForm1.ClientWrite(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add(FormatDateTime('hh:nn:ss,zzz', now) + ' - ' +'Evento Cliente Write '+AdressEdit.Text+' na porta '+PortClient.Text);
end;

procedure TForm1.OpenBtnClick(Sender: TObject);
begin
  if PortEdit.Text = '' Then
  begin
    Application.MessageBox('Informe a porta do servidor.', 'Informação', MB_ICONINFORMATION)
  end
  else
    if ServerSocket.Active then
      Application.MessageBox('Socket já está ativo.', 'Erro', MB_ICONWARNING)
    else
    begin
      ServerSocket.Port := strtoint(PortEdit.Text);
      ServerSocket.Open;
    end;  { else }
end;


procedure TForm1.CloseBtnClick(Sender: TObject);
begin
  ServerSocket.Close;
end;

procedure TForm1.Button4Click(Sender: TObject);
begin
  if (AdressEdit.Text = '') or (PortClient.Text = '') Then
  begin
    Application.MessageBox('Informe o endereço e a porta do cliente.', 'Informação', MB_ICONINFORMATION)
  end
  else
    if Client.Active then
      Application.MessageBox('Socket já está ativo.', 'Erro', MB_ICONWARNING)
    else
    begin
      if Application.MessageBox('Limpar InBuffer?', 'Confirmação', MB_ICONQUESTION OR MB_YESNO) = mrYes then
        InbufMemo.Clear;
      Client.Address := AdressEdit.Text;
      Client.Port    := strtoint(PortClient.Text);
      Client.Open;
    end;  { else }
end;

procedure TForm1.Button5Click(Sender: TObject);
begin
  Client.Close;
end;


procedure TForm1.Button6Click(Sender: TObject);
begin
  if sdgSalvaDados.Execute Then
    InbufMemo.Lines.SaveToFile(sdgSalvaDados.FileName);
end;

end.
