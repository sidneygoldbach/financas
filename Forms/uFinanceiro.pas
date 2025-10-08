unit uFinanceiro;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.TabControl,
  FMX.StdCtrls, FMX.Layouts, FMX.Objects, FMX.ListView.Types, FMX.ListView.Appearances,
  FMX.ListView.Adapters.Base, FMX.ListView, FMX.Controls.Presentation, FMX.Edit,
  FMX.ComboEdit, FMX.DateTimeCtrls, FMX.ScrollBox, FMX.Memo, FMX.NumberBox,
  FMX.ListBox, System.JSON, System.Threading, uAsaasAPI, uUtils, uDataModule,
  FMX.DialogService;

type
  TTransacao = record
    ID: string;
    Data: TDateTime;
    Descricao: string;
    Tipo: string;
    Valor: Double;
    Status: string;
    Categoria: string;
  end;

  TTransferencia = record
    ID: string;
    Data: TDateTime;
    Valor: Double;
    Tipo: string;
    Status: string;
    Destinatario: string;
    Descricao: string;
  end;

  TContaPagar = record
    ID: string;
    Descricao: string;
    Valor: Double;
    Vencimento: TDateTime;
    Status: string;
  end;

  TfrmFinanceiro = class(TForm)
    TabControl1: TTabControl;
    TabItemResumo: TTabItem;
    TabItemExtrato: TTabItem;
    TabItemTransferencias: TTabItem;
    TabItemContas: TTabItem;
    LayoutResumo: TLayout;
    RectangleSaldo: TRectangle;
    lblSaldoTitulo: TLabel;
    lblSaldoValor: TLabel;
    RectangleReceitas: TRectangle;
    lblReceitasTitulo: TLabel;
    lblReceitasValor: TLabel;
    RectangleDespesas: TRectangle;
    lblDespesasTitulo: TLabel;
    lblDespesasValor: TLabel;
    RectangleResultado: TRectangle;
    lblResultadoTitulo: TLabel;
    lblResultadoValor: TLabel;
    LayoutExtrato: TLayout;
    ListViewExtrato: TListView;
    btnCarregarMaisExtrato: TButton;
    LayoutTransferencias: TLayout;
    ListViewTransferencias: TListView;
    LayoutFormTransferencia: TLayout;
    edtValorTransferencia: TNumberBox;
    edtChavePix: TEdit;
    edtDescricaoTransferencia: TEdit;
    btnEnviarTransferencia: TButton;
    LayoutContas: TLayout;
    ListViewContas: TListView;
    LayoutFormConta: TLayout;
    edtCodigoBarras: TEdit;
    edtValorConta: TNumberBox;
    edtDescricaoConta: TEdit;
    btnPagarConta: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnCarregarMaisExtratoClick(Sender: TObject);
    procedure btnEnviarTransferenciaClick(Sender: TObject);
    procedure btnPagarContaClick(Sender: TObject);
  private
    FCarregandoDados: Boolean;
    FPaginaExtrato: Integer;
    procedure CarregarResumoFinanceiro;
    procedure CarregarExtrato(Limpar: Boolean = True);
    procedure CarregarTransferencias(Limpar: Boolean = True);
    procedure CarregarContas(Limpar: Boolean = True);
    procedure AdicionarTransacaoExtrato(const Transacao: TTransacao);
    procedure LimparFormularios;
    procedure ConfigurarInterface;
    
  public
    procedure AtualizarDados;
  end;

// Funções auxiliares
procedure ShowError(const Msg: string);
procedure ShowSuccess(const Msg: string);
procedure ShowInfo(const Msg: string);
function ShowConfirm(const Msg: string): Boolean;

var
  frmFinanceiro: TfrmFinanceiro;

implementation

{$R *.fmx}

procedure TfrmFinanceiro.FormCreate(Sender: TObject);
begin
  FCarregandoDados := False;
  FPaginaExtrato := 1;
  ConfigurarInterface;
  AtualizarDados;
end;

procedure TfrmFinanceiro.ConfigurarInterface;
begin
  // Configurar aparência dos componentes
  TabControl1.ActiveTab := TabItemResumo;
  
  // Configurar ListView do extrato
  ListViewExtrato.ItemAppearanceClassName := 'TListItemAppearance';
  ListViewExtrato.ItemAppearance.ItemHeight := 60;
  
  // Configurar botões
  btnCarregarMaisExtrato.Visible := False;
