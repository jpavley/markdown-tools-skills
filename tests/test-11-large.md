# Large Spec Document Test

This file simulates a realistic specification document with 1000+ lines,
5 large tables, and mixed content throughout.

## 1. Overview

This document describes a hypothetical mobile application called DataSync Pro.
DataSync Pro provides real-time data synchronization between mobile devices,
tablets, and desktop computers. The application supports offline-first
architecture with conflict resolution.

### 1.1 Purpose

The purpose of this specification is to define the complete feature set,
architecture, and implementation details for DataSync Pro v2.0.

### 1.2 Scope

This specification covers:
- User interface design and navigation
- Data model and persistence layer
- Network synchronization protocol
- Conflict resolution strategies
- Performance requirements
- Security and privacy considerations

### 1.3 Definitions

| Term | Definition |
| --- | --- |
| CRDT | Conflict-free Replicated Data Type |
| OT | Operational Transformation |
| WAL | Write-Ahead Log |
| SSE | Server-Sent Events |
| MVCC | Multi-Version Concurrency Control |
| LWW | Last-Writer-Wins |
| HLC | Hybrid Logical Clock |
| VV | Version Vector |

## 2. Architecture

### 2.1 System Components

The system consists of the following major components:

- **Mobile Client** — iOS and Android native applications
- **Desktop Client** — macOS and Windows Electron-based applications
- **Sync Server** — Cloud-hosted synchronization coordinator
- **Conflict Resolver** — Server-side conflict resolution engine
- **Storage Layer** — Distributed database with replication

### 2.2 Component Interactions

Each client maintains a local database that mirrors the server state.
Changes are queued locally and sent to the server when connectivity
is available. The server broadcasts changes to all connected clients
using Server-Sent Events (SSE).

### 2.3 Technology Stack

| Layer | Technology | Version | Notes |
| --- | --- | --- | --- |
| iOS Client | Swift + SwiftUI | 6.0 | Minimum iOS 18 |
| Android Client | Kotlin + Compose | 2.0 | Minimum API 28 |
| Desktop Client | Electron + React | 28.0 | Cross-platform |
| Sync Server | Go | 1.22 | High concurrency |
| Database | PostgreSQL | 16 | JSONB support |
| Cache | Redis | 7.2 | Pub/sub + caching |
| Message Queue | NATS | 2.10 | At-most-once delivery |
| CDN | CloudFront | N/A | Static assets only |
| Auth | Auth0 | N/A | OAuth 2.0 + OIDC |
| Monitoring | Datadog | N/A | APM + logs + metrics |
| CI/CD | GitHub Actions | N/A | Build + test + deploy |
| Infrastructure | Terraform + AWS | 1.7 | IaC managed |

### 2.4 Data Flow

```
Client --> Local DB --> Sync Queue --> Server --> Broadcast --> Other Clients
                                        |
                                        v
                                  Conflict Check
                                        |
                                   +---------+
                                   | Resolve |
                                   +---------+
```

## 3. Data Model

### 3.1 Core Entities

The application manages the following core entities:

#### User

```json
{
  "id": "uuid",
  "email": "string",
  "displayName": "string",
  "avatarUrl": "string?",
  "createdAt": "datetime",
  "updatedAt": "datetime",
  "syncVersion": "integer"
}
```

#### Workspace

```json
{
  "id": "uuid",
  "name": "string",
  "ownerId": "uuid",
  "memberIds": ["uuid"],
  "settings": "json",
  "createdAt": "datetime",
  "updatedAt": "datetime",
  "syncVersion": "integer"
}
```

#### Document

```json
{
  "id": "uuid",
  "workspaceId": "uuid",
  "title": "string",
  "content": "json",
  "authorId": "uuid",
  "tags": ["string"],
  "createdAt": "datetime",
  "updatedAt": "datetime",
  "syncVersion": "integer"
}
```

#### SyncEvent

```json
{
  "id": "uuid",
  "entityType": "string",
  "entityId": "uuid",
  "operation": "create|update|delete",
  "payload": "json",
  "clientId": "uuid",
  "timestamp": "hlc",
  "version": "integer"
}
```

### 3.2 Entity Relationships

- A User belongs to many Workspaces
- A Workspace has many Documents
- A Document has many SyncEvents
- A SyncEvent references one Entity

