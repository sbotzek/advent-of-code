(ns day09
  (:require [clojure.set :as set]
            [clojure.string :as str]))

(def shapes {\| #{:n :s}
             \- #{:e :w}
             \F #{:s :e}
             \7 #{:s :w}
             \L #{:n :e}
             \J #{:n :w}})
(def shape-time {\| 2
                 \- 3
                 \F 5
                 \7 7
                 \L 11
                 \J 13})
(def dirs {:n [-1 0]
           :s [1 0]
           :e [0 1]
           :w [0 -1]})
(def reverse-dir {:n :s
                  :s :n
                  :e :w
                  :w :e})

(defn possible?
  "Checks the grid to see if it's possible for shape to appear at pos in the grid."
  [grid pos shape]
  (every? (fn [[d delta]]
            (let [nbr (grid (mapv + pos delta))
                  connects-back? #(contains? (shapes %) (reverse-dir d))]
              (if (contains? (shapes shape) d)
                (some connects-back? nbr)
                (or (nil? nbr) (some (complement connects-back?) nbr)))))
          dirs))

(defn possible-candidates
  "Returns the possible candidates for a position "
  [grid pos]
  (set (filter #(possible? grid pos %) (grid pos))))

(defn prune-step
  "One step of pruning every position."
  [grid]
  (into {}
        (map (fn [pos] [pos (possible-candidates grid pos)]))
        (keys grid)))

(defn repeat-until-stable
  "Repeats f until (f x) = x."
  [f x]
  (let [x' (f x)]
    (if (= x x')
      x
      (recur f x'))))

(defn parse
  "Parses string into a map of [row, col] => #{candidate shapes}."
  [s]
  (into {}
        (for [[row line] (map-indexed vector (str/split-lines s))
              [col ch] (map-indexed vector line)
              :when (not= ch \#)]
          [[row col] (if (= ch \.)
                       (set (keys shapes))
                       #{ch})])))

(defn print-time
  "Calculates total print time for a grid."
  [grid]
  (reduce + (for [[[row col] candidates] grid
                  :when (= 1 (count candidates))]
              (* (shape-time (first candidates))
                 (+ 1 row (* 1000 col))))))

(defn part1
  [filename]
  (->> filename
       (slurp)
       (parse)
       (repeat-until-stable prune-step)
       (print-time)))

(defn loop-length
  "Number of tiles in the loop through start."
  [grid start]
  (loop [pos start
         from nil
         n 1]
    (let [d (first (disj (shapes (first (grid pos))) from))
          pos' (mapv + pos (dirs d))]
      (if (= pos' start)
        n
        (recur pos' (reverse-dir d) (inc n))))))

(defn definite-dirs
  [grid pos]
  (apply set/intersection (map shapes (grid pos))))

(defn walk
  "Follows definite connections from start; returns [end length]."
  [grid start]
  (loop [pos start
         from nil
         n 1]
    (if-let [d (first (disj (definite-dirs grid pos) from))]
      (recur (mapv + pos (dirs d)) (reverse-dir d) (inc n))
      [pos n])))

(defn forbid-short-loops
  "Drops candidates that would join the two ends of a path that misses part of the board."
  [grid]
  (if (some empty? (vals grid))
    grid
    (reduce (fn [grid' a]
              (let [[b n] (walk grid a)
                    d (some (fn [[d delta]] (when (= b (mapv + a delta)) d)) dirs)]
                (if (and d (< 2 n (count grid)))
                  (update grid' a (fn [candidates]
                                    (set (remove #(contains? (shapes %) d) candidates))))
                  grid')))
            grid
            (filter #(= 1 (count (definite-dirs grid %))) (keys grid)))))

(defn solve
  "Deduces what it can, then guesses a shape and backtracks on dead ends."
  [grid]
  (let [grid (repeat-until-stable
              #(forbid-short-loops (repeat-until-stable prune-step %))
              grid)
        undecided (filter #(< 1 (count (val %))) grid)]
    (cond
      (some empty? (vals grid)) nil
      (seq undecided) (let [[pos candidates] (apply min-key (comp count val) undecided)]
                        (some #(solve (assoc grid pos #{%})) candidates))
      (= (count grid) (loop-length grid (key (first grid)))) grid)))

(defn part2
  [filename]
  (->> filename
       (slurp)
       (parse)
       (solve)
       (print-time)))

(println "part1: " (part1 "day09.input"))
(println "part2: " (part2 "day09.input"))
