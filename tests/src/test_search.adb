--  Search tests against brute-force references.

with Ada.Command_Line;
with Ada.Text_IO;

with Provopt.Binary_Search;
with Provopt.Ternary_Search;

procedure Test_Search is

   use Ada.Text_IO;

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
   --  Binary search
   ---------------------------------------------------------------------

   procedure Test_Binary_Search is
      use Provopt.Binary_Search;

      procedure Check_All (A : Int_Array; Label : String) is
         Lo : constant Integer := (if A'Length = 0 then 0 else A (A'First));
         Hi : constant Integer := (if A'Length = 0 then 0 else A (A'Last));
      begin
         --  Hits and misses, including either side.
         for V in Lo - 2 .. Hi + 2 loop
            declare
               R : constant Natural := Search (A, V);
            begin
               if Contains (A, V) then
                  Expect (R in A'Range and then A (R) = V,
                          Label & ": did not find" & V'Image);
               else
                  Expect (R = Not_Found,
                          Label & ": false hit for" & V'Image);
               end if;
            end;
         end loop;
      end Check_All;

      Empty  : constant Int_Array (1 .. 0) := [];
      One    : constant Int_Array := [1 => 5];
      Evens  : constant Int_Array := [2, 4, 6, 8, 10, 12, 14];
      Dups   : constant Int_Array := [1, 1, 3, 3, 3, 7, 9, 9];
      Same   : constant Int_Array := [4, 4, 4, 4];
      --  Mid + 1 would overflow here.
      Top    : constant Int_Array (Positive'Last - 4 .. Positive'Last) :=
        [10, 20, 30, 40, 50];
   begin
      Check_All (Empty, "empty");
      Check_All (One, "single");
      Check_All (Evens, "evens");
      Check_All (Dups, "duplicates");
      Check_All (Same, "all equal");
      Check_All (Top, "top indices");
   end Test_Binary_Search;

   ---------------------------------------------------------------------
   --  Ternary search
   ---------------------------------------------------------------------

   --  Unimodal, with the minimum at Center.
   Center : Integer := 0;

   function V_Shape (X : Integer) return Integer is (abs (X - Center));

   function Lopsided (X : Integer) return Integer
   is (if X < Center then 3 * (Center - X) else X - Center);

   function Parabola (X : Integer) return Integer
   is ((X - Center) * (X - Center) - 1_000);

   function Rising (X : Integer) return Integer is (X);
   function Falling (X : Integer) return Integer is (-X);

   package V_Search is new Provopt.Ternary_Search (V_Shape);
   package Lopsided_Search is new Provopt.Ternary_Search (Lopsided);
   package Parabola_Search is new Provopt.Ternary_Search (Parabola);
   package Rising_Search is new Provopt.Ternary_Search (Rising);
   package Falling_Search is new Provopt.Ternary_Search (Falling);

   procedure Test_Ternary_Search is
      type Offsets is array (Positive range <>) of Integer;
      Starts : constant Offsets := [-5, 0, 7];
   begin
      --  Every width 0 .. 30 and minimum position, at a few offsets.
      for Lo of Starts loop
         for Hi in Lo .. Lo + 30 loop
            for C in Lo .. Hi loop
               Center := C;
               Expect (V_Search.Arg_Min (Lo, Hi) = C, "V-shape");
               Expect (Lopsided_Search.Arg_Min (Lo, Hi) = C, "lopsided");
               Expect (Parabola_Search.Arg_Min (Lo, Hi) = C, "parabola");
            end loop;
            Expect (Rising_Search.Arg_Min (Lo, Hi) = Lo, "rising");
            Expect (Falling_Search.Arg_Min (Lo, Hi) = Hi, "falling");
         end loop;
      end loop;

      --  Wider, off-center.
      Center := 137;
      Expect (Parabola_Search.Arg_Min (-100, 150) = 137, "wide parabola");
   end Test_Ternary_Search;

begin
   Test_Binary_Search;
   Test_Ternary_Search;

   Put_Line (Checks'Image & " checks," & Failures'Image & " failures");
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Test_Search;
