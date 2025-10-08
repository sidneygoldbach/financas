unit uClientes;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ListBox, FMX.Edit, FMX.ComboEdit,
  FMX.DateTimeCtrls, FMX.ListView.Types, FMX.ListView.Appearances,
  FMX.ListView.Adapters.Base, FMX.ListView, FMX.Objects, FMX.Memo,
  System.JSON, System.Net.HttpClient, System.Net.URLClient, FMX.TabControl,
  FMX.ScrollBox, FMX.Memo.Types, System.Threading, System.Generics.Collections;

type
  // Estrutura de dados para Cliente
  TCliente = record
    ID: string;
    Name: string;
    Email: string;
    Phone: string;
    MobilePhone: string;
    CpfCnpj: string;
    PostalCode: string;
    Address: string;
    AddressNumber: string;
    Complement: string;
    Province: string;
    City: string;
    State: string;
    Observations: string;
    PersonType: string; // FISICA ou JURIDICA
    DateCreated: TDateTime;
    // Campos específicos para inquilinos
    Profissao: string;
    RendaMensal: Currency;
    EstadoCivil: string;
    ContatoEmergenciaNome: string;
    ContatoEmergenciaTelefone: string;
  end;

  TfrmClientes = class(TForm)
    // Layout principal
    LayoutPrincipal: TLayout;
    
    // Header
    LayoutHeader: TLayout;
    lblTitulo: TLabel;
    lblSubtitulo: TLabel;
    btnNovoCliente: TButton;
    
    // Filtros
    LayoutFiltros: TLayout;
    RectangleFiltros: TRectangle;
    lblBuscar: TLabel;
    edtBuscar: TEdit;
    lblTipo: TLabel;
    cbTipo: TComboBox;
    lblStatus: TLabel;
    cbStatus: TComboBox;
    btnLimparFiltros: TButton;
    
    // Lista de clientes
    LayoutLista: TLayout;
    RectangleLista: TRectangle;
    LayoutHeaderLista: TLayout;
    lblTituloLista: TLabel;
    lblTotalClientes: TLabel;
    lvClientes: TListView;
    btnCarregarMais: TButton;
    
    // Loading e Empty State
    LayoutLoading: TLayout;
    lblLoading: TLabel;
    LayoutEmpty: TLayout;
    lblEmpty: TLabel;
    btnAdicionarPrimeiro: TButton;
    
    // Modal de Cliente
    LayoutModal: TLayout;
    RectangleModal: TRectangle;
    LayoutModalHeader: TLayout;
    lblTituloModal: TLabel;
    btnFecharModal: TButton;
    
    // Formulário do Cliente
    ScrollBoxForm: TScrollBox;
    LayoutForm: TLayout;
    
    // Dados Básicos
    lblDadosBasicos: TLabel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblDocumento: TLabel;
    edtDocumento: TEdit;
    lblEmail: TLabel;
    edtEmail: TEdit;
    lblTelefone: TLabel;
    edtTelefone: TEdit;
    lblCelular: TLabel;
    edtCelular: TEdit;
    
    // Endereço
    lblEndereco: TLabel;
    lblCEP: TLabel;
    edtCEP: TEdit;
    lblLogradouro: TLabel;
    edtLogradouro: TEdit;
    lblNumero: TLabel;
    edtNumero: TEdit;
    lblComplemento: TLabel;
    edtComplemento: TEdit;
    lblBairro: TLabel;
    edtBairro: TEdit;
    lblCidade: TLabel;
    edtCidade: TEdit;
    lblEstado: TLabel;
    edtEstado: TEdit;
    
    // Informações do Inquilino
    lblInfoInquilino: TLabel;
    lblProfissao: TLabel;
    edtProfissao: TEdit;
    lblRendaMensal: TLabel;
    edtRendaMensal: TEdit;
    lblEstadoCivil: TLabel;
    cbEstadoCivil: TComboBox;
    lblContatoEmergencia: TLabel;
    edtContatoEmergenciaNome: TEdit;
    lblTelefoneEmergencia: TLabel;
    edtContatoEmergenciaTelefone: TEdit;
    
    // Observações
    lblObservacoes: TLabel;
    memoObservacoes: TMemo;
    
    // Botões do Modal
    LayoutBotoesModal: TLayout;
    btnCancelar: TButton;
    btnSalvar: TButton;
    
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovoClienteClick(Sender: TObject);
    procedure btnFecharModalClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnLimparFiltrosClick(Sender: TObject);
    procedure btnCarregarMaisClick(Sender: TObject);
    procedure edtBuscarChangeTracking(Sender: TObject);
    procedure cbTipoChange(Sender: TObject);
    procedure cbStatusChange(Sender: TObject);
    procedure lvClientesItemClick(const Sender: TObject; const AItem: TListViewItem);
    procedure edtCEPExit(Sender: TObject);
    procedure edtDocumentoChangeTracking(Sender: TObject);
    procedure edtTelefoneChangeTracking(Sender: TObject);
    procedure edtCelularChangeTracking(Sender: TObject);
    
  private
    FClientes: TArray<TCliente>;
    FClienteEditando: TCliente;
    FPaginaAtual: Integer;
    FTotalPaginas: Integer;
    FCarregando: Boolean;
    
    procedure CarregarClientes;
    procedure FiltrarClientes;
    procedure RenderizarClientes;
    procedure MostrarLoading(AVisible: Boolean);
    procedure MostrarEmptyState(AVisible: Boolean);
    procedure AbrirModalCliente(ACliente: TCliente); overload;
    procedure AbrirModalCliente; overload;
    procedure FecharModalCliente;
    procedure LimparFormulario;
    procedure PreencherFormulario(const ACliente: TCliente);
    function ValidarFormulario: Boolean;
    function CriarClienteFromForm: TCliente;
    procedure SalvarCliente;
    procedure EditarCliente(const ACliente: TCliente);
    procedure ExcluirCliente(const AClienteID: string);
    function BuscarCEP(const ACEP: string): Boolean;
    procedure AplicarMascaraDocumento(const AEdit: TEdit);
    procedure AplicarMascaraTelefone(const AEdit: TEdit);
    procedure AplicarMascaraCEP(const AEdit: TEdit);
    function ValidarCPF(const ACPF: string): Boolean;
    function ValidarCNPJ(const ACNPJ: string): Boolean;
    function ValidarEmail(const AEmail: string): Boolean;
    function FormatarDocumento(const ADocumento: string): string;
    function FormatarTelefone(const ATelefone: string): string;
    
  public
    { Public declarations }
  end;

