--  Root-finding tests against brute-force references.

with Ada.Command_Line;
with Ada.Numerics.Long_Elementary_Functions;
with Ada.Text_IO;

with Provopt.Bisection;
with Provopt.Float_Brackets;
with Provopt.Integer_Sqrt;

procedure Test_Root_Finding is

   use Ada.Text_IO;

   type Long_Float_Array is array (Positive range <>) of Long_Float;

   Failures : Natural := 0;
   Checks   : Natural := 0;

   procedure Expect (Condition : Boolean; Message : String) is
   begin
      Checks := Checks + 1;
      if not Condition then
         Failures := Failures + 1;
         Put_Line ("FAIL: " & Message);
      end if;
   end Expect;

   ---------------------------------------------------------------------
   --  Integer square root
   ---------------------------------------------------------------------

   procedure Test_Integer_Sqrt is
      use Provopt.Integer_Sqrt;
      R : Natural := 0;
   begin
      --  Reference: step R up whenever (R + 1)**2 <= N.
      for N in 0 .. 1_000_000 loop
         while (R + 1) * (R + 1) <= N loop
            R := R + 1;
         end loop;
         Expect (Isqrt (N) = R, "isqrt" & N'Image);
      end loop;

      --  Squares and their neighbors up to Natural'Last.
      for K in 46_000 .. 46_340 loop
         Expect (Isqrt (K * K) = K, "isqrt of square" & K'Image);
         Expect (Isqrt (K * K - 1) = K - 1, "isqrt below square" & K'Image);
      end loop;
      Expect (Isqrt (Natural'Last) = 46_340, "isqrt Natural'Last");
   end Test_Integer_Sqrt;

   ---------------------------------------------------------------------
   --  Bisection
   ---------------------------------------------------------------------

   --  Sign change at Root.
   Root : Long_Float := 0.0;

   function Square_Minus (X : Long_Float) return Long_Float
   is (X * X - Root);

   function Rising (X : Long_Float) return Long_Float
   is (if X < Root then -1.0 elsif X > Root then 1.0 else 0.0);

   function Falling (X : Long_Float) return Long_Float is (Root - X);

   --  Jumps over zero at Root.
   function Step (X : Long_Float) return Long_Float
   is (if X < Root then -1.0 else 1.0);

   package Square_Bisection is new Provopt.Bisection (Square_Minus);
   package Rising_Bisection is new Provopt.Bisection (Rising);
   package Falling_Bisection is new Provopt.Bisection (Falling);
   package Step_Bisection is new Provopt.Bisection (Step);

   procedure Test_Bisection is
      use Ada.Numerics.Long_Elementary_Functions;

      Bound : constant Long_Float := Provopt.Float_Brackets.Bound;
      Tiny  : constant Long_Float := Long_Float'Succ (0.0);

      Lo, Hi    : Long_Float;
      Converged : Boolean;

      --  Fewest steps from [-Bound, Bound] to adjacent floats.
      function Steps_To_Adjacent return Natural is
      begin
         for K in 0 .. 3_000 loop
            Lo := -Bound;
            Hi := Bound;
            Rising_Bisection.Solve (Lo, Hi, 0.0, K, Converged);
            if Converged then
               return K;
            end if;
         end loop;
         return Natural'Last;
      end Steps_To_Adjacent;

      Worst : Natural := 0;
   begin
      --  Sqrt is correctly rounded, so it must end the final bracket.
      Root := 2.0;
      Lo := 0.0;
      Hi := 2.0;
      Square_Bisection.Solve (Lo, Hi, 1.0E-12, 100, Converged);
      Expect (Converged and then Hi - Lo <= 1.0E-12, "sqrt 2: tolerance");
      Expect (Lo * Lo <= 2.0 and then Hi * Hi >= 2.0, "sqrt 2: brackets");

      Lo := 0.0;
      Hi := 2.0;
      Square_Bisection.Solve (Lo, Hi, 0.0, 200, Converged);
      Expect (Converged and then Hi = Long_Float'Succ (Lo),
              "sqrt 2: adjacent");
      Expect (Lo = Sqrt (2.0) or else Hi = Sqrt (2.0),
              "sqrt 2: matches Sqrt");

      --  Too few steps.
      Lo := 0.0;
      Hi := 2.0;
      Square_Bisection.Solve (Lo, Hi, 0.0, 10, Converged);
      Expect (not Converged and then Hi - Lo <= 2.0 / 1024.0 * 1.000_001,
              "sqrt 2: ten steps");

      Lo := 0.0;
      Hi := 2.0;
      Square_Bisection.Solve (Lo, Hi, 0.0, 0, Converged);
      Expect (not Converged and then Lo = 0.0 and then Hi = 2.0,
              "sqrt 2: no steps");

      --  Zero at the first midpoint.
      Root := 0.0;
      Lo := -1.0;
      Hi := 1.0;
      Rising_Bisection.Solve (Lo, Hi, 0.0, 100, Converged);
      Expect (Converged and then Lo = 0.0 and then Hi = 0.0, "exact zero");

      --  Decreasing, root off the midpoints.
      Root := 0.3;
      Lo := 0.0;
      Hi := 10.0;
      Falling_Bisection.Solve (Lo, Hi, 0.0, 200, Converged);
      Expect (Converged and then Lo <= 0.3 and then 0.3 <= Hi,
              "falling: brackets 0.3");

      --  Uses Root, as Pred (0.3) would act on the exact 3/10.
      Lo := 0.0;
      Hi := 1.0;
      Step_Bisection.Solve (Lo, Hi, 0.0, 200, Converged);
      Expect (Converged and then Hi = Root
              and then Lo = Long_Float'Pred (Root), "step at 0.3");

      --  Widest bracket, roots from huge to subnormal.
      for R of Long_Float_Array'
        [Bound, -Bound, 1.0E300, 1.0, 0.3, 1.0E-300, 3.0 * Tiny, Tiny, 0.0,
         -Tiny, -1000.0 * Tiny, -7.5]
      loop
         Root := R;
         declare
            K : constant Natural := Steps_To_Adjacent;
         begin
            Expect (K <= 2_200, "widest bracket, root" & R'Image);
            Expect (Lo <= R and then R <= Hi, "widest bracket, contains"
                    & R'Image);
            Worst := Natural'Max (Worst, K);
         end;
      end loop;
      Put_Line ("bisection: at most" & Worst'Image
                & " steps from [-Bound, Bound] to adjacent floats");
   end Test_Bisection;

begin
   Test_Integer_Sqrt;
   Test_Bisection;

   Put_Line (Checks'Image & " checks," & Failures'Image & " failures");
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Test_Root_Finding;
