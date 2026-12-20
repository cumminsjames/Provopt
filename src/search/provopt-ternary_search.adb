package body Provopt.Ternary_Search
  with SPARK_Mode => On
is

   subtype Width is Long_Long_Integer range 0 .. 2**32;

   --  64-bit, as Hi - Lo can exceed Integer'Last.
   function Span (L, R : Integer) return Width
   is (Long_Long_Integer (R) - Long_Long_Integer (L))
   with Pre => L <= R;

   function Arg_Min (Lo, Hi : Integer) return Integer is
      L     : Integer := Lo;
      R     : Integer := Hi;
      M1    : Integer;
      M2    : Integer;
      Third : Integer;
      Best  : Integer;
   begin
      --  Drop the outer third that cannot hold the minimizer.
      while Span (L, R) > 2 loop
         pragma Loop_Invariant (Lo <= L and then L <= R and then R <= Hi);
         pragma Loop_Invariant
           (for some M in L .. R => Unimodal_At (M, Lo, Hi));
         pragma Loop_Variant (Decreases => Span (L, R));

         Third := Integer (Span (L, R) / 3);
         M1 := L + Third;
         M2 := R - Third;

         if F (M1) < F (M2) then
            R := M2 - 1;
         else
            L := M1 + 1;
         end if;
      end loop;

      --  Best of the at most three left.
      Best := L;
      for X in L .. R loop
         if F (X) < F (Best) then
            Best := X;
         end if;

         pragma Loop_Invariant (Best in L .. X);
         pragma Loop_Invariant (for all Y in L .. X => F (Best) <= F (Y));
      end loop;

      return Best;
   end Arg_Min;

end Provopt.Ternary_Search;
