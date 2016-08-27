unit FormTasks;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, StdCtrls, Buttons, DBXpress, DB, SqlExpr,
  DLServerConnection, Grids, DBGrids;

type
  TfmTasks = class(TForm)
    dgDados: TDBGrid;
    ds: TDataSource;
    btClose: TBitBtn;
    ckNaoRealizados: TCheckBox;
    btDelete: TBitBtn;
    btInsert: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure ckNaoRealizadosClick(Sender: TObject);
    procedure btCloseClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btDeleteClick(Sender: TObject);
    procedure btInsertClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fmTasks: TfmTasks;

implementation

uses TaskStart, TaskThread;

{$R *.dfm}

procedure TfmTasks.FormCreate(Sender: TObject);
begin
  fmTaskStart.cds.Filter := 'Feito = False';
  fmTaskStart.cds.Filtered := True;
end;

procedure TfmTasks.ckNaoRealizadosClick(Sender: TObject);
begin
  fmTaskStart.cds.Filtered := ckNaoRealizados.Checked;
end;

procedure TfmTasks.btCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TfmTasks.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := False;
  if fmTaskStart.cds.State in [dsEdit, dsInsert] then
    fmTaskStart.cds.Post;
  CanClose := True;
end;

procedure TfmTasks.btDeleteClick(Sender: TObject);
begin
  if not fmTaskStart.cds.Eof then
    fmTaskStart.cds.Delete;
end;

procedure TfmTasks.btInsertClick(Sender: TObject);
begin
  fmTaskStart.cds.Append;
end;

end.
