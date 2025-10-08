unit uDataModule;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.IniFiles,
  System.Generics.Collections, uAsaasAPI;

type
  TdmPrincipal = class(TDataModule)
  private
    FAsaasAPI: TAsaasAPI;
    FConfigFile: string;
    FApiKey: string;
    FEnvironment: TAsaasEnvironment;
    FCompanyName: string;
    FCompanyEmail: string;
    FCompanyPhone: string;
    
    procedure LoadConfiguration;
    procedure SaveConfiguration;
    function GetConfigFilePath: string;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    property AsaasAPI: TAsaasAPI read FAsaasAPI;
    property ApiKey: string read FApiKey write FApiKey;
    property Environment: TAsaasEnvironment read FEnvironment write FEnvironment;
    property CompanyName: string read FCompanyName write FCompanyName;
    property CompanyEmail: string read FCompanyEmail write FCompanyEmail;
    property CompanyPhone: string read FCompanyPhone write FCompanyPhone;
    
    // Métodos de configuração
    procedure SetApiConfiguration(const AApiKey: string; AEnvironment: TAsaasEnvironment);
    procedure SetCompanyInfo(const AName, AEmail, APhone: string);
    function IsConfigured: Boolean;
    
    // Cache de dados
    procedure ClearCache;
    function GetCachedCustomers: TObjectList<TAsaasCustomer>;
    procedure SetCachedCustomers(const ACustomers: TObjectList<TAsaasCustomer>);
    
    // Utilitários
    function TestApiConnection: Boolean;
    function GetAppVersion: string;
    function GetAppDataPath: string;
  end;

var
  dmPrincipal: TdmPrincipal;

implementation

uses
  System.IOUtils, uUtils;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TdmPrincipal }

constructor TdmPrincipal.Create(AOwner: TComponent);
begin
  inherited;
  FAsaasAPI := TAsaasAPI.Create;
  FConfigFile := GetConfigFilePath;
  LoadConfiguration;
end;

destructor TdmPrincipal.Destroy;
begin
  SaveConfiguration;
  FAsaasAPI.Free;
  inherited;
end;

function TdmPrincipal.GetConfigFilePath: string;
begin
  Result := TPath.Combine(GetAppDataPath, 'config.ini');
end;

function TdmPrincipal.GetAppDataPath: string;
begin
  {$IFDEF ANDROID}
  Result := TPath.GetDocumentsPath;
  {$ELSEIF IOS}
  Result := TPath.GetDocumentsPath;
  {$ELSEIF MACOS}
  Result := TPath.Combine(TPath.GetHomePath, 'Library/Application Support/SistemaFinancas');
  {$ELSEIF MSWINDOWS}
  Result := TPath.Combine(TPath.GetHomePath, 'AppData\Local\SistemaFinancas');
  {$ELSE}
  Result := TPath.GetDocumentsPath;
  {$ENDIF}
  
  // Criar diretório se não existir
  if not TDirectory.Exists(Result) then
    TDirectory.CreateDirectory(Result);
end;

procedure TdmPrincipal.LoadConfiguration;
var
  IniFile: TIniFile;
  EnvironmentStr: string;
begin
  if not FileExists(FConfigFile) then
    Exit;
    
  IniFile := TIniFile.Create(FConfigFile);
  try
    // Configurações da API
    FApiKey := IniFile.ReadString('API', 'ApiKey', '');
    EnvironmentStr := IniFile.ReadString('API', 'Environment', 'Sandbox');
    if SameText(EnvironmentStr, 'Production') then
      FEnvironment := aeProduction
    else
      FEnvironment := aeSandbox;
    
    // Informações da empresa
    FCompanyName := IniFile.ReadString('Company', 'Name', 'Minha Empresa');
    FCompanyEmail := IniFile.ReadString('Company', 'Email', '');
    FCompanyPhone := IniFile.ReadString('Company', 'Phone', '');
    
    // Aplicar configurações na API
    if FApiKey <> '' then
    begin
      FAsaasAPI.ApiKey := FApiKey;
      FAsaasAPI.Environment := FEnvironment;
    end;
  finally
    IniFile.Free;
  end;
end;

procedure TdmPrincipal.SaveConfiguration;
var
  IniFile: TIniFile;
  EnvironmentStr: string;
