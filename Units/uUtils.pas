unit uUtils;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.DateUtils,
  System.StrUtils, System.RegularExpressions, System.Net.HttpClient,
  System.Net.HttpClientComponent, System.UITypes, FMX.Graphics, FMX.Dialogs;

type
  TUtils = class
  public
    // Formatação de moeda
    class function FormatCurrency(const AValue: Currency): string;
    class function ParseCurrency(const AValue: string): Currency;
    
    // Formatação de data
    class function FormatDate(const ADate: TDateTime): string;
    class function FormatDateTime(const ADateTime: TDateTime): string;
    class function ParseDate(const ADateStr: string): TDateTime;
    class function GetDateRangeText(const AStartDate, AEndDate: TDateTime): string;
    
    // Validações
    class function ValidateEmail(const AEmail: string): Boolean;
    class function ValidatePhone(const APhone: string): Boolean;
    class function ValidateCEP(const ACEP: string): Boolean;
    
    // Formatação de strings
    class function FormatCPF(const ACPF: string): string;
    class function FormatCNPJ(const ACNPJ: string): string;
    class function FormatPhone(const APhone: string): string;
    class function FormatCEP(const ACEP: string): string;
    class function RemoveFormatting(const AValue: string): string;
    
    // Cores para status
    class function GetStatusColor(const AStatus: string): TAlphaColor;
    class function GetStatusText(const AStatus: string): string;
    
    // Utilitários de interface
    class function ShowConfirmDialog(const AMessage: string): Boolean;
    class procedure ShowInfoDialog(const AMessage: string);
    class procedure ShowErrorDialog(const AMessage: string);
    class procedure ShowSuccessDialog(const AMessage: string);
    
    // Utilitários de arquivo
    class function SaveToFile(const AContent, AFileName: string): Boolean;
    class function LoadFromFile(const AFileName: string): string;
    
    // Criptografia simples
    class function EncryptString(const AValue, AKey: string): string;
    class function DecryptString(const AValue, AKey: string): string;
    
    // Utilitários de rede
    class function IsInternetConnected: Boolean;
    class function GetDeviceInfo: string;
    
    // Constantes de status
    const
      STATUS_PENDING = 'PENDING';
      STATUS_RECEIVED = 'RECEIVED';
      STATUS_OVERDUE = 'OVERDUE';
      STATUS_CONFIRMED = 'CONFIRMED';
      STATUS_CANCELLED = 'CANCELLED';
      
      BILLING_BOLETO = 'BOLETO';
      BILLING_PIX = 'PIX';
      BILLING_CREDIT_CARD = 'CREDIT_CARD';
      BILLING_DEBIT_CARD = 'DEBIT_CARD';
  end;

implementation

uses
  System.Hash, System.NetEncoding;

{ TUtils }

class function TUtils.FormatCurrency(const AValue: Currency): string;
begin
  Result := FormatFloat('R$ #,##0.00', AValue);
end;

class function TUtils.ParseCurrency(const AValue: string): Currency;
var
  CleanValue: string;