### 3.3 Schema Versioning

| Version | Date | Changes | Migration |
| --- | --- | --- | --- |
| 1.0 | 2024-01-15 | Initial schema | N/A |
| 1.1 | 2024-03-01 | Added tags to Document | Additive |
| 1.2 | 2024-05-15 | Added settings to Workspace | Additive |
| 2.0 | 2024-08-01 | Restructured SyncEvent payload | Destructive |
| 2.1 | 2024-10-15 | Added HLC timestamps | Additive |
| 2.2 | 2025-01-10 | Added conflict metadata | Additive |
| 2.3 | 2025-03-20 | Partitioned SyncEvent table | Structural |
| 2.4 | 2025-06-01 | Added workspace archival flag | Additive |
| 2.5 | 2025-08-15 | Migrated to JSONB content | Destructive |
| 3.0 | 2025-11-01 | Full CRDT-based content model | Destructive |

## 4. Screens

### 4.1 Login Screen

The login screen supports email/password and OAuth providers.

Features:
- Email + password input
- "Sign in with Apple" button
- "Sign in with Google" button
- "Forgot password" link
- "Create account" link
- Biometric unlock (if previously authenticated)

### 4.2 Home Screen

The home screen shows recent documents and workspaces.

Features:
- Search bar at top
- Recent documents carousel
- Workspace list (grid or list view toggle)
- Sync status indicator
- Settings gear icon
- Create new document FAB

### 4.3 Document Editor

The document editor provides a rich text editing experience.

Features:
- Title editing
- Rich text toolbar (bold, italic, headings, lists)
- Real-time collaboration cursors
- Offline indicator
- Auto-save every 5 seconds
- Version history sidebar
- Conflict resolution banner (when applicable)

### 4.4 Settings Screen

The settings screen manages user preferences and sync configuration.

Features:
- Profile editing
- Notification preferences
- Sync frequency control
- Storage usage display
- Export/Import data
- Account deletion

### 4.5 Conflict Resolution Screen

When conflicts are detected, users are presented with a diff view.

Features:
- Side-by-side diff
- "Accept mine" / "Accept theirs" / "Merge" options
- Highlighted conflict regions
- Preview of merged result
- History of previous conflict resolutions

## 5. API Endpoints

### 5.1 Authentication

```
POST   /api/v2/auth/login
POST   /api/v2/auth/register
POST   /api/v2/auth/refresh
POST   /api/v2/auth/logout
DELETE /api/v2/auth/account
```

### 5.2 Workspaces

```
GET    /api/v2/workspaces
POST   /api/v2/workspaces
GET    /api/v2/workspaces/:id
PUT    /api/v2/workspaces/:id
DELETE /api/v2/workspaces/:id
POST   /api/v2/workspaces/:id/members
DELETE /api/v2/workspaces/:id/members/:userId
```

### 5.3 Documents

```
GET    /api/v2/workspaces/:id/documents
POST   /api/v2/workspaces/:id/documents
GET    /api/v2/documents/:id
PUT    /api/v2/documents/:id
DELETE /api/v2/documents/:id
GET    /api/v2/documents/:id/history
POST   /api/v2/documents/:id/restore/:version
```

### 5.4 Sync

```
GET    /api/v2/sync/status
POST   /api/v2/sync/push
GET    /api/v2/sync/pull?since=:version
GET    /api/v2/sync/stream (SSE)
POST   /api/v2/sync/resolve
```

## 6. Sync Protocol

### 6.1 Push Protocol

1. Client collects all pending SyncEvents from local queue
2. Client sends batch POST to `/api/v2/sync/push`
3. Server validates each event
4. Server checks for conflicts
5. If no conflicts: apply and broadcast
6. If conflicts: return conflict details for client resolution

### 6.2 Pull Protocol

1. Client sends GET to `/api/v2/sync/pull?since=<last_version>`
2. Server returns all events since the requested version
3. Client applies events to local database
4. Client updates its sync version bookmark

### 6.3 Real-time Stream

1. Client connects to SSE endpoint
2. Server pushes events as they occur
3. Client applies events incrementally
4. On disconnect, client falls back to pull protocol

### 6.4 Conflict Resolution

