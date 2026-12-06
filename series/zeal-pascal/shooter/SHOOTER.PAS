program BeaconDefender;

const ScreenWidth = 320;
      SpriteBias = 16; { hardware coordinate offset }
      ShipX = 24;
      ShipStartY = 112;
      LaneStep = 48;
      TopLane = 64;
      BottomLane = 160;
      EnemyStartX = 288;
      BaseEnemySpeed = 5;
      ShotSpeed = 40;
      FireInterval = 2;
      LastShot = 3;
      LastEnemy = 1;
      HitsToWin = 5;
      StartingShields = 3;
      ImpactHold = 5;
      SpawnGap = 8;

      ShipTile = 1;
      EnemyTile = 2;
      ShotTile = 3;
      MarkerOffTile = 4;
      MarkerOnTile = 5;

      ShipSlot = 0;
      FirstEnemy = 1;
      FirstShot = 3;
      FirstMarker = 7;
      FirstShield = 12;
      ImpactSlot = 15;

      Playing = 0;
      Won = 1;
      Lost = 2;

      LaneOrder: array[0..5] of Byte = (112, 64, 160, 112, 160, 64);

{$I H:/shooter/ART.INC}

var ShipY: Integer;
    EnemyX, EnemyY: array[0..LastEnemy] of Integer;
    EnemyDelay: array[0..LastEnemy] of Byte;
    ShotX, ShotY: array[0..LastShot] of Integer;
    ShotActive: array[0..LastShot] of Boolean;
    Hits, Shields, NextLane, State, Cooldown, ImpactFrames, EnemySpeed: Byte;
    FireQueued, Quit: Boolean;
    Key: Char;

{$I H:/shooter/VIDEO.INC}

procedure DrawHud;
var I: Byte;
begin
  for I := 0 to HitsToWin - 1 do
    if I < Hits then PlaceSprite(FirstMarker + I, MarkerOnTile, 8 + I * 18, 4)
    else PlaceSprite(FirstMarker + I, MarkerOffTile, 8 + I * 18, 4);
  for I := 0 to StartingShields - 1 do
    if I < Shields then PlaceSprite(FirstShield + I, ShipTile, 258 + I * 18, 4)
    else HideSprite(FirstShield + I)
end;

procedure DrawFrame;
var I: Byte;
begin
  for I := 0 to LastEnemy do
    if EnemyDelay[I] = 0 then
      PlaceSprite(FirstEnemy + I, EnemyTile, EnemyX[I], EnemyY[I]);
  for I := 0 to LastShot do
    if ShotActive[I] then PlaceSprite(FirstShot + I, ShotTile, ShotX[I], ShotY[I]);
  RenderSprites
end;

procedure StartEnemy(I: Byte);
begin
  EnemyX[I] := EnemyStartX;
  EnemyY[I] := LaneOrder[NextLane];
  EnemyDelay[I] := 0;
  NextLane := (NextLane + 1) mod 6
end;

procedure ResetRound;
var I: Byte;
begin
  ShipY := ShipStartY;
  NextLane := 0;
  StartEnemy(0);
  EnemyDelay[1] := 18;
  for I := 0 to LastShot do ShotActive[I] := False;
  Hits := 0;
  EnemySpeed := BaseEnemySpeed;
  Shields := StartingShields;
  Cooldown := 0;
  ImpactFrames := 0;
  FireQueued := False;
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
      Cooldown := FireInterval;
      FireQueued := False;
      Exit
    end
end;

procedure PollInput;
var PreviousY: Integer;
begin
  if KeyPressed then
  begin
    PreviousY := ShipY;
    Read(Kbd, Key);
    if (Key = 'w') and (ShipY > TopLane) then ShipY := ShipY - LaneStep;
    if (Key = 's') and (ShipY < BottomLane) then ShipY := ShipY + LaneStep;
    if ShipY <> PreviousY then PlaceSprite(ShipSlot, ShipTile, ShipX, ShipY);
    if Key = ' ' then FireQueued := True;
    if Key = 'q' then Quit := True
  end;
  if Cooldown > 0 then Cooldown := Cooldown - 1;
  if FireQueued and (Cooldown = 0) and not Quit then Fire
end;

procedure UpdateRound;
var Shot, Enemy, PreviousHits, PreviousShields: Byte;
    Speed, PreviousX: Integer;
begin
  if ImpactFrames > 0 then
  begin
    ImpactFrames := ImpactFrames - 1;
    if ImpactFrames = 0 then HideSprite(ImpactSlot)
  end;
  PreviousHits := Hits;
  PreviousShields := Shields;
  Speed := EnemySpeed;
  for Enemy := 0 to LastEnemy do
    if EnemyDelay[Enemy] = 0 then EnemyX[Enemy] := EnemyX[Enemy] - Speed
    else
    begin
      EnemyDelay[Enemy] := EnemyDelay[Enemy] - 1;
      if EnemyDelay[Enemy] = 0 then StartEnemy(Enemy)
    end;
  for Shot := 0 to LastShot do
    if ShotActive[Shot] then
    begin
      PreviousX := ShotX[Shot];
      ShotX[Shot] := PreviousX + ShotSpeed;
      for Enemy := 0 to LastEnemy do
        { Check the whole swept distance, including the enemy's movement. }
        if ShotActive[Shot] and (EnemyDelay[Enemy] = 0)
            and (PreviousX + 5 <= EnemyX[Enemy] + Speed + 13)
            and (ShotX[Shot] + 10 >= EnemyX[Enemy] + 1)
            and (ShotY[Shot] + 7 <= EnemyY[Enemy] + 13)
            and (ShotY[Shot] + 8 >= EnemyY[Enemy] + 2) then
        begin
          ShotActive[Shot] := False;
          EnemyDelay[Enemy] := SpawnGap;
          HideSprite(FirstEnemy + Enemy);
          PlaceSprite(ImpactSlot, MarkerOnTile, EnemyX[Enemy], EnemyY[Enemy]);
          ImpactFrames := ImpactHold;
          if Hits < HitsToWin then Hits := Hits + 1
        end;
      if ShotX[Shot] + 5 >= ScreenWidth then ShotActive[Shot] := False;
      if not ShotActive[Shot] then HideSprite(FirstShot + Shot)
    end;
  if Hits = HitsToWin then State := Won
  else
    for Enemy := 0 to LastEnemy do
      if (EnemyDelay[Enemy] = 0) and (EnemyX[Enemy] <= ShipX) then
      begin
        EnemyDelay[Enemy] := SpawnGap;
        HideSprite(FirstEnemy + Enemy);
        if Shields > 0 then Shields := Shields - 1;
        if Shields = 0 then State := Lost
      end;
  if Hits <> PreviousHits then EnemySpeed := BaseEnemySpeed + (Hits shr 1);
  if (Hits <> PreviousHits) or (Shields <> PreviousShields) then DrawHud
end;

procedure RunRound;
var Frame: Byte;
begin
  ResetRound;
  SetUpGraphics;
  PlaceSprite(ShipSlot, ShipTile, ShipX, ShipY);
  DrawHud;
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
    for Frame := 1 to 12 do
    begin
      BeginFrame;
      EndFrame
    end;
  RestoreVideo
end;

begin
  WriteLn(Con, 'Beacon Defender');
  WriteLn(Con, 'W/S switch lanes. Tap Space to fire. Q quits.');
  WriteLn(Con, 'Five hits win. Each enemy that gets through costs a shield.');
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
