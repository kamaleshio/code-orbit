import urllib.request
import urllib.error
import json
import time
import os

os.makedirs("tool/spikes/v4", exist_ok=True)

def fetch_json(url, data=None, headers=None):
    if headers is None:
        headers = {}
    if 'User-Agent' not in headers:
        headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
    
    body = None
    if data is not None:
        body = json.dumps(data).encode('utf-8')
        headers['Content-Type'] = 'application/json'
        
    req = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            return resp.status, json.loads(resp.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        err_body = e.read().decode('utf-8')
        try:
            return e.code, json.loads(err_body)
        except:
            return e.code, {"error": err_body}
    except Exception as e:
        return 0, {"error": str(e)}

print("=== 1. SPIKE LEETCODE PUBLIC QUERIES FOR kamalesh57 ===")
lc_url = "https://leetcode.com/graphql"

# Profile Query
user_profile_query = """
query getUserProfile($username: String!) {
  matchedUser(username: $username) {
    username
    githubUrl
    profile {
      realName
      userAvatar
      ranking
    }
    submitStatsGlobal {
      acSubmissionNum {
        difficulty
        count
        submissions
      }
    }
    userCalendar {
      streak
      totalActiveDays
      submissionCalendar
    }
    tagProblemCounts {
      advanced {
        tagName
        tagSlug
        problemsSolved
      }
      intermediate {
        tagName
        tagSlug
        problemsSolved
      }
      fundamental {
        tagName
        tagSlug
        problemsSolved
      }
    }
  }
}
"""

status, profile_data = fetch_json(lc_url, {
    "query": user_profile_query,
    "variables": {"username": "kamalesh57"}
}, headers={"Referer": "https://leetcode.com/kamalesh57/"})

print(f"Profile query status: {status}")
with open("tool/spikes/v4/leetcode_kamalesh57_profile.json", "w", encoding="utf-8") as f:
    json.dump(profile_data, f, indent=2)

matched = profile_data.get("data", {}).get("matchedUser")
if matched:
    stats = matched.get("submitStatsGlobal", {}).get("acSubmissionNum", [])
    print("kamalesh57 Solved Stats:", stats)
    cal = matched.get("userCalendar", {})
    print("kamalesh57 Calendar:", {
        "streak": cal.get("streak"),
        "totalActiveDays": cal.get("totalActiveDays"),
        "calendar_keys_count": len(json.loads(cal.get("submissionCalendar", "{}") or "{}"))
    })
else:
    print("matchedUser is null for kamalesh57!")

# Test limit in recentAcSubmissionList
for limit in [20, 50, 100]:
    recent_query = """
    query recentAcSubmissions($username: String!, $limit: Int!) {
      recentAcSubmissionList(username: $username, limit: $limit) {
        id
        title
        titleSlug
        timestamp
      }
    }
    """
    s, r_data = fetch_json(lc_url, {
        "query": recent_query,
        "variables": {"username": "kamalesh57", "limit": limit}
    }, headers={"Referer": "https://leetcode.com/kamalesh57/"})
    ac_list = r_data.get("data", {}).get("recentAcSubmissionList", [])
    print(f"recentAcSubmissionList with limit={limit} returned {len(ac_list)} items")
    if limit == 20:
        with open("tool/spikes/v4/leetcode_recent_ac_20.json", "w", encoding="utf-8") as f:
            json.dump(r_data, f, indent=2)
    elif limit == 50:
        with open("tool/spikes/v4/leetcode_recent_ac_50.json", "w", encoding="utf-8") as f:
            json.dump(r_data, f, indent=2)

# Check if there is any other query that returns user question progress
# Such as userProgressQuestionList or userSessionProgress
progress_queries = [
    ("userProgressQuestionList", """
    query userProgressQuestionList($pageNo: Int!, $numPerPage: Int!) {
      userProgressQuestionList(pageNo: $pageNo, numPerPage: $numPerPage) {
        totalNum
        questions {
          questionId
          titleSlug
        }
      }
    }
    """),
    ("userProfileUserQuestionProgress", """
    query userProfileUserQuestionProgress($userSlug: String!) {
      userProfileUserQuestionProgress(userSlug: $userSlug) {
        numAcceptedQuestions {
          difficulty
          count
        }
      }
    }
    """),
    ("skillStats", """
    query skillStats($username: String!) {
      matchedUser(username: $username) {
        tagProblemCounts {
          advanced { tagName tagSlug problemsSolved }
          intermediate { tagName tagSlug problemsSolved }
          fundamental { tagName tagSlug problemsSolved }
        }
      }
    }
    """)
]

for name, q in progress_queries:
    s, d = fetch_json(lc_url, {"query": q, "variables": {"userSlug": "kamalesh57", "username": "kamalesh57", "pageNo": 1, "numPerPage": 20}})
    print(f"Query {name} status: {s}, errors: {d.get('errors') is not None}")
    with open(f"tool/spikes/v4/leetcode_{name}.json", "w", encoding="utf-8") as f:
        json.dump(d, f, indent=2)

# Also test LeetCode daily coding challenge query
daily_query = """
query questionOfToday {
  activeDailyCodingChallengeQuestion {
    date
    userStatus
    link
    question {
      questionId
      questionFrontendId
      title
      titleSlug
      difficulty
      topicTags {
        name
        slug
      }
    }
  }
}
"""
s, daily_data = fetch_json(lc_url, {"query": daily_query})
print(f"Daily challenge query status: {s}")
with open("tool/spikes/v4/leetcode_daily_challenge.json", "w", encoding="utf-8") as f:
    json.dump(daily_data, f, indent=2)
daily_q = daily_data.get("data", {}).get("activeDailyCodingChallengeQuestion", {})
print("Daily question:", daily_q.get("date"), daily_q.get("question", {}).get("title"))

print("\n=== 2. SPIKE GITHUB REPO kamaleshio/Leetcode ===")
gh_repo_url = "https://api.github.com/repos/kamaleshio/Leetcode"
s, repo_info = fetch_json(gh_repo_url)
print(f"GitHub repo info status: {s}")
default_branch = repo_info.get("default_branch", "main")
print(f"Default branch: {default_branch}")
with open("tool/spikes/v4/github_repo_info.json", "w", encoding="utf-8") as f:
    json.dump(repo_info, f, indent=2)

# Fetch tree recursive
tree_url = f"https://api.github.com/repos/kamaleshio/Leetcode/git/trees/{default_branch}?recursive=1"
s, tree_data = fetch_json(tree_url)
print(f"GitHub tree status: {s}, truncated: {tree_data.get('truncated')}")
with open("tool/spikes/v4/github_tree.json", "w", encoding="utf-8") as f:
    json.dump(tree_data, f, indent=2)

tree_entries = tree_data.get("tree", [])
print(f"Total tree entries: {len(tree_entries)}")

# Fetch root README.md
readme_url = f"https://raw.githubusercontent.com/kamaleshio/Leetcode/{default_branch}/README.md"
try:
    req = urllib.request.Request(readme_url, headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(req, timeout=15) as resp:
        readme_text = resp.read().decode('utf-8')
        with open("tool/spikes/v4/github_root_readme.md", "w", encoding="utf-8") as f:
            f.write(readme_text)
        print("Root README.md fetched, length:", len(readme_text))
        # Print first 25 lines of README.md
        print("\n--- Root README preview ---")
        for line in readme_text.splitlines()[:25]:
            print(line)
        print("--- End preview ---\n")
except Exception as e:
    print("Error fetching root README:", e)

print("\n=== 3. SPIKE CODEFORCES CONTESTS ===")
cf_url = "https://codeforces.com/api/contest.list?gym=false"
s, cf_data = fetch_json(cf_url, headers={'User-Agent': 'CodeOrbitApp/1.0'})
print(f"Codeforces contest.list status: {s}, count: {len(cf_data.get('result', []))}")
with open("tool/spikes/v4/codeforces_contests.json", "w", encoding="utf-8") as f:
    json.dump(cf_data, f, indent=2)
if cf_data.get('result'):
    upcoming = [c for c in cf_data['result'] if c.get('phase') == 'BEFORE']
    print(f"Upcoming Codeforces contests: {len(upcoming)}")
    for c in upcoming[:3]:
        print(f" - {c.get('name')} (starts in {abs(c.get('relativeTimeSeconds', 0)) // 3600} hours)")
