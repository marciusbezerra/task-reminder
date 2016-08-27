unit TaskThread;

interface

uses
  Classes;

type
  TNewTaskMethod = procedure (TaskId: Integer) of object;
  TTaskThread = class(TThread)
  private
    FOnTaskFound: TNewTaskMethod;
  public
    procedure Execute; override;
    procedure SearchTasks(TaskFileName: String);
    property OnTaskFound: TNewTaskMethod read FOnTaskFound write FOnTaskFound;
  end;

var
  TaskFileName: String;

const
  SecsForVerification = 180;

implementation

uses
  DateUtils, SysUtils, UnitLog, Dialogs, TaskStart, DB;

{ TTaskService }

procedure TTaskThread.Execute;
var
  LastCheck: TDateTime;
begin
  inherited;
  LastCheck := Now;
  while not Terminated do
  begin
    if SecondsBetween(LastCheck, Now) > SecsForVerification then
    begin
      try
        SearchTasks(TaskFileName);
        LastCheck := Now;
      except
        on ex: exception do
          ShowMessage(ex.Message);
      end;
    end;
    Sleep(1000);
  end;
end;

procedure TTaskThread.SearchTasks(TaskFileName: String);
var
  DateTimeAlert: TDateTime;
  TaskDone: Boolean;
  Filtered: Boolean;
begin
  if not (fmTaskStart.cds.State in [dsEdit, dsInsert]) then
  begin
    Filtered := fmTaskStart.cds.Filtered;
    fmTaskStart.cds.Close;
    fmTaskStart.cds.Open;
    fmTaskStart.cds.Filtered := False;
    fmTaskStart.cds.DisableControls;
    try
      fmTaskStart.cds.First;
      while (not fmTaskStart.cds.Eof) and (fmTaskStart.cds.State in [dsBrowse]) do
      begin
        DateTimeAlert := IncSecond(fmTaskStart.cdsDataHoraAlerta.AsDateTime, -SecsForVerification);
        TaskDone := fmTaskStart.cdsFeito.AsBoolean;

        if ((DateTimeAlert < Now) and (not TaskDone)) then
          if Assigned(FOnTaskFound) then
            FOnTaskFound(fmTaskStart.cdsTaskId.AsInteger);

        fmTaskStart.cds.Next;
      end;
    finally
      fmTaskStart.cds.Filtered := Filtered;
      fmTaskStart.cds.EnableControls;
    end;
  end;
end;

end.
