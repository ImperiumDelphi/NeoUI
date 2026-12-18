unit NeoUI.Shapes.Material;

interface

Uses
   System.Types, System.Math,
   NeoUI.Shapes.Math, NeoUI.Shapes.Polygon;

Type
   TNeoMaterialShapes = Class
   Public
      // Básicos & Geométricos
      Class Function Circle: TNeoRoundedPolygon;
      Class Function Square(const aSmoothing: Single = 0.6): TNeoRoundedPolygon;
      Class Function Slanted: TNeoRoundedPolygon;
      Class Function Arch: TNeoRoundedPolygon;
      Class Function Semicircle: TNeoRoundedPolygon;
      Class Function Oval: TNeoRoundedPolygon;
      Class Function Pill: TNeoRoundedPolygon;
      Class Function Triangle: TNeoRoundedPolygon;
      Class Function Arrow: TNeoRoundedPolygon;
      Class Function Fan: TNeoRoundedPolygon;

      // Polígonos & Diamantes
      Class Function Diamond: TNeoRoundedPolygon;
      Class Function Clamshell: TNeoRoundedPolygon;
      Class Function Pentagon: TNeoRoundedPolygon;
      Class Function Gem: TNeoRoundedPolygon;

      // Expressivos (Cookies & Stars)
      Class Function Sunny: TNeoRoundedPolygon;
      Class Function VerySunny: TNeoRoundedPolygon;
      Class Function Cookie4: TNeoRoundedPolygon;
      Class Function Cookie6: TNeoRoundedPolygon;
      Class Function Cookie7: TNeoRoundedPolygon;
      Class Function Cookie9: TNeoRoundedPolygon;
      Class Function Cookie12: TNeoRoundedPolygon;
      Class Function Clover4: TNeoRoundedPolygon;
      Class Function Clover8: TNeoRoundedPolygon;
      Class Function Burst: TNeoRoundedPolygon;
      Class Function SoftBurst: TNeoRoundedPolygon;
      Class Function Boom: TNeoRoundedPolygon;
      Class Function SoftBoom: TNeoRoundedPolygon;
      Class Function Flower: TNeoRoundedPolygon;
      Class Function Puffy: TNeoRoundedPolygon;
      Class Function PuffyDiamond: TNeoRoundedPolygon;
      Class Function Ghostish: TNeoRoundedPolygon;
      Class Function PixelCircle: TNeoRoundedPolygon;
      Class Function PixelTriangle: TNeoRoundedPolygon;

      // Extras
      Class Function Heart: TNeoRoundedPolygon;
   End;

implementation

{ TNeoMaterialShapes }

{ TNeoMaterialShapes }

Class Function TNeoMaterialShapes.Arch : TNeoRoundedPolygon;
Var
   LRoundings : TArray<TNeoCornerRounding>;
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LRoundings := [TNeoCornerRounding.Create(1.0), TNeoCornerRounding.Create(1.0), TNeoCornerRounding.Create(0.2), TNeoCornerRounding.Create(0.2)];
LTemp1      := TNeoShapes.Rectangle(LRoundings, 1.0, 1.0, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Rotate(-135, 0.5, 0.5));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.Arrow : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500,  0.892, TNeoCornerRounding.Create(0.313)),
   TNeoPointNRound.Create(-0.216, 1.050, TNeoCornerRounding.Create(0.207)),
   TNeoPointNRound.Create(0.499, -0.160, TNeoCornerRounding.Create(0.215, 1.000)),
   TNeoPointNRound.Create(1.225,  1.060, TNeoCornerRounding.Create(0.211))];
LTemp := TNeoShapes.Custom(LPoints, 1);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Boom : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.457,  0.296, TNeoCornerRounding.Create(0.007)),
   TNeoPointNRound.Create(0.500, -0.051, TNeoCornerRounding.Create(0.007))];
LTemp := TNeoShapes.Custom(LPoints, 15);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Burst : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, -0.006, TNeoCornerRounding.Create(0.006)),
   TNeoPointNRound.Create(0.592,  0.158, TNeoCornerRounding.Create(0.006))];
