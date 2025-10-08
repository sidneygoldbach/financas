unit uDashboard;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Generics.Collections, System.JSON, System.DateUtils,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, FMX.ListView.Types,
  FMX.ListView.Appearances, FMX.ListView.Adapters.Base, FMX.ListView,
  FMX.Grid.Style, FMX.Grid, FMX.ScrollBox, FMX.Memo, FMX.Effects,
  uDataModule, uAsaasAPI, uUtils;

type
  TDashboardMetrics = record
    ReceitaTotal: Currency;
    ReceitaRecebida: Currency;
    ReceitaPendente: Currency;
    ReceitaVencida: Currency;
    TaxaInadimplencia: Double;
    TotalCobrancas: Integer;
    CobrancasRecebidas: Integer;
    CobrancasPendentes: Integer;
    CobrancasVencidas: Integer;
  end;

  TfrmDashboard = class(TForm)
    LayoutMain: TLayout;
    LayoutCards: TLayout;
    LayoutCharts: TLayout;
    LayoutTables: TLayout;
    ScrollBox: TScrollBox;
    
    // Cards de métricas
    CardReceitaTotal: TRectangle;
    lblReceitaTotal: TLabel;
    lblReceitaTotalValor: TLabel;
    lblReceitaTotalVariacao: TLabel;
    
    CardReceitaRecebida: TRectangle;
    lblReceitaRecebida: TLabel;
    lblReceitaRecebidaValor: TLabel;
    lblTaxaRecebimento: TLabel;
    
    CardReceitaPendente: TRectangle;
    lblReceitaPendente: TLabel;
    lblReceitaPendenteValor: TLabel;
    lblCobrancasPendentes: TLabel;
    
    CardInadimplencia: TRectangle;
    lblInadimplencia: TLabel;
    lblInadimplenciaValor: TLabel;
    lblValorVencido: TLabel;
    
    // Área de gráficos
    LayoutGraficos: TLayout;
    RectGraficoReceita: TRectangle;
    lblTituloGraficoReceita: TLabel;
    
    RectGraficoStatus: TRectangle;
    lblTituloGraficoStatus: TLabel;
    
    // Tabelas
    LayoutProximosVencimentos: TLayout;
    RectProximosVencimentos: TRectangle;
    lblTituloVencimentos: TLabel;
    ListViewVencimentos: TListView;
    
    LayoutInadimplentes: TLayout;
    RectInadimplentes: TRectangle;
    lblTituloInadimplentes: TLabel;
    ListViewInadimplentes: TListView;
    
    // Botão de atualização
    btnAtualizar: TButton;
    
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
  private
    FMetrics: TDashboardMetrics;
    FIsLoading: Boolean;
    
    procedure SetupUI;
    procedure LoadDashboardData;
    procedure UpdateMetricsCards;
    procedure LoadProximosVencimentos;
    procedure LoadMaioresInadimplentes;
    procedure ShowLoading(AShow: Boolean);
    procedure SetupCards;
    procedure SetupCharts;
    procedure SetupTables;
    function CalculateMetrics(const APayments: TObjectList<TAsaasPayment>): TDashboardMetrics;
    procedure UpdateCardStyle(ACard: TRectangle; AColor: TAlphaColor);
  public
    procedure RefreshData;
  end;

var
  frmDashboard: TfrmDashboard;

implementation

{$R *.fmx}

procedure TfrmDashboard.FormCreate(Sender: TObject);
begin
  FIsLoading := False;
  SetupUI;
end;

procedure TfrmDashboard.FormShow(Sender: TObject);
begin
  if not FIsLoading then
    LoadDashboardData;
end;

procedure TfrmDashboard.SetupUI;
begin
  SetupCards;
  SetupCharts;
  SetupTables;
  
  // Configurar botão de atualização
  btnAtualizar.Text := 'Atualizar Dados';
  btnAtualizar.StyleLookup := 'buttonstyle';
end;

procedure TfrmDashboard.SetupCards;
begin
  // Card Receita Total
  UpdateCardStyle(CardReceitaTotal, TAlphaColorRec.Green);
  lblReceitaTotal.Text := 'Receita Total';
  lblReceitaTotalValor.Text := 'R$ 0,00';
  lblReceitaTotalVariacao.Text := '+0% vs mês anterior';
  
  // Card Receita Recebida
  UpdateCardStyle(CardReceitaRecebida, TAlphaColorRec.Blue);
  lblReceitaRecebida.Text := 'Receita Recebida';
  lblReceitaRecebidaValor.Text := 'R$ 0,00';
  lblTaxaRecebimento.Text := '0% da receita total';
  
  // Card Receita Pendente
  UpdateCardStyle(CardReceitaPendente, TAlphaColorRec.Orange);
  lblReceitaPendente.Text := 'Receita Pendente';
  lblReceitaPendenteValor.Text := 'R$ 0,00';
  lblCobrancasPendentes.Text := '0 cobranças pendentes';
  
  // Card Inadimplência
  UpdateCardStyle(CardInadimplencia, TAlphaColorRec.Red);
  lblInadimplencia.Text := 'Taxa de Inadimplência';
  lblInadimplenciaValor.Text := '0%';
  lblValorVencido.Text := 'R$ 0,00 em atraso';
