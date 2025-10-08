unit uAsaasAPI;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Net.HttpClient,
  System.Net.HttpClientComponent, System.Net.URLClient, System.Generics.Collections;

type
  TAsaasEnvironment = (aeProduction, aeSandbox);

  TAsaasCustomer = class
  private
    FId: string;
    FName: string;
    FEmail: string;
    FPhone: string;
    FMobilePhone: string;
    FCpfCnpj: string;
    FPostalCode: string;
    FAddress: string;
    FAddressNumber: string;
    FComplement: string;
    FProvince: string;
    FCity: string;
    FState: string;
  public
    property Id: string read FId write FId;
    property Name: string read FName write FName;
    property Email: string read FEmail write FEmail;
    property Phone: string read FPhone write FPhone;
    property MobilePhone: string read FMobilePhone write FMobilePhone;
    property CpfCnpj: string read FCpfCnpj write FCpfCnpj;
    property PostalCode: string read FPostalCode write FPostalCode;
    property Address: string read FAddress write FAddress;
    property AddressNumber: string read FAddressNumber write FAddressNumber;
    property Complement: string read FComplement write FComplement;
    property Province: string read FProvince write FProvince;
    property City: string read FCity write FCity;
    property State: string read FState write FState;
    
    function ToJSON: TJSONObject;
    procedure FromJSON(const AJSONObject: TJSONObject);
  end;

  TAsaasPayment = class
  private
    FId: string;
    FCustomer: string;
    FBillingType: string;
    FValue: Currency;
    FNetValue: Currency;
    FOriginalValue: Currency;
    FInterestValue: Currency;
    FDueDate: TDateTime;
    FDateCreated: TDateTime;
    FDescription: string;
    FStatus: string;
    FInvoiceUrl: string;
    FBankSlipUrl: string;
    FTransactionReceiptUrl: string;
    FPixQrCode: string;
    FCustomerName: string;
    FFineValue: Currency;
    FDiscountValue: Currency;
  public
    property Id: string read FId write FId;
    property Customer: string read FCustomer write FCustomer;
    property CustomerName: string read FCustomerName write FCustomerName;
    property BillingType: string read FBillingType write FBillingType;
    property Value: Currency read FValue write FValue;
    property NetValue: Currency read FNetValue write FNetValue;
    property OriginalValue: Currency read FOriginalValue write FOriginalValue;
    property InterestValue: Currency read FInterestValue write FInterestValue;
    property FineValue: Currency read FFineValue write FFineValue;
    property DiscountValue: Currency read FDiscountValue write FDiscountValue;
    property DueDate: TDateTime read FDueDate write FDueDate;
    property DateCreated: TDateTime read FDateCreated write FDateCreated;
    property Description: string read FDescription write FDescription;
    property Status: string read FStatus write FStatus;
    property InvoiceUrl: string read FInvoiceUrl write FInvoiceUrl;
    property BankSlipUrl: string read FBankSlipUrl write FBankSlipUrl;
    property TransactionReceiptUrl: string read FTransactionReceiptUrl write FTransactionReceiptUrl;
    property PixQrCode: string read FPixQrCode write FPixQrCode;
    
    function ToJSON: TJSONObject;
    procedure FromJSON(const AJSONObject: TJSONObject);
  end;

  TAsaasBalance = class
  private
    FTotalBalance: Currency;
    FAvailableBalance: Currency;
    FPendingBalance: Currency;
  public
    property TotalBalance: Currency read FTotalBalance write FTotalBalance;
    property AvailableBalance: Currency read FAvailableBalance write FAvailableBalance;
    property PendingBalance: Currency read FPendingBalance write FPendingBalance;
    
    procedure FromJSON(const AJSONObject: TJSONObject);
  end;

  TAsaasAPI = class
  private
    FHttpClient: TNetHTTPClient;
    FApiKey: string;
    FBaseURL: string;
    FEnvironment: TAsaasEnvironment;
    
    function GetAuthHeader: string;
    function ExecuteRequest(const AMethod, AEndpoint: string; 
      const ABody: TJSONObject = nil): TJSONObject;
    procedure SetEnvironment(const Value: TAsaasEnvironment);
  public
    constructor Create;
    destructor Destroy; override;
    
    property ApiKey: string read FApiKey write FApiKey;
    property Environment: TAsaasEnvironment read FEnvironment write SetEnvironment;
    
    // Clientes
    function CreateCustomer(const ACustomer: TAsaasCustomer): TAsaasCustomer;
    function GetCustomer(const ACustomerId: string): TAsaasCustomer;
    function UpdateCustomer(const ACustomerId: string; const ACustomer: TAsaasCustomer): TAsaasCustomer;
    function ListCustomers(const AOffset: Integer = 0; const ALimit: Integer = 20): TObjectList<TAsaasCustomer>;
    
    // Cobranças
    function CreatePayment(const APayment: TAsaasPayment): TAsaasPayment;
    function GetPayment(const APaymentId: string): TAsaasPayment;
    function ListPayments(const AOffset: Integer = 0; const ALimit: Integer = 20; 
      const ACustomerId: string = ''; const AStatus: string = ''): TObjectList<TAsaasPayment>; overload;
    function ListPayments(const AStartDate, AEndDate: TDateTime; const AOffset: Integer = 0; 
      const ALimit: Integer = 20; const ACustomerId: string = ''; const AStatus: string = ''): TObjectList<TAsaasPayment>; overload;
    
    // Financeiro
    function GetBalance: TAsaasBalance;
    function GetFinancialTransactions(const AOffset: Integer = 0; 
      const ALimit: Integer = 20): TJSONObject;
    
    // Transferências
    function CreateTransfer(const AValue: Currency; const ABankAccount: TJSONObject): TJSONObject;
    function ListTransfers(const AOffset: Integer = 0; const ALimit: Integer = 20): TJSONObject;
    
    // Pagamento de Contas
    function PayBill(const AIdentificationField: string; const AValue: Currency): TJSONObject;
    function SimulateBill(const AIdentificationField: string): TJSONObject;
    
    // Utilitários
    class function FormatCurrency(const AValue: Currency): string;
    class function ParseCurrency(const AValue: string): Currency;
    class function FormatDate(const ADate: TDateTime): string;
    class function ParseDate(const ADateStr: string): TDateTime;
    class function ValidateCPF(const ACPF: string): Boolean;
    class function ValidateCNPJ(const ACNPJ: string): Boolean;
  end;

