local github = { from: 'notifications@github.com' };
local reason(name) = { cc: name + '@noreply.github.com' };
local archive = {
  archive: true,
  markRead: true,
};

{
  version: 'v1alpha3',
  rules: [
    // Automated security reports do not require inbox triage.
    {
      filter: {
        and: [
          { from: 'security-notifications@prefect.io' },
          {
            or: [
              { subject: 'Sysdig Scanning Report - New Workloads:' },
              { subject: 'Sysdig Scanning Report - New Hosts:' },
              { subject: 'SentinelOne - New Suspicious threat detected' },
            ],
          },
        ],
      },
      actions: archive,
    },
    // Ignore all GitHub activity performed by these automation bots. Gmail's
    // from operator matches the display name in GitHub's From header.
    {
      filter: {
        or: [
          { from: 'vercel[bot]' },
          { from: 'github-actions[bot]' },
          { from: 'dependabot[bot]' },
          { from: 'renovate[bot]' },
          { from: 'prefect-renovate[bot]' },
        ],
      },
      actions: archive,
    },
    // Ignore short-lived release automation PRs opened and merged by the
    // Prefect CI bot. This intentionally ignores comments on those PRs too.
    {
      filter: {
        and: [
          github,
          { subject: '[PrefectHQ/platform] nebula-' },
        ],
      },
      actions: archive,
    },
    // Ignore automated dependency rollout PRs across Prefect repositories.
    // This intentionally ignores comments on those PRs too.
    {
      filter: {
        and: [
          github,
          { subject: 'dependency-version-' },
        ],
      },
      actions: archive,
    },
    // Ignore Renovate and Dependabot PR threads, including human comments.
    {
      filter: {
        and: [
          github,
          {
            or: [
              { subject: '(deps): Update' },
              { subject: '] Bump ' },
            ],
          },
        ],
      },
      actions: archive,
    },
    // SwiftBar tracks outstanding reviews. Archive only the initial request
    // email so later comments on the PR still reach the inbox.
    {
      filter: {
        and: [
          github,
          reason('review_requested'),
          { has: 'requested your review on' },
        ],
      },
      actions: archive,
    },
    {
      filter: {
        and: [
          github,
          { subject: 'Deployment review in' },
        ],
      },
      actions: archive,
    },
    // CI results are available on the PR and do not require inbox triage.
    {
      filter: {
        and: [
          github,
          reason('ci_activity'),
        ],
      },
      actions: archive,
    },
    // Ignore merges, closures, and reopenings. GitHub lists every reason a
    // user is on a thread, so the state_change reason stays on later comments
    // and is missing from merges. Match the event text in the body instead.
    {
      filter: {
        and: [
          github,
          {
            or: [
              { has: 'Merged #' },
              { has: 'Closed #' },
              { has: 'Reopened #' },
            ],
          },
        ],
      },
      actions: archive,
    },
    // Ignore newly opened PRs received because a repository is watched,
    // unless they mention the user or a team.
    {
      filter: {
        and: [
          github,
          reason('subscribed'),
          { has: 'wants to merge' },
          { not: reason('mention') },
          { not: reason('team_mention') },
        ],
      },
      actions: archive,
    },
  ],
  tests: [
    {
      name: 'archive Sysdig new workload scanning reports',
      messages: [{
        from: 'security-notifications@prefect.io',
        subject: 'Sysdig Scanning Report - New Workloads: Daily High+ CVEs (cloud2) report available',
      }],
      actions: archive,
    },
    {
      name: 'archive Sysdig new host scanning reports',
      messages: [{
        from: 'security-notifications@prefect.io',
        subject: 'Sysdig Scanning Report - New Hosts: Daily High+ CVEs (cloud2) report available',
      }],
      actions: archive,
    },
    {
      name: 'archive SentinelOne suspicious threat notifications',
      messages: [{
        from: 'security-notifications@prefect.io',
        subject: "SentinelOne - New Suspicious threat detected - machine trent's Apple MacBook Pro",
      }],
      actions: archive,
    },
    {
      name: 'keep other security notifications',
      messages: [{
        from: 'security-notifications@prefect.io',
        subject: 'Action required: security incident update',
      }],
      actions: {},
    },
    {
      name: 'archive activity from Vercel bot',
      messages: [{
        from: 'vercel[bot]',
        subject: 'Preview deployment completed',
      }],
      actions: archive,
    },
    {
      name: 'archive activity from GitHub Actions bot',
      messages: [{
        from: 'github-actions[bot]',
        subject: 'Update dependency versions',
      }],
      actions: archive,
    },
    {
      name: 'archive activity from Dependabot',
      messages: [{
        from: 'dependabot[bot]',
        subject: '[PrefectHQ/prefect] Bump pydantic from 2.11.8 to 2.11.9 (PR #19001)',
      }],
      actions: archive,
    },
    {
      name: 'archive activity from Renovate',
      messages: [{
        from: 'renovate[bot]',
        subject: '[PrefectHQ/prefect] chore(deps): Update dependency pydantic to v2.11.9 (PR #19002)',
      }],
      actions: archive,
    },
    {
      name: 'archive activity from Prefect Renovate',
      messages: [{
        from: 'prefect-renovate[bot]',
        subject: 'Re: [PrefectHQ/cluster-deployment] chore(deps): Update Helm release sysdig-deploy to v1.116.1 (PR #609)',
      }],
      actions: archive,
    },
    {
      name: 'archive comments in Renovate PR threads',
      messages: [{
        from: 'notifications@github.com',
        subject: 'Re: [PrefectHQ/cluster-deployment] chore(deps): Update Helm release sysdig-deploy to v1.116.1 (PR #609)',
      }],
      actions: archive,
    },
    {
      name: 'archive comments in Dependabot PR threads',
      messages: [{
        from: 'notifications@github.com',
        subject: 'Re: [PrefectHQ/prefect] Bump pydantic from 2.11.8 to 2.11.9 (PR #19001)',
      }],
      actions: archive,
    },
    {
      name: 'keep activity from other bots',
      messages: [{
        from: 'codecov[bot]',
        subject: 'Coverage report',
      }],
      actions: {},
    },
    {
      name: 'archive a Prefect release automation PR',
      messages: [{
        from: 'notifications@github.com',
        subject: '[PrefectHQ/platform] nebula-7167fad (PR #12043)',
      }],
      actions: archive,
    },
    {
      name: 'archive an automated dependency rollout PR',
      messages: [{
        from: 'notifications@github.com',
        subject: 'Re: [PrefectHQ/cluster-deployment] dependency-version-minor-2026-07-30 (PR #539)',
      }],
      actions: archive,
    },
    {
      name: 'keep other PRs in PrefectHQ/platform',
      messages: [{
        from: 'notifications@github.com',
        subject: '[PrefectHQ/platform] Improve API reliability (PR #12044)',
      }],
      actions: {},
    },
    {
      name: 'archive a direct review request',
      messages: [{
        from: 'notifications@github.com',
        cc: ['review_requested@noreply.github.com'],
        body: 'alice requested your review on org/repo#123.',
      }],
      actions: archive,
    },
    {
      name: 'keep a comment while review is requested',
      messages: [{
        from: 'notifications@github.com',
        cc: ['review_requested@noreply.github.com'],
        body: 'alice commented on this pull request.',
      }],
      actions: {},
    },
    {
      name: 'archive GitHub deployment review requests',
      messages: [{
        from: 'notifications@github.com',
        subject: 'Deployment review in PrefectHQ/nebula-ui',
      }],
      actions: archive,
    },
    {
      name: 'archive CI activity',
      messages: [{
        from: 'notifications@github.com',
        cc: ['ci_activity@noreply.github.com'],
        body: 'Web tests failed.',
      }],
      actions: archive,
    },
    {
      name: 'archive a PR merge',
      messages: [{
        from: 'notifications@github.com',
        cc: ['review_requested@noreply.github.com', 'comment@noreply.github.com'],
        body: 'Merged #5911 into main.',
      }],
      actions: archive,
    },
    {
      name: 'archive a PR closure',
      messages: [{
        from: 'notifications@github.com',
        cc: ['author@noreply.github.com', 'state_change@noreply.github.com'],
        body: 'Closed #5912.',
      }],
      actions: archive,
    },
    {
      name: 'keep a review on a PR whose state the user changed',
      messages: [{
        from: 'notifications@github.com',
        cc: [
          'review_requested@noreply.github.com',
          'author@noreply.github.com',
          'state_change@noreply.github.com',
          'subscribed@noreply.github.com',
        ],
        body: '@alice approved this pull request.',
      }],
      actions: {},
    },
    {
      name: 'archive a newly opened watched PR',
      messages: [{
        from: 'notifications@github.com',
        cc: ['subscribed@noreply.github.com'],
        body: 'alice wants to merge two commits into main from feature.',
      }],
      actions: archive,
    },
    {
      name: 'keep a newly opened watched PR that mentions the user',
      messages: [{
        from: 'notifications@github.com',
        cc: ['mention@noreply.github.com', 'subscribed@noreply.github.com'],
        body: 'alice wants to merge two commits into main from feature.',
      }],
      actions: {},
    },
    {
      name: 'keep a comment on a watched PR',
      messages: [{
        from: 'notifications@github.com',
        cc: ['subscribed@noreply.github.com'],
        body: 'alice commented on this pull request.',
      }],
      actions: {},
    },
  ],
}
