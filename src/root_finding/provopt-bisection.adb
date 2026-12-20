package body Provopt.Bisection
  with SPARK_Mode => On
is

   --  Keep the half with a sign change, or collapse onto a zero.
   procedure Halve (Lo, Hi : in out Long_Float)
   with
     Pre  => Valid (Lo, Hi) and then not Adjacent (Lo, Hi),
     Post =>
       Valid (Lo, Hi)
       and then Lo'Old <= Lo
       and then Hi <= Hi'Old
       and then (Lo'Old < Lo or else Hi < Hi'Old)
   is
      M : constant Long_Float := Midpoint (Lo, Hi);
   begin
      Lemma_Midpoint_Strict (Lo, Hi);
      if F (M) = 0.0 then
         Lo := M;
         Hi := M;
      elsif Has_Sign_Change (Lo, M) then
         Hi := M;
      else
         Lo := M;
      end if;
   end Halve;

   procedure Solve
     (Lo, Hi    : in out Long_Float;
      Tol       : Long_Float;
      Max_Iter  : Natural;
      Converged : out Boolean)
   is
      Lo_0 : constant Long_Float := Lo with Ghost;
      Hi_0 : constant Long_Float := Hi with Ghost;
   begin
      for I in 1 .. Max_Iter loop
         pragma Loop_Invariant (Valid (Lo, Hi));
         pragma Loop_Invariant (Lo_0 <= Lo and then Hi <= Hi_0);
         exit when Tight (Lo, Hi, Tol);
         Halve (Lo, Hi);
      end loop;

      Converged := Tight (Lo, Hi, Tol);
   end Solve;

end Provopt.Bisection;
