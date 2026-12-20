--  Ternary search for the minimizer of a unimodal integer function.
--  F must have no side effects.
--  Checking the precondition at run time costs O ((Hi - Lo)**3) calls.

generic
   with function F (X : Integer) return Integer;
package Provopt.Ternary_Search
  with SPARK_Mode => On, Pure
is

   function Strictly_Decreasing (A, B : Integer) return Boolean
   is (for all I in A .. B =>
         (for all J in A .. B => (if I < J then F (I) > F (J))));

   function Strictly_Increasing (A, B : Integer) return Boolean
   is (for all I in A .. B =>
         (for all J in A .. B => (if I < J then F (I) < F (J))));

   --  F falls to M, then rises.
   function Unimodal_At (M, Lo, Hi : Integer) return Boolean
   is (Strictly_Decreasing (Lo, M) and then Strictly_Increasing (M, Hi));

   function Is_Unimodal (Lo, Hi : Integer) return Boolean
   is (for some M in Lo .. Hi => Unimodal_At (M, Lo, Hi));

   function Arg_Min (Lo, Hi : Integer) return Integer
   with
     Pre  => Lo <= Hi and then Is_Unimodal (Lo, Hi),
     Post =>
       Arg_Min'Result in Lo .. Hi
       and then (for all X in Lo .. Hi => F (Arg_Min'Result) <= F (X));

end Provopt.Ternary_Search;