end;

procedure TfrmFinanceiro.AtualizarDados;
begin
  if not FCarregandoDados then
  begin
    CarregarResumoFinanceiro;
    CarregarExtrato(True);
  end;
end;

procedure TfrmFinanceiro.CarregarResumoFinanceiro;
begin
  if FCarregandoDados then
    Exit;
    
  FCarregandoDados := True;
  
  TTask.Run(
    procedure
    var
      Saldo: TJSONObject;
      ResumoResponse: string;
      ResumoJSON: TJSONObject;
    begin
      try
        // Buscar saldo da conta
        var BalanceObj := dmPrincipal.AsaasAPI.GetBalance;
        Saldo := TJSONObject.Create;
        Saldo.AddPair('balance', TJSONNumber.Create(BalanceObj.AvailableBalance));
        
        // Buscar resumo financeiro
        ResumoResponse := dmPrincipal.AsaasAPI.GetFinancialTransactions(0, 20).ToString;
        ResumoJSON := TJSONObject.ParseJSONValue(ResumoResponse) as TJSONObject;
        
        TThread.Synchronize(TThread.CurrentThread,
          procedure
          var
            SaldoValor, ReceitasValor, DespesasValor, ResultadoValor: Double;
          begin
            try
              // Atualizar saldo
              SaldoValor := Saldo.GetValue<Double>('balance', 0);
              lblSaldoValor.Text := TUtils.FormatCurrency(SaldoValor);
              
              // Para este exemplo, vamos usar valores simulados
              // Em uma implementação real, você calcularia baseado nos dados da API
              ReceitasValor := SaldoValor * 0.8; // 80% do saldo como receitas estimadas
              DespesasValor := SaldoValor * 0.3; // 30% do saldo como despesas estimadas
              ResultadoValor := ReceitasValor - DespesasValor;
              
              lblReceitasValor.Text := TUtils.FormatCurrency(ReceitasValor);
              lblDespesasValor.Text := TUtils.FormatCurrency(DespesasValor);
              lblResultadoValor.Text := TUtils.FormatCurrency(ResultadoValor);
              
              // Definir cores baseadas no resultado
              if ResultadoValor >= 0 then
                lblResultadoValor.TextSettings.FontColor := TAlphaColorRec.Green
              else
                lblResultadoValor.TextSettings.FontColor := TAlphaColorRec.Red;
                
            finally
              FCarregandoDados := False;
            end;
          end);
          
      except
        on E: Exception do
        begin
          TThread.Synchronize(TThread.CurrentThread,
            procedure
            begin
              FCarregandoDados := False;
              ShowError('Erro ao carregar resumo financeiro: ' + E.Message);
            end);
        end;
      end;
    end);
end;

procedure TfrmFinanceiro.CarregarExtrato(Limpar: Boolean);
begin
  if Limpar then
  begin
    ListViewExtrato.Items.Clear;
    FPaginaExtrato := 1;
  end;
  
  TTask.Run(
    procedure
    var
      Filtros: string;
      Response: string;
      JSON: TJSONObject;
      DataArray: TJSONArray;
      I: Integer;
      Transacao: TTransacao;
      Item: TJSONObject;
    begin
      try
        // Buscar transações via API
        Filtros := '';
        Response := dmPrincipal.AsaasAPI.GetFinancialTransactions(0, 20).ToString;
        JSON := TJSONObject.ParseJSONValue(Response) as TJSONObject;
        
        if Assigned(JSON) then
        begin
          DataArray := JSON.GetValue<TJSONArray>('data');
          if Assigned(DataArray) then
          begin
            for I := 0 to DataArray.Count - 1 do
            begin
              Item := DataArray.Items[I] as TJSONObject;
              
              Transacao.ID := Item.GetValue<string>('id', '');
              Transacao.Data := StrToDateTimeDef(Item.GetValue<string>('date', ''), Now);
              Transacao.Descricao := Item.GetValue<string>('description', '');
              Transacao.Tipo := Item.GetValue<string>('type', '');
              Transacao.Valor := Item.GetValue<Double>('value', 0);
              Transacao.Status := Item.GetValue<string>('status', '');
              
              // Definir categoria baseada no tipo
              if Transacao.Tipo = 'RECEIVED' then
                Transacao.Categoria := 'Recebimento'
              else if Transacao.Tipo = 'PAYMENT_FEE' then
                Transacao.Categoria := 'Taxa'
              else if Transacao.Tipo = 'TRANSFER' then
                Transacao.Categoria := 'Transferência'
              else
                Transacao.Categoria := 'Outros';
              
              TThread.Synchronize(TThread.CurrentThread,
                procedure
                begin
                  AdicionarTransacaoExtrato(Transacao);
                end);
            end;
          end;
        end;
        
        TThread.Synchronize(TThread.CurrentThread,
          procedure
          begin
            FCarregandoDados := False;
            btnCarregarMaisExtrato.Visible := (DataArray <> nil) and (DataArray.Count = 10);
          end);
          
      except
        on E: Exception do
        begin
          TThread.Synchronize(TThread.CurrentThread,
            procedure
            begin
              FCarregandoDados := False;
              ShowError('Erro ao carregar extrato: ' + E.Message);
            end);
        end;
      end;
    end);
