unit uPrincipal;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, FMX.TabControl,
  FMX.Effects, FMX.Ani, uDataModule, uDashboard, uFinanceiro, uCobrancas,
  uClientes{, uImoveis, uContratos};

type
  TfrmPrincipal = class(TForm)
    LayoutMain: TLayout;
    LayoutHeader: TLayout;
    RectHeader: TRectangle;
    lblTitle: TLabel;
    btnMenu: TButton;
    LayoutSidebar: TLayout;
    RectSidebar: TRectangle;
    LayoutContent: TLayout;
    TabControl: TTabControl;
    TabDashboard: TTabItem;
    TabFinanceiro: TTabItem;
    TabCobrancas: TTabItem;
    TabClientes: TTabItem;
    TabImoveis: TTabItem;
    TabContratos: TTabItem;
    LayoutMenu: TLayout;
    btnDashboard: TButton;
    btnFinanceiro: TButton;
    btnCobrancas: TButton;
    btnClientes: TButton;
    btnImoveis: TButton;
    btnContratos: TButton;
    btnConfiguracoes: TButton;
    ShadowEffect1: TShadowEffect;
    FloatAnimation1: TFloatAnimation;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnMenuClick(Sender: TObject);
    procedure btnDashboardClick(Sender: TObject);
    procedure btnFinanceiroClick(Sender: TObject);
    procedure btnCobrancasClick(Sender: TObject);
    procedure btnClientesClick(Sender: TObject);
    procedure btnImoveisClick(Sender: TObject);
    procedure btnContratosClick(Sender: TObject);
    procedure btnConfiguracoesClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TabControlChange(Sender: TObject);
  private
    FSidebarVisible: Boolean;
    FfrmDashboard: TfrmDashboard;
    FfrmFinanceiro: TfrmFinanceiro;
    FfrmCobrancas: TfrmCobrancas;
    FfrmClientes: TfrmClientes;
    {FfrmImoveis: TfrmImoveis;
    FfrmContratos: TfrmContratos;}
    
    procedure ToggleSidebar;
    procedure ShowModule(ATabIndex: Integer);
    procedure CreateModuleForms;
    procedure UpdateMenuSelection(AButton: TButton);
    procedure CheckConfiguration;
    procedure ShowConfigurationDialog;
    procedure SetupUI;
    procedure SetupResponsiveLayout;
  public
    { Public declarations }
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  FMX.Platform, uUtils, uConfiguracao;

{$R *.fmx}

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  // Criar DataModule se não existir
  if not Assigned(dmPrincipal) then
    dmPrincipal := TdmPrincipal.Create(Self);
    
  FSidebarVisible := True;
  SetupUI;
  CreateModuleForms;
end;

procedure TfrmPrincipal.FormDestroy(Sender: TObject);
begin
  // Os formulários serão destruídos automaticamente
end;

procedure TfrmPrincipal.FormShow(Sender: TObject);
begin
  CheckConfiguration;
  SetupResponsiveLayout;
  ShowModule(0); // Mostrar Dashboard por padrão
end;

procedure TfrmPrincipal.SetupUI;
begin
  // Configurar cores e estilos
  RectHeader.Fill.Color := TAlphaColorRec.Darkblue;
  RectSidebar.Fill.Color := TAlphaColorRec.Whitesmoke;
  
  lblTitle.Text := 'Sistema Financeiro';
  lblTitle.TextSettings.FontColor := TAlphaColorRec.White;
  lblTitle.TextSettings.Font.Size := 18;
  lblTitle.TextSettings.Font.Style := [TFontStyle.fsBold];
  
  // Configurar botões do menu
  btnDashboard.Text := 'Dashboard';
  btnFinanceiro.Text := 'Financeiro';
  btnCobrancas.Text := 'Cobranças';
  btnClientes.Text := 'Clientes';
  btnImoveis.Text := 'Imóveis';
  btnContratos.Text := 'Contratos';
  btnConfiguracoes.Text := 'Configurações';
  
  // Configurar TabControl
  TabControl.TabPosition := TTabPosition.None;
  
  // Configurar animação da sidebar
  FloatAnimation1.PropertyName := 'Position.X';
  FloatAnimation1.Duration := 0.3;
end;

procedure TfrmPrincipal.SetupResponsiveLayout;
var
  ScreenService: IFMXScreenService;
  ScreenSize: TPointF;
begin
  if TPlatformServices.Current.SupportsPlatformService(IFMXScreenService, ScreenService) then
  begin
    ScreenSize := ScreenService.GetScreenSize;
    
    // Em dispositivos móveis, esconder sidebar por padrão
    {$IF DEFINED(ANDROID) OR DEFINED(IOS)}
    if ScreenSize.X < 768 then
    begin
      FSidebarVisible := False;
      LayoutSidebar.Position.X := -LayoutSidebar.Width;
    end;
    {$ENDIF}
  end;
end;

