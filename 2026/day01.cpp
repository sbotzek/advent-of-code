// g++ -std=c++26 -fsyntax-only day01.cpp
// The answer is the compile error.

#ifndef INPUT
#define INPUT "day01.input"
#endif

using Z = long long;

constexpr char input[] = {
#embed INPUT
    , 0};

template <class...> struct List {};
template <class... A, class... B> List<A..., B...> operator+(List<A...>, List<B...>);
template <class... Ls> using Cat = decltype((List<>{} + ... + Ls{}));

template <bool> struct If { template <class T, class> using then = T; };
template <> struct If<false> { template <class, class F> using then = F; };
template <bool B, class T> using When = typename If<B>::template then<List<T>, List<>>;

template <Z V> struct Id { static constexpr Z v = V; };
template <Z V, Z N> struct Freq { static constexpr Z id = V, n = N; };

template <unsigned I> constexpr bool digit = input[I] >= '0' && input[I] <= '9';

template <unsigned I, Z Acc, bool = digit<I>> struct Digits { using type = List<Id<Acc>>; };
template <unsigned I, Z Acc> struct Digits<I, Acc, true> : Digits<I + 1, Acc * 10 + input[I] - '0'> {};

template <unsigned I, bool = digit<I> && (I == 0 || input[I - 1] == '\n')> struct LineAt { using type = List<>; };
template <unsigned I> struct LineAt<I, true> : Digits<I, 0> {};

template <unsigned Lo, unsigned Hi, bool = Hi - Lo == 1> struct Scan {
    using type = Cat<typename Scan<Lo, (Lo + Hi) / 2>::type, typename Scan<(Lo + Hi) / 2, Hi>::type>;
};
template <unsigned Lo, unsigned Hi> struct Scan<Lo, Hi, true> : LineAt<Lo> {};

// Three-way quicksort; the equal partition is the count.
template <class> struct Tally;
template <> struct Tally<List<>> { using type = List<>; };
template <Z P, class... Xs> struct Tally<List<Id<P>, Xs...>> {
    using type = Cat<typename Tally<Cat<When<(Xs::v < P), Xs>...>>::type,
                     List<Freq<P, 1 + (0 + ... + (Xs::v == P))>>,
                     typename Tally<Cat<When<(Xs::v > P), Xs>...>>::type>;
};

template <template <class, class> class Before, class> struct Sort;
template <template <class, class> class Before> struct Sort<Before, List<>> { using type = List<>; };
template <template <class, class> class Before, class P, class... Xs> struct Sort<Before, List<P, Xs...>> {
    using type = Cat<typename Sort<Before, Cat<When<Before<Xs, P>::v, Xs>...>>::type,
                     List<P>,
                     typename Sort<Before, Cat<When<!Before<Xs, P>::v, Xs>...>>::type>;
};

template <class A, class B> struct MoreCommon { static constexpr bool v = A::n > B::n; };
template <class A, class B> struct Rarer { static constexpr bool v = A::n < B::n; };

template <class> struct Top3;
template <class A, class B, class C, class... Rest> struct Top3<List<A, B, C, Rest...>> {
    static constexpr Z product = A::id * B::id * C::id;
};

using Counts = Tally<Scan<0, sizeof input - 1>::type>::type;

template <char... Cs> struct Str {
    static constexpr char text[] = {Cs...};
    constexpr auto size() const { return sizeof...(Cs); }
    constexpr auto data() const { return text; }
};
template <char... A, char... B> Str<A..., B...> operator+(Str<A...>, Str<B...>);
template <class... Ss> using Join = decltype((Str<>{} + ... + Ss{}));
template <class C, C... Cs> Str<Cs...> operator""_s();
#define S(text) decltype(text##_s)

constexpr char font[] =
    "### # # # # # # ###" "  #   #   #   #   #" "###   # ### #   ###" "###   # ###   # ###" "# # # # ###   #   #"
    "### #   ###   # ###" "### #   ### # # ###" "###   #   #   #   #" "### # # ### # # ###" "### # # ###   # ###";

template <bool> struct Pixel : S("  ") {};
template <> struct Pixel<true> : S("██") {};

template <int D, int Row, int... Col> struct GlyphRow : Join<S("  "), Pixel<font[D * 19 + Row * 4 + Col] == '#'>...> {};

template <Z N, int... Ds> struct Big : Big<N / 10, N % 10, Ds...> {};
template <int... Ds> struct Big<0, Ds...> {
    template <int Row> struct Line : Join<S("  "), GlyphRow<Ds, Row, 0, 1, 2>..., S("\n")> {};
    using type = Join<Line<0>, Line<1>, Line<2>, Line<3>, Line<4>>;
};

template <Z Part1, Z Part2> struct Answer
    : Join<S("\n\n    *  Advent of Code 2026, day 1  *\n\n    part 1\n\n"), typename Big<Part1>::type,
           S("\n    part 2\n\n"), typename Big<Part2>::type> {};

static_assert(false, Answer<Top3<Sort<MoreCommon, Counts>::type>::product,
                            Top3<Sort<Rarer, Counts>::type>::product>{});
