program GestoreSystemApp;

uses
  Vcl.Forms,
  GestoreSystem in 'GestoreSystem.pas' {Form2},
  UnitViewEstoque in 'UnitViewEstoque.pas' {Form3},
  DM in 'DM.pas' {DataModule1: TDataModule};

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDataModule1, DataModule1);
  Application.CreateForm(TForm2, Form2);
  Application.Run;
end.
