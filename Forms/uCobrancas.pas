unit uCobrancas;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.TabControl, FMX.Layouts, FMX.ListBox,
  FMX.Edit, FMX.ComboEdit, FMX.DateTimeCtrls, FMX.ListView, FMX.ListView.Types, 
  FMX.ListView.Appearances, FMX.ListView.Adapters.Base, FMX.Objects,
  System.JSON, System.Generics.Collections, uAsaasAPI, uUtils, uDataModule;

type
  // Estrutura para cobrança
  TCobranca = record
    ID: string;
    Customer: string;
    CustomerName: string;
    ImovelID: string;
    Value: Double;
    DueDate: TDateTime;
    Status: string;
    BillingType: string;
    Description: string;
    DateCreated: TDateTime;
    NetValue: Double;
    OriginalValue: Double;
    InterestValue: Double;
    FineValue: Double;
    DiscountValue: Double;
    InvoiceUrl: string;
    BankSlipUrl: string;
    TransactionReceiptUrl: string;
  end;

  // Estrutura para assinatura (cobrança recorrente)
  TAssinatura = record
    ID: string;
    Customer: string;
    CustomerName: string;
    ImovelID: string;
    Value: Double;
    NextDueDate: TDateTime;
    Cycle: string;
    Status: string;
    BillingType: string;
    Description: string;
    DateCreated: TDateTime;
  end;

  // Estrutura para relatório de inadimplência
  TInadimplencia = record
    Customer: string;
    CustomerName: string;
    ValorTotal: Double;
    DiasAtraso: Integer;
    QuantidadeCobrancas: Integer;
  end;

  TfrmCobrancas = class(TForm)
    // Layout principal
    LayoutPrincipal: TLayout;
    
    // Header
    LayoutHeader: TLayout;
    RectHeader: TRectangle;
    lblTitulo: TLabel;
    lblSubtitulo: TLabel;
    lblSaldoAtual: TLabel;
    
    // Botões de ação
    LayoutBotoes: TLayout;
    btnNovaCobranca: TButton;
    btnCobrancaRecorrente: TButton;
    btnRelatorios: TButton;
    
    // Cards de resumo
    LayoutCards: TLayout;
    RectCardTotal: TRectangle;
    lblTotalCobrancas: TLabel;
    lblTotalCobrancasValor: TLabel;
    RectCardPagas: TRectangle;
    lblCobrancasPagas: TLabel;
    lblCobrancasPagasValor: TLabel;
    RectCardPendentes: TRectangle;
    lblCobrancasPendentes: TLabel;
    lblCobrancasPendentesValor: TLabel;
    RectCardVencidas: TRectangle;
    lblCobrancasVencidas: TLabel;
    lblCobrancasVencidasValor: TLabel;
    RectCardValorTotal: TRectangle;
    lblValorTotal: TLabel;
    lblValorTotalValor: TLabel;
    
    // Filtros
    LayoutFiltros: TLayout;
    RectFiltros: TRectangle;
    edtBuscar: TEdit;
    cmbStatus: TComboBox;
    cmbPeriodo: TComboBox;
    dtDataInicial: TDateEdit;
    dtDataFinal: TDateEdit;
    btnFiltrar: TButton;
    btnLimparFiltros: TButton;
    
    // TabControl para diferentes seções
    TabControl: TTabControl;
    TabCobrancas: TTabItem;
    TabAssinaturas: TTabItem;
    TabRelatorios: TTabItem;
    
    // Lista de cobranças
    lvCobrancas: TListView;
    btnCarregarMais: TButton;
    
    // Lista de assinaturas
    lvAssinaturas: TListView;
    btnCarregarMaisAssinaturas: TButton;
    
    // Relatórios
    LayoutRelatorios: TLayout;
    lvInadimplencia: TListView;
    btnGerarRelatorio: TButton;
    
    // Eventos
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnNovaCobrancaClick(Sender: TObject);
    procedure btnCobrancaRecorrenteClick(Sender: TObject);
    procedure btnRelatoriosClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparFiltrosClick(Sender: TObject);
    procedure btnCarregarMaisClick(Sender: TObject);
    procedure btnCarregarMaisAssinaturasClick(Sender: TObject);
    procedure btnGerarRelatorioClick(Sender: TObject);
    procedure lvCobrancasItemClick(const Sender: TObject; const AItem: TListViewItem);
    procedure TabControlChange(Sender: TObject);
    
  private
    FCobrancas: TList<TCobranca>;
    FAssinaturas: TList<TAssinatura>;
    FInadimplencias: TList<TInadimplencia>;
    FPaginaAtual: Integer;
    FPaginaAtualAssinaturas: Integer;
    FCarregando: Boolean;
    
    procedure ConfigurarInterface;
    procedure CarregarSaldoAtual;
    procedure CarregarResumo;
    procedure CarregarCobrancas(Limpar: Boolean = True);
    procedure CarregarAssinaturas(Limpar: Boolean = True);
    procedure CarregarRelatorioInadimplencia;
    procedure AtualizarListaCobrancas;
    procedure AtualizarListaAssinaturas;
    procedure AtualizarListaInadimplencia;
    procedure AbrirModalCobranca(Cobranca: TCobranca);
    procedure AbrirModalNovaCobranca;
    procedure AbrirModalCobrancaRecorrente;
    procedure ExibirDetalhesCobranca(const CobrancaID: string);
    function ObterFiltros: TJSONObject;
    function FormatarStatusCobranca(const Status: string): string;
    function ObterCorStatus(const Status: string): TAlphaColor;
    
  public
    procedure AtualizarDados;
  end;

