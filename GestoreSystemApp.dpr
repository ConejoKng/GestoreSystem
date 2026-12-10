program GestoreSystemApp;

uses
  Vcl.Forms,
  GestoreSystem in 'GestoreSystem.pas' {Form2},
  UnitViewEstoque in 'UnitViewEstoque.pas' {Form3},
  DM in 'DM.pas' {DataModule1: TDataModule},
  UnitViewMarca in 'UnitViewMarca.pas' {Form1},
  uGlobais in 'uGlobais.pas';

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDataModule1, DataModule1);
  Application.CreateForm(TForm2, Form2);
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
