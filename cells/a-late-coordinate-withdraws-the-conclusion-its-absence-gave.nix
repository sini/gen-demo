# Red at a gen-program whose bridge leaves the absent read out of the program: `supplied` is then true.
{ asserts, lcwRead }:
{
  construct = [ "a-late-coordinate-withdraws-the-conclusion-its-absence-gave" ];
  check = asserts (
    lcwRead == {
      passOneFlag = "P";
      supplied = false;
      onePass = false;
      neverSupplied = true;
    }
  );
}
