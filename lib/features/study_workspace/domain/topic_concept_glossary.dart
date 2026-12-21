/// Curated, static educational concept card for a topic tag or core technique.
class TopicConceptEntry {
  const TopicConceptEntry({
    required this.term,
    required this.definition,
    required this.whyItMatters,
    required this.typicalUse,
    this.isFallback = false,
  });

  final String term;
  final String definition;
  final String whyItMatters;
  final String typicalUse;
  final bool isFallback;
}

/// Static bundled glossary keyed by problem topic tags and algorithmic concepts.
/// Strictly provides general topic knowledge ("Concepts for this topic") and
/// never fabricates problem-specific statements, examples, or reasoning.
class TopicConceptGlossary {
  const TopicConceptGlossary._();

  static const Map<String, TopicConceptEntry> _entries = {
    'array': TopicConceptEntry(
      term: 'Array',
      definition:
          'Contiguous indexed sequence storing elements at O(1) random-access positions.',
      whyItMatters:
          'Predictable indexing enables single-pass scans, prefix sums, and in-place partitioning.',
      typicalUse:
          'Frequency tracking, subarray sums, interval sweeps, and two-pointer scans.',
    ),
    'string': TopicConceptEntry(
      term: 'String',
      definition:
          'Ordered sequence of characters manipulated via indexing, hashing, or character counts.',
      whyItMatters:
          'Knowing immutability costs avoids accidental O(n^2) concatenation bottlenecks.',
      typicalUse:
          'Anagrams, palindrome checks, substring matching, and tokenization.',
    ),
    'hash table': TopicConceptEntry(
      term: 'Hash Table',
      definition:
          'Key-value map computing a hash index for average O(1) lookup, insertion, and deletion.',
      whyItMatters:
          'Turns O(n) linear scans for complements or duplicates into constant-time checks.',
      typicalUse:
          'Complement lookup (e.g., Two Sum), grouping anagrams, and caching seen states.',
    ),
    'complement': TopicConceptEntry(
      term: 'Complement',
      definition:
          'The remaining value `target - current` needed alongside an element to satisfy a target condition.',
      whyItMatters:
          'Lets a single pass check whether a valid pair already exists without checking all pairs.',
      typicalUse:
          'Pair-sum, difference, and target-sum lookup paired with a Hash Table or sorted pointers.',
    ),
    'two pointers': TopicConceptEntry(
      term: 'Two Pointers',
      definition:
          'Two indices moving across linear data monotonically to avoid nested loops.',
      whyItMatters:
          'Shrinks O(n^2) pair comparisons down to O(n) time and O(1) extra memory.',
      typicalUse:
          'Sorted pair sums, deduplicating sorted arrays, and palindrome verification.',
    ),
    'sliding window': TopicConceptEntry(
      term: 'Sliding Window',
      definition:
          'Dynamic contiguous range [left, right] expanding and contracting as constraints change.',
      whyItMatters:
          'Reuses work across overlapping subarrays so each element enters and leaves at most once.',
      typicalUse:
          'Longest substring without repeats, minimum window bounds, and fixed-size averages.',
    ),
    'binary search': TopicConceptEntry(
      term: 'Binary Search',
      definition:
          'Halves a monotonic search space at each step for O(log n) lookup.',
      whyItMatters:
          'Works both on sorted arrays and monotonic answer predicates (search on answer).',
      typicalUse:
          'Lower/upper bound lookup, rotated arrays, and feasibility threshold search.',
    ),
    'dynamic programming': TopicConceptEntry(
      term: 'Dynamic Programming',
      definition:
          'Breaks overlapping subproblems into cached states built via recurrence transitions.',
      whyItMatters:
          'Eliminates exponential recomputation on problems with optimal substructure.',
      typicalUse:
          'Knapsack, sequence edit distance, path counting, and state-machine optimization.',
    ),
    'memoization': TopicConceptEntry(
      term: 'Memoization',
      definition:
          'Top-down caching of recursive subproblem results keyed by function parameters.',
      whyItMatters:
          'Preserves natural recursive structure while guaranteeing each state evaluates once.',
      typicalUse:
          'Recursive DP on trees, DAGs, and multi-parameter decision states.',
    ),
    'greedy': TopicConceptEntry(
      term: 'Greedy',
      definition:
          'Selects the locally optimal valid choice at each step hoping for global optimality.',
      whyItMatters:
          'Often runs in O(n log n) or O(n) with minimal state when the exchange property holds.',
      typicalUse:
          'Interval scheduling, jump reachability, and Huffman / minimum-cost pairing.',
    ),
    'dfs & bfs': TopicConceptEntry(
      term: 'DFS & BFS',
      definition:
          'Depth-first traversal explores branches to leaves; breadth-first expands level by level.',
      whyItMatters:
          'DFS fits recursion, cycles, and path backtracking; BFS guarantees shortest unweighted paths.',
      typicalUse:
          'Connected components, grid islands, shortest hop count, and tree traversals.',
    ),
    'tree': TopicConceptEntry(
      term: 'Tree',
      definition:
          'Connected acyclic hierarchical graph where each non-root node has one parent.',
      whyItMatters:
          'Subtree independence enables clean divide-and-conquer recursive aggregations.',
      typicalUse:
          'Lowest common ancestor, balanced BST validation, and diameter calculation.',
    ),
    'graph': TopicConceptEntry(
      term: 'Graph',
      definition:
          'Vertices connected by directed or undirected edges modeling arbitrary relationships.',
      whyItMatters:
          'Separates modeling dependency/connectivity structure from standard linear indexing.',
      typicalUse:
          'Routing, dependency ordering, cycle detection, and shortest weighted paths.',
    ),
    'topological sort': TopicConceptEntry(
      term: 'Topological Sort',
      definition:
          'Linear ordering of directed acyclic graph vertices so every prerequisite appears earlier.',
      whyItMatters:
          'Detects dependency cycles and orders build or course schedules deterministically.',
      typicalUse: 'Course schedules, build graphs, and DAG longest-path DP.',
    ),
    'union find': TopicConceptEntry(
      term: 'Union Find',
      definition:
          'Disjoint-set structure with path compression and union by rank tracking connected groups.',
      whyItMatters:
          'Answers connectivity and merges sets in near-constant amortized O(alpha(n)) time.',
      typicalUse:
          'Dynamic connectivity, cycle detection in undirected graphs, and Kruskal MST.',
    ),
    'stack': TopicConceptEntry(
      term: 'Stack & Queue',
      definition:
          'LIFO stack reverses/nests recent items; FIFO queue preserves arrival order.',
      whyItMatters:
          'Tracks nested scope or pending frontier levels explicitly without recursion overhead.',
      typicalUse:
          'Parenthesis matching, expression parsing, monotonic spans, and BFS queues.',
    ),
    'monotonic stack': TopicConceptEntry(
      term: 'Monotonic Stack',
      definition:
          'Stack maintaining elements in strictly increasing or decreasing order via pops.',
      whyItMatters:
          'Finds nearest greater/smaller elements for every index in O(n) total time.',
      typicalUse:
          'Next greater element, histogram largest rectangle, and stock span.',
    ),
    'heap': TopicConceptEntry(
      term: 'Heap / Priority Queue',
      definition:
          'Tree-backed structure exposing the minimum or maximum element in O(1) peek / O(log n) pop.',
      whyItMatters:
          'Maintains top-k or next-earliest items dynamically without re-sorting the whole collection.',
      typicalUse:
          'Top-k frequent items, k-way merge, Dijkstra shortest paths, and running medians.',
    ),
    'linked list': TopicConceptEntry(
      term: 'Linked List',
      definition:
          'Nodes chained via next/prev pointers supporting O(1) splice when the predecessor is known.',
      whyItMatters:
          'Allows in-place structural reordering, dummy heads, and fast/slow cycle checks.',
      typicalUse:
          'Cycle detection, pointer reversal, and LRU cache doubly-linked eviction.',
    ),
    'trie': TopicConceptEntry(
      term: 'Trie',
      definition:
          'Prefix tree branching on characters to store and query word dictionaries.',
      whyItMatters:
          'Queries shared prefixes in O(word length) independent of total dictionary size.',
      typicalUse: 'Autocomplete, prefix counting, and word search grids.',
    ),
    'recursion': TopicConceptEntry(
      term: 'Recursion & Backtracking',
      definition:
          'Explores candidate decisions recursively and undoes choices on dead ends.',
      whyItMatters:
          'Systematically prunes invalid branches early while enumerating valid combinations.',
      typicalUse:
          'Permutations, subsets, constraint satisfaction (N-Queens/Sudoku), and path search.',
    ),
    'bit manipulation': TopicConceptEntry(
      term: 'Bit Manipulation',
      definition:
          'Uses bitwise AND, OR, XOR, and shifts directly on binary representations.',
      whyItMatters:
          'Cancels duplicate bits cleanly via XOR and packs small boolean sets into one integer.',
      typicalUse:
          'Single number isolation, bitmask DP, and power-of-two checks.',
    ),
    'math': TopicConceptEntry(
      term: 'Math',
      definition:
          'Applies number theory, modular arithmetic, combinatorics, or algebraic invariants.',
      whyItMatters:
          'Can replace brute-force simulation with closed-form O(1) or O(log n) formulas.',
      typicalUse:
          'GCD/primes, modular exponentiation, counting combinations, and overflow guards.',
    ),
    'sorting & searching': TopicConceptEntry(
      term: 'Sorting & Searching',
      definition:
          'Orders records by key in O(n log n) to unlock binary search and adjacent grouping.',
      whyItMatters:
          'Imposing order turns unordered lookup or overlap checks into clean linear sweeps.',
      typicalUse:
          'Merging intervals, sweep-line events, and comparator-based ordering.',
    ),
    'matrix': TopicConceptEntry(
      term: 'Matrix',
      definition:
          'Two-dimensional grid indexed by (row, col) with cardinal or diagonal neighbors.',
      whyItMatters:
          'Separates boundary checks and directional vectors from traversal logic cleanly.',
      typicalUse:
          'In-place rotation, spiral bounds, grid BFS/DFS, and 2D prefix sums.',
    ),
    'prefix sum': TopicConceptEntry(
      term: 'Prefix Sum',
      definition:
          'Precomputed cumulative totals enabling O(1) range-sum queries via P[r+1] - P[l].',
      whyItMatters:
          'Avoids recomputing overlapping window sums inside queries or subarrays.',
      typicalUse:
          'Subarray sum equals k, range queries, and difference-array updates.',
    ),
    'divide and conquer': TopicConceptEntry(
      term: 'Divide and Conquer',
      definition:
          'Splits input into independent parts, solves recursively, and merges results.',
      whyItMatters:
          'Balances recursion depth to O(log n) when work is split cleanly in half.',
      typicalUse: 'Merge sort, quickselect, and balanced tree construction.',
    ),
    'design': TopicConceptEntry(
      term: 'Design',
      definition:
          'Composes multiple data structures to meet strict API latency and memory invariants.',
      whyItMatters:
          'Requires balancing read, write, and eviction guarantees simultaneously.',
      typicalUse:
          'LRU/LFU caches, iterators, rate limiters, and streaming structures.',
    ),
    'time complexity': TopicConceptEntry(
      term: 'Time Complexity',
      definition:
          'Asymptotic growth rate of operations relative to input size n under worst/average cases.',
      whyItMatters:
          'Predicts whether an approach stays well within constraints (e.g., n <= 10^5 needs O(n log n)).',
      typicalUse:
          'Choosing between brute-force, sorting, hashing, or binary search before coding.',
    ),
    'space complexity': TopicConceptEntry(
      term: 'Space Complexity',
      definition:
          'Extra auxiliary memory allocated (structures, recursion stack) beyond the input.',
      whyItMatters:
          'Guards against stack overflow on deep trees or tight memory caps.',
      typicalUse:
          'In-place swaps, iterative traversal, and rolling 1D DP compression.',
    ),
    'other': TopicConceptEntry(
      term: 'Problem Decomposition',
      definition:
          'Breaking requirements into input invariants, edge cases, and measurable step complexity.',
      whyItMatters:
          'Clarifies constraints and state transitions cleanly before writing code.',
      typicalUse:
          'Handling empty inputs, single elements, duplicates, and boundary overflow.',
    ),
  };