LTemp := TNeoShapes.Custom(LPoints, 12);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Circle : TNeoRoundedPolygon;
Var
   LTemp : TNeoRoundedPolygon;
Begin
LTemp := TNeoShapes.Circle(10, 1.0, 0.5, 0.5);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Clamshell : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.171, 0.841, TNeoCornerRounding.Create(0.159)),
   TNeoPointNRound.Create(-0.020, 0.500, TNeoCornerRounding.Create(0.140)),
   TNeoPointNRound.Create(0.170, 0.159, TNeoCornerRounding.Create(0.159))];
LTemp := TNeoShapes.Custom(LPoints, 2);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Clover4 : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [TNeoPointNRound.Create(0.500, 0.074), TNeoPointNRound.Create(0.725, -0.099, TNeoCornerRounding.Create(0.476))];
LTemp := TNeoShapes.Custom(LPoints, 4, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Clover8 : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [TNeoPointNRound.Create(0.500, 0.036), TNeoPointNRound.Create(0.758, -0.101, TNeoCornerRounding.Create(0.209))];
LTemp := TNeoShapes.Custom(LPoints, 8);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Cookie12 : TNeoRoundedPolygon;
Var
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LTemp1 := TNeoShapes.Star(TNeoCornerRounding.Create(0.5), 12, 1.0, 0.8, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Rotate(-90, 0.5, 0.5));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.Cookie4 : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(1.237, 1.236, TNeoCornerRounding.Create(0.258)),
   TNeoPointNRound.Create(0.500, 0.918, TNeoCornerRounding.Create(0.233))];
LTemp := TNeoShapes.Custom(LPoints, 4);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Cookie6 : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.723, 0.884, TNeoCornerRounding.Create(0.394)),
   TNeoPointNRound.Create(0.500, 1.099, TNeoCornerRounding.Create(0.398))];
LTemp := TNeoShapes.Custom(LPoints, 6);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Cookie7 : TNeoRoundedPolygon;
Var
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LTemp1 := TNeoShapes.Star(TNeoCornerRounding.Create(0.5), 7, 1.0, 0.75, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Rotate(-90, 0.5, 0.5));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.Cookie9 : TNeoRoundedPolygon;
Var
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LTemp1 := TNeoShapes.Star(TNeoCornerRounding.Create(0.5), 9, 1.0, 0.8, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Rotate(-90, 0.5, 0.5));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.Diamond : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 1.096, TNeoCornerRounding.Create(0.151, 0.524)),
   TNeoPointNRound.Create(0.040, 0.500, TNeoCornerRounding.Create(0.159))];
LTemp := TNeoShapes.Custom(LPoints, 2);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Fan : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(1.004,  1.000, TNeoCornerRounding.Create(0.148, 0.417)),
   TNeoPointNRound.Create(0.000,  1.000, TNeoCornerRounding.Create(0.151)),
   TNeoPointNRound.Create(0.000, -0.003, TNeoCornerRounding.Create(0.148)),
   TNeoPointNRound.Create(0.978,  0.020, TNeoCornerRounding.Create(0.803))];
LTemp := TNeoShapes.Custom(LPoints, 1);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Flower : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.370, 0.187),
   TNeoPointNRound.Create(0.416, 0.049, TNeoCornerRounding.Create(0.381)),
   TNeoPointNRound.Create(0.479, 0.001, TNeoCornerRounding.Create(0.095))];
LTemp := TNeoShapes.Custom(LPoints, 8, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Ghostish : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 0.000, TNeoCornerRounding.Create(1.000)),
   TNeoPointNRound.Create(1.000, 0.000, TNeoCornerRounding.Create(1.000)),
   TNeoPointNRound.Create(1.000, 1.140, TNeoCornerRounding.Create(0.254, 0.106)),
   TNeoPointNRound.Create(0.575, 0.906, TNeoCornerRounding.Create(0.253))];