| Conflict Type | Detection | Resolution Strategy |
| --- | --- | --- |
| Update-Update | Same entity modified by two clients | LWW with HLC timestamp |
| Update-Delete | Entity modified by one client, deleted by another | Delete wins (configurable) |
| Create-Create | Same ID created by two clients | Rename duplicate |
| Schema Mismatch | Client on older schema version | Force upgrade |
| Parent Delete | Child modified, parent deleted | Cascade delete (warn user) |
| Concurrent Move | Item moved to different parents | Last move wins |
| Content Merge | Text content changed in same region | Three-way merge |
| Permission Change | Access revoked during offline edit | Reject with notification |
| Batch Conflict | Multiple items in batch have conflicts | Per-item resolution |
| Quota Exceeded | Sync would exceed storage quota | Block sync, notify user |

## 7. Performance Requirements

### 7.1 Response Times

- Login: < 500ms
- Document load: < 200ms (local), < 1s (remote)
- Sync push: < 300ms per batch
- Sync pull: < 500ms for up to 1000 events
- Search: < 100ms (local), < 500ms (remote)
- Conflict resolution: < 2s per conflict

### 7.2 Throughput

- 10,000 concurrent SSE connections per server
- 5,000 sync pushes per second per server
- 50,000 document reads per second (cached)

### 7.3 Storage

- Maximum document size: 10MB
- Maximum workspace size: 1GB
- Maximum total storage per user: 5GB (free), 50GB (paid)

### 7.4 Battery and Network

- Background sync: < 1% battery per hour
- Sync payload compression: gzip, target 70% reduction
- Offline queue: unlimited entries, LRU eviction at 100MB

## 8. Security

### 8.1 Authentication

- OAuth 2.0 with PKCE for mobile clients
- JWT access tokens (15-minute expiry)
- Refresh tokens (30-day expiry, rotation on use)
- Biometric unlock stores encrypted refresh token in Keychain

### 8.2 Authorization

- Workspace-level RBAC: Owner, Editor, Viewer
- Document-level permissions inherit from workspace
- API key authentication for server-to-server

### 8.3 Encryption

- TLS 1.3 for all network communication
- AES-256-GCM for data at rest
- End-to-end encryption for premium workspaces (NaCl box)

### 8.4 Privacy

- GDPR compliant (data export, deletion, consent)
- CCPA compliant (opt-out, disclosure)
- No third-party analytics (first-party only)
- Minimal server-side logging (no PII in logs)

## 9. Testing Strategy

### 9.1 Unit Tests

- Minimum 80% code coverage
- All conflict resolution paths tested
- All data model serialization round-trips tested

### 9.2 Integration Tests

- Client-server sync flow
- Multi-client conflict scenarios
- Schema migration paths
- OAuth flow with mock provider

### 9.3 Performance Tests

- Load testing with k6 (10K concurrent users)
- Latency percentiles (p50, p95, p99)
- Memory leak detection (72-hour soak test)

### 9.4 Test Environments

| Environment | Purpose | Data | URL |
| --- | --- | --- | --- |
| Local | Development | Seeded mock data | localhost:8080 |
| Staging | Pre-release validation | Anonymized production snapshot | staging.datasync.dev |
| Canary | Rolling deployment (5% traffic) | Production data | canary.datasync.app |
| Production | Live service | Real user data | api.datasync.app |
| DR | Disaster recovery | Replicated from production | dr.datasync.app |

## 10. Deployment

### 10.1 Release Process

1. Feature branch PR reviewed and approved
2. CI runs all test suites
3. Merge to main triggers staging deploy
4. QA validation on staging (manual + automated)
5. Tag release version
6. Canary deployment (5% traffic)
7. Monitor error rates and latency for 1 hour
8. Full production rollout
9. Post-deploy verification

### 10.2 Rollback

- Automated rollback if error rate exceeds 1%
- Manual rollback via single-command deploy
- Database migrations are always backward-compatible
- Feature flags for gradual rollout

### 10.3 Infrastructure

- 3 AWS regions (us-east-1, eu-west-1, ap-southeast-1)
- Auto-scaling: 2-20 instances per region
- Database: Multi-AZ RDS with read replicas
- CDN: CloudFront for static assets
- WAF: AWS WAF with OWASP rule set

## 11. Monitoring

