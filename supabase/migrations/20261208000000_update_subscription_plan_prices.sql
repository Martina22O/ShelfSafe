-- ==============================================================================
-- ShelfSafe Schema Migration: Update Approved Paid Subscription Plan Pricing
-- ==============================================================================
-- Forward-only, minimal migration updating public.subscription_plans to the
-- approved pricing and durations:
--   - Monthly:     PHP 119.00 (1 month / 30 days)
--   - Quarterly:   PHP 329.00 (3 months / 90 days)
--   - Semi-Annual: PHP 599.00 (6 months / 180 days)
--   - Annual:      PHP 999.00 (12 months / 365 days)
--
-- Preserves existing plan IDs, existing user_subscriptions rows, expiration
-- dates, 30-day free trial behavior, and historical subscription_events records.
-- ==============================================================================

INSERT INTO public.subscription_plans (id, name, price_php, duration_days, billing_cycle, is_active)
VALUES
    ('premium_monthly', 'Monthly Premium', 119.00, 30, 'monthly', TRUE),
    ('premium_quarterly', 'Quarterly Premium', 329.00, 90, 'quarterly', TRUE),
    ('premium_semiannual', 'Semi-Annual Premium', 599.00, 180, 'semiannual', TRUE),
    ('premium_annual', 'Annual Premium', 999.00, 365, 'annual', TRUE)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    price_php = EXCLUDED.price_php,
    duration_days = EXCLUDED.duration_days,
    billing_cycle = EXCLUDED.billing_cycle,
    is_active = EXCLUDED.is_active;

-- Deactivate any non-approved plans without deleting historical references
UPDATE public.subscription_plans
SET is_active = FALSE
WHERE id NOT IN (
    'premium_monthly',
    'premium_quarterly',
    'premium_semiannual',
    'premium_annual'
);
