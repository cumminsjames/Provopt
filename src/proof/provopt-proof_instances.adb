--  Hidden from GNATprove, to keep the functions opaque.

package body Provopt.Proof_Instances
  with SPARK_Mode => Off
is

   function Any_Integer_Function (X : Integer) return Integer is (X);
   function Any_Float_Function (X : Long_Float) return Long_Float is (X);

end Provopt.Proof_Instances;