### 11.1 Metrics

- Request latency (p50, p95, p99)
- Error rate by endpoint
- Sync event throughput
- Conflict rate by type
- Active SSE connections
- Database query latency
- Cache hit rate

### 11.2 Alerts

| Alert | Threshold | Action |
| --- | --- | --- |
| High error rate | > 1% for 5 minutes | Page on-call |
| High latency | p99 > 5s for 10 minutes | Page on-call |
| Sync backlog | > 10K pending events | Warn in Slack |
| Database CPU | > 80% for 15 minutes | Auto-scale read replicas |
| Memory usage | > 90% for 5 minutes | Page on-call |
| Certificate expiry | < 30 days | Warn in Slack |
| Disk usage | > 85% | Warn in Slack |
| Failed deployments | Any | Page on-call |
| SSE disconnections | > 100/min | Warn in Slack |
| Conflict rate spike | > 5% of syncs | Investigate |

### 11.3 Dashboards

- **Overview** — Request rate, error rate, latency heatmap
- **Sync Health** — Event throughput, conflict rate, queue depth
- **Infrastructure** — CPU, memory, disk, network across all regions
- **User Activity** — DAU, MAU, documents created, sync frequency
- **Business** — Conversion rate, churn, storage usage, plan distribution

## 12. Roadmap

### 12.1 Phase 1: Foundation (Q1 2025)

- Core sync protocol
- iOS and Android clients
- Basic conflict resolution (LWW)
- Authentication and workspace management

### 12.2 Phase 2: Collaboration (Q2 2025)

- Real-time collaboration cursors
- Rich text editor improvements
- Comment threads on documents
- Workspace activity feed

### 12.3 Phase 3: Enterprise (Q3 2025)

- Admin console
- SAML SSO integration
- Audit logging
- Advanced RBAC

### 12.4 Phase 4: Intelligence (Q4 2025)

- Smart conflict resolution (ML-based)
- Document search with semantic understanding
- Auto-categorization and tagging
- Usage analytics dashboard

## 13. Appendix

### 13.1 Glossary

- **Sync Version** — Monotonically increasing counter for ordering events
- **HLC** — Hybrid Logical Clock combining physical and logical time
- **CRDT** — Data structure that can be merged without conflicts
- **LWW** — Last-Writer-Wins conflict resolution strategy
- **SSE** — Server-Sent Events for real-time server-to-client communication
- **RBAC** — Role-Based Access Control
- **PKCE** — Proof Key for Code Exchange (OAuth extension)

### 13.2 References

