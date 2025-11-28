unit tsttcp_m;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, MyDlls_DX, ExtCtrls, IdBaseComponent,
  IdComponent, IdUDPBase, IdSocketHandle, IdGlobal,
  IdUDPClient;

type
  TForm1 = class(TForm)
    Panel1: TPanel;
    Label3: TLabel;
    Label4: TLabel;
    AdressEdit: TEdit;
    edPortEdit: TEdit;
    OpenBtn: TButton;
    CloseBtn: TButton;
    pnlOutBuf: TPanel;
    pnlClearOutBuf: TPanel;
    lblEnvio: TLabel;
    Button1: TButton;
    OutBufMemo: TMemo;
    Splitter1: TSplitter;
    pnlInBuf: TPanel;
    Splitter2: TSplitter;
    pnlStatus: TPanel;
    pnlClearInBuf: TPanel;
    lblRecebimento: TLabel;
    Button2: TButton;
    pnlClearStatus: TPanel;
    lblStatus: TLabel;
    Button3: TButton;
    InbufMemo: TMemo;
    StatusMemo: TMemo;
    HexRadio: TRadioButton;
    DecRadio: TRadioButton;
    WriteBtn: TButton;
    UDPClient: TIdUDPClient;
    Timer1: TTimer;
    Label1: TLabel;
    procedure OpenBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure WriteBtnClick(Sender: TObject);
    procedure Label5DblClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
//    procedure ServerUDPClientUDPRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
    procedure UDPClientConnected(Sender: TObject);
    procedure UDPClientDisconnected(Sender: TObject);
    procedure UDPClientStatus(ASender: TObject;
      const AStatus: TIdStatus; const AStatusText: string);
    procedure Timer1Timer(Sender: TObject);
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
  if not UDPClient.Active Then
  begin
    if (AdressEdit.Text = '') or (edPortEdit.Text = '') Then
    begin
      Application.MessageBox('Informe o IP Adress, a porta do cliente e a porta de envio.', 'Informação', MB_ICONINFORMATION);
    end
    else
    begin
      Try
        UDPClient.Host := AdressEdit.Text;
        UDPClient.Port := strtoint(edPortEdit.Text);
        UDPClient.BroadcastEnabled := True;
        UDPClient.Active := True;
        UDPClient.Connect;

        if UDPClient.Active then
          StatusMemo.Lines.Add('Socket ativo')
        else
          StatusMemo.Lines.Add('Socket NÃO ativo')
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

procedure TForm1.Timer1Timer(Sender: TObject);
var
  i : integer;
  s, aux : string;
begin
  if not UDPClient.Connected then
    Exit;

  s := UDPClient.ReceiveString (1);
  if s <> '' then
  begin
    StatusMemo.Lines.Add('Read');
    try
      aux := '';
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
      InBufMemo.Text := InBufMemo.Text + aux;
    except
      StatusMemo.Lines.Add('Erro na procedure de leitura.');
    end;
  end;
end;

procedure TForm1.CloseBtnClick(Sender: TObject);
begin
  UDPClient.Active := False;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetApplicationPath + '\AspUdpClient.Ini');
  try
    AdressEdit.Text  := arq.ReadString ('Settings', 'Adress'         , '' );
    edPortEdit.Text    := arq.ReadString ('Settings', 'Port'           , '' );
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


procedure TForm1.UDPClientConnected(Sender: TObject);
begin
  StatusMemo.Lines.Add('Event OnConnected');
end;

procedure TForm1.UDPClientDisconnected(Sender: TObject);
begin
  StatusMemo.Lines.Add('Event OnDisconnected');
end;

procedure TForm1.UDPClientStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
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

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
var
  arq : TIniFile;
begin
  UDPClient.Disconnect;
  arq := TIniFile.Create(GetApplicationPath + '\AspUdpClient.Ini');
  try
    arq.WriteString ('Settings', 'Adress'         , AdressEdit.Text );
    arq.WriteString ('Settings', 'Port'           , edPortEdit.Text   );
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
//  ServerUDPClient.Send(AdressEdit.Text,strtoint(edPortEnvio.Text),s);
  UDPClient.Send(s);
end;

procedure TForm1.Label5DblClick(Sender: TObject);
var
  s : string;
begin
  s := 'monitor.txt';
  if InputQuery('Salvar como', 'Salvar Inbufer como:', s) then
    InbufMemo.Lines.SaveToFile(GetApplicationPath + '\' + s);
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  OutBufMemo.Clear;
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  InbufMemo.Clear;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  StatusMemo.Clear;
end;

//procedure TForm1.ServerUDPClientUDPRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
//var
//  i : integer;
//  s, aux : string;
//begin
//  StatusMemo.Lines.Add('Read');
//  try
//    //SetLength(s, AData.Size);
//    //AData.Read(Pointer(s)^, AData.Size);
//    s := BytesToString(AData);
//    aux := '';
//    if s  <> '' then
//    begin
//      for i := 1 to length(s) do
//      begin
//        case s[i] of
//           ' '..'~' : aux := aux + s[i];
//           else
//           begin
//             if DecRadio.Checked then
//               aux := aux + '<' + IntToStr(Ord(s[i])) + 'd>'
//             else
//               aux := aux + '<' + IntToHex(Ord(s[i]),2) + 'h>'
//           end;
//        end; //case
//      end; //for do
//    end;
//    InBufMemo.Text := InBufMemo.Text + aux;
//  except
//    StatusMemo.Lines.Add('Erro na procedure de leitura.');
//  end;
//end;


end.
