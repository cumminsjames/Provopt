--  Prints one result per method for tests/scipy/compare.py to check.

with Ada.Long_Float_Text_IO;
with Ada.Numerics.Long_Elementary_Functions;
with Ada.Text_IO; use Ada.Text_IO;

with Provopt.Binary_Search;
with Provopt.Bisection;
with Provopt.Integer_Sqrt;
with Provopt.Ternary_Search;

procedure Scipy_Cases is

   use Provopt.Binary_Search;

   function Bowl (X : Integer) return Integer is ((10 * X - 373) ** 2);
   package Bowl_Search is new Provopt.Ternary_Search (Bowl);

   function Cos_Minus (X : Long_Float) return Long_Float
   is (Ada.Numerics.Long_Elementary_Functions.Cos (X) - X);
   package Cos_Bisection is new Provopt.Bisection (Cos_Minus);

   Primes    : constant Int_Array := [2, 3, 5, 7, 11, 13, 17, 19, 23, 29];
   Lo        : Long_Float := 0.0;
   Hi        : Long_Float := 1.0;
   Converged : Boolean;

   procedure Put_Float (Key : String; X : Long_Float) is
   begin
      Put (Key & " ");
      Ada.Long_Float_Text_IO.Put (X, Fore => 1, Aft => 16, Exp => 3);
      New_Line;
   end Put_Float;

begin
   Put_Line ("binary_search" & Search (Primes, 19)'Image);
   Put_Line ("integer_sqrt"
             & Provopt.Integer_Sqrt.Isqrt (2_000_000_000)'Image);
   Put_Line ("ternary_search" & Bowl_Search.Arg_Min (-100, 100)'Image);
   Cos_Bisection.Solve (Lo, Hi, 1.0E-12, 100, Converged);
   Put_Float ("bisection_lo", Lo);
   Put_Float ("bisection_hi", Hi);
end Scipy_Cases;
