program Sniffer_UDP;

uses
  Sharemem,
  Forms,
  tsttcp_m in 'tsttcp_m.pas' {frmPrincipal};

{$R *.RES}

begin
  Application.Initialize;
  Application.Title := 'Sniffer UDP';
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