  static const Map<String, String> _aliases = {
    'arrays': 'array',
    'strings': 'string',
    'hash map': 'hash table',
    'hashmap': 'hash table',
    'hashing': 'hash table',
    'set': 'hash table',
    'hash set': 'hash table',
    'two pointer': 'two pointers',
    'dp': 'dynamic programming',
    'dfs': 'dfs & bfs',
    'bfs': 'dfs & bfs',
    'depth-first search': 'dfs & bfs',
    'depth first search': 'dfs & bfs',
    'breadth-first search': 'dfs & bfs',
    'breadth first search': 'dfs & bfs',
    'binary tree': 'tree',
    'binary search tree': 'tree',
    'bst': 'tree',
    'trees': 'tree',
    'graphs': 'graph',
    'shortest path': 'graph',
    'disjoint set': 'union find',
    'dsu': 'union find',
    'stack & queue': 'stack',
    'queue': 'stack',
    'priority queue': 'heap',
    'heap / priority queue': 'heap',
    'heap (priority queue)': 'heap',
    'backtracking': 'recursion',
    'recursion & backtracking': 'recursion',
    'sorting': 'sorting & searching',
    'searching': 'sorting & searching',
    'prefix-sum': 'prefix sum',
    'divide & conquer': 'divide and conquer',
    'bitmask': 'bit manipulation',
  };

