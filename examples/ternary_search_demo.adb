with Ada.Text_IO; use Ada.Text_IO;
with Provopt.Ternary_Search;

procedure Ternary_Search_Demo is
   function F (X : Integer) return Integer is ((X - 37) * (X - 37));
   package Search is new Provopt.Ternary_Search (F);
begin
   Put_Line ("minimizer of (X - 37)**2 on -100 .. 100:"
             & Search.Arg_Min (-100, 100)'Image);
end Ternary_Search_Demo;