var
  frmClientes: TfrmClientes;

implementation

{$R *.fmx}

uses
  uAsaasAPI, uUtils, System.RegularExpressions;

procedure TfrmClientes.FormCreate(Sender: TObject);
begin
  FPaginaAtual := 1;
  FCarregando := False;
  
  // Configurar ComboBoxes
  cbTipo.Items.Clear;
  cbTipo.Items.Add('Todos');
  cbTipo.Items.Add('Pessoa Física');
  cbTipo.Items.Add('Pessoa Jurídica');
  cbTipo.ItemIndex := 0;
  
  cbStatus.Items.Clear;
  cbStatus.Items.Add('Todos');
  cbStatus.Items.Add('Ativo');
  cbStatus.Items.Add('Inativo');
  cbStatus.ItemIndex := 0;
  
  cbEstadoCivil.Items.Clear;
  cbEstadoCivil.Items.Add('Solteiro(a)');
  cbEstadoCivil.Items.Add('Casado(a)');
  cbEstadoCivil.Items.Add('Divorciado(a)');
  cbEstadoCivil.Items.Add('Viúvo(a)');
  cbEstadoCivil.Items.Add('União Estável');
  
  // Configurar ListView
  lvClientes.ItemAppearanceClassName := 'TListItemAppearance';
  lvClientes.ItemAppearance.ItemHeight := 80;
  
  // Ocultar modal inicialmente
  LayoutModal.Visible := False;
end;

procedure TfrmClientes.FormShow(Sender: TObject);
begin
  CarregarClientes;
end;

