/// Canonical algorithmic template definition.
class DefaultTemplate {
  const DefaultTemplate({
    required this.topic,
    required this.language,
    required this.templateName,
    required this.code,
  });

  final String topic;
  final String language;
  final String templateName;
  final String code;
}

/// Bundled read-only canonical templates for LeetHub-Neo Topics replication.
class DefaultTemplatesRegistry {
  const DefaultTemplatesRegistry._();

  static const List<DefaultTemplate> templates = [
    // 1. Binary Search - Python
    DefaultTemplate(
      topic: 'Binary Search',
      language: 'Python3',
      templateName: 'Standard Binary Search (Bisect)',
      code: '''

def binary_search(arr: list[int], target: int) -> int:
    left, right = 0, len(arr) - 1
    while left <= right:
        mid = left + (right - left) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    return -1
''',
    ),
    // 2. Binary Search - C++
    DefaultTemplate(
      topic: 'Binary Search',
      language: 'C++',
      templateName: 'Lower Bound Binary Search',
      code: '''

#include <vector>

int binarySearch(const std::vector<int>& nums, int target) {
    int left = 0, right = nums.size() - 1;
    while (left <= right) {
        int mid = left + (right - left) / 2;
        if (nums[mid] == target) return mid;
        if (nums[mid] < target) left = mid + 1;
        else right = mid - 1;
    }
    return -1;
}
''',
    ),
    // 3. Binary Search - Java
    DefaultTemplate(
      topic: 'Binary Search',
      language: 'Java',
      templateName: 'Binary Search Loop',
      code: '''

class Solution {
    public int binarySearch(int[] nums, int target) {
        int left = 0, right = nums.length - 1;
        while (left <= right) {
            int mid = left + (right - left) / 2;
            if (nums[mid] == target) return mid;
            if (nums[mid] < target) left = mid + 1;
            else right = mid - 1;
        }
        return -1;
    }
}
''',
    ),
    // 4. Two Pointers - Python
    DefaultTemplate(
      topic: 'Two Pointers',
      language: 'Python3',
      templateName: 'Sliding Window (Variable Size)',
      code: '''

def sliding_window(nums: list[int], k: int) -> int:
    left = 0
    curr_sum = 0
    max_len = 0
    
    for right in range(len(nums)):
        curr_sum += nums[right]
        while curr_sum > k and left <= right:
            curr_sum -= nums[left]
            left += 1
        max_len = max(max_len, right - left + 1)
        
    return max_len
''',
    ),
    // 5. Dynamic Programming - Python
    DefaultTemplate(
      topic: 'Dynamic Programming',
      language: 'Python3',
      templateName: '1D State Tabulation (Knapsack / Subsequence)',
      code: '''

def solve_dp(nums: list[int]) -> int:
    n = len(nums)
    if not nums:
        return 0
    dp = [0] * (n + 1)
    dp[0] = 1
    
    for i in range(1, n + 1):
        dp[i] = dp[i - 1] + nums[i - 1]
    return dp[n]
''',
    ),
    // 6. Graph - Python
    DefaultTemplate(
      topic: 'Graph',
      language: 'Python3',
      templateName: 'BFS Traversal with Queue',
      code: '''

from collections import deque

def bfs(graph: dict[int, list[int]], start: int) -> list[int]:
    visited = {start}
    queue = deque([start])
    order = []
    
    while queue:
        node = queue.popleft()
        order.append(node)
        for neighbor in graph.get(node, []):
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)
    return order
''',
    ),
    // 7. Graph - C++
    DefaultTemplate(
      topic: 'Graph',
      language: 'C++',
      templateName: 'Dijkstra Shortest Path',
      code: '''

#include <vector>
#include <queue>

using PII = std::pair<int, int>;

std::vector<int> dijkstra(int n, int src, const std::vector<std::vector<PII>>& adj) {
    std::priority_queue<PII, std::vector<PII>, std::greater<PII>> pq;
    std::vector<int> dist(n, 1e9);
    
    dist[src] = 0;
    pq.push({0, src});
    
    while (!pq.empty()) {
        auto [d, u] = pq.top();
        pq.pop();
        if (d > dist[u]) continue;
        
        for (const auto& [v, w] : adj[u]) {
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w;
                pq.push({dist[v], v});
            }
        }
    }
    return dist;
}
''',
    ),
    // 8. Tree - Python
    DefaultTemplate(
      topic: 'Tree',
      language: 'Python3',
      templateName: 'DFS Tree Traversal (Inorder/Preorder)',
      code: '''

class TreeNode:
    def __init__(self, val=0, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right

def inorder_traversal(root: TreeNode | None) -> list[int]:
    result = []
    def dfs(node):
        if not node:
            return
        dfs(node.left)
        result.append(node.val)
        dfs(node.right)
    dfs(root)
    return result
''',
    ),
    // 9. Union Find - Python
    DefaultTemplate(
      topic: 'Union Find',
      language: 'Python3',
      templateName: 'Disjoint Set Union (Path Compression + Rank)',
      code: '''

class UnionFind:
    def __init__(self, size: int):
        self.parent = list(range(size))
        self.rank = [1] * size

    def find(self, x: int) -> int:
        if self.parent[x] != x:
            self.parent[x] = self.find(self.parent[x])
        return self.parent[x]

    def union(self, x: int, y: int) -> bool:
        root_x, root_y = self.find(x), self.find(y)
        if root_x == root_y:
            return False
        if self.rank[root_x] < self.rank[root_y]:
            root_x, root_y = root_y, root_x
        self.parent[root_y] = root_x
        if self.rank[root_x] == self.rank[root_y]:
            self.rank[root_x] += 1
        return True
''',
    ),
    // 10. Monotonic Stack - Python
    DefaultTemplate(
      topic: 'Stack',
      language: 'Python3',
      templateName: 'Next Greater Element',
      code: '''

def next_greater_elements(nums: list[int]) -> list[int]:
    n = len(nums)
    res = [-1] * n
    stack = []  # stores indices
    
    for i in range(n):
        while stack and nums[stack[-1]] < nums[i]:
            idx = stack.pop()
            res[idx] = nums[i]
        stack.append(i)
    return res
''',
    ),
  ];
}