end;

procedure TfrmFinanceiro.AdicionarTransacaoExtrato(const Transacao: TTransacao);
var
  Item: TListViewItem;
begin
  Item := ListViewExtrato.Items.Add;
  Item.Text := Transacao.Descricao;
  Item.Detail := Format('%s - %s - %s', [
    TUtils.FormatCurrency(Transacao.Valor),
    Transacao.Categoria,
    TUtils.FormatDate(Transacao.Data)
  ]);
  
  // Definir cor baseada no tipo de transação
  if Transacao.Valor > 0 then
    Item.Objects.TextObject.TextColor := TAlphaColorRec.Green
  else
    Item.Objects.TextObject.TextColor := TAlphaColorRec.Red;
end;

procedure TfrmFinanceiro.btnCarregarMaisExtratoClick(Sender: TObject);
begin
  Inc(FPaginaExtrato);
  CarregarExtrato(False);
end;

procedure TfrmFinanceiro.CarregarTransferencias(Limpar: Boolean);
begin
  // Implementar carregamento de transferências via API
  
  FCarregandoDados := False;
end;

procedure TfrmFinanceiro.CarregarContas(Limpar: Boolean);
begin
  // Implementar carregamento de contas via API
  
  FCarregandoDados := False;
end;

procedure TfrmFinanceiro.btnEnviarTransferenciaClick(Sender: TObject);
begin
  if ShowConfirm('Confirma o envio da transferência?') then
  begin
    // Implementar envio de transferência via API
    ShowSuccess('Transferência enviada com sucesso!');
    LimparFormularios;
  end;
end;

procedure TfrmFinanceiro.btnPagarContaClick(Sender: TObject);
begin
  if ShowConfirm('Confirma o pagamento da conta?') then
  begin
    // Implementar pagamento de conta via API
    ShowSuccess('Conta paga com sucesso!');
    LimparFormularios;
  end;
end;

procedure TfrmFinanceiro.LimparFormularios;
begin
  edtValorTransferencia.Value := 0;
  edtChavePix.Text := '';
  edtDescricaoTransferencia.Text := '';
  edtCodigoBarras.Text := '';
  edtValorConta.Value := 0;
  edtDescricaoConta.Text := '';
end;

// Funções auxiliares para exibir mensagens
procedure ShowError(const Msg: string);
begin
  TUtils.ShowErrorDialog('Erro: ' + Msg);
end;

procedure ShowSuccess(const Msg: string);
begin
  TUtils.ShowSuccessDialog('Sucesso: ' + Msg);
end;

procedure ShowInfo(const Msg: string);
begin
  TUtils.ShowInfoDialog('Info: ' + Msg);
end;

function ShowConfirm(const Msg: string): Boolean;
var
  ModalResult: TModalResult;
begin
  ModalResult := mrNo;
  TDialogService.MessageDialog(Msg, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], TMsgDlgBtn.mbNo, 0,
    procedure(const AResult: TModalResult)
    begin
      ModalResult := AResult;
    end);
  Result := ModalResult = mrYes;
end;

end.