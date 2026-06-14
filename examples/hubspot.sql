-- Coral hubspot community source (PR #489)
-- Requires: HUBSPOT_ACCESS_TOKEN=pat-na1-...

-- Contacts with owner
SELECT c.email, c.firstname, c.lastname, o.email AS owner_email
FROM hubspot.contacts c
LEFT JOIN hubspot.owners o ON c.hubspot_owner_id = o.id
LIMIT 20;

-- Exact email lookup (search_contacts requires email filter)
SELECT id, contact_email, firstname, lastname
FROM hubspot.search_contacts
WHERE email = 'customer@example.com'
LIMIT 5;

-- Pipeline summary
SELECT dealstage, COUNT(*) AS deal_count
FROM hubspot.deals
GROUP BY dealstage
ORDER BY deal_count DESC;

-- Open tickets
SELECT subject, content, hs_pipeline_stage, hs_ticket_priority
FROM hubspot.tickets
WHERE hs_pipeline_stage NOT IN ('closed', '4')
LIMIT 20;