LTemp := TNeoShapes.Custom(LPoints, 1, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Gem : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.499,  1.023, TNeoCornerRounding.Create(0.241, 0.778)),
   TNeoPointNRound.Create(-0.005, 0.792, TNeoCornerRounding.Create(0.208)),
   TNeoPointNRound.Create(0.073,  0.258, TNeoCornerRounding.Create(0.228)),
   TNeoPointNRound.Create(0.433, -0.000, TNeoCornerRounding.Create(0.491))];
LTemp := TNeoShapes.Custom(LPoints, 1, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Heart : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 0.268, TNeoCornerRounding.Create(0.016)),
   TNeoPointNRound.Create(0.792, -0.066, TNeoCornerRounding.Create(0.958)),
   TNeoPointNRound.Create(1.064, 0.276, TNeoCornerRounding.Create(1.000)),
   TNeoPointNRound.Create(0.501, 0.946, TNeoCornerRounding.Create(0.129))];
LTemp := TNeoShapes.Custom(LPoints, 1, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Oval : TNeoRoundedPolygon;
Var
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LTemp1 := TNeoShapes.Circle(10, 1.0, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Scale(1.0, 0.64));
   Try
      Result := LTemp2.Transformed(TNeoTransform.Rotate(-45, 0.5, 0.5)).Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.Pentagon : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, -0.009, TNeoCornerRounding.Create(0.172)),
   TNeoPointNRound.Create(1.030,  0.365, TNeoCornerRounding.Create(0.164)),
   TNeoPointNRound.Create(0.828,  0.970, TNeoCornerRounding.Create(0.169))];
LTemp := TNeoShapes.Custom(LPoints, 1, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.PixelCircle : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 0.000),
   TNeoPointNRound.Create(0.704, 0.000),
   TNeoPointNRound.Create(0.704, 0.065),
   TNeoPointNRound.Create(0.843, 0.065),
   TNeoPointNRound.Create(0.843, 0.148),
   TNeoPointNRound.Create(0.926, 0.148),
   TNeoPointNRound.Create(0.926, 0.296),
   TNeoPointNRound.Create(1.000, 0.296)];
LTemp := TNeoShapes.Custom(LPoints, 2, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.PixelTriangle : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.110, 0.500),
   TNeoPointNRound.Create(0.113, 0.000),
   TNeoPointNRound.Create(0.287, 0.000),
   TNeoPointNRound.Create(0.287, 0.087),
   TNeoPointNRound.Create(0.421, 0.087),
   TNeoPointNRound.Create(0.421, 0.170),
   TNeoPointNRound.Create(0.560, 0.170),
   TNeoPointNRound.Create(0.560, 0.265),
   TNeoPointNRound.Create(0.674, 0.265),
   TNeoPointNRound.Create(0.675, 0.344),
   TNeoPointNRound.Create(0.789, 0.344),
   TNeoPointNRound.Create(0.789, 0.439),
   TNeoPointNRound.Create(0.888, 0.439)];
LTemp := TNeoShapes.Custom(LPoints, 1, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Pill : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.961, 0.039, TNeoCornerRounding.Create(0.426)),
   TNeoPointNRound.Create(1.001, 0.428),
   TNeoPointNRound.Create(1.000, 0.609, TNeoCornerRounding.Create(1.000))];
LTemp := TNeoShapes.Custom(LPoints, 2, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Puffy : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 0.053),
   TNeoPointNRound.Create(0.545, -0.040, TNeoCornerRounding.Create(0.405)),
   TNeoPointNRound.Create(0.670, -0.035, TNeoCornerRounding.Create(0.426)),
   TNeoPointNRound.Create(0.717,  0.066, TNeoCornerRounding.Create(0.574)),
   TNeoPointNRound.Create(0.722,  0.128),
   TNeoPointNRound.Create(0.777,  0.002, TNeoCornerRounding.Create(0.360)),
   TNeoPointNRound.Create(0.914,  0.149, TNeoCornerRounding.Create(0.660)),
   TNeoPointNRound.Create(0.926,  0.289, TNeoCornerRounding.Create(0.660)),
   TNeoPointNRound.Create(0.881,  0.346),
   TNeoPointNRound.Create(0.940,  0.344, TNeoCornerRounding.Create(0.126)),
   TNeoPointNRound.Create(1.003,  0.437, TNeoCornerRounding.Create(0.255))];
