package body Provopt.Binary_Search
  with SPARK_Mode => On
is

   function Search (A : Int_Array; Value : Integer) return Natural is
      Lo  : Positive;
      Hi  : Positive;
      Mid : Positive;
   begin
      if A'Length = 0 then
         return Not_Found;
      end if;

      Lo := A'First;
      Hi := A'Last;

      --  Value can only be in A (Lo .. Hi).
      while Lo <= Hi loop
         pragma Loop_Invariant (Lo in A'Range and then Hi in A'Range);
         pragma Loop_Invariant
           (for all I in A'Range => (if I < Lo then A (I) < Value));
         pragma Loop_Invariant
           (for all I in A'Range => (if I > Hi then A (I) > Value));
         pragma Loop_Variant (Decreases => Hi - Lo);

         Mid := Lo + (Hi - Lo) / 2;

         if A (Mid) = Value then
            return Mid;
         elsif A (Mid) < Value then
            --  Avoids overflow in Mid + 1.
            if Mid = A'Last then
               return Not_Found;
            end if;
            Lo := Mid + 1;
         else
            if Mid = A'First then
               return Not_Found;
            end if;
            Hi := Mid - 1;
         end if;
      end loop;

      return Not_Found;
   end Search;

end Provopt.Binary_Search;