- [Martin Kleppmann: Designing Data-Intensive Applications](https://dataintensive.net)
- [CRDTs: The Hard Parts (Martin Kleppmann)](https://www.youtube.com/watch?v=x7drE24geUw)
- [Hybrid Logical Clocks (Kulkarni et al.)](https://cse.buffalo.edu/tech-reports/2014-04.pdf)
- [RFC 6749: OAuth 2.0](https://tools.ietf.org/html/rfc6749)
- [Apple: Synchronizing a Local Store to the Cloud](https://developer.apple.com/documentation/coredata/synchronizing_a_local_store_to_the_cloud)

### 13.3 Change Log

| Date | Author | Change |
| --- | --- | --- |
| 2024-01-15 | A. Smith | Initial draft |
| 2024-03-01 | B. Jones | Added sync protocol |
| 2024-05-15 | A. Smith | Added security section |
| 2024-08-01 | C. Park | Restructured data model |
| 2024-10-15 | A. Smith | Added HLC details |
| 2025-01-10 | D. Lee | Added conflict resolution |
| 2025-03-20 | B. Jones | Added monitoring section |
| 2025-06-01 | A. Smith | Added roadmap |
| 2025-08-15 | C. Park | Updated deployment section |
| 2025-11-01 | A. Smith | Added CRDT content model |

## 14. Detailed API Reference

### 14.1 Authentication Endpoints

#### POST /api/v2/auth/login

Request body:

```json
{
  "email": "user@example.com",
  "password": "securePassword123",
  "deviceId": "uuid",
  "deviceName": "John's iPhone"
}
```

Response (200):

```json
{
  "accessToken": "eyJhbGciOi...",
  "refreshToken": "dGhpcyBpcyB...",
  "expiresIn": 900,
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "displayName": "John"
  }
}
```

Error responses:

| Status | Code | Description |
| --- | --- | --- |
| 400 | INVALID_REQUEST | Missing required fields |
| 401 | INVALID_CREDENTIALS | Wrong email or password |
| 403 | ACCOUNT_LOCKED | Too many failed attempts |
| 403 | ACCOUNT_SUSPENDED | Account suspended by admin |
| 429 | RATE_LIMITED | Too many requests |
| 500 | INTERNAL_ERROR | Server error |

#### POST /api/v2/auth/register

Request body:

```json
{
  "email": "newuser@example.com",
  "password": "securePassword123",
  "displayName": "New User",
  "acceptedTerms": true
}
```

Response (201):

```json
{
  "user": {
    "id": "uuid",
    "email": "newuser@example.com",
    "displayName": "New User"
  },
  "verificationEmailSent": true
}
```

#### POST /api/v2/auth/refresh

Request body:

```json
{
  "refreshToken": "dGhpcyBpcyB..."
}
```

Response (200):

```json
{
  "accessToken": "eyJhbGciOi...",
  "refreshToken": "bmV3IHJlZnJl...",
  "expiresIn": 900
}
```

### 14.2 Workspace Endpoints

#### GET /api/v2/workspaces

Query parameters:
- `page` (integer, default: 1)
- `perPage` (integer, default: 20, max: 100)
- `sort` (string: "name", "updatedAt", "createdAt")
- `order` (string: "asc", "desc")

Response (200):

```json
{
  "workspaces": [
    {
      "id": "uuid",
      "name": "My Workspace",
      "memberCount": 5,
      "documentCount": 42,
      "updatedAt": "2025-01-15T10:30:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "perPage": 20,
    "total": 3,
    "totalPages": 1
  }
}
```

#### POST /api/v2/workspaces

Request body:

```json
{
  "name": "New Workspace",
  "settings": {
    "defaultPermission": "editor",
    "allowPublicSharing": false,
    "encryptionEnabled": true
  }
}
```

### 14.3 Document Endpoints

#### GET /api/v2/documents/:id/history

Query parameters:
- `limit` (integer, default: 50)
- `before` (datetime, for pagination)

Response (200):

```json
{
  "versions": [
    {
      "version": 42,
      "authorId": "uuid",
      "authorName": "Alice",
      "timestamp": "2025-01-15T10:30:00Z",
      "changesSummary": "Updated introduction section",
      "sizeBytes": 15420
    }
  ],
  "hasMore": true
}
```

### 14.4 Sync Endpoints

#### POST /api/v2/sync/push

Request body:

```json
{
  "clientId": "uuid",
  "events": [
    {
      "entityType": "document",
      "entityId": "uuid",
      "operation": "update",
      "payload": { "title": "New Title" },
      "timestamp": "2025-01-15T10:30:00Z:0001",
      "version": 42
    }
  ]
}
```

Response (200 — no conflicts):

```json
{
  "accepted": 1,
  "rejected": 0,
  "conflicts": [],
  "serverVersion": 1043
}
```

Response (209 — conflicts detected):

```json
{
  "accepted": 0,
  "rejected": 1,
  "conflicts": [
    {
      "entityType": "document",
      "entityId": "uuid",
      "clientVersion": 42,
      "serverVersion": 43,
      "conflictType": "update-update",
      "serverPayload": { "title": "Different Title" }
    }
  ],
  "serverVersion": 1043
}
```

## 15. Error Handling

### 15.1 Error Response Format

All errors follow a consistent format:

```json
{
  "error": {
    "code": "ENTITY_NOT_FOUND",
    "message": "The requested document was not found",
    "details": {
      "entityType": "document",
      "entityId": "uuid"
    },
    "requestId": "uuid",
    "timestamp": "2025-01-15T10:30:00Z"
  }
}
```

### 15.2 Error Code Reference

| Code | HTTP Status | Description | Retry |
| --- | --- | --- | --- |
| INVALID_REQUEST | 400 | Request validation failed | No |
| UNAUTHORIZED | 401 | Authentication required | No |
| TOKEN_EXPIRED | 401 | Access token expired | Yes (refresh) |
| FORBIDDEN | 403 | Insufficient permissions | No |
| ENTITY_NOT_FOUND | 404 | Resource does not exist | No |
| CONFLICT | 409 | Version conflict detected | Yes (resolve) |
| PAYLOAD_TOO_LARGE | 413 | Request body exceeds limit | No |
| RATE_LIMITED | 429 | Too many requests | Yes (backoff) |
| INTERNAL_ERROR | 500 | Unexpected server error | Yes (backoff) |
| SERVICE_UNAVAILABLE | 503 | Server is temporarily down | Yes (backoff) |
| GATEWAY_TIMEOUT | 504 | Upstream service timeout | Yes (backoff) |
| SYNC_VERSION_MISMATCH | 409 | Client sync version is stale | Yes (pull) |
| QUOTA_EXCEEDED | 402 | Storage quota reached | No (upgrade) |
| MAINTENANCE_MODE | 503 | Scheduled maintenance window | Yes (wait) |
| SCHEMA_UPGRADE_REQUIRED | 426 | Client needs app update | No (update) |

### 15.3 Retry Strategy

Clients should implement exponential backoff for retryable errors:

1. Initial delay: 100ms
2. Multiplier: 2x
3. Max delay: 30s
4. Max retries: 5
5. Jitter: +/- 20% random variation

## 16. Client SDK

### 16.1 iOS SDK API

```swift
class DataSyncClient {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
    func getWorkspaces() async throws -> [Workspace]
    func createWorkspace(name: String) async throws -> Workspace
    func getDocuments(workspaceId: UUID) async throws -> [Document]
    func createDocument(workspaceId: UUID, title: String) async throws -> Document
    func updateDocument(_ document: Document) async throws -> Document
    func deleteDocument(id: UUID) async throws
    func syncPush() async throws -> SyncResult
    func syncPull() async throws -> [SyncEvent]
    func startRealtimeSync() async throws -> AsyncStream<SyncEvent>
    func resolveConflict(_ conflict: Conflict, resolution: Resolution) async throws
}
```

### 16.2 Android SDK API

```kotlin
class DataSyncClient {
    suspend fun login(email: String, password: String): User
    suspend fun logout()
    suspend fun getWorkspaces(): List<Workspace>
    suspend fun createWorkspace(name: String): Workspace
    suspend fun getDocuments(workspaceId: UUID): List<Document>
    suspend fun createDocument(workspaceId: UUID, title: String): Document
    suspend fun updateDocument(document: Document): Document
    suspend fun deleteDocument(id: UUID)
    suspend fun syncPush(): SyncResult
    suspend fun syncPull(): List<SyncEvent>
    fun startRealtimeSync(): Flow<SyncEvent>
    suspend fun resolveConflict(conflict: Conflict, resolution: Resolution)
}
```

### 16.3 SDK Configuration

| Setting | Default | Description |
| --- | --- | --- |
| baseUrl | https://api.datasync.app | Server URL |
| syncInterval | 30s | Auto-sync frequency |
| maxRetries | 5 | Max retry attempts |
| retryDelay | 100ms | Initial retry delay |
| maxBatchSize | 100 | Max events per sync push |
| enableRealtime | true | Use SSE for real-time updates |
| compressionEnabled | true | Gzip request/response bodies |
| logLevel | warn | SDK logging level |
| offlineQueueLimit | 100MB | Max offline queue size |
| conflictStrategy | lww | Default conflict resolution |
| encryptionKey | null | E2E encryption key |
| certificatePinning | true | Enable certificate pinning |

## 17. Migration Guide

### 17.1 Migrating from v1 to v2

Key changes in v2:

1. **Authentication** — Moved from API keys to OAuth 2.0
2. **Sync Protocol** — Changed from polling to SSE
3. **Data Model** — SyncEvent payload restructured
4. **Conflict Resolution** — Added HLC-based ordering
5. **API Prefix** — Changed from `/api/v1/` to `/api/v2/`

### 17.2 Breaking Changes

- `POST /api/v1/sync` replaced by `POST /api/v2/sync/push`
- `GET /api/v1/sync` replaced by `GET /api/v2/sync/pull`
- SyncEvent.timestamp changed from Unix epoch to HLC string
- Workspace.members changed from embedded to reference IDs
- Document.content changed from string to JSONB

### 17.3 Migration Steps

1. Update SDK to v2.0
2. Run database migration script
3. Re-authenticate all active sessions
4. Update webhook URLs (if configured)
5. Verify sync status after migration

## 18. Operational Runbooks

### 18.1 High Error Rate

**Symptoms:** Error rate > 1% for 5+ minutes

**Investigation steps:**
1. Check Datadog APM for error distribution
2. Identify affected endpoints
3. Check database connection pool status
4. Review recent deployments
5. Check third-party service status (Auth0, Redis)

**Mitigation:**
- If deployment-related: rollback
- If database-related: failover to replica
- If third-party: enable fallback mode

### 18.2 Sync Backlog

**Symptoms:** > 10K pending sync events

**Investigation steps:**
1. Check NATS queue depth
2. Monitor sync worker CPU and memory
3. Check for poison messages
4. Review sync event payload sizes

**Mitigation:**
- Scale sync workers
- Increase batch processing size
- Purge stale events (> 30 days)

### 18.3 Database Performance

**Symptoms:** Query latency p99 > 1s

**Investigation steps:**
1. Check slow query log
2. Review index usage statistics
3. Check table bloat and vacuum status
4. Monitor connection pool utilization

**Mitigation:**
- Add missing indexes
- Run VACUUM ANALYZE
- Scale read replicas
- Optimize problematic queries

## 19. Compliance

### 19.1 GDPR Requirements

| Requirement | Implementation | Status |
| --- | --- | --- |
| Right to access | Data export API | Complete |
| Right to erasure | Account deletion flow | Complete |
| Data portability | JSON/CSV export | Complete |
| Consent management | In-app consent UI | Complete |
| Breach notification | Automated alerting | Complete |
| DPO contact | Support page | Complete |
| Processing records | Audit log | Complete |
| Cross-border transfers | EU data residency | Complete |

### 19.2 SOC 2 Controls

- Access control reviews (quarterly)
- Encryption key rotation (annual)
- Penetration testing (annual)
- Vulnerability scanning (weekly)
- Security awareness training (annual)
- Incident response drills (semi-annual)

### 19.3 HIPAA Considerations

Currently not HIPAA compliant. Required changes for HIPAA:
- BAA agreements with all subprocessors
- PHI encryption at rest and in transit
- Minimum necessary access controls
- Audit logging of all PHI access
- Employee HIPAA training

## 20. Capacity Planning

### 20.1 Growth Projections

| Metric | Current | 6 Months | 12 Months | 24 Months |
| --- | --- | --- | --- | --- |
| Monthly Active Users | 10,000 | 25,000 | 75,000 | 200,000 |
| Documents Created/Day | 5,000 | 12,000 | 40,000 | 100,000 |
| Sync Events/Day | 500,000 | 1,200,000 | 4,000,000 | 10,000,000 |
| Storage (TB) | 2 | 5 | 15 | 40 |
| SSE Connections (peak) | 3,000 | 8,000 | 25,000 | 60,000 |
| API Requests/Day | 2,000,000 | 5,000,000 | 15,000,000 | 40,000,000 |

### 20.2 Infrastructure Scaling Triggers

| Component | Current Size | Scale Trigger | Scale Action |
| --- | --- | --- | --- |
| API Servers | 4 instances | CPU > 70% avg | Add 2 instances |
| Sync Workers | 4 instances | Queue > 5K | Add 2 instances |
| Database Primary | db.r6g.xlarge | CPU > 60% | Upgrade instance |
| Read Replicas | 2 replicas | Query latency > 500ms | Add replica |
| Redis Cluster | 3 nodes | Memory > 80% | Add node |
| NATS Cluster | 3 nodes | Message backlog > 10K | Add node |

### 20.3 Cost Projections

Monthly infrastructure costs by growth stage:

- **Current (10K MAU):** $3,200/month
- **6 months (25K MAU):** $5,800/month
- **12 months (75K MAU):** $14,500/month
- **24 months (200K MAU):** $38,000/month

Cost optimization opportunities:
- Reserved instances for predictable workloads (30% savings)
- S3 Intelligent-Tiering for document storage (15% savings)
- Spot instances for batch processing (60% savings)
- CDN caching for read-heavy endpoints (20% reduction in API load)

---

*End of specification document.*