procedure TfrmClientes.CarregarClientes;
begin
  if FCarregando then Exit;
  
  FCarregando := True;
  MostrarLoading(True);
  
  TTask.Run(
    procedure
    var
      AsaasAPI: TAsaasAPI;
      CustomersList: TObjectList<TAsaasCustomer>;
      Response: TJSONObject;
      ClientesArray: TJSONArray;
      I: Integer;
      Cliente: TCliente;
      ClienteObj: TJSONObject;
    begin
      try
        AsaasAPI := TAsaasAPI.Create;
        try
          // Usar ListCustomers em vez de ListarClientes
          CustomersList := AsaasAPI.ListCustomers((FPaginaAtual - 1) * 20, 20);
          
          if Assigned(CustomersList) then
          begin
            if FPaginaAtual = 1 then
              SetLength(FClientes, 0);
            
            for var AsaasCustomer in CustomersList do
            begin
              Cliente.ID := AsaasCustomer.Id;
              Cliente.Name := AsaasCustomer.Name;
              Cliente.Email := AsaasCustomer.Email;
              Cliente.Phone := AsaasCustomer.Phone;
              Cliente.MobilePhone := AsaasCustomer.MobilePhone;
              Cliente.CpfCnpj := AsaasCustomer.CpfCnpj;
              Cliente.PostalCode := AsaasCustomer.PostalCode;
              Cliente.Address := AsaasCustomer.Address;
              Cliente.AddressNumber := AsaasCustomer.AddressNumber;
              Cliente.Complement := AsaasCustomer.Complement;
              Cliente.Province := AsaasCustomer.Province;
              Cliente.City := AsaasCustomer.City;
              Cliente.State := AsaasCustomer.State;
              Cliente.Observations := ''; // TAsaasCustomer não tem observations
              Cliente.PersonType := ''; // Será determinado pelo CPF/CNPJ
              
              // Determinar se é pessoa física ou jurídica pelo CPF/CNPJ
              if Length(Cliente.CpfCnpj.Replace('.', '').Replace('-', '').Replace('/', '')) <= 11 then
                Cliente.PersonType := 'FISICA'
              else
                Cliente.PersonType := 'JURIDICA';
              
              SetLength(FClientes, Length(FClientes) + 1);
              FClientes[High(FClientes)] := Cliente;
            end;
            
            TThread.Synchronize(nil,
              procedure
              begin
                RenderizarClientes;
                MostrarLoading(False);
                MostrarEmptyState(Length(FClientes) = 0);
              end);
          end;
          
        finally
          AsaasAPI.Free;
          CustomersList.Free; // Liberar a lista de clientes
        end;
        
      except
        on E: Exception do
        begin
          TThread.Synchronize(TThread.CurrentThread,
            procedure
            begin
              MostrarLoading(False);
              MostrarEmptyState(True);
              TUtils.ShowErrorDialog('Erro ao carregar clientes: ' + E.Message);
            end);
        end;
      end;
      
      FCarregando := False;
    end);
end;

procedure TfrmClientes.RenderizarClientes;
var
  I: Integer;
  Item: TListViewItem;
  Cliente: TCliente;
  TipoTexto, StatusTexto: string;
begin
  lvClientes.BeginUpdate;
  try
    if FPaginaAtual = 1 then
      lvClientes.Items.Clear;
    
    for I := 0 to High(FClientes) do
    begin
      Cliente := FClientes[I];
      
      Item := lvClientes.Items.Add;
      Item.Text := Cliente.Name;
      Item.Detail := Cliente.Email;
      
      // Determinar tipo
      if Cliente.PersonType = 'FISICA' then
        TipoTexto := 'Pessoa Física'
      else
        TipoTexto := 'Pessoa Jurídica';
      
      StatusTexto := 'Ativo'; // Por padrão, todos são ativos no Asaas
      
      Item.Objects.TextObject.Text := Cliente.Name;
      Item.Objects.DetailObject.Text := Cliente.Email + ' • ' + FormatarDocumento(Cliente.CpfCnpj);
      
      // Adicionar informações extras
      if Cliente.Phone <> '' then
        Item.Objects.DetailObject.Text := Item.Objects.DetailObject.Text + ' • ' + FormatarTelefone(Cliente.Phone);
      
      Item.Tag := I;
    end;
    
    lblTotalClientes.Text := Format('%d cliente(s) encontrado(s)', [Length(FClientes)]);
    
  finally
    lvClientes.EndUpdate;
  end;
end;

procedure TfrmClientes.MostrarLoading(AVisible: Boolean);
begin
  LayoutLoading.Visible := AVisible;
  lvClientes.Visible := not AVisible;
end;

procedure TfrmClientes.MostrarEmptyState(AVisible: Boolean);
begin
  LayoutEmpty.Visible := AVisible and not FCarregando;
  lvClientes.Visible := not AVisible or FCarregando;
end;

procedure TfrmClientes.btnNovoClienteClick(Sender: TObject);
begin
  AbrirModalCliente;
end;

procedure TfrmClientes.AbrirModalCliente(ACliente: TCliente);
begin
  FClienteEditando := ACliente;
  
  if ACliente.ID <> '' then
  begin
    lblTituloModal.Text := 'Editar Cliente';
    PreencherFormulario(ACliente);
  end
  else
  begin
    lblTituloModal.Text := 'Novo Cliente';
    LimparFormulario;
  end;
  
  LayoutModal.Visible := True;
  edtNome.SetFocus;
end;

procedure TfrmClientes.AbrirModalCliente;
var
  ClienteVazio: TCliente;
