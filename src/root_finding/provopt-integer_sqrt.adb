package body Provopt.Integer_Sqrt
  with SPARK_Mode => On
is

   function Isqrt (N : Natural) return Natural is
      Target : constant Long_Long_Integer := Long_Long_Integer (N);
      Lo     : Wide := 0;
      Hi     : Wide := Wide (N) + 1;
      Mid    : Wide;
   begin
      --  Halve [Lo, Hi) until it holds one integer.
      while Hi - Lo > 1 loop
         pragma Loop_Invariant (Square (Lo) <= Target);
         pragma Loop_Invariant (Target < Square (Hi));
         pragma Loop_Variant (Decreases => Hi - Lo);

         Mid := Lo + (Hi - Lo) / 2;

         if Square (Mid) <= Target then
            Lo := Mid;
         else
            Hi := Mid;
         end if;
      end loop;

      return Natural (Lo);
   end Isqrt;

end Provopt.Integer_Sqrt;