var
  frmCobrancas: TfrmCobrancas;

implementation

{$R *.fmx}

procedure TfrmCobrancas.FormCreate(Sender: TObject);
begin
  FCobrancas := TList<TCobranca>.Create;
  FAssinaturas := TList<TAssinatura>.Create;
  FInadimplencias := TList<TInadimplencia>.Create;
  FPaginaAtual := 1;
  FPaginaAtualAssinaturas := 1;
  FCarregando := False;
  
  ConfigurarInterface;
end;

procedure TfrmCobrancas.FormShow(Sender: TObject);
begin
  AtualizarDados;
end;

procedure TfrmCobrancas.ConfigurarInterface;
begin
  // Configurar TabControl
  TabControl.ActiveTab := TabCobrancas;
  
  // Configurar ComboBoxes
  cmbStatus.Items.Clear;
  cmbStatus.Items.Add('Todos');
  cmbStatus.Items.Add('Pendente');
  cmbStatus.Items.Add('Pago');
  cmbStatus.Items.Add('Vencido');
  cmbStatus.Items.Add('Confirmado');
  cmbStatus.ItemIndex := 0;
  
  cmbPeriodo.Items.Clear;
  cmbPeriodo.Items.Add('Todos');
  cmbPeriodo.Items.Add('Hoje');
  cmbPeriodo.Items.Add('Esta semana');
  cmbPeriodo.Items.Add('Este mês');
  cmbPeriodo.Items.Add('Vencidas');
  cmbPeriodo.ItemIndex := 0;
  
  // Configurar ListView de cobranças
  lvCobrancas.ItemAppearanceClassName := 'TListItemAppearance';
  lvCobrancas.ItemAppearance.ItemHeight := 80;
  
  // Configurar ListView de assinaturas
  lvAssinaturas.ItemAppearanceClassName := 'TListItemAppearance';
  lvAssinaturas.ItemAppearance.ItemHeight := 80;
  
  // Configurar ListView de inadimplência
  lvInadimplencia.ItemAppearanceClassName := 'TListItemAppearance';
  lvInadimplencia.ItemAppearance.ItemHeight := 80;
end;

