program BeaconDefender;

const ScreenWidth = 320;
      SpriteBias = 16; { hardware coordinate offset }
      ShipX = 24;
      ShipStartY = 112;
      ShipStep = 16;
      TopEdge = 24;
      BottomEdge = 224;
      EnemyStartX = 304;
      EnemySpeed = 2;
      ShotSpeed = 12; { Combined speed stays below the 18-pixel hit window. }
      LastShot = 2;
      HitsToWin = 3;
      StartingShields = 3;

      ShipTile = 1;
      EnemyTile = 2;
      ShotTile = 3;
      MarkerOffTile = 4;
      MarkerOnTile = 5;

      ShipSlot = 0;
      EnemySlot = 1;
      FirstShot = 2;
      FirstMarker = 5;
      FirstShield = 8;

      Playing = 0;
      Won = 1;
      Lost = 2;

      LaneOrder: array[0..5] of Byte = (112, 64, 160, 112, 160, 64);

{$I H:/shooter/ART.INC}

var ShipY, EnemyX, EnemyY: Integer;
    ShotX, ShotY: array[0..LastShot] of Integer;
    ShotActive: array[0..LastShot] of Boolean;
    Hits, Shields, NextLane, State: Byte;
    Quit: Boolean;
    Key: Char;

{$I H:/shooter/VIDEO.INC}

procedure DrawFrame;
var I: Byte;
begin
  PlaceSprite(ShipSlot, ShipTile, ShipX, ShipY);
  PlaceSprite(EnemySlot, EnemyTile, EnemyX, EnemyY);
  for I := 0 to LastShot do
    if ShotActive[I] then PlaceSprite(FirstShot + I, ShotTile, ShotX[I], ShotY[I])
    else HideSprite(FirstShot + I);
  for I := 0 to HitsToWin - 1 do
    if I < Hits then PlaceSprite(FirstMarker + I, MarkerOnTile, 8 + I * 18, 4)
    else PlaceSprite(FirstMarker + I, MarkerOffTile, 8 + I * 18, 4);
  for I := 0 to StartingShields - 1 do
    if I < Shields then PlaceSprite(FirstShield + I, ShipTile, 258 + I * 18, 4)
    else HideSprite(FirstShield + I);
  RenderSprites
end;

procedure StartEnemy;
begin
  EnemyX := EnemyStartX;
  EnemyY := LaneOrder[NextLane];
  NextLane := (NextLane + 1) mod 6
end;

procedure ResetRound;
var I: Byte;
begin
  ShipY := ShipStartY;
  NextLane := 0;
  StartEnemy;
  for I := 0 to LastShot do ShotActive[I] := False;
  Hits := 0;
  Shields := StartingShields;
  State := Playing
end;

procedure Fire;
var I: Byte;
begin
  for I := 0 to LastShot do
    if not ShotActive[I] then
    begin
      { Shot pixels begin five pixels into the tile. }
      ShotX[I] := ShipX + 9;
      ShotY[I] := ShipY;
      ShotActive[I] := True;
      Exit
    end
end;

procedure PollInput;
begin
  if KeyPressed then
  begin
    Read(Kbd, Key);
    if (Key = 'w') and (ShipY - ShipStep >= TopEdge) then ShipY := ShipY - ShipStep;
    if (Key = 's') and (ShipY + ShipStep <= BottomEdge) then ShipY := ShipY + ShipStep;
    if Key = ' ' then Fire;
    if Key = 'q' then Quit := True
  end
end;

procedure UpdateRound;
var I: Byte;
    EnemyHit: Boolean;
begin
  EnemyX := EnemyX - EnemySpeed;
  EnemyHit := False;
  for I := 0 to LastShot do
    if ShotActive[I] then
    begin
      ShotX[I] := ShotX[I] + ShotSpeed;
      if (ShotX[I] + 5 <= EnemyX + 13)
          and (ShotX[I] + 10 >= EnemyX + 1)
          and (ShotY[I] + 7 <= EnemyY + 13)
          and (ShotY[I] + 8 >= EnemyY + 2) then
      begin
        ShotActive[I] := False;
        EnemyHit := True
      end
      else if ShotX[I] + 5 >= ScreenWidth then ShotActive[I] := False
    end;
  if EnemyHit then
  begin
    Hits := Hits + 1;
    if Hits = HitsToWin then State := Won
    else StartEnemy
  end
  else if EnemyX <= ShipX then
  begin
    Shields := Shields - 1;
    if Shields = 0 then State := Lost
    else StartEnemy
  end;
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
  WriteLn(Con, 'Three hits win. Each enemy that gets through costs a shield.');
  WriteLn(Con, 'Hits are on the left. Shields are on the right.');
  WriteLn(Con, 'Press R to start or Q to quit.');
  repeat Read(Kbd, Key) until (Key = 'r') or (Key = 'q');
  Quit := Key = 'q';
  while not Quit do
  begin
    RunRound;
    if not Quit then
    begin
      if State = Won then WriteLn(Con, 'You won!')
      else WriteLn(Con, 'All shields lost.');
      WriteLn(Con, 'Hits: ', Hits, '. R restarts. Q quits.');
      repeat Read(Kbd, Key) until (Key = 'r') or (Key = 'q');
      Quit := Key = 'q'
    end
  end;
  WriteLn('Flight closed.')
end.
