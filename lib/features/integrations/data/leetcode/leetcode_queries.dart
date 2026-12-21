/// Official public GraphQL queries used by LeetCode for profile,
/// recent accepted submissions, and problem details.
class LeetCodeQueries {
  const LeetCodeQueries._();

  static const String getUserProfile = r'''
query getUserProfile($username: String!) {
  matchedUser(username: $username) {
    username
    profile {
      userAvatar
      realName
      ranking
    }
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
}
''';

  static const String getAllQuestionsCount = '''
query allQuestionsCount {
  allQuestionsCount {
    difficulty
    count
  }
}
''';

  static const String getUserQuestionProgress = r'''
query userProfileUserQuestionProgress($userSlug: String!) {
  userProfileUserQuestionProgressV2(userSlug: $userSlug) {
    numAcceptedQuestions {
      count
      difficulty
    }
    numFailedQuestions {
      count
      difficulty
    }
    numUntouchedQuestions {
      count
      difficulty
    }
    userSessionBeatsPercentage {
      difficulty
      percentage
    }
    totalQuestionBeatsPercentage
  }
}
''';

  static const String getRecentAcSubmissions = r'''
query recentAcSubmissions($username: String!, $limit: Int!) {
  recentAcSubmissionList(username: $username, limit: $limit) {
    id
    title
    titleSlug
    timestamp
  }
}
''';

  static const String getQuestionDetail = r'''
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
''';

  /// Public: Search problems by title or frontend id keyword.
  static const String searchProblemset = r'''
query problemsetQuestionList($categorySlug: String, $limit: Int, $skip: Int, $filters: QuestionListFilterInput) {
  problemsetQuestionList: questionList(
    categorySlug: $categorySlug
    limit: $limit
    skip: $skip
    filters: $filters
  ) {
    questions: data {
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
''';

  /// Authenticated: Session status check and username identity.
  static const String getUserStatus = '''
query globalData {
  userStatus {
    isSignedIn
    username
    realName
    avatar
    userSlug
    isPremium
  }
}
''';

  /// Authenticated: Paginated submission history list.
  static const String getSubmissionList = r'''
query submissionList($offset: Int!, $limit: Int!, $lastKey: String, $slug: String) {
  submissionList(offset: $offset, limit: $limit, lastKey: $lastKey, questionSlug: $slug) {
    lastKey
    hasNext
    submissions {
      id
      statusDisplay
      lang
      runtime
      timestamp
      url
      isPending
      title
      memory
      titleSlug
    }
  }
}
''';

  /// Authenticated: Full submission details including source code, percentiles, and runtime.
  static const String getSubmissionDetails = r'''
query submissionDetails($submissionId: Int!) {
  submissionDetails(submissionId: $submissionId) {
    runtime
    runtimeDisplay
    runtimePercentile
    memory
    memoryDisplay
    memoryPercentile
    code
    timestamp
    statusCode
    lang {
      name
      verboseName
    }
    question {
      questionId
      titleSlug
      title
    }
    notes
    topicTags {
      tagId
      slug
      name
    }
  }
}
''';
}