LTemp1 := TNeoShapes.Custom(LPoints, 2, 0.5, 0.5, True);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Scale(1.0, 0.742));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.PuffyDiamond : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.870, 0.130, TNeoCornerRounding.Create(0.146)),
   TNeoPointNRound.Create(0.818, 0.357),
   TNeoPointNRound.Create(1.000, 0.332, TNeoCornerRounding.Create(0.853))];
LTemp := TNeoShapes.Custom(LPoints, 4, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Semicircle : TNeoRoundedPolygon;
Var
   LRoundings : TArray<TNeoCornerRounding>;
   LTemp      : TNeoRoundedPolygon;
Begin
LRoundings := [TNeoCornerRounding.Create(0.2), TNeoCornerRounding.Create(0.2), TNeoCornerRounding.Create(1.0), TNeoCornerRounding.Create(1.0)];
LTemp      := TNeoShapes.Rectangle(LRoundings, 1.6, 1.0, 0.5, 0.5);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Slanted : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.926,  0.970, TNeoCornerRounding.Create(0.189, 0.811)),
   TNeoPointNRound.Create(-0.021, 0.967, TNeoCornerRounding.Create(0.187, 0.057))];
LTemp := TNeoShapes.Custom(LPoints, 2);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.SoftBoom : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.733, 0.454),
   TNeoPointNRound.Create(0.839, 0.437, TNeoCornerRounding.Create(0.532)),
   TNeoPointNRound.Create(0.949, 0.449, TNeoCornerRounding.Create(0.439, 1.000)),
   TNeoPointNRound.Create(0.998, 0.478, TNeoCornerRounding.Create(0.174))];
LTemp := TNeoShapes.Custom(LPoints, 16, 0.5, 0.5, True);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.SoftBurst : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.193, 0.277, TNeoCornerRounding.Create(0.053)),
   TNeoPointNRound.Create(0.176, 0.055, TNeoCornerRounding.Create(0.053))];
LTemp := TNeoShapes.Custom(LPoints, 10);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Square(const aSmoothing : Single) : TNeoRoundedPolygon;
Var
   LTemp : TNeoRoundedPolygon;
Begin
LTemp := TNeoShapes.Rectangle(TNeoCornerRounding.Create(0.3, aSmoothing), 1.0, 1.0, 0.5, 0.5);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Sunny : TNeoRoundedPolygon;
Var
   LTemp : TNeoRoundedPolygon;
Begin
LTemp := TNeoShapes.Star(TNeoCornerRounding.Create(0.15), 8, 1.0, 0.8, 0.5, 0.5);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

Class Function TNeoMaterialShapes.Triangle : TNeoRoundedPolygon;
Var
   LTemp1, LTemp2 : TNeoRoundedPolygon;
Begin
LTemp1 := TNeoRoundedPolygon.Create(3, TNeoCornerRounding.Create(0.2), 1.0, 0.5, 0.5);
Try
   LTemp2 := LTemp1.Transformed(TNeoTransform.Rotate(-90, 0.5, 0.5));
   Try
      Result := LTemp2.Normalized;
   Finally
      LTemp2.Free;
      End;
Finally
   LTemp1.Free;
   End;
End;

Class Function TNeoMaterialShapes.VerySunny : TNeoRoundedPolygon;
Var
   LPoints : TArray<TNeoPointNRound>;
   LTemp   : TNeoRoundedPolygon;
Begin
LPoints := [
   TNeoPointNRound.Create(0.500, 1.080, TNeoCornerRounding.Create(0.085)),
   TNeoPointNRound.Create(0.358, 0.843, TNeoCornerRounding.Create(0.085))];
LTemp := TNeoShapes.Custom(LPoints, 8);
Try
   Result := LTemp.Normalized;
Finally
   LTemp.Free;
   End;
End;

end.
