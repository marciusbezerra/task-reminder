unit TaskList;

interface

uses
  Classes, DLJSON, DateUtils, SysUtils, Variants, DLException, Contnrs,
  Dialogs, DLGeneralUtils;

const
  opSim = 'sim';
  opNao = 'não';  

type

  TTask = class
  private
    FJsonObj: TDLJSONObject;
    function GetDataHoraCadastro: TDateTime;
    function GetDataHoraAlerta: TDateTime;
    function GetMensagem: String;
    function GetFeito: Boolean;
    procedure SetDataHoraCadastro(v: TDateTime);
    procedure SetDataHoraAlerta(v: TDateTime);
    procedure SetMensagem(v: String);
    procedure SetFeito(v: Boolean);
  public
    property DataHoraCadastro: TDateTime read GetDataHoraCadastro write SetDataHoraCadastro;
    property DataHoraAlerta: TDateTime read GetDataHoraAlerta write SetDataHoraAlerta;
    property Mensagem: String read GetMensagem write SetMensagem;
    property Feito: Boolean read GetFeito write SetFeito;
    property JsonObj: TDLJSONObject read FJsonObj write FJsonObj;
  end;

  TListTasks = class(TObjectList)
  private
    FJsonfilename: String;
    jo: TDLJSONObject;
    function GetListTasks(Index: Integer): TTask;
    procedure SetListTasks(Index: Integer; const Value: TTask);
  public
//    function Add: TTask;
    property Items[Index: Integer]: TTask read GetListTasks write SetListTasks; default;
    procedure FinishTask(Task: TTask);
    procedure SetNextAlert(Task: TTask; NextAlert: TDateTime);
    constructor Create(Jsonfilename: String);
    procedure Fill;
    destructor Destroy; override;
  end;

implementation

uses Math;

{ TListTasks }

constructor TListTasks.Create(Jsonfilename: String);
var
  s: TStringList;
begin
  FJsonfilename := Jsonfilename;
  s := TStringList.Create;
  try
    s.LoadFromFile(FJsonfilename);
    if (Pos('"tasks":', AnsiLowerCase(s.Text)) = 0) then
      jo := TDLJSON.ParseText('{"Tasks":'+UTF8Encode(StringReplace(s.Text, '}','}'#13, [rfReplaceAll]) + '}')
      ) as TDLJSONObject
    else
      jo := TDLJSON.ParseText(UTF8Encode(s.Text)) as TDLJSONObject;
  finally
    FreeAndNil(s);
  end;
end;

destructor TListTasks.Destroy;
begin
  FreeAndNil(jo);
  inherited;
end;

procedure TListTasks.Fill;
var
  Lista: TDLJSONlist;
  i: Integer;
  Task: TTask;
begin
  Lista := jo.FieldByIndex[0] as TDLJSONlist;
  for i := 0 to Lista.Count - 1 do
  begin
    Task := TTask.Create;
    Task.JsonObj := Lista.getObject(i);
    Add(Task);
  end;
end;

procedure TListTasks.FinishTask(Task: TTask);
var
  s: TStringList;
  jsonText: String;
begin
  Task.JsonObj.GetField('Feito').Value := opSim;
  jsonText := TDLJSON.GenerateText(jo);
  s := TStringList.Create;
  try
    s.Text := jsonText;
    s.SaveToFile(FJsonfilename);
  finally
    FreeAndNil(s);
  end;
end;

function TListTasks.GetListTasks(Index: Integer): TTask;
begin
  Result := TTask(inherited Items[Index]);
end;

procedure TListTasks.SetListTasks(Index: Integer; const Value: TTask);
begin
  inherited Items[Index] := Value;
end;

procedure TListTasks.SetNextAlert(Task: TTask; NextAlert: TDateTime);
var
  s: TStringList;
  jsonText: String;
begin
  Task.JsonObj.GetField('DataHoraAlerta').Value := NextAlert;
  jsonText := TDLJSON.GenerateText(jo);
  s := TStringList.Create;
  try
    s.Text := jsonText;
    s.SaveToFile(FJsonfilename);
  finally
    FreeAndNil(s);
  end;
end;

{ TTask }

function TTask.GetDataHoraCadastro: TDateTime;
begin
  Result := 0;
  if (Assigned(FJsonObj)) and (FJsonObj <> nil) then
    Result := StrToDateTime(FJsonObj.GetField('DataHoraCadastro').Value);
end;

procedure TTask.SetDataHoraCadastro(v: TDateTime);
begin
  FJsonObj.GetField('DataHoraCadastro').Value := v;
end;

function TTask.GetDataHoraAlerta: TDateTime;
begin
  Result := 0;
  if (Assigned(FJsonObj)) and (FJsonObj <> nil) then
    Result := StrToDateTime(FJsonObj.GetField('DataHoraAlerta').Value);
end;

procedure TTask.SetDataHoraAlerta(v: TDateTime);
begin
  FJsonObj.GetField('DataHoraAlerta').Value := v;
end;

function TTask.GetFeito: Boolean;
begin
  Result := False;
  if (Assigned(FJsonObj)) and (FJsonObj <> nil) then
    Result := AnsiLowerCase(VarToStr(FJsonObj.GetField('Feito').Value)) = opSim;
end;

function TTask.GetMensagem: String;
begin
  if (Assigned(FJsonObj)) and (FJsonObj <> nil) then
    Result := VarToStr(FJsonObj.GetField('Mensagem').Value);
end;

procedure TTask.SetFeito(v: Boolean);
begin
  FJsonObj.GetField('Feito').Value := iif(v, opSim, opNao);
end;

procedure TTask.SetMensagem(v: String);
begin
  FJsonObj.GetField('Mensagem').Value := v;
end;

end.
