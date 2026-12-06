program BeaconDefender;

const ScreenWidth = 320;
      SpriteBias = 16; { hardware coordinate offset }
      ShipX = 24;
      ShipStartY = 112;
      ShipStep = 8;
      TopEdge = 24;
      BottomEdge = 224;
      EnemyStartX = 304;
      EnemyY = ShipStartY;
      EnemySpeed = 1;
      ShotSpeed = 4;
      HitsToWin = 3;

      ShipTile = 1;
      EnemyTile = 2;
      ShotTile = 3;
      MarkerOffTile = 4;
      MarkerOnTile = 5;

      ShipSlot = 0;
      EnemySlot = 1;
      ShotSlot = 2;
      FirstMarker = 3;

      Playing = 0;
      Won = 1;
      Lost = 2;

{$I H:/shooter/ART.INC}

var ShipY, EnemyX, ShotX, ShotY: Integer;
    Hits, State: Byte;
    ShotActive, Quit: Boolean;
    Key: Char;

{$I H:/shooter/VIDEO.INC}

procedure DrawFrame;
var I: Byte;
begin
  PlaceSprite(ShipSlot, ShipTile, ShipX, ShipY);
  PlaceSprite(EnemySlot, EnemyTile, EnemyX, EnemyY);
  if ShotActive then PlaceSprite(ShotSlot, ShotTile, ShotX, ShotY)
  else HideSprite(ShotSlot);
  for I := 0 to HitsToWin - 1 do
    if I < Hits then PlaceSprite(FirstMarker + I, MarkerOnTile, 8 + I * 18, 4)
    else PlaceSprite(FirstMarker + I, MarkerOffTile, 8 + I * 18, 4);
  RenderSprites
end;

procedure ResetRound;
begin
  ShipY := ShipStartY;
  EnemyX := EnemyStartX;
  ShotActive := False;
  Hits := 0;
  State := Playing
end;

procedure PollInput;
begin
  if KeyPressed then
  begin
    Read(Kbd, Key);
    if (Key = 'w') and (ShipY > TopEdge) then ShipY := ShipY - ShipStep;
    if (Key = 's') and (ShipY < BottomEdge) then ShipY := ShipY + ShipStep;
    if (Key = ' ') and not ShotActive then
    begin
      { Shot pixels begin five pixels into the tile. }
      ShotX := ShipX + 9;
      ShotY := ShipY;
      ShotActive := True
    end;
    if Key = 'q' then Quit := True
  end
end;

procedure UpdateRound;
begin
  EnemyX := EnemyX - EnemySpeed;
  if ShotActive then
  begin
    ShotX := ShotX + ShotSpeed;
    if ShotX + 5 >= ScreenWidth then ShotActive := False
    else if (ShotX + 5 <= EnemyX + 13)
        and (ShotX + 10 >= EnemyX + 1)
        and (ShotY + 7 <= EnemyY + 13)
        and (ShotY + 8 >= EnemyY + 2) then
    begin
      ShotActive := False;
      Hits := Hits + 1;
      EnemyX := EnemyStartX;
      if Hits = HitsToWin then State := Won
    end
  end;
  if EnemyX <= ShipX then State := Lost
end;

procedure RunRound;
var Frame: Byte;
begin
  ResetRound;
  SetUpGraphics;
  DrawFrame;
  ShowScreen;
  while (State = Playing) and not Quit do
  begin
    PollInput;
    if not Quit then
    begin
      UpdateRound;
      BeginFrame;
      DrawFrame;
      EndFrame
    end
  end;
  if not Quit then
    for Frame := 1 to 30 do
    begin
      BeginFrame;
      EndFrame
    end;
  RestoreVideo
end;

begin
  WriteLn(Con, 'Beacon Defender');
  WriteLn(Con, 'W/S move. Space fires. Q quits.');
  WriteLn(Con, 'Stop three enemies. Do not let one through.');
  WriteLn(Con, 'Press R to start or Q to quit.');
  repeat Read(Kbd, Key) until (Key = 'r') or (Key = 'q');
  Quit := Key = 'q';
  while not Quit do
  begin
    RunRound;
    if not Quit then
    begin
      if State = Won then WriteLn(Con, 'You won!')
      else WriteLn(Con, 'An enemy got through.');
      WriteLn(Con, 'Hits: ', Hits, '. R restarts. Q quits.');
      repeat Read(Kbd, Key) until (Key = 'r') or (Key = 'q');
      Quit := Key = 'q'
    end
  end;
  WriteLn('Flight closed.')
end.
