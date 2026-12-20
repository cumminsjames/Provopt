with Ada.Text_IO; use Ada.Text_IO;
with Provopt.Integer_Sqrt; use Provopt.Integer_Sqrt;

procedure Integer_Sqrt_Demo is
begin
   Put_Line ("isqrt (99) =" & Isqrt (99)'Image);
   Put_Line ("isqrt (Natural'Last) =" & Isqrt (Natural'Last)'Image);
end Integer_Sqrt_Demo;