end;

procedure TfrmDashboard.UpdateCardStyle(ACard: TRectangle; AColor: TAlphaColor);
begin
  ACard.Fill.Color := TAlphaColorRec.White;
  ACard.Stroke.Color := TAlphaColorRec.Lightgray;
  ACard.XRadius := 8;
  ACard.YRadius := 8;
  
  // Adicionar sombra
  if not Assigned(ACard.FindStyleResource('ShadowEffect')) then
  begin
    // Implementar sombra se necessário
  end;
end;

procedure TfrmDashboard.SetupCharts;
begin
  // Configurar área de gráficos
  RectGraficoReceita.Fill.Color := TAlphaColorRec.White;
  RectGraficoReceita.Stroke.Color := TAlphaColorRec.Lightgray;
  RectGraficoReceita.XRadius := 8;
  RectGraficoReceita.YRadius := 8;
  lblTituloGraficoReceita.Text := 'Receita dos Últimos 6 Meses';
  
  RectGraficoStatus.Fill.Color := TAlphaColorRec.White;
  RectGraficoStatus.Stroke.Color := TAlphaColorRec.Lightgray;
  RectGraficoStatus.XRadius := 8;
  RectGraficoStatus.YRadius := 8;
  lblTituloGraficoStatus.Text := 'Status das Cobranças';
end;

procedure TfrmDashboard.SetupTables;
begin
  // Configurar ListView de Próximos Vencimentos
  RectProximosVencimentos.Fill.Color := TAlphaColorRec.White;
  RectProximosVencimentos.Stroke.Color := TAlphaColorRec.Lightgray;
  RectProximosVencimentos.XRadius := 8;
  RectProximosVencimentos.YRadius := 8;
  lblTituloVencimentos.Text := 'Próximos Vencimentos (7 dias)';
  
  ListViewVencimentos.ItemAppearanceClassName := 'TImageListItemBottomDetailAppearance';
  
  // Configurar ListView de Inadimplentes
  RectInadimplentes.Fill.Color := TAlphaColorRec.White;
  RectInadimplentes.Stroke.Color := TAlphaColorRec.Lightgray;
  RectInadimplentes.XRadius := 8;
  RectInadimplentes.YRadius := 8;
  lblTituloInadimplentes.Text := 'Maiores Inadimplentes';
  
  ListViewInadimplentes.ItemAppearanceClassName := 'TImageListItemBottomDetailAppearance';
end;

procedure TfrmDashboard.LoadDashboardData;
var
  StartDate, EndDate: TDateTime;
  Payments: TObjectList<TAsaasPayment>;
begin
  if not Assigned(dmPrincipal) or not dmPrincipal.IsConfigured then
  begin
    TUtils.ShowErrorDialog('Configuração Necessária: Configure a API do Asaas antes de usar o Dashboard.');
    Exit;
  end;

  ShowLoading(True);
  try
    // Período: mês atual
    StartDate := StartOfTheMonth(Now);
    EndDate := EndOfTheMonth(Now);
    
    // Buscar cobranças do período
    Payments := dmPrincipal.AsaasAPI.ListPayments(
      StartDate, // data inicial
      EndDate,   // data final
      0,         // offset
      1000,      // limit
      '',        // customer id
      ''         // status - todos os status
    );
    
    try
      // Calcular métricas
      FMetrics := CalculateMetrics(Payments);
      
      // Atualizar interface
      UpdateMetricsCards;
      LoadProximosVencimentos;
      LoadMaioresInadimplentes;
      
    finally
      Payments.Free;
    end;
    
  except
    on E: Exception do
    begin
      TUtils.ShowErrorDialog('Erro ao Carregar Dashboard: Não foi possível carregar os dados do dashboard. Erro: ' + E.Message);
    end;
  end;
  
  ShowLoading(False);
end;

function TfrmDashboard.CalculateMetrics(const APayments: TObjectList<TAsaasPayment>): TDashboardMetrics;
var
  Payment: TAsaasPayment;
  I: Integer;
begin
  // Inicializar métricas
  FillChar(Result, SizeOf(Result), 0);
  
  for I := 0 to APayments.Count - 1 do
  begin
    Payment := APayments[I];
    
    Result.ReceitaTotal := Result.ReceitaTotal + Payment.Value;
    Inc(Result.TotalCobrancas);
    
    if (Payment.Status = 'RECEIVED') or (Payment.Status = 'CONFIRMED') then
    begin
      Result.ReceitaRecebida := Result.ReceitaRecebida + Payment.Value;
      Inc(Result.CobrancasRecebidas);
    end
    else if Payment.Status = 'PENDING' then
    begin
      Result.ReceitaPendente := Result.ReceitaPendente + Payment.Value;
      Inc(Result.CobrancasPendentes);
    end
    else if Payment.Status = 'OVERDUE' then
    begin
      Result.ReceitaVencida := Result.ReceitaVencida + Payment.Value;
      Inc(Result.CobrancasVencidas);
    end;
  end;
  
  // Calcular taxa de inadimplência
  if Result.ReceitaTotal > 0 then
    Result.TaxaInadimplencia := (Result.ReceitaVencida / Result.ReceitaTotal) * 100
  else
    Result.TaxaInadimplencia := 0;
