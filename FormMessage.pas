unit FormMessage;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons;

type
  TfmMessage = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    lbData: TLabel;
    lbHora: TLabel;
    mmMsg: TMemo;
    btDone: TBitBtn;
    btPostPone: TBitBtn;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    procedure btDoneClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btPostPoneClick(Sender: TObject);
  private
    FPostBoneMinutes: Integer;
  public
    property PostBoneMinutes: Integer read FPostBoneMinutes write FPostBoneMinutes;
    procedure SetDateTime(Value: TDateTime);
    procedure SetMessage(Value: String);
  end;

var
  fmMessage: TfmMessage;

implementation

uses DateUtils;

{$R *.dfm}

procedure TfmMessage.btDoneClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TfmMessage.SetDateTime(Value: TDateTime);
begin
  lbData.Caption := FormatDateTime('dd/mm/yyyy', DateOf(Value));
  lbHora.Caption := FormatDateTime('HH:nn', TimeOf(Value));
end;

procedure TfmMessage.SetMessage(Value: String);
begin
  mmMsg.Lines.Clear;
  mmMsg.Lines.Add(Value);
end;

procedure TfmMessage.FormCreate(Sender: TObject);
begin
  SetWindowPos(Self.Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
end;

procedure TfmMessage.btPostPoneClick(Sender: TObject);
begin
  FPostBoneMinutes := TBitBtn(Sender).Tag;
end;

end.
