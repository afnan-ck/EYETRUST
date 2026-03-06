-- Manual migration for link_clicks table
-- Adds reviewer_id, is_user_affiliate, processed columns

ALTER TABLE link_clicks ADD COLUMN reviewer_id INT NULL;
ALTER TABLE link_clicks ADD COLUMN is_user_affiliate BOOLEAN DEFAULT FALSE;
ALTER TABLE link_clicks ADD COLUMN processed BOOLEAN DEFAULT FALSE;

-- Do NOT add FK constraint to reviewer_id to avoid issues with existing null data.
-- Application logic should handle referential integrity.