begin
  // Inicializa cliente vazio
  ClienteVazio.ID := '';
  ClienteVazio.Name := '';
  ClienteVazio.Email := '';
  ClienteVazio.Phone := '';
  ClienteVazio.CpfCnpj := '';
  ClienteVazio.PostalCode := '';
  ClienteVazio.Address := '';
  ClienteVazio.AddressNumber := '';
  ClienteVazio.Complement := '';
  ClienteVazio.Province := '';
  ClienteVazio.City := '';
  ClienteVazio.State := '';
  
  AbrirModalCliente(ClienteVazio);
end;

procedure TfrmClientes.FecharModalCliente;
begin
  LayoutModal.Visible := False;
  LimparFormulario;
end;

procedure TfrmClientes.btnFecharModalClick(Sender: TObject);
begin
  FecharModalCliente;
end;

procedure TfrmClientes.btnCancelarClick(Sender: TObject);
begin
  FecharModalCliente;
end;

procedure TfrmClientes.LimparFormulario;
begin
  edtNome.Text := '';
  edtDocumento.Text := '';
  edtEmail.Text := '';
  edtTelefone.Text := '';
  edtCelular.Text := '';
  edtCEP.Text := '';
  edtLogradouro.Text := '';
  edtNumero.Text := '';
  edtComplemento.Text := '';
  edtBairro.Text := '';
  edtCidade.Text := '';
  edtEstado.Text := '';
  edtProfissao.Text := '';
  edtRendaMensal.Text := '';
  cbEstadoCivil.ItemIndex := -1;
  edtContatoEmergenciaNome.Text := '';
  edtContatoEmergenciaTelefone.Text := '';
  memoObservacoes.Text := '';
end;

procedure TfrmClientes.PreencherFormulario(const ACliente: TCliente);
begin
  edtNome.Text := ACliente.Name;
  edtDocumento.Text := ACliente.CpfCnpj;
  edtEmail.Text := ACliente.Email;
  edtTelefone.Text := ACliente.Phone;
  edtCelular.Text := ACliente.MobilePhone;
  edtCEP.Text := ACliente.PostalCode;
  edtLogradouro.Text := ACliente.Address;
  edtNumero.Text := ACliente.AddressNumber;
  edtComplemento.Text := ACliente.Complement;
  edtBairro.Text := ACliente.Province;
  edtCidade.Text := ACliente.City;
  edtEstado.Text := ACliente.State;
  edtProfissao.Text := ACliente.Profissao;
  if ACliente.RendaMensal > 0 then
    edtRendaMensal.Text := FormatFloat('#,##0.00', ACliente.RendaMensal);
  edtContatoEmergenciaNome.Text := ACliente.ContatoEmergenciaNome;
  edtContatoEmergenciaTelefone.Text := ACliente.ContatoEmergenciaTelefone;
  memoObservacoes.Text := ACliente.Observations;
end;

function TfrmClientes.ValidarFormulario: Boolean;
begin
  Result := True;
  
  if Trim(edtNome.Text) = '' then
  begin
    TUtils.ShowInfoDialog('Nome é obrigatório');
    edtNome.SetFocus;
    Exit(False);
  end;
  
  if Trim(edtDocumento.Text) = '' then
  begin
    TUtils.ShowInfoDialog('CPF/CNPJ é obrigatório');
    edtDocumento.SetFocus;
    Exit(False);
  end;
  
  if Trim(edtEmail.Text) = '' then
  begin
    TUtils.ShowInfoDialog('Email é obrigatório');
    edtEmail.SetFocus;
    Exit(False);
  end;
  
  if not ValidarEmail(edtEmail.Text) then
  begin
    TUtils.ShowInfoDialog('Email inválido');
    edtEmail.SetFocus;
    Exit(False);
  end;
  
  // Validar CPF/CNPJ
  var DocLimpo := edtDocumento.Text.Replace('.', '').Replace('-', '').Replace('/', '');
  if Length(DocLimpo) = 11 then
  begin
    if not ValidarCPF(DocLimpo) then
    begin
      TUtils.ShowInfoDialog('CPF inválido');
      edtDocumento.SetFocus;
      Exit(False);
    end;
  end
  else if Length(DocLimpo) = 14 then
  begin
    if not ValidarCNPJ(DocLimpo) then
    begin
      TUtils.ShowInfoDialog('CNPJ inválido');
      edtDocumento.SetFocus;
      Exit(False);
    end;
  end
  else
  begin
    TUtils.ShowInfoDialog('CPF/CNPJ deve ter 11 ou 14 dígitos');
    edtDocumento.SetFocus;
    Exit(False);
  end;
end;