implementation

uses
  System.DateUtils, System.StrUtils, System.RegularExpressions;

{ TAsaasCustomer }

function TAsaasCustomer.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('name', FName);
  Result.AddPair('email', FEmail);
  if FPhone <> '' then
    Result.AddPair('phone', FPhone);
  if FMobilePhone <> '' then
    Result.AddPair('mobilePhone', FMobilePhone);
  Result.AddPair('cpfCnpj', FCpfCnpj);
  if FPostalCode <> '' then
    Result.AddPair('postalCode', FPostalCode);
  if FAddress <> '' then
    Result.AddPair('address', FAddress);
  if FAddressNumber <> '' then
    Result.AddPair('addressNumber', FAddressNumber);
  if FComplement <> '' then
    Result.AddPair('complement', FComplement);
  if FProvince <> '' then
    Result.AddPair('province', FProvince);
  if FCity <> '' then
    Result.AddPair('city', FCity);
  if FState <> '' then
    Result.AddPair('state', FState);
end;

procedure TAsaasCustomer.FromJSON(const AJSONObject: TJSONObject);
begin
  FId := AJSONObject.GetValue<string>('id', '');
  FName := AJSONObject.GetValue<string>('name', '');
  FEmail := AJSONObject.GetValue<string>('email', '');
  FPhone := AJSONObject.GetValue<string>('phone', '');
  FMobilePhone := AJSONObject.GetValue<string>('mobilePhone', '');
  FCpfCnpj := AJSONObject.GetValue<string>('cpfCnpj', '');
  FPostalCode := AJSONObject.GetValue<string>('postalCode', '');
  FAddress := AJSONObject.GetValue<string>('address', '');
  FAddressNumber := AJSONObject.GetValue<string>('addressNumber', '');
  FComplement := AJSONObject.GetValue<string>('complement', '');
  FProvince := AJSONObject.GetValue<string>('province', '');
  FCity := AJSONObject.GetValue<string>('city', '');
  FState := AJSONObject.GetValue<string>('state', '');
