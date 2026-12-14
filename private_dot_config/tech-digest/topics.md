# What the weekly tech digest watches

Edit freely: tech-digest pastes this file verbatim into the prompt.

## Reader

Staff-level JVM engineer and architect on a B2B SaaS platform team: Kotlin and Spring Boot
services on AWS ECS Fargate, Terraform, Datadog, GitHub Actions and CircleCI, Gradle builds.
Owns infra, CI/CD, authorization infrastructure and the API gateway. Uses Claude Code
heavily, and runs local LLMs as a hobby. Twenty years in, so skip the basics and give
consequences: what breaks, what to plan for, what it costs.

## Stack, highest priority first

- Spring: Boot, Framework, Security (authz, OAuth2 resource server, method security),
  Data, Cloud, Spring AI, Spring Cloud AWS (awspring.io)
- JVM: OpenJDK releases and JEPs (Valhalla, Loom, Leyden, Panama), GraalVM, Kotlin and
  KEEPs, coroutines, Jackson 3, Netty, Micrometer, Testcontainers
- Build and CI: Gradle, Maven, GitHub Actions (runner, pricing, security), CircleCI
- AWS: ECS, Fargate, ALB, API Gateway, IAM, RDS and Aurora PostgreSQL, S3, SQS/SNS,
  CloudFront, Bedrock, CDK. Skip regional-availability-only announcements.
- Infra as code: Terraform, the AWS provider, OpenTofu
- Observability: Datadog (APM, dd-trace-java, agent, pricing), OpenTelemetry
- PostgreSQL releases
- AI-assisted engineering: Claude Code, Claude models and API, MCP spec, agentic coding
  practice, and what it does to teams and review
- Security: CVEs and supply-chain incidents touching anything above
- Architecture and engineering practice: API gateways, authz (Zanzibar-style, OPA/Cedar),
  platform engineering, multi-tenant SaaS, the industry itself (hiring, layoffs, AI's effect)

## Sources to check

- spring.io/blog, calendar.spring.io, awspring.io
- inside.java, openjdk.org/jeps (targeted, proposed), jdk.java.net
- blog.jetbrains.com/kotlin, github.com/Kotlin/KEEP
- blog.gradle.org
- aws.amazon.com/new and aws.amazon.com/blogs/containers
- hashicorp.com/blog, github.blog/changelog, circleci.com/changelog
- datadoghq.com/blog and docs.datadoghq.com release notes
- anthropic.com/news, the Claude Code changelog, modelcontextprotocol.io
- postgresql.org/about/news
- infoq.com (Java, architecture), martinfowler.com, Thoughtworks Technology Radar (new volumes)
- The Pragmatic Engineer: newsletter.pragmaticengineer.com/feed for public posts; full
  paid issues if they were forwarded to work Gmail
- Hacker News and lobste.rs threads on any of the above, for what practitioners actually think
