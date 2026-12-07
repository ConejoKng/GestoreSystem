unit UnitViewEstoque;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Buttons, Vcl.StdCtrls,
  Data.DB, Vcl.Grids, Vcl.DBGrids, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client;

type
  TForm3 = class(TForm)
    Panel1: TPanel;
    SpeedButton1: TSpeedButton;
    Label1: TLabel;
    txtBuscaNome: TEdit;
    Label2: TLabel;
    GroupBox2: TGroupBox;
    txtBuscaID: TEdit;
    Label3: TLabel;
    txtBuscaEstoque: TEdit;
    label7: TLabel;
    txtBuscaMarca: TEdit;
    label6: TLabel;
    txtBuscaValor: TEdit;
    label5: TLabel;
    txtBuscaNf: TEdit;
    label4: TLabel;
    bntBuscar: TButton;
    bntLimpar: TButton;
    DBGrid1: TDBGrid;
    tdEstoque: TFDQuery;
    dsEstoque: TDataSource;
    label9: TLabel;
    contadorEstoque: TLabel;
    foto: TImage;
    GroupBox1: TGroupBox;
    Label8: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    txtID: TEdit;
    txtNome: TEdit;
    txtValor: TEdit;
    txtNf: TEdit;
    Label15: TLabel;
    BntEditar: TButton;
    dsEstoqueFoto: TDataSource;
    tdEstoqueFT: TFDQuery;
    txtEstoque: TEdit;
    bntLimparSelecao: TButton;
    comboMarca: TComboBox;
    bntCacelarEdit: TButton;
    procedure SpeedButton1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure bntBuscarClick(Sender: TObject);
    procedure bntLimparClick(Sender: TObject);
    procedure DBGrid1CellClick(Column: TColumn);
    procedure bntLimparSelecaoClick(Sender: TObject);
    procedure BntEditarClick(Sender: TObject);
    procedure bntCacelarEditClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form3: TForm3;
  sqlBase: string;
  fotoStream: TStream;
  nomeOld: string;
  marcaOld: string;
  valorOld: Double;
  nfOld: string;

implementation

{$R *.dfm}

uses DM;

procedure TForm3.bntCacelarEditClick(Sender: TObject);
begin
  // nao sumir ao salvar
end;

procedure TForm3.BntEditarClick(Sender: TObject);
var
  qMarca: TFDQuery;
  I: Integer;
begin
  bntCacelarEdit.Visible := True;
  bntLimparSelecao.Visible := False;
  comboMarca.Items.Clear;
  nomeOld := txtNome.Text;
  valorOld := StrToFloat(txtValor.Text);

  txtNome.ReadOnly := False;
  txtValor.ReadOnly := False;

  qMarca := TFDQuery.Create(nil);
  try
    qMarca.Connection := DataModule1.Conexao;
    qMarca.Connection.Connected := True;
    qMarca.Close;

    qMarca.SQL.Add('SELECT * FROM MARCA WHERE ID = :ID');
    qMarca.ParamByName('ID').AsInteger := tdEstoque.FieldByName('id_marca').AsInteger;
    qMarca.Open;

    comboMarca.Items.Add(qMarca.FieldByName('NOME').AsString);
    comboMarca.ItemIndex := 0;

    qMarca.SQL.Clear;
    qMarca.SQL.Add('SELECT NOME FROM MARCA WHERE ID <> :ID');
    qMarca.ParamByName('ID').AsInteger := tdEstoque.FieldByName('id_marca').AsInteger;
    qMarca.Open;

    while not qMarca.Eof do
    begin
      comboMarca.Items.Add(qMarca.FieldByName('NOME').AsString);
      qMarca.Next;
    end;
  except
  on E: Exception do
    ShowMessage('Error: ' + E.Message);
  end;

end;

procedure TForm3.bntLimparClick(Sender: TObject);
begin
  txtBuscaNome.Text := '';
  txtBuscaID.Text := '';
  txtBuscaEstoque.Text := '';
  txtBuscaMarca.Text := '';
  txtBuscaValor.Text := '';
  txtBuscaNf.Text := '';
  contadorEstoque.Caption := '';
  
  tdEstoque.Close;
  tdEstoque.SQL.Clear;
  tdEstoque.SQL.Add(sqlBase +  ' ORDER BY ID ASC');
  tdEstoque.Open;

  contadorEstoque.Caption := IntToStr(tdEstoque.RecordCount);
end;

procedure TForm3.bntLimparSelecaoClick(Sender: TObject);
begin
  txtNome.Text := '';
  txtId.Text := '';
  txtEstoque.Text := '';
  txtValor.Text := '';
  txtNf.Text := '';
  foto.Picture.Assign(nil);
  bntLimparSelecao.Visible := False;
  BntEditar.Visible := False;
end;

procedure TForm3.DBGrid1CellClick(Column: TColumn);
var
  qMarca: TFDQuery;