procedure TfrmCobrancas.AtualizarDados;
begin
  CarregarSaldoAtual;
  CarregarResumo;
  
  case TabControl.ActiveTab.Index of
    0: CarregarCobrancas;
    1: CarregarAssinaturas;
    2: CarregarRelatorioInadimplencia;
  end;
end;

procedure TfrmCobrancas.CarregarSaldoAtual;
var
  Balance: TAsaasBalance;
begin
  try
    if Assigned(dmPrincipal) and Assigned(dmPrincipal.AsaasAPI) then
    begin
      Balance := dmPrincipal.AsaasAPI.GetBalance;
      if Assigned(Balance) then
      begin
        lblSaldoAtual.Text := TUtils.FormatCurrency(Balance.AvailableBalance);
        Balance.Free;
      end;
    end;
  except
    on E: Exception do
      TUtils.ShowErrorDialog('Erro ao carregar saldo: ' + E.Message);
  end;
end;

procedure TfrmCobrancas.CarregarResumo;
var
  JSONResponse: TJSONObject;
  JSONArray: TJSONArray;
  JSONItem: TJSONObject;
  Payments: TObjectList<TAsaasPayment>;
  Payment: TAsaasPayment;
  I: Integer;
  TotalCobrancas, CobrancasPagas, CobrancasPendentes, CobrancasVencidas: Integer;
  ValorTotal: Double;
  Status: string;
begin
  try
    if not Assigned(dmPrincipal) or not Assigned(dmPrincipal.AsaasAPI) then
      Exit;
    
    TotalCobrancas := 0;
    CobrancasPagas := 0;
    CobrancasPendentes := 0;
    CobrancasVencidas := 0;
    ValorTotal := 0;
    
    // Buscar todas as cobranças para calcular resumo
    Payments := dmPrincipal.AsaasAPI.ListPayments(0, 1000);
    if Assigned(Payments) then
    try
      TotalCobrancas := Payments.Count;
      
      for I := 0 to Payments.Count - 1 do
      begin
        Payment := Payments[I];
        Status := Payment.Status;
        ValorTotal := ValorTotal + Payment.Value;
        
        if Status = 'RECEIVED' then
          Inc(CobrancasPagas)
        else if Status = 'PENDING' then
          Inc(CobrancasPendentes)
        else if Status = 'OVERDUE' then
          Inc(CobrancasVencidas);
      end;
    finally
      Payments.Free;
    end;
    
    // Atualizar cards
    lblTotalCobrancasValor.Text := IntToStr(TotalCobrancas);
    lblCobrancasPagasValor.Text := IntToStr(CobrancasPagas);
    lblCobrancasPendentesValor.Text := IntToStr(CobrancasPendentes);
    lblCobrancasVencidasValor.Text := IntToStr(CobrancasVencidas);
    lblValorTotalValor.Text := TUtils.FormatCurrency(ValorTotal);
    
  except
    on E: Exception do
      TUtils.ShowErrorDialog('Erro ao carregar resumo: ' + E.Message);
  end;
end;

procedure TfrmCobrancas.CarregarCobrancas(Limpar: Boolean = True);
var
  Payments: TObjectList<TAsaasPayment>;
  Payment: TAsaasPayment;
  Filtros: TJSONObject;
  I: Integer;
  Cobranca: TCobranca;
  Customer, Status, DueDate, DateCreated: string;
  Limit, Offset: Integer;