begin
  // Criar diretório se não existir
  ForceDirectories(ExtractFilePath(FConfigFile));
  
  IniFile := TIniFile.Create(FConfigFile);
  try
    // Configurações da API
    IniFile.WriteString('API', 'ApiKey', FApiKey);
    if FEnvironment = aeProduction then
      EnvironmentStr := 'Production'
    else
      EnvironmentStr := 'Sandbox';
    IniFile.WriteString('API', 'Environment', EnvironmentStr);
    
    // Informações da empresa
    IniFile.WriteString('Company', 'Name', FCompanyName);
    IniFile.WriteString('Company', 'Email', FCompanyEmail);
    IniFile.WriteString('Company', 'Phone', FCompanyPhone);
  finally
    IniFile.Free;
  end;
end;

procedure TdmPrincipal.SetApiConfiguration(const AApiKey: string; 
  AEnvironment: TAsaasEnvironment);
begin
  FApiKey := AApiKey;
  FEnvironment := AEnvironment;
  
  FAsaasAPI.ApiKey := FApiKey;
  FAsaasAPI.Environment := FEnvironment;
  
  SaveConfiguration;
end;

procedure TdmPrincipal.SetCompanyInfo(const AName, AEmail, APhone: string);
begin
  FCompanyName := AName;
  FCompanyEmail := AEmail;
  FCompanyPhone := APhone;
  SaveConfiguration;
end;

function TdmPrincipal.IsConfigured: Boolean;
begin
  Result := (FApiKey <> '') and (FCompanyName <> '');
end;

procedure TdmPrincipal.ClearCache;
var
  CacheDir: string;
begin
  CacheDir := TPath.Combine(GetAppDataPath, 'Cache');
  if TDirectory.Exists(CacheDir) then
  begin
    try
      TDirectory.Delete(CacheDir, True);
      TDirectory.CreateDirectory(CacheDir);
    except
      // Ignorar erros de limpeza de cache
    end;
  end;
end;

function TdmPrincipal.GetCachedCustomers: TObjectList<TAsaasCustomer>;
var
  CacheFile: string;
  JsonStr: string;
  JsonArray: TJSONArray;
  JsonObj: TJSONObject;
  Customer: TAsaasCustomer;
  I: Integer;
begin
  Result := TObjectList<TAsaasCustomer>.Create;
  CacheFile := TPath.Combine(GetAppDataPath, 'Cache\customers.json');
  
  if not FileExists(CacheFile) then
    Exit;
    
  try
    JsonStr := TUtils.LoadFromFile(CacheFile);
    if JsonStr = '' then
      Exit;
      
    JsonArray := TJSONObject.ParseJSONValue(JsonStr) as TJSONArray;
    if Assigned(JsonArray) then
    try
      for I := 0 to JsonArray.Count - 1 do
      begin
        JsonObj := JsonArray.Items[I] as TJSONObject;
        Customer := TAsaasCustomer.Create;
        Customer.FromJSON(JsonObj);
        Result.Add(Customer);
      end;
    finally
      JsonArray.Free;
    end;
  except
    // Em caso de erro, retornar lista vazia
  end;
end;

procedure TdmPrincipal.SetCachedCustomers(const ACustomers: TObjectList<TAsaasCustomer>);
var
  CacheFile: string;
  JsonArray: TJSONArray;
  I: Integer;
begin
  CacheFile := TPath.Combine(GetAppDataPath, 'Cache\customers.json');
  ForceDirectories(ExtractFilePath(CacheFile));
  
  JsonArray := TJSONArray.Create;
  try
    for I := 0 to ACustomers.Count - 1 do
      JsonArray.AddElement(ACustomers[I].ToJSON);
    
    TUtils.SaveToFile(JsonArray.ToJSON, CacheFile);
  finally
    JsonArray.Free;
  end;
end;

function TdmPrincipal.TestApiConnection: Boolean;
begin
  Result := False;
  if not IsConfigured then
    Exit;
    
  try
    // Tentar obter o saldo para testar a conexão
    FAsaasAPI.GetBalance.Free;
    Result := True;
  except
    Result := False;
  end;
end;

function TdmPrincipal.GetAppVersion: string;
begin
  Result := '1.0.0';
end;

end.