unit uConfiguracao;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, FMX.Edit, FMX.ListBox,
  uDataModule, uAsaasAPI, uUtils;

type
  TfrmConfiguracao = class(TForm)
    LayoutMain: TLayout;
    LayoutHeader: TLayout;
    RectHeader: TRectangle;
    lblTitle: TLabel;
    LayoutContent: TLayout;
    LayoutButtons: TLayout;
    btnSalvar: TButton;
    btnCancelar: TButton;
    btnTestar: TButton;
    LayoutForm: TLayout;
    lblApiKey: TLabel;
    edtApiKey: TEdit;
    lblEnvironment: TLabel;
    cbEnvironment: TComboBox;
    lblCompanyName: TLabel;
    edtCompanyName: TEdit;
    lblCompanyEmail: TLabel;
    edtCompanyEmail: TEdit;
    lblCompanyPhone: TLabel;
    edtCompanyPhone: TEdit;
    RectForm: TRectangle;
    procedure FormCreate(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnTestarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    procedure LoadConfiguration;
    procedure SaveConfiguration;
    function ValidateForm: Boolean;
    procedure TestApiConnection;
    procedure SetupUI;
  public
    { Public declarations }
  end;

var
  frmConfiguracao: TfrmConfiguracao;

implementation

{$R *.fmx}

procedure TfrmConfiguracao.FormCreate(Sender: TObject);
begin
  SetupUI;
end;

procedure TfrmConfiguracao.FormShow(Sender: TObject);
begin
  LoadConfiguration;
end;

procedure TfrmConfiguracao.SetupUI;
begin
  // Configurar cores e estilos
  RectHeader.Fill.Color := TAlphaColorRec.Darkblue;
  RectForm.Fill.Color := TAlphaColorRec.White;
  RectForm.Stroke.Color := TAlphaColorRec.Lightgray;
  
  lblTitle.Text := 'Configurações do Sistema';
  lblTitle.TextSettings.FontColor := TAlphaColorRec.White;
  lblTitle.TextSettings.Font.Size := 18;
  lblTitle.TextSettings.Font.Style := [TFontStyle.fsBold];
  
  // Configurar labels
  lblApiKey.Text := 'Chave da API Asaas:';
  lblEnvironment.Text := 'Ambiente:';
  lblCompanyName.Text := 'Nome da Empresa:';
  lblCompanyEmail.Text := 'E-mail da Empresa:';
  lblCompanyPhone.Text := 'Telefone da Empresa:';
  
  // Configurar ComboBox de ambiente
  cbEnvironment.Items.Clear;
  cbEnvironment.Items.Add('Sandbox (Teste)');
  cbEnvironment.Items.Add('Produção');
  cbEnvironment.ItemIndex := 0;
  
  // Configurar botões
  btnSalvar.Text := 'Salvar';
  btnCancelar.Text := 'Cancelar';
  btnTestar.Text := 'Testar Conexão';
  
  // Configurar placeholders
  edtApiKey.TextPrompt := 'Digite sua chave da API Asaas';
  edtCompanyName.TextPrompt := 'Nome da sua empresa';
  edtCompanyEmail.TextPrompt := 'email@empresa.com';
  edtCompanyPhone.TextPrompt := '(11) 99999-9999';
end;

procedure TfrmConfiguracao.LoadConfiguration;
begin
  if Assigned(dmPrincipal) then
  begin
    edtApiKey.Text := dmPrincipal.ApiKey;
    edtCompanyName.Text := dmPrincipal.CompanyName;
    edtCompanyEmail.Text := dmPrincipal.CompanyEmail;
    edtCompanyPhone.Text := dmPrincipal.CompanyPhone;
    
    if dmPrincipal.Environment = aeProduction then
      cbEnvironment.ItemIndex := 1
    else
      cbEnvironment.ItemIndex := 0;
  end;
end;

procedure TfrmConfiguracao.SaveConfiguration;
var
  Environment: TAsaasEnvironment;
begin
  if not ValidateForm then
    Exit;
    
  if cbEnvironment.ItemIndex = 1 then
    Environment := aeProduction
  else
    Environment := aeSandbox;
    
  if Assigned(dmPrincipal) then
  begin
    dmPrincipal.SetApiConfiguration(edtApiKey.Text, Environment);
    dmPrincipal.SetCompanyInfo(edtCompanyName.Text, edtCompanyEmail.Text, 
      edtCompanyPhone.Text);
  end;
  
  TUtils.ShowSuccessDialog('As configurações foram salvas com sucesso!');
end;

function TfrmConfiguracao.ValidateForm: Boolean;
begin
  Result := False;
  
  if Trim(edtApiKey.Text) = '' then
  begin
    TUtils.ShowErrorDialog('A chave da API é obrigatória.');
    edtApiKey.SetFocus;
    Exit;
  end;
  
  if Trim(edtCompanyName.Text) = '' then
  begin
    TUtils.ShowErrorDialog('O nome da empresa é obrigatório.');
    edtCompanyName.SetFocus;
    Exit;
  end;

  if (Trim(edtCompanyEmail.Text) <> '') and
     (not TUtils.ValidateEmail(edtCompanyEmail.Text)) then
  begin
    TUtils.ShowErrorDialog('E-mail inválido.');
    edtCompanyEmail.SetFocus;
    Exit;
  end;
  
  Result := True;
end;

procedure TfrmConfiguracao.TestApiConnection;
var
  TempAPI: TAsaasAPI;
  Environment: TAsaasEnvironment;
  Balance: TAsaasBalance;
begin
  if not ValidateForm then
    Exit;
    
  if cbEnvironment.ItemIndex = 1 then
    Environment := aeProduction
  else
    Environment := aeSandbox;
    
  TempAPI := TAsaasAPI.Create;
  try
    TempAPI.ApiKey := edtApiKey.Text;
    TempAPI.Environment := Environment;
    
    try
      Balance := TempAPI.GetBalance;
      try
        TUtils.ShowSuccessDialog(Format('Conexão com a API estabelecida com sucesso!' + sLineBreak +
                 'Saldo atual: %s', [TUtils.FormatCurrency(Balance.AvailableBalance)]));
      finally
        Balance.Free;
      end;
    except
      on E: Exception do
        TUtils.ShowErrorDialog('Não foi possível conectar com a API Asaas.' + sLineBreak +
          'Verifique sua chave e tente novamente.' + sLineBreak + sLineBreak +
          'Erro: ' + E.Message);
    end;
  finally
    TempAPI.Free;
  end;
end;

procedure TfrmConfiguracao.btnSalvarClick(Sender: TObject);
begin
  SaveConfiguration;
  ModalResult := mrOk;
end;

procedure TfrmConfiguracao.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TfrmConfiguracao.btnTestarClick(Sender: TObject);
begin
  TestApiConnection;
end;

end.