begin
  if FCarregando then
    Exit;
    
  FCarregando := True;
  try
    if not Assigned(dmPrincipal) or not Assigned(dmPrincipal.AsaasAPI) then
      Exit;
    
    if Limpar then
    begin
      FCobrancas.Clear;
      FPaginaAtual := 1;
    end;
    
    Limit := 20;
    Offset := (FPaginaAtual - 1) * Limit;
    
    Filtros := ObterFiltros;
    try
      Customer := '';
      Status := '';
      DueDate := '';
      DateCreated := '';
      
      if Filtros.TryGetValue<string>('customer', Customer) then;
      if Filtros.TryGetValue<string>('status', Status) then;
      if Filtros.TryGetValue<string>('dueDate_ge', DueDate) then;
      if Filtros.TryGetValue<string>('dateCreated_ge', DateCreated) then;
      
      Payments := dmPrincipal.AsaasAPI.ListPayments(Offset, Limit, Customer, Status);
      if Assigned(Payments) then
      try
        for I := 0 to Payments.Count - 1 do
        begin
          Payment := Payments[I];
          
          Cobranca.ID := Payment.ID;
          Cobranca.Customer := Payment.Customer;
          Cobranca.CustomerName := Payment.CustomerName;
          Cobranca.Value := Payment.Value;
          Cobranca.Status := Payment.Status;
          Cobranca.BillingType := Payment.BillingType;
          Cobranca.Description := Payment.Description;
          Cobranca.DueDate := Payment.DueDate;
          Cobranca.DateCreated := Payment.DateCreated;
          Cobranca.NetValue := Payment.NetValue;
          Cobranca.OriginalValue := Payment.OriginalValue;
          Cobranca.InterestValue := Payment.InterestValue;
          Cobranca.FineValue := Payment.FineValue;
          Cobranca.DiscountValue := Payment.DiscountValue;
          Cobranca.InvoiceUrl := Payment.InvoiceUrl;
          Cobranca.BankSlipUrl := Payment.BankSlipUrl;
          Cobranca.TransactionReceiptUrl := Payment.TransactionReceiptUrl;
          
          FCobrancas.Add(Cobranca);
        end;
      finally
        Payments.Free;
      end;
    finally
      Filtros.Free;
    end;
    
    AtualizarListaCobrancas;
    
  finally
    FCarregando := False;
  end;
end;

procedure TfrmCobrancas.CarregarAssinaturas(Limpar: Boolean = True);
var
  JSONResponse: TJSONObject;
  JSONArray: TJSONArray;
  JSONItem: TJSONObject;
  I: Integer;
  Assinatura: TAssinatura;
  NextDueDate, DateCreated: string;
  Limit, Offset: Integer;
begin
  if FCarregando then
    Exit;
    
  FCarregando := True;
  try
    if not Assigned(dmPrincipal) or not Assigned(dmPrincipal.AsaasAPI) then
      Exit;
    
    if Limpar then
    begin
      FAssinaturas.Clear;
      FPaginaAtualAssinaturas := 1;
    end;
    
    Limit := 20;
    Offset := (FPaginaAtualAssinaturas - 1) * Limit;
    
    // JSONResponse := dmPrincipal.AsaasAPI.ListSubscriptions('', '', Limit, Offset);
    // TODO: Implementar método ListSubscriptions na API
    JSONResponse := TJSONObject.Create;
    JSONResponse.AddPair('data', TJSONArray.Create);
    if Assigned(JSONResponse) then
    try
      JSONArray := JSONResponse.GetValue<TJSONArray>('data');
      if Assigned(JSONArray) then
      begin
        for I := 0 to JSONArray.Count - 1 do
        begin
          JSONItem := JSONArray.Items[I] as TJSONObject;
          
          Assinatura.ID := JSONItem.GetValue<string>('id');
          Assinatura.Customer := JSONItem.GetValue<string>('customer');
          Assinatura.CustomerName := JSONItem.GetValue<string>('customerName');
          Assinatura.Value := JSONItem.GetValue<Double>('value');
          Assinatura.Status := JSONItem.GetValue<string>('status');
          Assinatura.BillingType := JSONItem.GetValue<string>('billingType');
          Assinatura.Description := JSONItem.GetValue<string>('description');
          Assinatura.Cycle := JSONItem.GetValue<string>('cycle');
          
          // Converter datas
          if JSONItem.TryGetValue<string>('nextDueDate', NextDueDate) then
            Assinatura.NextDueDate := TUtils.ParseDate(NextDueDate);
          if JSONItem.TryGetValue<string>('dateCreated', DateCreated) then
            Assinatura.DateCreated := TUtils.ParseDate(DateCreated);
          
          FAssinaturas.Add(Assinatura);
        end;
      end;
    finally
      JSONResponse.Free;
    end;
    
    AtualizarListaAssinaturas;
    
  finally
    FCarregando := False;
  end;