begin
  CleanValue := StringReplace(AValue, 'R$', '', [rfReplaceAll]);
  CleanValue := StringReplace(CleanValue, ' ', '', [rfReplaceAll]);
  CleanValue := StringReplace(CleanValue, '.', '', [rfReplaceAll]);
  CleanValue := StringReplace(CleanValue, ',', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  Result := StrToCurrDef(CleanValue, 0);
end;

class function TUtils.FormatDate(const ADate: TDateTime): string;
begin
  if ADate = 0 then
    Result := ''
  else
    Result := System.SysUtils.FormatDateTime('dd/mm/yyyy', ADate);
end;

class function TUtils.FormatDateTime(const ADateTime: TDateTime): string;
begin
  if ADateTime = 0 then
    Result := ''
  else
    Result := System.SysUtils.FormatDateTime('dd/mm/yyyy hh:nn', ADateTime);
end;

class function TUtils.ParseDate(const ADateStr: string): TDateTime;
begin
  if ADateStr = '' then
    Result := 0
  else
  begin
    try
      // Tentar formato ISO (yyyy-mm-dd)
      if Pos('-', ADateStr) > 0 then
        Result := StrToDate(ADateStr)
      else
        // Formato brasileiro (dd/mm/yyyy)
        Result := StrToDate(ADateStr);
    except
      Result := 0;
    end;
  end;
end;

class function TUtils.GetDateRangeText(const AStartDate, AEndDate: TDateTime): string;
begin
  if (AStartDate = 0) and (AEndDate = 0) then
    Result := 'Período não definido'
  else if AStartDate = 0 then
    Result := 'Até ' + FormatDate(AEndDate)
  else if AEndDate = 0 then
    Result := 'A partir de ' + FormatDate(AStartDate)
  else
    Result := FormatDate(AStartDate) + ' até ' + FormatDate(AEndDate);
end;

class function TUtils.ValidateEmail(const AEmail: string): Boolean;
const
  EmailPattern = '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
begin
  Result := TRegEx.IsMatch(AEmail, EmailPattern);
end;

class function TUtils.ValidatePhone(const APhone: string): Boolean;
var
  CleanPhone: string;
begin
  CleanPhone := RemoveFormatting(APhone);
  Result := (Length(CleanPhone) >= 10) and (Length(CleanPhone) <= 11);
end;

class function TUtils.ValidateCEP(const ACEP: string): Boolean;
var
  CleanCEP: string;
begin
  CleanCEP := RemoveFormatting(ACEP);
  Result := Length(CleanCEP) = 8;
end;

class function TUtils.FormatCPF(const ACPF: string): string;
var
  CleanCPF: string;
begin
  CleanCPF := RemoveFormatting(ACPF);
  if Length(CleanCPF) = 11 then
    Result := Format('%s.%s.%s-%s', [
      Copy(CleanCPF, 1, 3),
      Copy(CleanCPF, 4, 3),
      Copy(CleanCPF, 7, 3),
      Copy(CleanCPF, 10, 2)
    ])
  else
    Result := ACPF;
end;

class function TUtils.FormatCNPJ(const ACNPJ: string): string;
var
  CleanCNPJ: string;
begin
  CleanCNPJ := RemoveFormatting(ACNPJ);
  if Length(CleanCNPJ) = 14 then
    Result := Format('%s.%s.%s/%s-%s', [
      Copy(CleanCNPJ, 1, 2),
      Copy(CleanCNPJ, 3, 3),
      Copy(CleanCNPJ, 6, 3),
      Copy(CleanCNPJ, 9, 4),
      Copy(CleanCNPJ, 13, 2)
    ])
  else
    Result := ACNPJ;
end;

class function TUtils.FormatPhone(const APhone: string): string;
var
  CleanPhone: string;
begin
  CleanPhone := RemoveFormatting(APhone);
  case Length(CleanPhone) of
    10: Result := Format('(%s) %s-%s', [
          Copy(CleanPhone, 1, 2),
          Copy(CleanPhone, 3, 4),
          Copy(CleanPhone, 7, 4)
        ]);
    11: Result := Format('(%s) %s-%s', [
          Copy(CleanPhone, 1, 2),
          Copy(CleanPhone, 3, 5),
          Copy(CleanPhone, 8, 4)
        ]);
  else
    Result := APhone;
  end;
end;

class function TUtils.FormatCEP(const ACEP: string): string;
var
  CleanCEP: string;
begin
  CleanCEP := RemoveFormatting(ACEP);
  if Length(CleanCEP) = 8 then
    Result := Format('%s-%s', [
      Copy(CleanCEP, 1, 5),
      Copy(CleanCEP, 6, 3)
    ])
  else
    Result := ACEP;
end;

class function TUtils.RemoveFormatting(const AValue: string): string;
begin
  Result := TRegEx.Replace(AValue, '\D', '');
end;

class function TUtils.GetStatusColor(const AStatus: string): TAlphaColor;
begin
  if SameText(AStatus, STATUS_RECEIVED) or SameText(AStatus, STATUS_CONFIRMED) then
    Result := TAlphaColorRec.Green
  else if SameText(AStatus, STATUS_PENDING) then
    Result := TAlphaColorRec.Orange
  else if SameText(AStatus, STATUS_OVERDUE) then
    Result := TAlphaColorRec.Red
  else if SameText(AStatus, STATUS_CANCELLED) then
    Result := TAlphaColorRec.Gray
  else
    Result := TAlphaColorRec.Blue;
end;

class function TUtils.GetStatusText(const AStatus: string): string;
begin
  if SameText(AStatus, STATUS_PENDING) then
    Result := 'Pendente'
  else if SameText(AStatus, STATUS_RECEIVED) then
    Result := 'Recebido'
  else if SameText(AStatus, STATUS_OVERDUE) then
    Result := 'Vencido'
  else if SameText(AStatus, STATUS_CONFIRMED) then
    Result := 'Confirmado'
  else if SameText(AStatus, STATUS_CANCELLED) then
    Result := 'Cancelado'
  else
    Result := AStatus;
end;

class function TUtils.ShowConfirmDialog(const AMessage: string): Boolean;
begin
  Result := MessageDlg(AMessage, TMsgDlgType.mtConfirmation, 
    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) = mrYes;
end;

class procedure TUtils.ShowInfoDialog(const AMessage: string);
begin
  MessageDlg(AMessage, TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
end;

class procedure TUtils.ShowErrorDialog(const AMessage: string);
begin
  MessageDlg('Erro: ' + AMessage, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
end;

class procedure TUtils.ShowSuccessDialog(const AMessage: string);
begin
  MessageDlg(AMessage, TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
end;

class function TUtils.SaveToFile(const AContent, AFileName: string): Boolean;
var
  FileStream: TFileStream;
  StringStream: TStringStream;
begin
  Result := False;
  try
    FileStream := TFileStream.Create(AFileName, fmCreate);
    try
      StringStream := TStringStream.Create(AContent, TEncoding.UTF8);
      try
        FileStream.CopyFrom(StringStream, 0);
        Result := True;
      finally
        StringStream.Free;
      end;
    finally
      FileStream.Free;
    end;
  except
    on E: Exception do
      ShowErrorDialog('Erro ao salvar arquivo: ' + E.Message);
  end;
end;

class function TUtils.LoadFromFile(const AFileName: string): string;
var
  FileStream: TFileStream;
  StringStream: TStringStream;
begin
  Result := '';
  if not FileExists(AFileName) then
    Exit;
    
  try
    FileStream := TFileStream.Create(AFileName, fmOpenRead);
    try
      StringStream := TStringStream.Create('', TEncoding.UTF8);
      try
        StringStream.CopyFrom(FileStream, 0);
        Result := StringStream.DataString;
      finally
        StringStream.Free;
      end;
    finally
      FileStream.Free;
    end;
  except
    on E: Exception do
      ShowErrorDialog('Erro ao carregar arquivo: ' + E.Message);
  end;
end;

class function TUtils.EncryptString(const AValue, AKey: string): string;
var
  Hash: string;
begin
  Hash := THashMD5.GetHashString(AKey);
  Result := TNetEncoding.Base64.Encode(AValue + Hash);
end;

class function TUtils.DecryptString(const AValue, AKey: string): string;
var
  Decoded, Hash: string;
begin
  try
    Decoded := TNetEncoding.Base64.Decode(AValue);
    Hash := THashMD5.GetHashString(AKey);
    if EndsText(Hash, Decoded) then
      Result := Copy(Decoded, 1, Length(Decoded) - Length(Hash))
    else
      Result := '';
  except
    Result := '';
  end;
end;

class function TUtils.IsInternetConnected: Boolean;
var
  HttpClient: TNetHTTPClient;
  Response: IHTTPResponse;
begin
  Result := False;
  HttpClient := TNetHTTPClient.Create(nil);
  try
    HttpClient.ConnectionTimeout := 5000;
    HttpClient.ResponseTimeout := 5000;
    try
      Response := HttpClient.Get('https://www.google.com');
      Result := Response.StatusCode = 200;
    except
      Result := False;
    end;
  finally
    HttpClient.Free;
  end;
end;

class function TUtils.GetDeviceInfo: string;
begin
  {$IFDEF ANDROID}
  Result := 'Android';
  {$ELSEIF IOS}
  Result := 'iOS';
  {$ELSEIF MACOS}
  Result := 'macOS';
  {$ELSEIF MSWINDOWS}
  Result := 'Windows';
  {$ELSE}
  Result := 'Desconhecido';
  {$ENDIF}
end;

end.