function TfrmClientes.CriarClienteFromForm: TCliente;
begin
  Result.ID := FClienteEditando.ID;
  Result.Name := Trim(edtNome.Text);
  Result.Email := Trim(edtEmail.Text);
  Result.Phone := Trim(edtTelefone.Text);
  Result.MobilePhone := Trim(edtCelular.Text);
  Result.CpfCnpj := Trim(edtDocumento.Text);
  Result.PostalCode := Trim(edtCEP.Text);
  Result.Address := Trim(edtLogradouro.Text);
  Result.AddressNumber := Trim(edtNumero.Text);
  Result.Complement := Trim(edtComplemento.Text);
  Result.Province := Trim(edtBairro.Text);
  Result.City := Trim(edtCidade.Text);
  Result.State := Trim(edtEstado.Text);
  Result.Observations := Trim(memoObservacoes.Text);
  Result.Profissao := Trim(edtProfissao.Text);
  
  if Trim(edtRendaMensal.Text) <> '' then
    Result.RendaMensal := StrToCurrDef(edtRendaMensal.Text.Replace('.', '').Replace(',', '.'), 0);
  
  if cbEstadoCivil.ItemIndex >= 0 then
    Result.EstadoCivil := cbEstadoCivil.Items[cbEstadoCivil.ItemIndex];
  
  Result.ContatoEmergenciaNome := Trim(edtContatoEmergenciaNome.Text);
  Result.ContatoEmergenciaTelefone := Trim(edtContatoEmergenciaTelefone.Text);
end;

procedure TfrmClientes.btnSalvarClick(Sender: TObject);
begin
  if ValidarFormulario then
    SalvarCliente;
end;

procedure TfrmClientes.SalvarCliente;
var
  Cliente: TCliente;
begin
  Cliente := CriarClienteFromForm;
  
  TTask.Run(
    procedure
    var
      AsaasAPI: TAsaasAPI;
      Response: TJSONObject;
      Success: Boolean;
    begin
      try
        AsaasAPI := TAsaasAPI.Create;
        try
          if Cliente.ID <> '' then
          begin
            // Converter TCliente para TAsaasCustomer para atualização
            var AsaasCustomer := TAsaasCustomer.Create;
            try
              AsaasCustomer.Id := Cliente.ID;
              AsaasCustomer.Name := Cliente.Name;
              AsaasCustomer.Email := Cliente.Email;
              AsaasCustomer.Phone := Cliente.Phone;
              AsaasCustomer.MobilePhone := Cliente.MobilePhone;
              AsaasCustomer.CpfCnpj := Cliente.CpfCnpj;
              AsaasCustomer.PostalCode := Cliente.PostalCode;
              AsaasCustomer.Address := Cliente.Address;
              AsaasCustomer.AddressNumber := Cliente.AddressNumber;
              AsaasCustomer.Complement := Cliente.Complement;
              AsaasCustomer.Province := Cliente.Province;
              AsaasCustomer.City := Cliente.City;
              AsaasCustomer.State := Cliente.State;
              
              var UpdatedCustomer := AsaasAPI.UpdateCustomer(Cliente.ID, AsaasCustomer);
              Success := Assigned(UpdatedCustomer);
              if Assigned(UpdatedCustomer) then
                UpdatedCustomer.Free;
            finally
              AsaasCustomer.Free;
            end;
          end
          else
          begin
            // Converter TCliente para TAsaasCustomer para criação
            var AsaasCustomer := TAsaasCustomer.Create;
            try
              AsaasCustomer.Name := Cliente.Name;
              AsaasCustomer.Email := Cliente.Email;
              AsaasCustomer.Phone := Cliente.Phone;
              AsaasCustomer.MobilePhone := Cliente.MobilePhone;
              AsaasCustomer.CpfCnpj := Cliente.CpfCnpj;
              AsaasCustomer.PostalCode := Cliente.PostalCode;
              AsaasCustomer.Address := Cliente.Address;
              AsaasCustomer.AddressNumber := Cliente.AddressNumber;
              AsaasCustomer.Complement := Cliente.Complement;
              AsaasCustomer.Province := Cliente.Province;
              AsaasCustomer.City := Cliente.City;
              AsaasCustomer.State := Cliente.State;
              
              var CreatedCustomer := AsaasAPI.CreateCustomer(AsaasCustomer);
              Success := Assigned(CreatedCustomer);
              if Assigned(CreatedCustomer) then
                CreatedCustomer.Free;
            finally
              AsaasCustomer.Free;
            end;
          end;
          
          TThread.Synchronize(nil,
            procedure
            begin
              if Success then
              begin
                TUtils.ShowSuccessDialog('Cliente salvo com sucesso!');
                FecharModalCliente;
                FPaginaAtual := 1;
                CarregarClientes;
              end
              else
              begin
                TUtils.ShowErrorDialog('Erro ao salvar cliente');
              end;
            end);
          
        finally
          AsaasAPI.Free;
        end;
        
      except
        on E: Exception do
        begin
          TThread.Synchronize(nil,
            procedure
            begin
              TUtils.ShowErrorDialog('Erro ao salvar cliente: ' + E.Message);
            end);
        end;
      end;
    end);