  static String _normalizeKey(String raw) {
    final trimmed = raw.trim().toLowerCase();
    return _aliases[trimmed] ?? trimmed;
  }

  /// Looks up a single tag in the glossary or returns a graceful general fallback.
  static TopicConceptEntry lookup(String rawTag) {
    final cleaned = rawTag.trim();
    if (cleaned.isEmpty) {
      return _entries['other']!;
    }
    final key = _normalizeKey(cleaned);
    final exact = _entries[key];
    if (exact != null) return exact;

    return TopicConceptEntry(
      term: cleaned,
      definition:
          'General algorithmic topic tag representing $cleaned patterns and data invariants.',
      whyItMatters:
          'Understanding common $cleaned techniques helps select clean complexity bounds.',
      typicalUse:
          'Applying core data structures and invariant checks suited to $cleaned tasks.',
      isFallback: true,
    );
  }

  /// Returns deduplicated curated glossary concepts for a problem's real tags.
  static List<TopicConceptEntry> conceptsForTags(
    Iterable<String> rawTags, {
    String? primaryTopic,
  }) {
    final combined = <String>[
      ...rawTags,
      if (primaryTopic != null && primaryTopic.trim().isNotEmpty) primaryTopic,
    ];
    final seenTerms = <String>{};
    final result = <TopicConceptEntry>[];

    for (final raw in combined) {
      final t = raw.trim();
      if (t.isEmpty) continue;
      final entry = lookup(t);
      if (seenTerms.add(entry.term.toLowerCase())) {
        result.add(entry);
      }
    }

    if (result.isEmpty) {
      result.add(_entries['other']!);
    }
    return result;
  }

  static bool hasCuratedEntry(String rawTag) =>
      _entries.containsKey(_normalizeKey(rawTag));
}
