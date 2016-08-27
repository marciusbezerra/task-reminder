program TaskReminder;

uses
  Forms,
  TaskStart in 'TaskStart.pas' {fmTaskStart},
  NotifyIcon in 'NotifyIcon.pas',
  TaskThread in 'TaskThread.pas',
  UnitLog in 'UnitLog.pas',
  FormMessage in 'FormMessage.pas' {fmMessage},
  FormTasks in 'FormTasks.pas' {fmTasks};

{$R *.res}

begin
  Application.Initialize;
  Application.ShowMainForm := False;
  Application.Title := 'Task Reminder';
  Application.CreateForm(TfmTaskStart, fmTaskStart);
  Application.CreateForm(TfmMessage, fmMessage);
  Application.CreateForm(TfmTasks, fmTasks);
  Application.Run;
end.
