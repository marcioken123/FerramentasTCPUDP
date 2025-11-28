program TESTE2;

uses
  Forms,
  Teste2Unit1 in 'Teste2Unit1.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