end;

procedure TfrmCobrancas.CarregarRelatorioInadimplencia;
var
  Payments: TObjectList<TAsaasPayment>;
  Payment: TAsaasPayment;
  I: Integer;
  Inadimplencia: TInadimplencia;
  DiasAtraso: Integer;
  DataVencimento: TDateTime;
  DueDate: string;
  ClientesInadimplentes: TDictionary<string, TInadimplencia>;
  Cliente: string;
begin
  try
    if not Assigned(dmPrincipal) or not Assigned(dmPrincipal.AsaasAPI) then
      Exit;
    
    FInadimplencias.Clear;
    ClientesInadimplentes := TDictionary<string, TInadimplencia>.Create;
    try
      // Buscar cobranças vencidas
      Payments := dmPrincipal.AsaasAPI.ListPayments(0, 1000, '', 'OVERDUE');
      if Assigned(Payments) then
      try
        for I := 0 to Payments.Count - 1 do
        begin
          Payment := Payments[I];
          Cliente := Payment.Customer;
          
          if not ClientesInadimplentes.TryGetValue(Cliente, Inadimplencia) then
          begin
            Inadimplencia.Customer := Cliente;
            Inadimplencia.CustomerName := Payment.CustomerName;
            Inadimplencia.ValorTotal := 0;
            Inadimplencia.DiasAtraso := 0;
            Inadimplencia.QuantidadeCobrancas := 0;
          end;
          
          Inadimplencia.ValorTotal := Inadimplencia.ValorTotal + Payment.Value;
          Inc(Inadimplencia.QuantidadeCobrancas);
          
          // Calcular dias de atraso
          DataVencimento := Payment.DueDate;
          DiasAtraso := Trunc(Now - DataVencimento);
          if DiasAtraso > Inadimplencia.DiasAtraso then
            Inadimplencia.DiasAtraso := DiasAtraso;
          
          ClientesInadimplentes.AddOrSetValue(Cliente, Inadimplencia);
        end;
      finally
        Payments.Free;
      end;
      
      // Converter para lista
      for Inadimplencia in ClientesInadimplentes.Values do
        FInadimplencias.Add(Inadimplencia);
        
    finally
      ClientesInadimplentes.Free;
    end;
    
    AtualizarListaInadimplencia;
    
  except
    on E: Exception do
      TUtils.ShowErrorDialog('Erro ao carregar relatório de inadimplência: ' + E.Message);
  end;
end;

procedure TfrmCobrancas.AtualizarListaCobrancas;
var
  I: Integer;
  Item: TListViewItem;
  Cobranca: TCobranca;
begin
  lvCobrancas.BeginUpdate;
  try
    if FPaginaAtual = 1 then
      lvCobrancas.Items.Clear;
    
    for I := 0 to FCobrancas.Count - 1 do
    begin
      Cobranca := FCobrancas[I];
      Item := lvCobrancas.Items.Add;
      
      Item.Text := Cobranca.CustomerName;
      Item.Detail := 'Venc: ' + DateToStr(Cobranca.DueDate) + ' | ' + TUtils.FormatCurrency(Cobranca.Value);
      Item.ButtonText := FormatarStatusCobranca(Cobranca.Status);
      Item.Data['id'] := Cobranca.ID;
      Item.Data['status'] := Cobranca.Status;
      
      // Usar opacity para indicar status: cobranças vencidas ficam mais transparentes
      if Cobranca.Status = 'OVERDUE' then
        Item.Objects.AccessoryObject.Opacity := 0.5
      else if Cobranca.Status = 'RECEIVED' then
        Item.Objects.AccessoryObject.Opacity := 1.0
      else
        Item.Objects.AccessoryObject.Opacity := 0.8;
    end;
    
    btnCarregarMais.Visible := FCobrancas.Count >= 20;
    
  finally
    lvCobrancas.EndUpdate;
  end;
