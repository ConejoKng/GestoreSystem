unit GestoreSystem;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Imaging.pngimage,
  Vcl.Menus, Vcl.Buttons;

type
  TForm2 = class(TForm)
    w: TImage;
    MainMenu1: TMainMenu;
    Sistema1: TMenuItem;
    Sair1: TMenuItem;
    EstoqueForm: TMenuItem;
    Registros1: TMenuItem;
    RegistrarVenda1: TMenuItem;
    RegistrarEntrada1: TMenuItem;
    Reltorios1: TMenuItem;
    Venda1: TMenuItem;
    Estoque1: TMenuItem;
    Registrarmarca1: TMenuItem;
    Marca1: TMenuItem;
    bntFornecedores: TMenuItem;
    rocardeusurio1: TMenuItem;
    procedure SpeedButton3Click(Sender: TObject);
    procedure Sair1Click(Sender: TObject);
    procedure EstoqueFormClick(Sender: TObject);
    procedure bntFornecedoresClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form2: TForm2;

implementation

{$R *.dfm}

uses UnitViewEstoque, UnitViewMarca;

// Visualizar Estoque
procedure TForm2.bntFornecedoresClick(Sender: TObject);
begin
  if not Assigned(Form1) then
  begin
    Application.CreateForm(TForm1, Form1);
  end;

  try
    Form1.ShowModal;
  finally
    FreeAndNil(Form1);
  end;
end;

procedure TForm2.EstoqueFormClick(Sender: TObject);
begin
  if not Assigned(Form3) then
  begin
    Application.CreateForm(TForm3, Form3);
  end;

  try
    Form3.ShowModal;
  finally
    FreeAndNil(Form3);
  end;
end;

procedure TForm2.Sair1Click(Sender: TObject);
begin
  Close;
end;

procedure TForm2.SpeedButton3Click(Sender: TObject);
begin
  Close
end;

end.