end;

procedure TfrmClientes.FiltrarClientes;
begin
  FPaginaAtual := 1;
  CarregarClientes;
end;

procedure TfrmClientes.btnLimparFiltrosClick(Sender: TObject);
begin
  edtBuscar.Text := '';
  cbTipo.ItemIndex := 0;
  cbStatus.ItemIndex := 0;
  FiltrarClientes;
end;

procedure TfrmClientes.btnCarregarMaisClick(Sender: TObject);
begin
  Inc(FPaginaAtual);
  CarregarClientes;
end;

procedure TfrmClientes.edtBuscarChangeTracking(Sender: TObject);
begin
  FiltrarClientes;
end;

procedure TfrmClientes.cbTipoChange(Sender: TObject);
begin
  FiltrarClientes;
end;

procedure TfrmClientes.cbStatusChange(Sender: TObject);
begin
  FiltrarClientes;
end;

procedure TfrmClientes.lvClientesItemClick(const Sender: TObject; const AItem: TListViewItem);
begin
  if (AItem.Tag >= 0) and (AItem.Tag < Length(FClientes)) then
    AbrirModalCliente(FClientes[AItem.Tag]);
end;

procedure TfrmClientes.edtCEPExit(Sender: TObject);
begin
  if Length(edtCEP.Text.Replace('-', '')) = 8 then
    BuscarCEP(edtCEP.Text);
end;

function TfrmClientes.BuscarCEP(const ACEP: string): Boolean;
begin
  Result := False;
  
  TTask.Run(
    procedure
    var
      HttpClient: THTTPClient;
      Response: IHTTPResponse;
      JSONResponse: TJSONObject;
      CEPLimpo: string;
    begin
      try
        CEPLimpo := ACEP.Replace('-', '');
        
        HttpClient := THTTPClient.Create;
        try
          Response := HttpClient.Get('https://viacep.com.br/ws/' + CEPLimpo + '/json/');
          
          if Response.StatusCode = 200 then
          begin
            JSONResponse := TJSONObject.ParseJSONValue(Response.ContentAsString) as TJSONObject;
            try
              if not JSONResponse.GetValue<Boolean>('erro') then
              begin
                TThread.Synchronize(nil,
                  procedure
                  begin
                    edtLogradouro.Text := JSONResponse.GetValue<string>('logradouro');
                    edtBairro.Text := JSONResponse.GetValue<string>('bairro');
                    edtCidade.Text := JSONResponse.GetValue<string>('localidade');
                    edtEstado.Text := JSONResponse.GetValue<string>('uf');
                  end);
              end;
            finally
              JSONResponse.Free;
            end;
          end;
          
        finally
          HttpClient.Free;
        end;
        
      except
        // Silenciar erros de CEP
      end;
    end);
end;

procedure TfrmClientes.edtDocumentoChangeTracking(Sender: TObject);
begin
  AplicarMascaraDocumento(edtDocumento);
end;

procedure TfrmClientes.edtTelefoneChangeTracking(Sender: TObject);
begin
  AplicarMascaraTelefone(edtTelefone);
end;

procedure TfrmClientes.edtCelularChangeTracking(Sender: TObject);
begin
  AplicarMascaraTelefone(edtCelular);
end;

procedure TfrmClientes.AplicarMascaraDocumento(const AEdit: TEdit);
var
  Texto, NumeroLimpo: string;
  CursorPos: Integer;
begin
  Texto := AEdit.Text;
  CursorPos := AEdit.CaretPosition;
  NumeroLimpo := Texto.Replace('.', '').Replace('-', '').Replace('/', '');
  
  if Length(NumeroLimpo) <= 11 then
  begin
    // CPF: 000.000.000-00
    if Length(NumeroLimpo) > 3 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 3) + '.' + Copy(NumeroLimpo, 4, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 7 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 7) + '.' + Copy(NumeroLimpo, 8, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 11 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 11) + '-' + Copy(NumeroLimpo, 12, Length(NumeroLimpo));
  end
  else
  begin
    // CNPJ: 00.000.000/0000-00
    if Length(NumeroLimpo) > 2 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 2) + '.' + Copy(NumeroLimpo, 3, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 6 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 6) + '.' + Copy(NumeroLimpo, 7, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 10 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 10) + '/' + Copy(NumeroLimpo, 11, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 15 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 15) + '-' + Copy(NumeroLimpo, 16, Length(NumeroLimpo));
  end;
  
  AEdit.Text := NumeroLimpo;
  AEdit.CaretPosition := CursorPos;
