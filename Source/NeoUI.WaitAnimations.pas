{*******************************************************************************
  ISFramework - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.WaitAnimations;

interface

uses
   System.SysUtils, System.Classes, System.UITypes, NeoUI.SVG, FMX.Graphics;

type
   TNeoWaitAnimations = class
      public
         class function CircleSpin     (aColor: TAlphaColor): String;
         class function ThreeDotsBounce(aColor: TAlphaColor): String;
         class function WindowsRing    (aColor: TAlphaColor): String;
         class function Pulse          (aColor: TAlphaColor): String;
         class function Wave           (aColor: TAlphaColor): String;
         class function DualRing       (aColor: TAlphaColor): String;
         class function Clock          (aColor: TAlphaColor): String;
         class function Gear           (aColor: TAlphaColor): String;
         class function FadingGrid     (aColor: TAlphaColor): String;
         class function InfinityLoop   (aColor: TAlphaColor): String;
      end;

implementation

{ TNeoWaitAnimations }

class function TNeoWaitAnimations.CircleSpin(aColor: TAlphaColor): String;
begin
Result := TNeoSVG.New
   .SetSize(100, 100)
   .SetViewBox(0, 0, 100, 100)
   .AddGroup('spinner')
      .SetAttr('transform-origin', '50 50')
      .AddCircle(50, 50, 40)
         .SetFill('none')
         .SetStroke(aColor)
         .SetThickness(4)
         .SetStrokeDashArray([80, 170]) // 80 drawn, 170 gap
         .SetStrokeLineCap('round')
      .EndGroup
      .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('0 50 50', '360 50 50')
         .SetAnimateDuration('1s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform
   .EndGroup
   .SaveToString;
end;

class function TNeoWaitAnimations.ThreeDotsBounce(aColor: TAlphaColor): String;
begin
Result := TNeoSVG.New
   .SetSize(100, 100)
   .SetViewBox(0, 0, 100, 100)
   // Dot 1
   .AddCircle(20, 50, 10)
      .SetFill(aColor)
      .BeginAnimate('cy')
         .SetAnimateValues('50;25;50;50') 
         .SetAnimateKeyTimes('0;0.3;0.6;1')
         .SetAnimateDuration('1.2s')
         .SetAnimateBegin('0s')
         .SetAnimateRepeatCount('indefinite')
         .SetAnimateCalcMode('spline')
         .SetAnimateKeySplines('0.33 0 0.67 1; 0.33 0 0.67 1; 0 0 1 1')
      .EndAnimate
   // Dot 2
   .AddCircle(50, 50, 10)
      .SetFill(aColor)
      .BeginAnimate('cy')
         .SetAnimateValues('50;25;50;50') 
         .SetAnimateKeyTimes('0;0.3;0.6;1')
         .SetAnimateDuration('1.2s')
         .SetAnimateBegin('0.2s')
         .SetAnimateRepeatCount('indefinite')
         .SetAnimateCalcMode('spline')
         .SetAnimateKeySplines('0.33 0 0.67 1; 0.33 0 0.67 1; 0 0 1 1')
      .EndAnimate
   // Dot 3
   .AddCircle(80, 50, 10)
      .SetFill(aColor)
      .BeginAnimate('cy')
         .SetAnimateValues('50;25;50;50') 
         .SetAnimateKeyTimes('0;0.3;0.6;1')
         .SetAnimateDuration('1.2s')
         .SetAnimateBegin('0.4s')
         .SetAnimateRepeatCount('indefinite')
         .SetAnimateCalcMode('spline')
         .SetAnimateKeySplines('0.33 0 0.67 1; 0.33 0 0.67 1; 0 0 1 1')
      .EndAnimate
   .SaveToString;
end;

class function TNeoWaitAnimations.WindowsRing(aColor: TAlphaColor): String;
Var
   LI : Integer;
begin
// Windows-style loading ring
with TNeoSVG.New do
   begin
   SetSize(100, 100);
   SetViewBox(0, 0, 100, 100);

   for LI := 0 to 4 do
      AddGroup('dot' + LI.ToString)
         // Static rotation for Preview (Design Time). 
         // Runtime animation overwrites this because it is not additive.
         .SetAttr('transform', 'rotate(' + (LI * 72).ToString + ' 50 50)')
         .BeginAnimateTransform('rotate')
            .SetAnimateValues('0 50 50; 360 50 50; 720 50 50')
            .SetAnimateKeyTimes('0;0.5;1')
            .SetAnimateDuration('3s')
            .SetAnimateBegin(FloatToStr(LI * 0.15, TFormatSettings.Invariant) + 's') 
            .SetAnimateRepeatCount('indefinite')
            .SetAnimateCalcMode('spline')
            .SetAnimateKeySplines('0.5 0 0.5 1; 0.5 0 0.5 1')
         .EndAnimateTransform
         .AddCircle(50, 10, 5) 
            .SetFill(aColor)
            .SetAttr('opacity', '1') 
      .EndGroup;

   Result := SaveToString;
   end;
end;

class function TNeoWaitAnimations.Pulse(aColor: TAlphaColor): String;
begin
Result := TNeoSVG.New
   .SetSize(100, 100)
   .SetViewBox(0, 0, 100, 100)
   .AddCircle(50, 50, 10)
      .SetFill(aColor)
      .SetStroke(aColor)
      .BeginAnimate('r')
         .SetAnimateValues('10; 45')
         .SetAnimateDuration('1s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimate
      .BeginAnimate('opacity')
         .SetAnimateValues('1; 0')
         .SetAnimateDuration('1s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimate
   .SaveToString;
end;

class function TNeoWaitAnimations.Wave(aColor: TAlphaColor): String;
Var
   LI : Integer;
begin
with TNeoSVG.New do
   begin
   SetSize(100, 100);
   SetViewBox(0, 0, 100, 100);

   for LI := 0 to 4 do
      AddRect(15 + (LI * 15), 30, 10, 40)
         .SetFill(aColor)
         .SetAttr('rx', '3') // Rounded corners
         .SetAttr('ry', '3')
         .BeginAnimate('height')
            .SetAnimateValues('30; 70; 30')
            .SetAnimateDuration('1s')
            .SetAnimateBegin(FormatFloat('0.0', LI * 0.1, TFormatSettings.Invariant) + 's')
            .SetAnimateRepeatCount('indefinite')
            .SetAnimateCalcMode('spline')
            .SetAnimateKeySplines('0.45 0 0.55 1; 0.45 0 0.55 1')
         .EndAnimate
         .BeginAnimate('y')
            .SetAnimateValues('30; 15; 30')
            .SetAnimateDuration('1s')
            .SetAnimateBegin(FormatFloat('0.0', LI * 0.1, TFormatSettings.Invariant) + 's')
            .SetAnimateRepeatCount('indefinite')
            .SetAnimateCalcMode('spline')
            .SetAnimateKeySplines('0.45 0 0.55 1; 0.45 0 0.55 1')
         .EndAnimate;

   Result := SaveToString;
   end;
end;

class function TNeoWaitAnimations.DualRing(aColor: TAlphaColor): String;
begin
Result := TNeoSVG.New
   .SetSize(100, 100)
   .SetViewBox(0, 0, 100, 100)

   // Outer Ring
   .AddCircle(50, 50, 40)
      .SetFill('none')
      .SetStroke(aColor)
      .SetThickness(4)
      .SetStrokeDashArray([80, 100])
      .SetAttr('opacity', '1')
      .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('0 50 50', '360 50 50')
         .SetAnimateDuration('1.5s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform

   // Inner Ring (Reverse)
   .AddCircle(50, 50, 25)
      .SetFill('none')
      .SetStroke(aColor)
      .SetThickness(4)
      .SetStrokeDashArray([50, 50])
      .SetAttr('opacity', '0.7')
       .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('360 50 50', '0 50 50')
         .SetAnimateDuration('1.5s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform
   .SaveToString;
end;

class function TNeoWaitAnimations.Clock(aColor: TAlphaColor): String;
begin
Result := TNeoSVG.New
   .SetSize(100, 100)
   .SetViewBox(0, 0, 100, 100)
   // Frame
   .AddCircle(50, 50, 45)
      .SetFill('none')
      .SetStroke(aColor)
      .SetThickness(4)
   // Hour Hand
   .AddLine(50, 50, 50, 25)
      .SetStroke(aColor)
      .SetThickness(4)
      .SetStrokeLineCap('round')
      .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('0 50 50', '360 50 50')
         .SetAnimateDuration('6s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform
   // Minute Hand (Faster)
   .AddLine(50, 50, 50, 15)
      .SetStroke(aColor)
      .SetThickness(3)
      .SetStrokeLineCap('round')
      .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('0 50 50', '360 50 50')
         .SetAnimateDuration('1s')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform
   // Center Dot
   .AddCircle(50, 50, 3)
      .SetFill(aColor)
   .SaveToString;
end;

class function TNeoWaitAnimations.Gear(aColor: TAlphaColor): String;
begin
with TNeoSVG.New do
   begin
   SetSize(100, 100);
   SetViewBox(0, 0, 24, 24); // Material Icon standard size
   
   AddGroup('gear_body')
      .BeginAnimateTransform('rotate')
         .SetAnimateFromTo('0 12 12', '360 12 12') // Rotate around center 12,12
         .SetAnimateDuration('3s') // Slightly faster
         .SetAnimateRepeatCount('indefinite')
      .EndAnimateTransform
      
      .AddPath('M12,8A4,4 0 0,1 16,12A4,4 0 0,1 12,16A4,4 0 0,1 8,12A4,4 0 0,1 12,8M12,10A2,2 0 0,0 10,12A2,2 0 0,0 12,14A2,2 0 0,0 14,12A2,2 0 0,0 12,10'+
              'M10,22C9.75,22 9.54,21.82 9.5,21.58L9.13,18.93C8.5,18.68 7.96,18.34 7.44,17.94L4.95,18.95C4.73,19.03 4.46,18.95 4.34,18.73L2.34,15.27C2.21,15.05 2.27,14.78 2.46,14.63'+
              'L4.57,12.97L4.5,12L4.57,11L2.46,9.37C2.27,9.22 2.21,8.95 2.34,8.73L4.34,5.27C4.46,5.05 4.73,4.96 4.95,5.05L7.44,6.05C7.96,5.66 8.5,5.32 9.13,5.07L9.5,2.42'+
              'C9.54,2.18 9.75,2 10,2H14C14.25,2 14.46,2.18 14.5,2.42L14.87,5.07C15.5,5.32 16.04,5.66 16.56,6.05L19.05,5.05C19.27,4.96 19.54,5.05 19.66,5.27L21.66,8.73'+
              'C21.79,8.95 21.73,9.22 21.54,9.37L19.43,11L19.5,12L19.43,13L21.54,14.63C21.73,14.78 21.79,15.05 21.66,15.27L19.66,18.73C19.54,18.95 19.27,19.04 19.05,18.95'+
              'L16.56,17.95C16.04,18.34 15.5,18.68 14.87,18.93L14.5,21.58C14.46,21.82 14.25,22 14,22H10M11.25,4L10.88,6.61C9.68,6.86 8.62,7.5 7.85,8.39L5.44,7.35L4.69,8.65'+
              'L6.8,10.2C6.4,11.37 6.4,12.64 6.8,13.8L4.68,15.36L5.43,16.66L7.86,15.62C8.63,16.5 9.68,17.14 10.87,17.38L11.24,20H12.76L13.13,17.39C14.32,17.14 15.37,16.5 16.14,15.62'+
              'L18.57,16.66L19.32,15.36L17.2,13.81C17.6,12.64 17.6,11.37 17.2,10.2L19.31,8.65L18.56,7.35L16.15,8.39C15.38,7.5 14.32,6.86 13.12,6.62L12.75,4H11.25Z')
         .SetFill(aColor)
         .SetThickness(1);

   EndGroup; 

   Result := SaveToString;
   end;
end;

class function TNeoWaitAnimations.FadingGrid(aColor: TAlphaColor): String;
Var
   LRow : Integer;
   LCol : Integer;
begin
with TNeoSVG.New do
   begin
   SetSize(100, 100);
   SetViewBox(0, 0, 100, 100);

   for LRow := 0 to 2 do
      for LCol := 0 to 2 do
         AddRect(20 + (LCol * 22), 20 + (LRow * 22), 18, 18)
            .SetFill(aColor)
            .BeginAnimate('opacity')
               .SetAnimateValues('1; 0.2; 1')
               .SetAnimateDuration('1s')
               .SetAnimateBegin(((LRow * 3 + LCol) * 0.1).ToString + 's') // Staggered delay
               .SetAnimateRepeatCount('indefinite')
            .EndAnimate;

   Result := SaveToString;
   end;
end;

class function TNeoWaitAnimations.InfinityLoop(aColor: TAlphaColor): String;
begin
with TNeoSVG.New do
   begin
   SetSize(300, 150);
   SetViewBox(0, 0, 300, 150);

   AddPath('M275 75c0 31-27 50-50 50-58 0-92-100-150-100-28 0-50 22-50 50s23 50 50 50c58 0 92-100 150-100 24 0 50 19 50 50Z')
      .SetFill('none')
      .SetStroke(aColor)
      .SetThickness(15)
      .SetStrokeLineCap('round')
      .SetStrokeDashArray([300, 385])
      .BeginAnimate('stroke-dashoffset')
         .SetAnimateValues('685; -685')
         .SetAnimateDuration('2s')
         .SetAnimateCalcMode('spline')
         .SetAnimateKeySplines('0 0 1 1')
         .SetAnimateRepeatCount('indefinite')
      .EndAnimate;

   Result := SaveToString;
   end;
end;

end.