end;

procedure TfrmCobrancas.AtualizarListaAssinaturas;
var
  I: Integer;
  Item: TListViewItem;
  Assinatura: TAssinatura;
begin
  lvAssinaturas.BeginUpdate;
  try
    if FPaginaAtualAssinaturas = 1 then
      lvAssinaturas.Items.Clear;
    
    for I := 0 to FAssinaturas.Count - 1 do
    begin
      Assinatura := FAssinaturas[I];
      Item := lvAssinaturas.Items.Add;
      
      Item.Text := Assinatura.CustomerName;
      Item.Detail := 'Próximo: ' + DateToStr(Assinatura.NextDueDate) + ' | ' + TUtils.FormatCurrency(Assinatura.Value);
      Item.ButtonText := Assinatura.Cycle;
      Item.Data['id'] := Assinatura.ID;
      Item.Data['status'] := Assinatura.Status;
    end;
    
    btnCarregarMaisAssinaturas.Visible := FAssinaturas.Count >= 20;
    
  finally
    lvAssinaturas.EndUpdate;
  end;
end;

procedure TfrmCobrancas.AtualizarListaInadimplencia;
var
  I: Integer;
  Item: TListViewItem;
  Inadimplencia: TInadimplencia;
begin
  lvInadimplencia.BeginUpdate;
  try
    lvInadimplencia.Items.Clear;
    
    for I := 0 to FInadimplencias.Count - 1 do
    begin
      Inadimplencia := FInadimplencias[I];
      Item := lvInadimplencia.Items.Add;
      
      Item.Text := Inadimplencia.CustomerName;
      Item.Detail := Format('%d cobranças | %d dias atraso', [Inadimplencia.QuantidadeCobrancas, Inadimplencia.DiasAtraso]);
      Item.ButtonText := TUtils.FormatCurrency(Inadimplencia.ValorTotal);
      Item.Data['customer'] := Inadimplencia.Customer;
      
      // Destaque visual para inadimplência
      Item.Objects.AccessoryObject.Opacity := 0.7;
    end;
    
  finally
    lvInadimplencia.EndUpdate;
  end;
end;

function TfrmCobrancas.ObterFiltros: TJSONObject;
var
  Status: string;
begin
  Result := TJSONObject.Create;
  
  // Filtro de busca
  if Trim(edtBuscar.Text) <> '' then
    Result.AddPair('search', edtBuscar.Text);
  
  // Filtro de status
  if (cmbStatus.ItemIndex > 0) and (cmbStatus.ItemIndex < cmbStatus.Items.Count) then
  begin
    case cmbStatus.ItemIndex of
      1: Status := 'PENDING';
      2: Status := 'RECEIVED';
      3: Status := 'OVERDUE';
      4: Status := 'CONFIRMED';
    end;
    Result.AddPair('status', Status);
  end;
  
  // Filtros de data
  if dtDataInicial.Date <> 0 then
    Result.AddPair('dateCreated_ge', FormatDateTime('yyyy-mm-dd', dtDataInicial.Date));
  if dtDataFinal.Date <> 0 then
    Result.AddPair('dateCreated_le', FormatDateTime('yyyy-mm-dd', dtDataFinal.Date));
end;

function TfrmCobrancas.FormatarStatusCobranca(const Status: string): string;
begin
  if Status = 'PENDING' then
    Result := 'Pendente'
  else if Status = 'RECEIVED' then
    Result := 'Pago'
  else if Status = 'OVERDUE' then
    Result := 'Vencido'
  else if Status = 'CONFIRMED' then
    Result := 'Confirmado'
  else
    Result := Status;
end;