end;

procedure TfrmDashboard.UpdateMetricsCards;
var
  TaxaRecebimento: Double;
begin
  // Receita Total
  lblReceitaTotalValor.Text := TUtils.FormatCurrency(FMetrics.ReceitaTotal);
  
  // Receita Recebida
  lblReceitaRecebidaValor.Text := TUtils.FormatCurrency(FMetrics.ReceitaRecebida);
  if FMetrics.ReceitaTotal > 0 then
  begin
    TaxaRecebimento := (FMetrics.ReceitaRecebida / FMetrics.ReceitaTotal) * 100;
    lblTaxaRecebimento.Text := Format('%.1f%% da receita total', [TaxaRecebimento]);
  end
  else
    lblTaxaRecebimento.Text := '0% da receita total';
  
  // Receita Pendente
  lblReceitaPendenteValor.Text := TUtils.FormatCurrency(FMetrics.ReceitaPendente);
  lblCobrancasPendentes.Text := Format('%d cobranças pendentes', [FMetrics.CobrancasPendentes]);
  
  // Inadimplência
  lblInadimplenciaValor.Text := Format('%.1f%%', [FMetrics.TaxaInadimplencia]);
  lblValorVencido.Text := Format('%s em atraso', [TUtils.FormatCurrency(FMetrics.ReceitaVencida)]);
end;

procedure TfrmDashboard.LoadProximosVencimentos;
var
  Payments: TObjectList<TAsaasPayment>;
  Payment: TAsaasPayment;
  Item: TListViewItem;
  I: Integer;
  StartDate, EndDate: TDateTime;
begin
  ListViewVencimentos.Items.Clear;
  
  if not Assigned(dmPrincipal) or not dmPrincipal.IsConfigured then
    Exit;
    
  try
    // Próximos 7 dias
    StartDate := Now;
    EndDate := Now + 7;
    
    Payments := dmPrincipal.AsaasAPI.ListPayments(
      StartDate, // data inicial
      EndDate,   // data final
      0,         // offset
      50,        // limit
      '',        // customer id
      'PENDING'  // status - apenas pendentes
    );
    
    try
      for I := 0 to Payments.Count - 1 do
      begin
        Payment := Payments[I];
        
        Item := ListViewVencimentos.Items.Add;
        Item.Text := Payment.Customer; // ID do cliente
        Item.Detail := Format('Vence em %s - %s', 
          [System.SysUtils.FormatDateTime('dd/mm/yyyy', Payment.DueDate), 
           TUtils.FormatCurrency(Payment.Value)]);
        Item.Data['payment_id'] := Payment.Id;
      end;
    finally
      Payments.Free;
    end;
    
  except
    // Ignorar erros silenciosamente para não interromper o dashboard
  end;
end;

procedure TfrmDashboard.LoadMaioresInadimplentes;
var
  Payments: TObjectList<TAsaasPayment>;
  Payment: TAsaasPayment;
  Item: TListViewItem;
  I: Integer;
begin
  ListViewInadimplentes.Items.Clear;
  
  if not Assigned(dmPrincipal) or not dmPrincipal.IsConfigured then
    Exit;
    
  try
    Payments := dmPrincipal.AsaasAPI.ListPayments(
      0,         // offset
      10,        // limit
      '',        // customer id
      'OVERDUE'  // status
    );
    
    try
      for I := 0 to Payments.Count - 1 do
      begin
        Payment := Payments[I];
        
        Item := ListViewInadimplentes.Items.Add;
        Item.Text := Payment.Customer; // ID do cliente
        Item.Detail := Format('Em atraso: %s - Valor: %s', 
          [System.SysUtils.FormatDateTime('dd/mm/yyyy', Payment.DueDate), 
           TUtils.FormatCurrency(Payment.Value)]);
        Item.Data['payment_id'] := Payment.Id;
      end;
    finally
      Payments.Free;
    end;
    
  except
    // Ignorar erros silenciosamente
  end;
end;

procedure TfrmDashboard.ShowLoading(AShow: Boolean);
begin
  FIsLoading := AShow;
  btnAtualizar.Enabled := not AShow;
  
  if AShow then
    btnAtualizar.Text := 'Carregando...'
  else
    btnAtualizar.Text := 'Atualizar Dados';
end;

procedure TfrmDashboard.RefreshData;
begin
  LoadDashboardData;
end;

procedure TfrmDashboard.btnAtualizarClick(Sender: TObject);
begin
  RefreshData;
end;

end.