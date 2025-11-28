unit tsttcp_m;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ScktComp, IniFiles, MyDlls_D7, ExtCtrls;

type
  TForm1 = class(TForm)
    Client: TClientSocket;
    Panel1: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    AdressEdit: TEdit;
    DomainEdit: TEdit;
    PortEdit: TEdit;
    ServiceEdit: TEdit;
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
    procedure OpenBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ClientConnect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientConnecting(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientDisconnect(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientError(Sender: TObject; Socket: TCustomWinSocket;
      ErrorEvent: TErrorEvent; var ErrorCode: Integer);
    procedure ClientLookup(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientRead(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientWrite(Sender: TObject; Socket: TCustomWinSocket);
    procedure WriteBtnClick(Sender: TObject);
    procedure Label5DblClick(Sender: TObject);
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
  if Client.Active then
    Application.MessageBox('Socket já está ativo.', 'Erro', MB_ICONWARNING)
  else
  begin
    if Application.MessageBox('Limpar InBuffer?', 'Confirmação', MB_ICONQUESTION OR MB_YESNO) = mrYes then
      InbufMemo.Clear;
    Client.Address := AdressEdit.Text;
    Client.Host    := DomainEdit.Text;
    Client.Service := ServiceEdit.Text;
    Client.Port    := strtoint(PortEdit.Text);
    Client.Open;
  end;  { else }
end;

procedure TForm1.CloseBtnClick(Sender: TObject);
begin
  Client.Close;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  arq : TIniFile;
begin
  arq := TIniFile.Create(GetApplicationPath + '\AspTcpIp.Ini');
  try
    AdressEdit.Text  := arq.ReadString ('Settings', 'Adress'         , '' );
    ServiceEdit.Text := arq.ReadString ('Settings', 'Service'        , '' );
    DomainEdit.Text  := arq.ReadString ('Settings', 'Domain'         , '' );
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
    arq.WriteString ('Settings', 'Adress'         , AdressEdit.Text );
    arq.WriteString ('Settings', 'Service'        , ServiceEdit.Text);
    arq.WriteString ('Settings', 'Domain'         , DomainEdit.Text );
    arq.WriteString ('Settings', 'Port'           , PortEdit.Text   );
    arq.WriteInteger('Position', 'pnlOutBufHeight', pnlOutBuf.Height);
    arq.WriteInteger('Position', 'pnlInBufHeight' , pnlInBuf .Height);
  finally
    arq.Free;
  end;  { try .. finally }
  SavePosition(Form1);
end;


procedure TForm1.ClientConnect(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Connect');
end;

procedure TForm1.ClientConnecting (Sender: TObject;
                                   Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Connecting');
end;

procedure TForm1.ClientDisconnect (Sender: TObject;
                                   Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Disconnect');
end;

procedure TForm1.ClientError (Sender: TObject; Socket: TCustomWinSocket;
                              ErrorEvent: TErrorEvent; var ErrorCode: Integer);
begin
  StatusMemo.Lines.Add('Erro: ' + inttostr(ErrorCode));
end;

procedure TForm1.ClientLookup(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Lookup');
end;

procedure TForm1.ClientRead(Sender: TObject; Socket: TCustomWinSocket);
var
  i : integer;
  s, aux : string;
begin
  StatusMemo.Lines.Add('Read');
  try
    s := Client.Socket.ReceiveText;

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

procedure TForm1.ClientWrite(Sender: TObject; Socket: TCustomWinSocket);
begin
  StatusMemo.Lines.Add('Write');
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

  Client.Socket.SendText(s);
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

end.