function TfrmCobrancas.ObterCorStatus(const Status: string): TAlphaColor;
begin
  if Status = 'PENDING' then
    Result := TAlphaColorRec.Orange
  else if Status = 'RECEIVED' then
    Result := TAlphaColorRec.Green
  else if Status = 'OVERDUE' then
    Result := TAlphaColorRec.Red
  else if Status = 'CONFIRMED' then
    Result := TAlphaColorRec.Blue
  else
    Result := TAlphaColorRec.Gray;
end;

// Eventos de botões
procedure TfrmCobrancas.btnNovaCobrancaClick(Sender: TObject);
begin
  AbrirModalNovaCobranca;
end;

procedure TfrmCobrancas.btnCobrancaRecorrenteClick(Sender: TObject);
begin
  AbrirModalCobrancaRecorrente;
end;

procedure TfrmCobrancas.btnRelatoriosClick(Sender: TObject);
begin
  TabControl.ActiveTab := TabRelatorios;
  CarregarRelatorioInadimplencia;
end;

procedure TfrmCobrancas.btnFiltrarClick(Sender: TObject);
begin
  CarregarCobrancas;
end;

procedure TfrmCobrancas.btnLimparFiltrosClick(Sender: TObject);
begin
  edtBuscar.Text := '';
  cmbStatus.ItemIndex := 0;
  cmbPeriodo.ItemIndex := 0;
  dtDataInicial.Date := 0;
  dtDataFinal.Date := 0;
  CarregarCobrancas;
end;

procedure TfrmCobrancas.btnCarregarMaisClick(Sender: TObject);
begin
  Inc(FPaginaAtual);
  CarregarCobrancas(False);
end;

procedure TfrmCobrancas.btnCarregarMaisAssinaturasClick(Sender: TObject);
begin
  Inc(FPaginaAtualAssinaturas);
  CarregarAssinaturas(False);
end;

procedure TfrmCobrancas.btnGerarRelatorioClick(Sender: TObject);
begin
  CarregarRelatorioInadimplencia;
end;

procedure TfrmCobrancas.lvCobrancasItemClick(const Sender: TObject; const AItem: TListViewItem);
var
  CobrancaID: string;
begin
  if Assigned(AItem) and not AItem.Data['id'].IsEmpty then
  begin
    CobrancaID := AItem.Data['id'].AsString;
    ExibirDetalhesCobranca(CobrancaID);
  end;
end;

procedure TfrmCobrancas.TabControlChange(Sender: TObject);
begin
  case TabControl.ActiveTab.Index of
    0: CarregarCobrancas;
    1: CarregarAssinaturas;
    2: CarregarRelatorioInadimplencia;
  end;
end;

// Métodos auxiliares
procedure TfrmCobrancas.AbrirModalCobranca(Cobranca: TCobranca);
begin
  // TODO: Implementar modal de detalhes da cobrança
  TUtils.ShowInfoDialog('Detalhes da cobrança: ' + Cobranca.ID);
end;

procedure TfrmCobrancas.AbrirModalNovaCobranca;
begin
  // TODO: Implementar modal de nova cobrança
  TUtils.ShowInfoDialog('Modal de nova cobrança será implementado');
end;

procedure TfrmCobrancas.AbrirModalCobrancaRecorrente;
begin
  // TODO: Implementar modal de cobrança recorrente
  TUtils.ShowInfoDialog('Modal de cobrança recorrente será implementado');
end;

procedure TfrmCobrancas.ExibirDetalhesCobranca(const CobrancaID: string);
var
  I: Integer;
  Cobranca: TCobranca;
  Encontrado: Boolean;
begin
  Encontrado := False;
  for I := 0 to FCobrancas.Count - 1 do
  begin
    if FCobrancas[I].ID = CobrancaID then
    begin
      Cobranca := FCobrancas[I];
      Encontrado := True;
      Break;
    end;
  end;
  
  if Encontrado then
    AbrirModalCobranca(Cobranca)
  else
    TUtils.ShowErrorDialog('Cobrança não encontrada');
end;

end.