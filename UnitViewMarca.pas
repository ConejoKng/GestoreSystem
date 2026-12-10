unit UnitViewMarca;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, Vcl.ExtCtrls,
  Vcl.Mask, Vcl.Grids, Vcl.DBGrids, FireDAC.Comp.Client, Data.DB,  Vcl.Imaging.jpeg, Vcl.Imaging.pngimage;

type
  TForm1 = class(TForm)
    Panel1: TPanel;
    SpeedButton1: TSpeedButton;
    Label1: TLabel;
    GroupBox1: TGroupBox;
    txtBuscaNome: TEdit;
    Label2: TLabel;
    txtBuscaId: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    txtBuscaCnpj: TMaskEdit;
    DBGrid1: TDBGrid;
    bntBuscar: TButton;
    bntLimparBusca: TButton;
    Label5: TLabel;
    contadorRegistros: TLabel;
    dsMarca: TDataSource;
    GroupBox2: TGroupBox;
    foto: TImage;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    txtId: TEdit;
    txtNome: TEdit;
    txtCnpj: TMaskEdit;
    bntLimparSelecao: TButton;
    procedure SpeedButton1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure bntBuscarClick(Sender: TObject);
    procedure bntLimparBuscaClick(Sender: TObject);
    procedure DBGrid1CellClick(Column: TColumn);
    procedure bntLimparSelecaoClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  qMarca: TFDQuery;
  sqlBase: string;
  fotoStream: TStream;

implementation

{$R *.dfm}

uses DM, uGlobais;

procedure TForm1.bntBuscarClick(Sender: TObject);
var
qMarcaCount: TFDQuery;
begin
  qMarca.Close;
  qMarca.SQL.Clear;
  qMarca.SQL.Add(sqlBase);

  qMarcaCount := TFDQuery.Create(nil);
  qMarcaCount.Connection := DataModule1.Conexao;
  qMarcaCount.Connection.Connected := True;
  qMarcaCount.Close;
  qMarcaCount.SQL.Clear;
  qMarcaCount.SQL.Add('SELECT COUNT(*) as TOTAL FROM MARCA');

  if txtBuscaId.Text <> '' then
  begin
    qMarca.SQL.Text := SQLWhereAnd(qMarca.SQL.Text);
    qMarca.SQL.Add('ID = :ID');
    qMarca.ParamByName('ID').AsInteger := StrToInt(txtBuscaId.Text);

    qMarcaCount.SQL.Text := SQLWhereAnd(qMarcaCount.SQL.Text);
    qMarcaCount.SQL.Add('ID = :ID');
    qMarcaCount.ParamByName('ID').AsInteger := StrToInt(txtBuscaId.Text);
  end;

  if txtBuscaNome.Text <> '' then
  begin
    qMarca.SQL.Text := SQLWhereAnd(qMarca.SQL.Text);
    qMarca.SQL.Add('NOME LIKE :NOME');
    qMarca.ParamByName('NOME').AsString := '%' + txtBuscaNome.Text + '%';

    qMarcaCount.SQL.Text := SQLWhereAnd(qMarcaCount.SQL.Text);
    qMarcaCount.SQL.Add('NOME LIKE :NOME');
    qMarcaCount.ParamByName('NOME').AsString := '%' + txtBuscaNome.Text + '%';
  end;

  if txtBuscaCnpj.Text <> '' then
  begin
    qMarca.SQL.Text := SQLWhereAnd(qMarca.SQL.Text);
    qMarca.SQL.Add('CNPJ LIKE :CNPJ');
    qMarca.ParamByName('CNPJ').AsString := '%' + txtBuscaCnpj.Text + '%';

    qMarcaCount.SQL.Text := SQLWhereAnd(qMarcaCount.SQL.Text);
    qMarcaCount.SQL.Add('CNPJ LIKE :CNPJ');
    qMarcaCount.ParamByName('CNPJ').AsString := '%' + txtBuscaCnpj.Text + '%';
  end;

  qMarca.SQL.Add(' ORDER BY ID ASC');

  try
    qMarca.Open;
    qMarcaCount.Open;
    contadorRegistros.Caption := IntToStr(qMarcaCount.FieldByName('TOTAL').AsInteger);
  except
  on E: Exception do
    ShowMessage('error:' + e.Message);
  end;
end;

procedure TForm1.bntLimparBuscaClick(Sender: TObject);
begin
  txtBuscaNome.Text := '';
  txtBuscaId.Text := '';
  txtBuscaCnpj.Text := '';

  qMarca.Close;
  qMarca.SQL.Clear;
  qMarca.SQL.Add(sqlBase);
  qMarca.SQL.Add(' ORDER BY ID ASC');
  qMarca.Open;
  contadorRegistros.Caption := IntToStr(qMarca.RecordCount);
end;

procedure TForm1.bntLimparSelecaoClick(Sender: TObject);
begin
  txtNome.Text := '';
  txtId.Text := '';
  txtCnpj.Text := '';
  foto.Picture.Assign(nil);
  bntLimparSelecao.Visible := False;
end;

procedure TForm1.DBGrid1CellClick(Column: TColumn);
var
  qMarcaFoto: TFDQuery;
begin
  bntLimparSelecao.Visible := True;
  txtNome.Text := qMarca.FieldByName('NOME').AsString;
  txtId.Text := IntToStr(qMarca.FieldByName('ID').AsInteger);
  txtCnpj.Text := qMarca.FieldByName('CNPJ').AsString;

  try
  qMarcaFoto := TFDQuery.Create(nil);
  qMarcaFoto.Connection := DataModule1.Conexao;
  qMarcaFoto.Connection.Connected := True;
  qMarcaFoto.Close;
  qMarcaFoto.SQL.Clear;
  qMarcaFoto.SQL.Add('SELECT FOTO FROM MARCA WHERE ID = :ID');
  qMarcaFoto.ParamByName('ID').AsInteger := qMarca.FieldByName('ID').AsInteger;
  qMarcaFoto.Open;

  fotoStream := qMarcaFoto.CreateBlobStream(qMarcaFoto.FieldByName('FOTO'),bmRead);

  try
    foto.Picture.LoadFromStream(fotoStream);
  except
  on E: Exception do
    ShowMessage('error:' + e.Message);
  end;
  finally
    qMarcaFoto.Close;
    qMarcaFoto.Free;
    fotoStream.Free;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  sqlBase := 'SELECT ID, NOME, CNPJ FROM MARCA ';

  qMarca := TFDQuery.Create(nil);
  qMarca.Connection := DataModule1.Conexao;
  qMarca.Connection.Connected := True;
  qMarca.Close;
  qMarca.SQL.Clear;
  qMarca.SQL.Add(sqlBase);
  qMarca.SQL.Add('ORDER BY ID ASC');
  dsMarca.DataSet := qMarca;
  DBGrid1.DataSource := dsMarca;
  qMarca.Open;

  contadorRegistros.Caption := IntToStr(qMarca.RecordCount);
end;

procedure TForm1.SpeedButton1Click(Sender: TObject);
begin
  Close;
end;

end.