end;

{ TAsaasPayment }

function TAsaasPayment.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('customer', FCustomer);
  Result.AddPair('billingType', FBillingType);
  Result.AddPair('value', TJSONNumber.Create(FValue));
  Result.AddPair('dueDate', TAsaasAPI.FormatDate(FDueDate));
  if FDescription <> '' then
    Result.AddPair('description', FDescription);
  // Outras propriedades são somente leitura da API
end;

procedure TAsaasPayment.FromJSON(const AJSONObject: TJSONObject);
begin
  FId := AJSONObject.GetValue<string>('id', '');
  FCustomer := AJSONObject.GetValue<string>('customer', '');
  FCustomerName := ''; // Será preenchido separadamente se necessário
  FBillingType := AJSONObject.GetValue<string>('billingType', '');
  FValue := AJSONObject.GetValue<Double>('value', 0);
  FNetValue := AJSONObject.GetValue<Double>('netValue', 0);
  FOriginalValue := AJSONObject.GetValue<Double>('originalValue', 0);
  FInterestValue := AJSONObject.GetValue<Double>('interestValue', 0);
  FFineValue := 0; // Calculado a partir do objeto 'fine' se necessário
  FDiscountValue := 0; // Calculado a partir do objeto 'discount' se necessário
  FDueDate := TAsaasAPI.ParseDate(AJSONObject.GetValue<string>('dueDate', ''));
  FDateCreated := TAsaasAPI.ParseDate(AJSONObject.GetValue<string>('dateCreated', ''));
  FDescription := AJSONObject.GetValue<string>('description', '');
  FStatus := AJSONObject.GetValue<string>('status', '');
  FInvoiceUrl := AJSONObject.GetValue<string>('invoiceUrl', '');
  FBankSlipUrl := AJSONObject.GetValue<string>('bankSlipUrl', '');
  FTransactionReceiptUrl := AJSONObject.GetValue<string>('transactionReceiptUrl', '');
  FPixQrCode := AJSONObject.GetValue<string>('pixQrCode', '');
end;

{ TAsaasBalance }

procedure TAsaasBalance.FromJSON(const AJSONObject: TJSONObject);
begin
  FTotalBalance := AJSONObject.GetValue<Double>('totalBalance', 0);
  FAvailableBalance := AJSONObject.GetValue<Double>('availableBalance', 0);
  FPendingBalance := AJSONObject.GetValue<Double>('pendingBalance', 0);
end;

{ TAsaasAPI }

constructor TAsaasAPI.Create;
begin
  inherited;
  FHttpClient := TNetHTTPClient.Create(nil);
  FEnvironment := aeSandbox;
  SetEnvironment(FEnvironment);
end;

destructor TAsaasAPI.Destroy;
begin
  FHttpClient.Free;
  inherited;
end;

function TAsaasAPI.GetAuthHeader: string;
begin
  Result := 'Bearer ' + FApiKey;
end;

procedure TAsaasAPI.SetEnvironment(const Value: TAsaasEnvironment);
begin
  FEnvironment := Value;
  case FEnvironment of
    aeProduction: FBaseURL := 'https://api.asaas.com/v3';
    aeSandbox: FBaseURL := 'https://sandbox.asaas.com/api/v3';
  end;
end;

function TAsaasAPI.ExecuteRequest(const AMethod, AEndpoint: string; 
  const ABody: TJSONObject): TJSONObject;
var
  Response: IHTTPResponse;
  RequestBody: TStringStream;
  ResponseStr: string;
