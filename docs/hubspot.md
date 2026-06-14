# HubSpot source (PR #489)

**Upstream:** [sources/community/hubspot](https://github.com/withcoral/coral/tree/main/sources/community/hubspot)  
**Merged:** [withcoral/coral#489](https://github.com/withcoral/coral/pull/489)

Query HubSpot CRM contacts, companies, deals, tickets, and owners. Designed for cross-source joins with bundled Stripe, Intercom, and Linear sources on `email`.

## Install

```bash
export HUBSPOT_ACCESS_TOKEN=pat-na1-...
coral source add --file sources/community/hubspot/manifest.yaml
coral source test hubspot
```

Create private app: **Settings → Integrations → Private Apps** with CRM read scopes.

## Tables

| Table | Description |
|-------|-------------|
| `contacts` | People; join key `email` |
| `companies` | Accounts; join key `domain` |
| `deals` | Pipeline opportunities |
| `tickets` | CRM service tickets |
| `owners` | CRM owners |
| `search_contacts` | Exact email lookup (requires `email` filter) |

## Example queries

```sql
-- Contacts with owner
SELECT c.email, c.firstname, c.lastname, o.email AS owner_email
FROM hubspot.contacts c
LEFT JOIN hubspot.owners o ON c.hubspot_owner_id = o.id
LIMIT 20;

-- Lookup by email
SELECT id, contact_email, firstname, lastname
FROM hubspot.search_contacts
WHERE email = 'customer@example.com'
LIMIT 5;

-- Pipeline summary
SELECT dealstage, COUNT(*) AS deal_count
FROM hubspot.deals
GROUP BY dealstage
ORDER BY deal_count DESC;
```

More: [examples/hubspot.sql](../examples/hubspot.sql)

## Cross-source (requires bundled Stripe)

```sql
SELECT s.email, d.dealname, d.dealstage
FROM stripe.customers s
JOIN hubspot.contacts c ON LOWER(s.email) = LOWER(c.email)
JOIN hubspot.deals d ON d.hubspot_owner_id = c.hubspot_owner_id
WHERE d.dealstage NOT IN ('closedwon', 'closedlost')
LIMIT 20;
```

## Notes

- Read-only v1; HubSpot Cloud only
- Use `search_contacts` when you know the email (rate limits ~4 req/s)
- Fixed property set per table in v1
