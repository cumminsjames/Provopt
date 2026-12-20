--  Integer square root by bisection.

package Provopt.Integer_Sqrt
  with SPARK_Mode => On, Pure
is

   --  64-bit, as (Natural'Last + 1)**2 overflows Integer.
   subtype Wide is Long_Long_Integer range 0 .. 2**31;

   function Square (X : Wide) return Long_Long_Integer
   is (X * X);

   function Isqrt (N : Natural) return Natural
   with
     Post =>
       Square (Wide (Isqrt'Result)) <= Long_Long_Integer (N)
       and then Long_Long_Integer (N) < Square (Wide (Isqrt'Result) + 1);

end Provopt.Integer_Sqrt;