begin
  Result := nil;
  RequestBody := nil;
  
  try
    // Configurar headers
    FHttpClient.CustomHeaders['Authorization'] := GetAuthHeader;
    FHttpClient.CustomHeaders['Content-Type'] := 'application/json';
    
    // Preparar body se necessário
    if Assigned(ABody) then
    begin
      RequestBody := TStringStream.Create(ABody.ToJSON, TEncoding.UTF8);
    end;
    
    // Executar request
    if SameText(AMethod, 'GET') then
      Response := FHttpClient.Get(FBaseURL + AEndpoint)
    else if SameText(AMethod, 'POST') then
      Response := FHttpClient.Post(FBaseURL + AEndpoint, RequestBody)
    else if SameText(AMethod, 'PUT') then
      Response := FHttpClient.Put(FBaseURL + AEndpoint, RequestBody)
    else if SameText(AMethod, 'DELETE') then
      Response := FHttpClient.Delete(FBaseURL + AEndpoint)
    else
      raise Exception.Create('Método HTTP não suportado: ' + AMethod);
    
    ResponseStr := Response.ContentAsString;
    
    // Verificar se houve erro
    if Response.StatusCode >= 400 then
    begin
      raise Exception.CreateFmt('Erro na API Asaas (%d): %s', 
        [Response.StatusCode, ResponseStr]);
    end;
    
    // Parse da resposta
    if ResponseStr <> '' then
      Result := TJSONObject.ParseJSONValue(ResponseStr) as TJSONObject;
      
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.CreateCustomer(const ACustomer: TAsaasCustomer): TAsaasCustomer;
var
  RequestBody, Response: TJSONObject;
begin
  Result := TAsaasCustomer.Create;
  RequestBody := ACustomer.ToJSON;
  try
    Response := ExecuteRequest('POST', '/customers', RequestBody);
    try
      Result.FromJSON(Response);
    finally
      Response.Free;
    end;
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.GetCustomer(const ACustomerId: string): TAsaasCustomer;
var
  Response: TJSONObject;
begin
  Result := TAsaasCustomer.Create;
  Response := ExecuteRequest('GET', '/customers/' + ACustomerId);
  try
    Result.FromJSON(Response);
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.UpdateCustomer(const ACustomerId: string; 
  const ACustomer: TAsaasCustomer): TAsaasCustomer;
var
  RequestBody, Response: TJSONObject;
begin
  Result := TAsaasCustomer.Create;
  RequestBody := ACustomer.ToJSON;
  try
    Response := ExecuteRequest('PUT', '/customers/' + ACustomerId, RequestBody);
    try
      Result.FromJSON(Response);
    finally
      Response.Free;
    end;
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.ListCustomers(const AOffset, ALimit: Integer): TObjectList<TAsaasCustomer>;
var
  Response: TJSONObject;
  DataArray: TJSONArray;
  Customer: TAsaasCustomer;
  I: Integer;
  Endpoint: string;
begin
  Result := TObjectList<TAsaasCustomer>.Create;
  Endpoint := Format('/customers?offset=%d&limit=%d', [AOffset, ALimit]);
  
  Response := ExecuteRequest('GET', Endpoint);
  try
    DataArray := Response.GetValue<TJSONArray>('data');
    if Assigned(DataArray) then
    begin
      for I := 0 to DataArray.Count - 1 do
      begin
        Customer := TAsaasCustomer.Create;
        Customer.FromJSON(DataArray.Items[I] as TJSONObject);
        Result.Add(Customer);
      end;
    end;
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.CreatePayment(const APayment: TAsaasPayment): TAsaasPayment;
var
  RequestBody, Response: TJSONObject;
begin
  Result := TAsaasPayment.Create;
  RequestBody := APayment.ToJSON;
  try
    Response := ExecuteRequest('POST', '/payments', RequestBody);
    try
      Result.FromJSON(Response);
    finally
      Response.Free;
    end;
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.GetPayment(const APaymentId: string): TAsaasPayment;
var
  Response: TJSONObject;
