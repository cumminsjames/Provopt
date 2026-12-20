--  Bisection for a sign change of a floating-point function.
--  F must have no side effects and return finite values.

with Provopt.Float_Brackets; use Provopt.Float_Brackets;

generic
   with function F (X : Long_Float) return Long_Float;
package Provopt.Bisection
  with SPARK_Mode => On, Pure
is

   function Has_Sign_Change (Lo, Hi : Long_Float) return Boolean
   is ((F (Lo) <= 0.0 and then F (Hi) >= 0.0)
       or else (F (Lo) >= 0.0 and then F (Hi) <= 0.0));

   function Valid (Lo, Hi : Long_Float) return Boolean
   is (In_Bounds (Lo)
       and then In_Bounds (Hi)
       and then Lo <= Hi
       and then Has_Sign_Change (Lo, Hi));

   procedure Solve
     (Lo, Hi    : in out Long_Float;
      Tol       : Long_Float;
      Max_Iter  : Natural;
      Converged : out Boolean)
   with
     Always_Terminates,
     Pre  => Valid (Lo, Hi) and then Tol >= 0.0,
     Post =>
       Valid (Lo, Hi)
       and then Lo'Old <= Lo
       and then Hi <= Hi'Old
       and then Converged = Tight (Lo, Hi, Tol);

end Provopt.Bisection;
