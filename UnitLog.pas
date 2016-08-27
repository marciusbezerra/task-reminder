unit UnitLog;

interface

uses
  SysUtils;

procedure Log(Msg: String);

implementation

procedure Log(Msg: String);
var
  f: TextFile;
  LogFileName: String;
begin
  LogFileName := ChangeFileExt(ParamStr(0), '.log');
  AssignFile(f, LogFileName);
  if FileExists(LogFileName) then
    Append(f)
  else
    Rewrite(f);
  Writeln(f, Msg);
  CloseFile(f);
end;

end.
