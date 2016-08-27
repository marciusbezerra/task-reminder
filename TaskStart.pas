unit TaskStart;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, NotifyIcon, TaskThread, Menus, DB, DBClient;

type
  TfmTaskStart = class(TForm)
    mnOpcoes: TPopupMenu;
    mnLembretes: TMenuItem;
    mnFinalizar: TMenuItem;
    cds: TClientDataSet;
    cdsDataHoraCadastro: TDateTimeField;
    cdsDataHoraAlerta: TDateTimeField;
    cdsMensagem: TStringField;
    cdsFeito: TBooleanField;
    cdsTaskId: TAutoIncField;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure cdsAfterPost(DataSet: TDataSet);
    procedure cdsAfterDelete(DataSet: TDataSet);
    procedure mnLembretesClick(Sender: TObject);
    procedure cdsAfterInsert(DataSet: TDataSet);
    procedure mnFinalizarClick(Sender: TObject);
  private
    NotifyIcon: TNotifyIcon;
    TaskThread: TTaskThread;
    procedure ShowTask(TaskId: Integer);
    procedure TrayMessage(var Msg: TMessage); message WM_TRAY;
  public
    procedure Beep;
  end;

var
  fmTaskStart: TfmTaskStart;

implementation

uses UnitLog, DateUtils, FormMessage, FormTasks, mmsystem;

{$R *.dfm}
{$R beeps.res}

procedure TfmTaskStart.FormCreate(Sender: TObject);
begin
  TaskFileName := IncludeTrailingBackslash(ExtractFilePath(ParamStr(0))) + 'Todo.xml';
  cds.Close;
  cds.FileName := TaskFileName;
  if not FileExists(TaskFileName) then
    cds.CreateDataSet
  else
    cds.Open;

  NotifyIcon := TNotifyIcon.Create;
  NotifyIcon.ShowTrayIcon(Handle, Application.Icon.Handle, True, 'Task Service está em iniciado!');
  TaskThread := TTaskThread.Create(True);
  TaskThread.FreeOnTerminate := True;
  TaskThread.OnTaskFound := ShowTask;
  TaskThread.Resume;
end;

procedure TfmTaskStart.FormDestroy(Sender: TObject);
begin
  NotifyIcon.ShowTrayIcon(Handle, Application.Icon.Handle, False, 'Serviço do Task Service finalizado');
  NotifyIcon.HideTrayIcon;
  NotifyIcon.Destroy;
  TaskThread.Terminate;
end;

procedure TfmTaskStart.ShowTask(TaskId: Integer);
var
  DataCadastro: TDateTime;
  Mensagem: String;
  Done: Boolean;
const
  SnoozeMinutes = 15;
begin
  if cds.Locate('TaskId', TaskId, []) then
  begin
    DataCadastro := cdsDataHoraCadastro.AsDateTime;
    Mensagem := cdsMensagem.AsString;

    NotifyIcon.ShowTrayIcon(Handle, Application.Icon.Handle, False,
      'Data: '+DateTimeToStr(DateOf(DataCadastro))+#13+#10' Hora: '+
      DateTimeToStr(TimeOf(DataCadastro))+#13+#10#13+#10+
      Trim(Mensagem));

    fmMessage := TfmMessage.Create(Self);
    try
      fmMessage.SetDateTime(DataCadastro);
      fmMessage.SetMessage(Mensagem);
      Beep;
      Done := (fmMessage.ShowModal = mrOk);
      if cds.Locate('TaskId', TaskId, []) then
      begin
        if Done then
        begin
          cds.Edit;
          cdsFeito.AsBoolean := True;
          cds.Post;
        end
        else
        begin
          cds.Edit;
          if (fmMessage.PostBoneMinutes < 0) then
            cdsDataHoraAlerta.AsDateTime := DateOf(IncDay(Now))+EncodeTime(09,00,00,00)
          else
            cdsDataHoraAlerta.AsDateTime := IncMinute(Now, fmMessage.PostBoneMinutes);
          cds.Post;

          if (fmMessage.PostBoneMinutes < 0) then
            NotifyIcon.ShowTrayIcon(Handle, Application.Icon.Handle, False,
              'Você será lembrado desse compromisso amanhã às 09:00!')
          else
            NotifyIcon.ShowTrayIcon(Handle, Application.Icon.Handle, False,
              Format('Você será lembrado desse compromisso novamente em %d minutos!', [fmMessage.PostBoneMinutes]));
        end;
      end;
    finally
      fmMessage.Free;
    end;
  end;
end;

procedure TfmTaskStart.cdsAfterPost(DataSet: TDataSet);
begin
  cds.SaveToFile(TaskFileName);
end;

procedure TfmTaskStart.cdsAfterDelete(DataSet: TDataSet);
begin
  cds.SaveToFile(TaskFileName);
end;

procedure TfmTaskStart.mnLembretesClick(Sender: TObject);
begin
  fmTasks := TfmTasks.Create(Self);
  try
    fmTasks.ShowModal;
  finally
    fmTasks.Free;
  end;
end;

procedure TfmTaskStart.TrayMessage(var Msg: TMessage);
var
  mouse : TPoint;
begin
  case Msg.LParam of
    WM_LBUTTONDBLCLK:
      mnLembretesClick(mnLembretes);
    WM_RBUTTONDOWN:
    begin
      GetCursorPos(Mouse);
      mnOpcoes.Popup(Mouse.X , Mouse.Y);
    end;
  end;
end;

procedure TfmTaskStart.cdsAfterInsert(DataSet: TDataSet);
begin
  cdsDataHoraCadastro.AsDateTime := Now;
  cdsDataHoraAlerta.AsDateTime := Now;
  cdsFeito.AsBoolean := False;
end;

procedure TfmTaskStart.mnFinalizarClick(Sender: TObject);
begin
  Halt;
end;

procedure TfmTaskStart.Beep;
var
  hFind, hRes: THandle;
  Song: PChar;
begin
  hFind := FindResource(HInstance, 'beep', 'WAVE');
  if hFind <> 0 then
  begin
    hRes:=LoadResource(HInstance, hFind);
    if hRes <> 0 then
    begin
      Song:=LockResource(hRes);
      if Assigned(Song) then
        SndPlaySound(Song, snd_ASync or snd_Memory);
      UnlockResource(hRes);
    end;
    FreeResource(hFind);
  end;
end;

end.
