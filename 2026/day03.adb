with Ada.Text_IO; use Ada.Text_IO;
with Ada.Strings.Text_Buffers; use Ada.Strings.Text_Buffers;
with Ada.Containers.Indefinite_Vectors;

procedure Day03 is
   -- Tiles!
   type Tile is (Ground, Tree);
   function To_Tile(C : Character) return Tile is
     (case C is
         when '.' => Ground,
         when '#' => Tree,
         when others => raise Constraint_Error with "bad tile: " & C);
      
   -- Grid!
   type Tile_Grid is array(Positive range <>, Positive range <>) of Tile
     with Put_Image => Put_Grid;
   function In_Grid(Grid : Tile_Grid; X, Y : Integer) return Boolean is
     (X in Grid'Range(1) and Y in Grid'Range(2));
   procedure Put_Grid(Buffer: in out Root_Buffer_Type'Class; Grid : Tile_Grid);
   procedure Put_Grid(Buffer: in out Root_Buffer_Type'Class; Grid : Tile_Grid) is
   begin
      for Y in Grid'Range(2) loop
         Buffer.New_Line;
         for X in Grid'Range(1) loop
            Buffer.Put(case Grid(X, Y) is
                          when Ground => ".",
                          when Tree => "#");
         end loop;
      end loop;
   end Put_Grid;

   
   function Load(Filename : String) return Tile_Grid is
      package String_Vectors is new Ada.Containers.Indefinite_Vectors(Positive, String);
      Lines : String_Vectors.Vector;
      File : File_Type;
   begin
      Open(File, In_File, Filename);

      while not End_Of_File(File) loop
         Lines.Append(Get_Line(File));
      end loop;
      Close(File);

      declare
         Grid : Tile_Grid(1..Lines.First_Element'Length, 1..Natural(Lines.Length));
      begin
         for X in Grid'Range(1) loop
            for Y in Grid'Range(2) loop
               Grid(X, Y) := To_Tile(Lines(Y)(X));
            end loop;
         end loop;
         return Grid;
      end;
   exception
      when others =>
         if Is_Open(File) then
            Close(File);
         end if;
         raise;
   end Load;

   function Part1(Grid : Tile_Grid) return Natural is
      Square_Count : Natural := 0;
   begin
      for X in Grid'Range(1) loop
         for Y in Grid'Range(2) loop
            -- Check if each position is the top left corner of a square
            if Grid(X, Y) = Tree then
               declare
                  X_Remaining : constant Natural := Grid'Length(1) - X;
                  Y_Remaining : constant Natural := Grid'Length(2) - Y;
                  Min_Remaining : constant Natural := Integer'Min(X_Remaining, Y_Remaining);
               begin
                  for J in Natural range 1 .. Min_Remaining loop
                     if Grid(X + J, Y) = Tree and then Grid(X, Y + J) = Tree and then Grid(X + J, Y + J) = Tree then
                        Square_Count := Square_Count + 1;
                     end if;
                  end loop;
               end;
            end if;
         end loop;
      end loop;
      return Square_Count;
   end Part1;

   function Part2(Grid : Tile_Grid) return Natural is
      Square_Count : Natural := 0;
   begin
      for X in Grid'Range(1) loop
         for Y in Grid'Range(2) loop
            -- Check if each position is the top left corner of a square
            if Grid(X, Y) = Tree then
               declare
                  X_Remaining : constant Natural := Grid'Length(1) - X;
                  Y_Remaining : constant Natural := Grid'Length(2) - Y;
               begin
                  for X_Mod in Natural range 1 .. X_Remaining loop
                     for Y_Mod in Natural range 0 .. Y_Remaining loop
                        declare
                           X2 : Integer := X + X_Mod;
                           Y2 : Integer := Y + Y_Mod;
                           X3 : Integer := X2 - Y_Mod;
                           Y3 : Integer := Y2 + X_Mod;
                           X4 : Integer := X3 - X_Mod;
                           Y4 : Integer := Y3 - Y_Mod;
                        begin
                           if In_Grid(Grid, X2, Y2) and then In_Grid(Grid, X3, Y3) and then In_Grid(Grid, X4, Y4)
                              and then Grid(X2, Y2) = Tree and then Grid(X3, Y3) = Tree and then Grid(X4, Y4) = Tree then
                              Square_Count := Square_Count + 1;
                           end if;
                        end;
                     end loop;
                  end loop;
               end;
            end if;
         end loop;
      end loop;
      return Square_Count;
   end Part2;
begin
   Put_Line("Part 1: " & Part1(Load("day03.input"))'Image);
   Put_Line("Part 2: " & Part2(Load("day03.input"))'Image);
end Day03;