begin
  Result := TAsaasPayment.Create;
  Response := ExecuteRequest('GET', '/payments/' + APaymentId);
  try
    Result.FromJSON(Response);
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.ListPayments(const AOffset, ALimit: Integer; 
  const ACustomerId, AStatus: string): TObjectList<TAsaasPayment>;
var
  Response: TJSONObject;
  DataArray: TJSONArray;
  Payment: TAsaasPayment;
  I: Integer;
  Endpoint: string;
begin
  Result := TObjectList<TAsaasPayment>.Create;
  Endpoint := Format('/payments?offset=%d&limit=%d', [AOffset, ALimit]);
  
  if ACustomerId <> '' then
    Endpoint := Endpoint + '&customer=' + ACustomerId;
  if AStatus <> '' then
    Endpoint := Endpoint + '&status=' + AStatus;
  
  Response := ExecuteRequest('GET', Endpoint);
  try
    DataArray := Response.GetValue<TJSONArray>('data');
    if Assigned(DataArray) then
    begin
      for I := 0 to DataArray.Count - 1 do
      begin
        Payment := TAsaasPayment.Create;
        Payment.FromJSON(DataArray.Items[I] as TJSONObject);
        Result.Add(Payment);
      end;
    end;
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.ListPayments(const AStartDate, AEndDate: TDateTime; const AOffset, ALimit: Integer; 
  const ACustomerId, AStatus: string): TObjectList<TAsaasPayment>;
var
  Response: TJSONObject;
  DataArray: TJSONArray;
  Payment: TAsaasPayment;
  I: Integer;
  Endpoint: string;
  StartDateStr, EndDateStr: string;
begin
  Result := TObjectList<TAsaasPayment>.Create;
  
  // Formatar as datas para o formato esperado pela API (yyyy-mm-dd)
  StartDateStr := FormatDateTime('yyyy-mm-dd', AStartDate);
  EndDateStr := FormatDateTime('yyyy-mm-dd', AEndDate);
  
  Endpoint := Format('/payments?offset=%d&limit=%d&dateCreated[ge]=%s&dateCreated[le]=%s', 
    [AOffset, ALimit, StartDateStr, EndDateStr]);
  
  if ACustomerId <> '' then
    Endpoint := Endpoint + '&customer=' + ACustomerId;
  if AStatus <> '' then
    Endpoint := Endpoint + '&status=' + AStatus;
  
  Response := ExecuteRequest('GET', Endpoint);
  try
    DataArray := Response.GetValue<TJSONArray>('data');
    if Assigned(DataArray) then
    begin
      for I := 0 to DataArray.Count - 1 do
      begin
        Payment := TAsaasPayment.Create;
        Payment.FromJSON(DataArray.Items[I] as TJSONObject);
        Result.Add(Payment);
      end;
    end;
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.GetBalance: TAsaasBalance;
var
  Response: TJSONObject;
begin
  Result := TAsaasBalance.Create;
  Response := ExecuteRequest('GET', '/finance/balance');
  try
    Result.FromJSON(Response);
  finally
    Response.Free;
  end;
end;

function TAsaasAPI.GetFinancialTransactions(const AOffset, ALimit: Integer): TJSONObject;
var
  Endpoint: string;
begin
  Endpoint := Format('/financialTransactions?offset=%d&limit=%d', [AOffset, ALimit]);
  Result := ExecuteRequest('GET', Endpoint);
end;

function TAsaasAPI.CreateTransfer(const AValue: Currency; 
  const ABankAccount: TJSONObject): TJSONObject;
var
  RequestBody: TJSONObject;
begin
  RequestBody := TJSONObject.Create;
  try
    RequestBody.AddPair('value', TJSONNumber.Create(AValue));
    RequestBody.AddPair('bankAccount', ABankAccount.Clone as TJSONObject);
    Result := ExecuteRequest('POST', '/transfers', RequestBody);
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.ListTransfers(const AOffset, ALimit: Integer): TJSONObject;
var
  Endpoint: string;
begin
  Endpoint := Format('/transfers?offset=%d&limit=%d', [AOffset, ALimit]);
  Result := ExecuteRequest('GET', Endpoint);
