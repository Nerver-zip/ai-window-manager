-- awm:temp-store-memory
-- awm:transaction-immediate
-- Remove retired Antigravity Argon data from current/history views.
-- Durable action intents remain to preserve dedupe and uncertain-outcome safety.
DELETE FROM usage_intervals
WHERE provider_id = 'antigravity' AND window_kind GLOB 'antigravity_argon_*';

DELETE FROM window_samples
WHERE provider_id = 'antigravity' AND window_kind GLOB 'antigravity_argon_*';

DELETE FROM usage_series_state
WHERE provider_id = 'antigravity' AND window_kind GLOB 'antigravity_argon_*';

DELETE FROM observed_window_cycles
WHERE provider_id = 'antigravity' AND window_kind GLOB 'antigravity_argon_*';

DELETE FROM observed_cycle_closures
WHERE provider_id = 'antigravity' AND window_kind GLOB 'antigravity_argon_*';

-- Remove event history that carries retired Argon targets, including the previous
-- retirement audit and the observation/scheduler events that exposed old labels.
DELETE FROM events
WHERE provider_id = 'antigravity'
  AND lower(COALESCE(data_json, '')) LIKE '%argon%';

DELETE FROM events
WHERE provider_id = 'antigravity'
  AND lower(COALESCE(reason_code, '')) LIKE '%argon%';

-- Keep each durable intent and its unique dedupe key, but remove Argon-specific
-- target and retirement metadata from its explanation.
UPDATE action_intents
SET explanation_json = json_remove(
  explanation_json,
  '$.windowKind',
  '$.currentWindow',
  '$.eligibilityGeneration',
  '$.policyId',
  '$.retiredQuotaScope',
  '$.retiredPolicyId',
  '$.retiredIntentState',
  '$.retiredReasonCode'
)
WHERE provider_id = 'antigravity'
  AND json_valid(explanation_json)
  AND lower(explanation_json) LIKE '%argon%';
