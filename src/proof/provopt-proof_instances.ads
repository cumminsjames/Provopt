--  Instances for GNATprove to prove the generic methods through. Their
--  functions are opaque, so the proofs hold for any function.

with Provopt.Bisection;
with Provopt.Ternary_Search;

package Provopt.Proof_Instances
  with SPARK_Mode => On
is

   function Any_Integer_Function (X : Integer) return Integer;
   function Any_Float_Function (X : Long_Float) return Long_Float;

   package Ternary_Search_Any is new
     Provopt.Ternary_Search (F => Any_Integer_Function);

   package Bisection_Any is new
     Provopt.Bisection (F => Any_Float_Function);

end Provopt.Proof_Instances;
