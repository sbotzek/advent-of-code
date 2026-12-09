with Ada.Text_IO; use Ada.Text_IO;
with SPARK.Containers.Formal.Vectors;
with Ada.Containers; use type Ada.Containers.Count_Type;

procedure Day02 with SPARK_Mode => On is
   -- You can also make character-based enums, but this is closer to what you'd
   -- do in a real program.
   type Waypoint_Color is (Red, Orange, Yellow, Green, Blue, Violet);
   Waypoint_Start : constant Waypoint_Color := Red;
   subtype Waypoint_Color_Char is Character
     with Static_Predicate => Waypoint_Color_Char in 'r' | 'o' | 'y' | 'g' | 'b' | 'v';

   function To_Color (Ch : Waypoint_Color_Char) return Waypoint_Color is
     (case Ch is
         when 'r' => Red,
         when 'o' => Orange,
         when 'y' => Yellow,
         when 'g' => Green,
         when 'b' => Blue,
         when 'v' => Violet);

   Max_Waypoints : constant := 2048;
   
   package Waypoint_Color_Vectors is new SPARK.Containers.Formal.Vectors
     (Index_Type => Positive, Element_Type => Waypoint_Color);
   subtype Waypoint_Color_Vector is Waypoint_Color_Vectors.Vector(Capacity => Max_Waypoints);

   type Load_Status is (Ok, Cannot_Open, Bad_Color, Line_Too_Long, Unexpected_End_Of_File);
   type Load_Result (Status : Load_Status := Ok) is record
      case Status is
         when Bad_Color =>
            Ch : Character;
            Column : Positive;
         when others =>
            null;
      end case;
   end record;

   procedure Load(Filename : String; Colors : in out Waypoint_Color_Vector; Result : out Load_Result)
     with Pre => not Result'Constrained
   is
      File : File_Type;
      Line : String(1 .. Max_Waypoints) with Relaxed_Initialization;
      Char_Count : Natural;
   begin
      begin
         Open(File, In_File, Filename);
      exception
         when Name_Error | Use_Error =>
            Result := (Status => Cannot_Open);
            return;
      end;

      begin
         Get_Line(File, Line, Char_Count);
         Close(File);
      exception
         when End_Error =>
            Close(File);
            Result := (Status => Unexpected_End_Of_File);
            return;
      end;

      if Char_Count = Max_Waypoints then
         Result := (Status => Line_Too_Long);
         return;
      end if;

      Waypoint_Color_Vectors.Clear(Colors);
      for I in Positive'First .. Char_Count loop
         pragma Loop_Invariant
           (Waypoint_Color_Vectors.Length(Colors) = Ada.Containers.Count_Type(I - 1));
         declare
            Ch : constant Character := Line(I);
         begin
            if Ch not in Waypoint_Color_Char then
               Result := (Status => Bad_Color,
                          Ch => Ch, Column => I);
               return;
            end if;
            
            Waypoint_Color_Vectors.Append(Colors, To_Color(Ch));
         end;
      end loop;

      Result := (Status => Ok);
   end Load;

   type Distance is new Integer range 0 .. Integer'Last;
   Max_Waypoint_Distance : constant := Waypoint_Color'Pos(Waypoint_Color'Last) + 1;

   function Distance_Between(From, To : Waypoint_Color) return Distance
     with Post => Distance_Between'Result <= Max_Waypoint_Distance
   is
      Diff : constant Integer := Waypoint_Color'Pos(To) - Waypoint_Color'Pos(From);
   begin
      if Diff > 0 then
         return Distance(Diff);
      else
         return Distance(Diff + Waypoint_Color'Pos(Waypoint_Color'Last) + 1);
      end if;
   end Distance_Between;

   function Part1(Waypoint_Visits : Waypoint_Color_Vector) return Distance is
      Current_Waypoint : Waypoint_Color := Waypoint_Start;
      Total_Distance : Distance := 0;
   begin
      for I in 1 .. Waypoint_Color_Vectors.Last_Index(Waypoint_Visits) loop
         pragma Loop_Invariant
           (Total_Distance <= Distance(I - 1) * Max_Waypoint_Distance);
         declare
            To_Waypoint : constant Waypoint_Color := Waypoint_Color_Vectors.Element(Waypoint_Visits, I);
            New_Distance : constant Distance := Distance_Between(Current_Waypoint, To_Waypoint);
         begin
            Total_Distance := Total_Distance + New_Distance;
            Current_Waypoint := To_Waypoint;
         end;
      end loop;

      return Total_Distance;
   end Part1;

   function By_Distance_From_Start(Left, Right : Waypoint_Color) return Boolean is
     (Distance_Between(Waypoint_Start, Left) > Distance_Between(Waypoint_Start, Right));

   package Waypoint_Color_Sorting is new Waypoint_Color_Vectors.Generic_Sorting
     ("<" => By_Distance_From_Start);

   function Part2(Waypoint_Visits : Waypoint_Color_Vector) return Distance is
      Sorted : Waypoint_Color_Vector := Waypoint_Visits;
   begin
      Waypoint_Color_Sorting.Sort(Sorted);
      return Part1(Sorted);
   end Part2;

   Input : Waypoint_Color_Vector;
   Input_Load_Result : Load_Result;
begin
   Load("day02.input", Input, Input_Load_Result);
   if Input_Load_Result.Status /= Ok then
      Put_Line("Failed to load input: status " & Input_Load_Result.Status'Image);
      return;
   end if;
   Put_Line("Part 1: " & Part1(Input)'Image);
   Put_Line("Part 2: " & Part2(Input)'Image);
end Day02;