end;

procedure TfrmClientes.AplicarMascaraTelefone(const AEdit: TEdit);
var
  Texto, NumeroLimpo: string;
  CursorPos: Integer;
begin
  Texto := AEdit.Text;
  CursorPos := AEdit.CaretPosition;
  NumeroLimpo := Texto.Replace('(', '').Replace(')', '').Replace(' ', '').Replace('-', '');
  
  if Length(NumeroLimpo) <= 10 then
  begin
    // Telefone fixo: (00) 0000-0000
    if Length(NumeroLimpo) > 2 then
      NumeroLimpo := '(' + Copy(NumeroLimpo, 1, 2) + ') ' + Copy(NumeroLimpo, 3, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 9 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 9) + '-' + Copy(NumeroLimpo, 10, Length(NumeroLimpo));
  end
  else
  begin
    // Celular: (00) 00000-0000
    if Length(NumeroLimpo) > 2 then
      NumeroLimpo := '(' + Copy(NumeroLimpo, 1, 2) + ') ' + Copy(NumeroLimpo, 3, Length(NumeroLimpo));
    if Length(NumeroLimpo) > 10 then
      NumeroLimpo := Copy(NumeroLimpo, 1, 10) + '-' + Copy(NumeroLimpo, 11, Length(NumeroLimpo));
  end;
  
  AEdit.Text := NumeroLimpo;
  AEdit.CaretPosition := CursorPos;
end;

procedure TfrmClientes.AplicarMascaraCEP(const AEdit: TEdit);
var
  Texto, NumeroLimpo: string;
  CursorPos: Integer;
begin
  Texto := AEdit.Text;
  CursorPos := AEdit.CaretPosition;
  NumeroLimpo := Texto.Replace('-', '');
  
  if Length(NumeroLimpo) > 5 then
    NumeroLimpo := Copy(NumeroLimpo, 1, 5) + '-' + Copy(NumeroLimpo, 6, Length(NumeroLimpo));
  
  AEdit.Text := NumeroLimpo;
  AEdit.CaretPosition := CursorPos;
end;

function TfrmClientes.ValidarCPF(const ACPF: string): Boolean;
var
  I, Soma, Resto: Integer;
  CPF: string;
begin
  Result := False;
  CPF := ACPF.Replace('.', '').Replace('-', '');
  
  if Length(CPF) <> 11 then Exit;
  
  // Verificar se todos os dígitos são iguais
  if CPF = StringOfChar(CPF[1], 11) then Exit;
  
  // Calcular primeiro dígito verificador
  Soma := 0;
  for I := 1 to 9 do
    Soma := Soma + StrToInt(CPF[I]) * (11 - I);
  
  Resto := Soma mod 11;
  if Resto < 2 then
    Resto := 0
  else
    Resto := 11 - Resto;
  
  if StrToInt(CPF[10]) <> Resto then Exit;
  
  // Calcular segundo dígito verificador
  Soma := 0;
  for I := 1 to 10 do
    Soma := Soma + StrToInt(CPF[I]) * (12 - I);
  
  Resto := Soma mod 11;
  if Resto < 2 then
    Resto := 0
  else
    Resto := 11 - Resto;
  
  Result := StrToInt(CPF[11]) = Resto;
end;

function TfrmClientes.ValidarCNPJ(const ACNPJ: string): Boolean;
var
  I, Soma, Resto: Integer;
  CNPJ: string;
  Pesos1, Pesos2: array[1..12] of Integer;
begin
  Result := False;
  CNPJ := ACNPJ.Replace('.', '').Replace('-', '').Replace('/', '');
  
  if Length(CNPJ) <> 14 then Exit;
  
  // Verificar se todos os dígitos são iguais
  if CNPJ = StringOfChar(CNPJ[1], 14) then Exit;
  
  // Pesos para cálculo
  Pesos1[1] := 5; Pesos1[2] := 4; Pesos1[3] := 3; Pesos1[4] := 2;
  Pesos1[5] := 9; Pesos1[6] := 8; Pesos1[7] := 7; Pesos1[8] := 6;
  Pesos1[9] := 5; Pesos1[10] := 4; Pesos1[11] := 3; Pesos1[12] := 2;
  
  Pesos2[1] := 6; Pesos2[2] := 5; Pesos2[3] := 4; Pesos2[4] := 3;
  Pesos2[5] := 2; Pesos2[6] := 9; Pesos2[7] := 8; Pesos2[8] := 7;
  Pesos2[9] := 6; Pesos2[10] := 5; Pesos2[11] := 4; Pesos2[12] := 3;
  
  // Calcular primeiro dígito verificador
  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + StrToInt(CNPJ[I]) * Pesos1[I];
  
  Resto := Soma mod 11;
  if Resto < 2 then
    Resto := 0
  else
    Resto := 11 - Resto;
  
  if StrToInt(CNPJ[13]) <> Resto then Exit;
  
  // Calcular segundo dígito verificador
  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + StrToInt(CNPJ[I]) * Pesos2[I];
  Soma := Soma + Resto * 2;
  
  Resto := Soma mod 11;
  if Resto < 2 then
    Resto := 0
  else
    Resto := 11 - Resto;
  
  Result := StrToInt(CNPJ[14]) = Resto;
