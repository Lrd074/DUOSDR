-- Reserve explicit audit action names for the future content and AI admin endpoints.
-- The current app has no content editor endpoint; existing audit writes remain unchanged.
alter table public.admin_audit_logs drop constraint if exists admin_audit_logs_action_check;
alter table public.admin_audit_logs
  add constraint admin_audit_logs_action_check check (action in (
    'permission.granted', 'permission.revoked', 'role.changed',
    'module.access_granted', 'module.access_revoked', 'setting.changed',
    'content.edited', 'content.published', 'ai.config_changed'
  ));

