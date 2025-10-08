program SistemaFinancas;

uses
  System.StartUpCopy,
  FMX.Forms,
  uPrincipal in 'Forms\uPrincipal.pas' {frmPrincipal},
  uDashboard in 'Forms\uDashboard.pas' {frmDashboard},
  uFinanceiro in 'Forms\uFinanceiro.pas' {frmFinanceiro},
  uCobrancas in 'Forms\uCobrancas.pas' {frmCobrancas},
  uClientes in 'Forms\uClientes.pas' {frmClientes},
  uConfiguracao in 'Forms\uConfiguracao.pas' {frmConfiguracao},
  uAsaasAPI in 'Units\uAsaasAPI.pas',
  uUtils in 'Units\uUtils.pas',
  uDataModule in 'Units\uDataModule.pas' {dmPrincipal: TDataModule};
  (*uImoveis in 'Forms\uImoveis.pas' {frmImoveis},
  uContratos in 'Forms\uContratos.pas' {frmContratos},
  uRelatorios in 'Forms\uRelatorios.pas' {frmRelatorios},*)

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TdmPrincipal, dmPrincipal);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.