import static java.util.Map.Entry.comparingByValue;
import static java.util.stream.Collectors.counting;
import static java.util.stream.Collectors.groupingBy;

long solve(List<Integer> ids, Comparator<Long> better) {
    return ids.stream()
        .collect(groupingBy(id -> id, counting()))
        .entrySet().stream()
        .sorted(comparingByValue(better))
        .limit(3)
        .mapToLong(Map.Entry::getKey)
        .reduce(1, (product, id) -> product * id);
}

void main() throws IOException {
    List<Integer> ids;
    try (var lines = Files.lines(Path.of("day01.input"))) {
        ids = lines.map(Integer::valueOf).toList();
    }

    IO.println("Part1: " + solve(ids, Comparator.reverseOrder()));
    IO.println("Part2: " + solve(ids, Comparator.naturalOrder()));
}
