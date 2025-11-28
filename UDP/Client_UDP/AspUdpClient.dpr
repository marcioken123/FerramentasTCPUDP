program AspUdpClient;

uses
  Sharemem,
  Forms,
  tsttcp_m in 'tsttcp_m.pas' {Form1};

{$R *.RES}

begin
  Application.Initialize;
  Application.Title := 'Client UDP';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
