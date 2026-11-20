import urllib.request
import json
import time

def test_leetcode_public(username="neal_wu"):
    url = 'https://leetcode.com/graphql'
    query = """
    query getUserProfile($username: String!) {
      matchedUser(username: $username) {
        username
        submitStatsGlobal {
          acSubmissionNum {
            difficulty
            count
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
      recentAcSubmissionList(username: $username, limit: 15) {
        id
        title
        titleSlug
        timestamp
      }
    }
    """
    body = json.dumps({"query": query, "variables": {"username": username}}).encode('utf-8')
    headers = {
        'Content-Type': 'application/json',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Referer': f'https://leetcode.com/{username}/',
    }
    t0 = time.time()
    req = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = resp.read().decode('utf-8')
            elapsed = time.time() - t0
            parsed = json.loads(data)
            print(f"LeetCode Public query status: {resp.status} ({elapsed*1000:.1f} ms)")
            with open("tool/spikes/leetcode_public_response.json", "w", encoding="utf-8") as f:
                f.write(json.dumps(parsed, indent=2))
            matched = parsed.get("data", {}).get("matchedUser")
            if matched:
                print(f"Matched user: {matched.get('username')}")
                print(f"Solved counts: {matched.get('submitStatsGlobal', {}).get('acSubmissionNum')}")
                print(f"Recent AC count: {len(parsed.get('data', {}).get('recentAcSubmissionList', []))}")
            else:
                print("No matchedUser found:", parsed)
            return True
    except Exception as e:
        print(f"LeetCode Public query error: {e}")
        return False

def test_codeforces_public(handle="tourist"):
    url = f"https://codeforces.com/api/user.info?handles={handle}"
    sub_url = f"https://codeforces.com/api/user.status?handle={handle}&from=1&count=10"
    headers = {'User-Agent': 'CodeOrbitApp/1.0'}
    
    t0 = time.time()
    try:
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req, timeout=10) as resp:
            info = json.loads(resp.read().decode('utf-8'))
            elapsed = time.time() - t0
            print(f"Codeforces user.info status: {resp.status} ({elapsed*1000:.1f} ms), status field: {info.get('status')}")
            with open("tool/spikes/codeforces_info_response.json", "w", encoding="utf-8") as f:
                f.write(json.dumps(info, indent=2))
                
        time.sleep(2) # Codeforces rate limit: 1 request per 2 seconds
        t0 = time.time()
        req2 = urllib.request.Request(sub_url, headers=headers)
        with urllib.request.urlopen(req2, timeout=10) as resp2:
            subs = json.loads(resp2.read().decode('utf-8'))
            elapsed = time.time() - t0
            print(f"Codeforces user.status status: {resp2.status} ({elapsed*1000:.1f} ms), returned {len(subs.get('result', []))} submissions")
            with open("tool/spikes/codeforces_subs_response.json", "w", encoding="utf-8") as f:
                f.write(json.dumps(subs, indent=2))
            return True
    except Exception as e:
        print(f"Codeforces query error: {e}")
        return False

def test_github_device_flow():
    # GitHub device flow initiation endpoint
    url = "https://github.com/login/device/code"
    headers = {
        'Accept': 'application/json',
        'User-Agent': 'CodeOrbitApp/1.0',
        'Content-Type': 'application/json',
    }
    # Test with dummy client id to verify the endpoint behavior and response structure
    body = json.dumps({"client_id": "dummy_client_id_for_spike", "scope": "repo"}).encode('utf-8')
    req = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = resp.read().decode('utf-8')
            print(f"GitHub Device Flow status: {resp.status}")
    except urllib.error.HTTPError as e:
        resp_body = e.read().decode('utf-8')
        print(f"GitHub Device Flow endpoint reached (HTTP {e.code}): {resp_body}")
        with open("tool/spikes/github_device_flow_probe.json", "w", encoding="utf-8") as f:
            f.write(resp_body)
    except Exception as e:
        print(f"GitHub Device Flow error: {e}")

def test_leetcode_problem(slug="two-sum"):
    url = 'https://leetcode.com/graphql'
    query = """
    query questionDetail($titleSlug: String!) {
      question(titleSlug: $titleSlug) {
        questionId
        questionFrontendId
        title
        titleSlug
        difficulty
        content
        topicTags {
          name
          slug
        }
      }
    }
    """
    body = json.dumps({"query": query, "variables": {"titleSlug": slug}}).encode('utf-8')
    headers = {
        'Content-Type': 'application/json',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
    }
    req = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            q = data['data']['question']
            print(f"LeetCode Problem {q['questionFrontendId']}: {q['title']} ({q['difficulty']})")
            print(f"Tags: {[t['name'] for t in q['topicTags']]}")
            print(f"HTML statement length: {len(q['content'])} chars")
            with open("tool/spikes/leetcode_problem_response.json", "w", encoding="utf-8") as f:
                f.write(json.dumps(data, indent=2))
            return True
    except Exception as e:
        print(f"LeetCode Problem query error: {e}")
        return False

def test_active_users():
    url = 'https://leetcode.com/graphql'
    query = """
    query recentAcSubmissions($username: String!, $limit: Int!) {
      recentAcSubmissionList(username: $username, limit: $limit) {
        id
        title
        titleSlug
        timestamp
      }
    }
    """
    for u in ['lee215', 'StefanPochmann', 'votrubac']:
        body = json.dumps({'query': query, 'variables': {'username': u, 'limit': 5}}).encode('utf-8')
        req = urllib.request.Request(url, data=body, headers={'Content-Type': 'application/json', 'User-Agent': 'Mozilla/5.0'})
        try:
            with urllib.request.urlopen(req, timeout=10) as r:
                d = json.loads(r.read().decode('utf-8'))
                subs = d.get('data', {}).get('recentAcSubmissionList', [])
                print(f"User {u} recent AC count: {len(subs)}")
                if subs:
                    print("Sample submission:", subs[0])
                    with open("tool/spikes/leetcode_recent_ac_sample.json", "w", encoding="utf-8") as f:
                        f.write(json.dumps(subs, indent=2))
                    break
        except Exception as e:
            print(f"{u} error: {e}")

if __name__ == "__main__":
    print("Testing LeetCode Public API...")
    test_leetcode_public()
    print("\nTesting LeetCode Active User AC list...")
    test_active_users()
    print("\nTesting LeetCode Problem Detail...")
    test_leetcode_problem()
    print("\nTesting Codeforces Public API...")
    test_codeforces_public()
    print("\nTesting GitHub Device Flow endpoint...")
    test_github_device_flow()