begin
  bntLimparSelecao.Visible := True;
  BntEditar.Visible := True;
  txtNome.Text := tdEstoque.FieldByName('NOME').AsString;
  txtId.Text := IntToStr(tdEstoque.FieldByName('ID').AsInteger);
  txtEstoque.Text := IntToStr(tdEstoque.FieldByName('ESTOQUE').AsInteger);
  txtValor.Text := FloatToStr(tdEstoque.FieldByName('VALOR').AsFloat);
  txtNf.Text := tdEstoque.FieldByName('NOTA_FISCAL').AsString;

  try
    tdEstoqueFT.Close;
    tdEstoqueFT.ParamByName('ID').AsInteger :=  tdEstoque.FieldByName('ID').AsInteger;
    tdEstoqueFT.Open;

    fotoStream := tdEstoqueFT.CreateBlobStream(tdEstoqueFT.FieldByName('FOTO'),bmRead);

    try
      foto.Picture.LoadFromStream(fotoStream);
    finally
      fotoStream.Free;
    end;
  except
  on E: Exception do
    ShowMessage('error:' + e.Message);
  end;

  qMarca := TFDQuery.Create(nil);
  comboMarca.Items.Clear;
  try
    qMarca.Connection := DataModule1.Conexao;
    qMarca.Connection.Connected := True;
    qMarca.Close;

    qMarca.SQL.Add('SELECT * FROM MARCA WHERE ID = :ID');
    qMarca.ParamByName('ID').AsInteger := tdEstoque.FieldByName('id_marca').AsInteger;
    qMarca.Open;

    comboMarca.Items.Add(qMarca.FieldByName('NOME').AsString);
    comboMarca.ItemIndex := 0;
  except
  on E: Exception do
    ShowMessage('Error: ' + E.Message);
  end;

end;

procedure TForm3.FormCreate(Sender: TObject);
begin
  sqlBase :=           'SELECT e.ID, e.NOME, e.ESTOQUE, e.VALOR, e.COMISSAO, e.NOTA_FISCAL, e.id_marca, m.NOME AS marca FROM ESTOQUE e ';
  sqlbase := sqlBase + 'INNER JOIN marca m ON m.id = e.id_marca                                                                        ';

  tdEstoque.Close;
  tdEstoque.SQL.Clear;
  tdEstoque.SQL.Add(sqlBase);
  tdEstoque.Open;

  contadorEstoque.Caption := IntToStr(tdEstoque.RecordCount);

  comboMarca.ItemIndex := 0;
end;

procedure TForm3.bntBuscarClick(Sender: TObject);
var
where_adicionado: Boolean;
begin
  where_adicionado := False;
  tdEstoque.Close;
  tdEstoque.SQL.Clear;
  tdEstoque.SQL.Add(sqlBase);

  if txtBuscaNome.Text <> '' then
  begin
    tdEstoque.SQL.Add('WHERE E.NOME LIKE :NOME');
    where_adicionado := True;
  end;

  if txtBuscaID.text <> '' then
  begin 
    if not where_adicionado then
    begin
      tdEstoque.SQL.Add('WHERE E.ID = :ID');
      where_adicionado := True;
    end
    else
    begin
      tdEstoque.SQL.Add('AND E.ID = :ID');
    end;
  end;

  if txtBuscaEstoque.Text <> '' then
  begin
    if not where_adicionado then
    begin
      tdEstoque.sql.Add('WHERE E.ESTOQUE = :ESTOQUE');
      where_adicionado := True;
    end
    else 
    begin
      tdEstoque.SQL.Add('AND E.ESTOQUE = :ESTOQUE');
    end;
  end;

  if txtBuscaMarca.Text <> '' then
  begin
    if not where_adicionado then
    begin
      tdEstoque.SQL.Add('WHERE M.NOME LIKE :NOMEM');
      where_adicionado := True;
    end
    else
    begin
      tdEstoque.SQL.Add('AND M.NOME LIKE :NOMEM');
    end;
  end;

  if txtBuscaValor.Text <> '' then
  begin
    if not where_adicionado then
    begin
      tdEstoque.SQL.Add('WHERE E.VALOR = :VALOR');
      where_adicionado := True;
    end
    else
    begin
      tdEstoque.SQL.Add('AND E.VALOR = :VALOR');
    end;
  end;

  if txtBuscaNf.Text <> '' then
  begin
    if not where_adicionado then
    begin
      tdEstoque.SQL.Add('WHERE E.NOTA_FISCAL = :NF');
      where_adicionado := True;
    end
    else
    begin
      tdEstoque.SQL.Add('AND E.NOTA_FISCAL = :NF');
    end;
  end;

  tdEstoque.SQL.Add(' ORDER BY ID ASC');

  try
    if txtBuscaNome.Text <> '' then tdEstoque.ParamByName('NOME').AsString :=  '%' + txtBuscaNome.Text + '%';
    if txtBuscaID.Text <> '' then tdEstoque.ParamByName('ID').AsInteger := StrToInt(txtBuscaID.Text);
    if txtBuscaEstoque.Text <> '' then tdEstoque.ParamByName('ESTOQUE').AsFloat := StrToFloat(txtBuscaEstoque.Text);
    if txtBuscaMarca.Text <> '' then tdEstoque.ParamByName('NOMEM').AsString := '%' + txtBuscaMarca.Text + '%';
    if txtBuscaValor.Text <> '' then tdEstoque.ParamByName('VALOR').AsFloat := StrToFloat(txtBuscaValor.Text);
    if txtBuscaNf.Text <> '' then tdEstoque.ParamByName('NF').AsString := txtBuscaNf.Text;
    tdEstoque.Open;

    contadorEstoque.Caption := IntToStr(tdEstoque.RecordCount);

  except
  on E: Exception do
    ShowMessage('error:' + e.Message);
  end;
  
end;

procedure TForm3.SpeedButton1Click(Sender: TObject);
begin
  Close;
end;

end.
