with Ada.Text_IO; use Ada.Text_IO;
with Provopt.Bisection;

procedure Bisection_Demo is
   function F (X : Long_Float) return Long_Float is (X * X - 2.0);
   package Root is new Provopt.Bisection (F);

   Lo        : Long_Float := 0.0;
   Hi        : Long_Float := 2.0;
   Converged : Boolean;
begin
   Root.Solve (Lo, Hi, Tol => 1.0E-12, Max_Iter => 100,
               Converged => Converged);
   Put_Line ("sqrt 2 in [" & Lo'Image & "," & Hi'Image & " ]");
   Put_Line ("converged: " & Converged'Image);
end Bisection_Demo;