end;

function TfrmClientes.ValidarEmail(const AEmail: string): Boolean;
begin
  Result := TRegEx.IsMatch(AEmail, '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
end;

function TfrmClientes.FormatarDocumento(const ADocumento: string): string;
var
  DocLimpo: string;
begin
  DocLimpo := ADocumento.Replace('.', '').Replace('-', '').Replace('/', '');
  
  if Length(DocLimpo) = 11 then
  begin
    // CPF
    Result := Copy(DocLimpo, 1, 3) + '.' + Copy(DocLimpo, 4, 3) + '.' + 
              Copy(DocLimpo, 7, 3) + '-' + Copy(DocLimpo, 10, 2);
  end
  else if Length(DocLimpo) = 14 then
  begin
    // CNPJ
    Result := Copy(DocLimpo, 1, 2) + '.' + Copy(DocLimpo, 3, 3) + '.' + 
              Copy(DocLimpo, 6, 3) + '/' + Copy(DocLimpo, 9, 4) + '-' + Copy(DocLimpo, 13, 2);
  end
  else
    Result := ADocumento;
end;

function TfrmClientes.FormatarTelefone(const ATelefone: string): string;
var
  TelLimpo: string;
begin
  TelLimpo := ATelefone.Replace('(', '').Replace(')', '').Replace(' ', '').Replace('-', '');
  
  if Length(TelLimpo) = 10 then
  begin
    // Telefone fixo
    Result := '(' + Copy(TelLimpo, 1, 2) + ') ' + Copy(TelLimpo, 3, 4) + '-' + Copy(TelLimpo, 7, 4);
  end
  else if Length(TelLimpo) = 11 then
  begin
    // Celular
    Result := '(' + Copy(TelLimpo, 1, 2) + ') ' + Copy(TelLimpo, 3, 5) + '-' + Copy(TelLimpo, 8, 4);
  end
  else
    Result := ATelefone;
end;

procedure TfrmClientes.EditarCliente(const ACliente: TCliente);
begin
  // Preencher os campos do formulário com os dados do cliente
  edtNome.Text := ACliente.Name;
  edtEmail.Text := ACliente.Email;
  edtTelefone.Text := ACliente.Phone;
  edtCelular.Text := ACliente.MobilePhone;
  edtDocumento.Text := ACliente.CpfCnpj;
  edtCEP.Text := ACliente.PostalCode;
  edtLogradouro.Text := ACliente.Address;
  edtNumero.Text := ACliente.AddressNumber;
  edtComplemento.Text := ACliente.Complement;
  edtBairro.Text := ACliente.Province;
  edtCidade.Text := ACliente.City;
  edtEstado.Text := ACliente.State;
  memoObservacoes.Text := ACliente.Observations;
  
  // Definir o tipo de pessoa
  if ACliente.PersonType = 'FISICA' then
    cbTipo.ItemIndex := 0
  else
    cbTipo.ItemIndex := 1;
  
  // Armazenar o ID do cliente sendo editado
  FClienteEditando := ACliente;
  
  // Abrir o modal de cliente
  AbrirModalCliente(ACliente);
end;

procedure TfrmClientes.ExcluirCliente(const AClienteID: string);
begin
  // Implementação básica - pode ser expandida conforme necessário
  // Por enquanto, apenas remove da lista local
  var I: Integer;
  for I := 0 to High(FClientes) do
  begin
    if FClientes[I].ID = AClienteID then
    begin
      // Remove o cliente da lista
      if I < High(FClientes) then
      begin
        Move(FClientes[I + 1], FClientes[I], (High(FClientes) - I) * SizeOf(TCliente));
      end;
      SetLength(FClientes, Length(FClientes) - 1);
      Break;
    end;
  end;
  
  // Atualizar a visualização
  RenderizarClientes;
  MostrarEmptyState(Length(FClientes) = 0);
end;

end.