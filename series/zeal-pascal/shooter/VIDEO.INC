var SpriteBytes: array[0..127] of Byte;
    SavedPalette: array[0..511] of Byte;
    SavedScroll: array[0..7] of Byte;
    SavedMode, SavedScreen, SavedDevice: Byte;

{ ZVB transfer routine from Zeal Pascal revision 2b4356c.
  Copyright 2024-2026 Zeal 8-bit Computer. Apache-2.0.
  See ZVB-NOTICE.md. The bounded transfer restores page zero
  and the interrupt state before it returns. }
procedure VRAMTransfer(Page: Byte; Offset: Word; var Buffer; Count: Word;
  Add, Flags: Byte);
begin
  Inline(
    $DD/$6E/$0A/$DD/$66/$0B/$DD/$5E/$0C/$DD/$56/$0D/$DD/$4E/
    $08/$DD/$46/$09/$ED/$57/$F5/$F3/$AF/$DB/$F0/$F5/$DD/$7E/
    $0E/$D3/$F0/$78/$B1/$28/$3F/$DD/$7E/$04/$E6/$FE/$28/$06/
    $FE/$02/$20/$34/$18/$06/$DD/$7E/$06/$B7/$20/$2C/$E5/$60/
    $69/$19/$38/$25/$7C/$FE/$40/$38/$06/$20/$1E/$7D/$B7/$20/
    $1A/$E1/$DD/$7E/$04/$E6/$02/$20/$04/$ED/$B0/$18/$5E/$DD/
    $7E/$06/$EB/$5F/$73/$23/$0B/$78/$B1/$20/$F9/$18/$50/$E1/
    $78/$B1/$28/$4B/$DD/$CB/$04/$5E/$28/$04/$1A/$77/$18/$2D/
    $DD/$CB/$04/$56/$28/$0E/$7B/$E6/$01/$DD/$BE/$06/$28/$03/
    $1A/$18/$1B/$7E/$18/$18/$DD/$CB/$04/$4E/$20/$0F/$7E/$B7/
    $20/$06/$DD/$CB/$04/$46/$20/$08/$DD/$86/$06/$18/$03/$DD/
    $7E/$06/$12/$23/$13/$0B/$7A/$FE/$40/$20/$BD/$16/$00/$DD/
    $34/$0E/$DD/$7E/$0E/$D3/$F0/$18/$B1/$F1/$D3/$F0/$C1/$CB/
    $51/$28/$01/$FB)
end;


procedure SetUpGraphics;
var I: Integer;
begin
  SavedMode := Port[$9C];
  SavedScreen := Port[$9D] and $80;
  SavedDevice := Port[$8E];
  for I := 0 to 7 do SavedScroll[I] := Port[$94 + I];
  VRAMTransfer($40, $0E00, SavedPalette, 512, 0, 8);
  Port[$9D] := 0;
  Port[$9C] := 7; { 320x240 with packed 4-bit tiles }
  for I := 0 to 7 do Port[$94 + I] := 0;
  VRAMTransfer($40, 0, SpriteBytes, 3200, 0, 2);
  VRAMTransfer($40, $1000, SpriteBytes, 3200, 0, 2);
  VRAMTransfer($40, $2800, SpriteBytes, 1024, 0, 2);
  VRAMTransfer($40, $0E00, ShooterPalette, SizeOf(ShooterPalette), 0, 0);
  VRAMTransfer($44, 0, SpriteBytes, 128, 0, 2);
  VRAMTransfer($44, 128, ShooterTiles, SizeOf(ShooterTiles), 0, 0);
  for I := 0 to SizeOf(SpriteBytes) - 1 do SpriteBytes[I] := 0
end;

procedure RestoreVideo;
var I: Integer;
begin
  Port[$9D] := 0;
  VRAMTransfer($40, $2800, SpriteBytes, 1024, 0, 2);
  VRAMTransfer($40, $0E00, SavedPalette, 512, 0, 0);
  for I := 0 to 7 do Port[$94 + I] := SavedScroll[I];
  Port[$9C] := SavedMode;
  Port[$9D] := SavedScreen;
  Port[$8E] := 0;
  VRAMTransfer($40, 0, SpriteBytes, 3200, 0, 2);
  VRAMTransfer($40, $1000, SpriteBytes, 3200, Port[$A5], 2);
  Port[$A3] := 0;
  Port[$A4] := 0;
  Port[$A1] := 0;
  Port[$A2] := 0;
  Port[$8E] := SavedDevice
end;

procedure PlaceSprite(Slot, Tile: Byte; X, Y: Integer);
var I: Byte;
begin
  I := Slot * 8;
  SpriteBytes[I] := Byte(Y + SpriteBias);
  SpriteBytes[I + 1] := 0;
  SpriteBytes[I + 2] := Byte(X + SpriteBias);
  SpriteBytes[I + 3] := Byte((X + SpriteBias) shr 8);
  SpriteBytes[I + 4] := Tile
end;

procedure HideSprite(Slot: Byte);
var I: Byte;
begin
  I := Slot * 8;
  SpriteBytes[I] := 0;
  SpriteBytes[I + 2] := 0;
  SpriteBytes[I + 3] := 0
end;

procedure ShowScreen;
begin
  Port[$9D] := $80
end;

procedure BeginFrame;
begin
  while (Port[$9D] and 2) = 0 do begin end
end;

procedure EndFrame;
begin
  while (Port[$9D] and 2) <> 0 do begin end
end;

procedure RenderSprites;
begin
  VRAMTransfer($40, $2800, SpriteBytes, SizeOf(SpriteBytes), 0, 0)
end;