procedure TfrmPrincipal.CreateModuleForms;
begin
  // Criar formulários dos módulos
  FfrmDashboard := TfrmDashboard.Create(Self);
  FfrmDashboard.Parent := TabDashboard;
  FfrmDashboard.Align := TAlignLayout.Client;
  
  FfrmFinanceiro := TfrmFinanceiro.Create(Self);
  FfrmFinanceiro.Parent := TabFinanceiro;
  FfrmFinanceiro.Align := TAlignLayout.Client;
  
  FfrmCobrancas := TfrmCobrancas.Create(Self);
  FfrmCobrancas.Parent := TabCobrancas;
  FfrmCobrancas.Align := TAlignLayout.Client;
  
  FfrmClientes := TfrmClientes.Create(Self);
  FfrmClientes.Parent := TabClientes;
  FfrmClientes.Align := TAlignLayout.Client;
  
  FfrmImoveis := TfrmImoveis.Create(Self);
  FfrmImoveis.Parent := TabImoveis;
  FfrmImoveis.Align := TAlignLayout.Client;
  
  FfrmContratos := TfrmContratos.Create(Self);
  FfrmContratos.Parent := TabContratos;
  FfrmContratos.Align := TAlignLayout.Client;
end;

procedure TfrmPrincipal.CheckConfiguration;
begin
  if not dmPrincipal.IsConfigured then
  begin
    TUtils.ShowInfoDialog('É necessário configurar a API do Asaas antes de usar o sistema.');
    ShowConfigurationDialog;
  end;
end;

procedure TfrmPrincipal.ShowConfigurationDialog;
var
  frmConfig: TfrmConfiguracao;
begin
  frmConfig := TfrmConfiguracao.Create(Self);
  try
    frmConfig.ShowModal;
  finally
    frmConfig.Free;
  end;
end;

procedure TfrmPrincipal.btnMenuClick(Sender: TObject);
begin
  ToggleSidebar;
end;

procedure TfrmPrincipal.ToggleSidebar;
begin
  FSidebarVisible := not FSidebarVisible;
  
  FloatAnimation1.StopValue := IfThen(FSidebarVisible, 0, -LayoutSidebar.Width);
  FloatAnimation1.Start;
end;

procedure TfrmPrincipal.btnDashboardClick(Sender: TObject);
begin
  ShowModule(0);
  UpdateMenuSelection(btnDashboard);
end;

procedure TfrmPrincipal.btnFinanceiroClick(Sender: TObject);
begin
  ShowModule(1);
  UpdateMenuSelection(btnFinanceiro);
end;

procedure TfrmPrincipal.btnCobrancasClick(Sender: TObject);
begin
  ShowModule(2);
  UpdateMenuSelection(btnCobrancas);
end;

procedure TfrmPrincipal.btnClientesClick(Sender: TObject);
begin
  ShowModule(3);
  UpdateMenuSelection(btnClientes);
end;

procedure TfrmPrincipal.btnImoveisClick(Sender: TObject);
begin
  ShowModule(4);
  UpdateMenuSelection(btnImoveis);
end;

procedure TfrmPrincipal.btnContratosClick(Sender: TObject);
begin
  ShowModule(5);
  UpdateMenuSelection(btnContratos);
end;

procedure TfrmPrincipal.btnConfiguracoesClick(Sender: TObject);
begin
  ShowConfigurationDialog;
end;

procedure TfrmPrincipal.ShowModule(ATabIndex: Integer);
begin
  TabControl.TabIndex := ATabIndex;
  
  // Atualizar título
  case ATabIndex of
    0: lblTitle.Text := 'Dashboard';
    1: lblTitle.Text := 'Financeiro';
    2: lblTitle.Text := 'Cobranças';
    3: lblTitle.Text := 'Clientes';
    4: lblTitle.Text := 'Imóveis';
    5: lblTitle.Text := 'Contratos';
  end;
  
  // Em dispositivos móveis, esconder sidebar após seleção
  {$IF DEFINED(ANDROID) OR DEFINED(IOS)}
  if FSidebarVisible then
    ToggleSidebar;
  {$ENDIF}
end;

procedure TfrmPrincipal.UpdateMenuSelection(AButton: TButton);
var
  I: Integer;
begin
  // Resetar todos os botões
  for I := 0 to LayoutMenu.ChildrenCount - 1 do
  begin
    if LayoutMenu.Children[I] is TButton then
      TButton(LayoutMenu.Children[I]).StyleLookup := '';
  end;
  
  // Destacar botão selecionado
  AButton.StyleLookup := 'buttonstyle';
end;

procedure TfrmPrincipal.TabControlChange(Sender: TObject);
begin
  // Atualizar seleção do menu quando tab muda programaticamente
  case TabControl.TabIndex of
    0: UpdateMenuSelection(btnDashboard);
    1: UpdateMenuSelection(btnFinanceiro);
    2: UpdateMenuSelection(btnCobrancas);
    3: UpdateMenuSelection(btnClientes);
    4: UpdateMenuSelection(btnImoveis);
    5: UpdateMenuSelection(btnContratos);
  end;
end;

end.