with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Vectors;
with Ada.Containers.Ordered_Maps;

procedure Day01 is
   -- overkill for advent of code, but hey let's do it
   type Thing_Id_Or_None is new Integer range -1 .. Integer'Last;
   subtype Thing_Id is Thing_Id_Or_None range 0 .. Thing_Id_Or_None'Last;
   Thing_Id_None : constant Thing_Id_Or_None := -1;

   package Thing_Id_Vectors is new Ada.Containers.Vectors(Positive, Thing_Id);
   subtype Thing_Id_Vector is Thing_Id_Vectors.Vector;

   function Load(Filename : String) return Thing_Id_Vector is
      File : File_Type;
      Result : Thing_Id_Vector;
   begin
      Open(File, In_File, Filename);

      while not End_Of_File(File) loop
         Result.Append(Thing_Id'Value(Get_Line(File)));
      end loop;

      Close(File);

      return Result;
   exception
      -- no finally statement in Ada, so gotta handle close twice
      when others =>
         if Is_Open(File) then
            Close(File);
         end if;
         raise;
   end Load;

   type Answer is new Long_Long_Integer;
   
   generic
      with function Choose(Left, Right : Natural) return Boolean;
   function Solve(Ids : Thing_Id_Vector) return Answer;

   function Solve(Ids : Thing_Id_Vector) return Answer is
      package Count_Maps is new Ada.Containers.Ordered_Maps (Thing_Id, Natural);
      Counts: Count_Maps.Map;

      type Chosen_Thing_Ids is array(1..3) of Thing_Id_Or_None;
      Chosen : Chosen_Thing_Ids := [others => Thing_Id_None];

      Result : Answer;
   begin
      -- Count the ids
      for Id of Ids loop
         if Counts.Contains(Id) then
            Counts(Id) := Counts(Id) + 1;
         else
            Counts.Insert(Id, 1);
         end if;
      end loop;

      -- Find the ids with the best counts
      for Id_Cursor in Counts.Iterate loop
         declare
            Id : constant Thing_Id := Count_Maps.Key(Id_Cursor);
         begin
            for I in Chosen'Range loop
               declare
                  Chosen_Id : constant Thing_Id_Or_None := Chosen(I);
               begin
                  if Chosen_Id = Thing_Id_None then
                     Chosen(I) := Id;
                     exit;
                  elsif Choose(Counts(Id), Counts(Chosen_Id)) then
                     for J in reverse I + 1 .. Chosen'Last loop
                        Chosen(J) := Chosen(J - 1);
                     end loop;
                     Chosen(I) := Id;
                     exit;
                  end if;
               end;
            end loop;
         end;
      end loop;

      Result := 1;
      for Id of Chosen loop
         if Id /= Thing_Id_None then
            Result := Result * Answer(Id);
         end if;
      end loop;

      return Result;
   end Solve;

   function Part1 is new Solve(">");
   function Part2 is new Solve("<");

   Thing_Ids : constant Thing_Id_Vector := Load ("day01.input");
   -- Example_Thing_Ids : constant Thing_Id_Vector := Load ("day01.example");
begin
   Put_Line("Part1:" & Part1(Thing_Ids)'Image);
   Put_Line("Part2:" & Part2(Thing_Ids)'Image);
end Day01;