end;

function TAsaasAPI.PayBill(const AIdentificationField: string; 
  const AValue: Currency): TJSONObject;
var
  RequestBody: TJSONObject;
begin
  RequestBody := TJSONObject.Create;
  try
    RequestBody.AddPair('identificationField', AIdentificationField);
    RequestBody.AddPair('value', TJSONNumber.Create(AValue));
    Result := ExecuteRequest('POST', '/bill', RequestBody);
  finally
    RequestBody.Free;
  end;
end;

function TAsaasAPI.SimulateBill(const AIdentificationField: string): TJSONObject;
var
  Endpoint: string;
begin
  Endpoint := '/bill/simulate?identificationField=' + AIdentificationField;
  Result := ExecuteRequest('GET', Endpoint);
end;

class function TAsaasAPI.FormatCurrency(const AValue: Currency): string;
begin
  Result := FormatFloat('0.00', AValue);
end;

class function TAsaasAPI.ParseCurrency(const AValue: string): Currency;
begin
  Result := StrToCurrDef(StringReplace(AValue, '.', ',', [rfReplaceAll]), 0);
end;

class function TAsaasAPI.FormatDate(const ADate: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd', ADate);
end;

class function TAsaasAPI.ParseDate(const ADateStr: string): TDateTime;
begin
  if ADateStr = '' then
    Result := 0
  else
    Result := StrToDateDef(ADateStr, 0);
end;

class function TAsaasAPI.ValidateCPF(const ACPF: string): Boolean;
var
  CPF: string;
  I, Sum, Digit1, Digit2: Integer;
begin
  Result := False;
  CPF := TRegEx.Replace(ACPF, '\D', '');
  
  if Length(CPF) <> 11 then
    Exit;
    
  // Verificar se todos os dígitos são iguais
  if CPF = StringOfChar(CPF[1], 11) then
    Exit;
  
  // Calcular primeiro dígito verificador
  Sum := 0;
  for I := 1 to 9 do
    Sum := Sum + StrToInt(CPF[I]) * (11 - I);
  Digit1 := 11 - (Sum mod 11);
  if Digit1 >= 10 then
    Digit1 := 0;
  
  // Calcular segundo dígito verificador
  Sum := 0;
  for I := 1 to 10 do
    Sum := Sum + StrToInt(CPF[I]) * (12 - I);
  Digit2 := 11 - (Sum mod 11);
  if Digit2 >= 10 then
    Digit2 := 0;
  
  Result := (StrToInt(CPF[10]) = Digit1) and (StrToInt(CPF[11]) = Digit2);
end;

class function TAsaasAPI.ValidateCNPJ(const ACNPJ: string): Boolean;
const
  Weights1: array[0..11] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  Weights2: array[0..12] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  CNPJ: string;
  I, Sum, Digit1, Digit2: Integer;
begin
  Result := False;
  CNPJ := TRegEx.Replace(ACNPJ, '\D', '');
  
  if Length(CNPJ) <> 14 then
    Exit;
    
  // Verificar se todos os dígitos são iguais
  if CNPJ = StringOfChar(CNPJ[1], 14) then
    Exit;
  
  // Calcular primeiro dígito verificador
  Sum := 0;
  for I := 0 to 11 do
    Sum := Sum + StrToInt(CNPJ[I + 1]) * Weights1[I];
  Digit1 := Sum mod 11;
  if Digit1 < 2 then
    Digit1 := 0
  else
    Digit1 := 11 - Digit1;
  
  // Calcular segundo dígito verificador
  Sum := 0;
  for I := 0 to 12 do
    Sum := Sum + StrToInt(CNPJ[I + 1]) * Weights2[I];
  Digit2 := Sum mod 11;
  if Digit2 < 2 then
    Digit2 := 0
  else
    Digit2 := 11 - Digit2;
  
  Result := (StrToInt(CNPJ[13]) = Digit1) and (StrToInt(CNPJ[14]) = Digit2);
end;

end.