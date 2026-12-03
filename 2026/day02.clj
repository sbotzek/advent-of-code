(ns day02
  (:require [clojure.string :as str]))

(def colors "roygbv")
(def start-color \r)

(defn distance-to
  [from to]
  (let [n (count colors)
        d (- (str/index-of colors to)
             (str/index-of colors from))]
    (inc (mod (dec d) n))))

(defn path-distance
  [s]
  (reduce + (map distance-to s (rest s))))

(defn load-data
  [filename]
  (->> (slurp filename)
       (str/trim)
       (str start-color)))

(defn part1
  [filename]
  (path-distance (load-data filename)))

(defn part2
  [filename]
  (->> (load-data filename)
       (sort-by (fn distance-from-start[c] (- (distance-to start-color c))))
       (path-distance)))

(println (part1 "day02.input"))
(println (part2 "day02.input"))

