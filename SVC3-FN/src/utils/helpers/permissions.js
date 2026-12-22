// import { Permission, Role } from 'node-appwrite';


export function requireRole(req, res, next, allowed) {
  if (!req.team) return res.json({statusCode:400,message:'No team in context'},400);
  if (!allowed.includes(req.team.role)) return res.json({statusCode:403,message:'Forbidden'},403);
  return next();
}


// export const readTeam  = id => Permission.read(Role.team(id));
// export const writeTeam = id => Permission.update(Role.team(id, 'admin'));


// utils/permissions.js
import { Permission, Role } from 'node-appwrite';

export const perms = {
  /** Anyone in the team can read */
  read:       teamId => Permission.read(Role.team(teamId)),

  /** Only admins and above can update */
  update:     teamId => Permission.update(Role.team(teamId, 'admin')),

  /** Only the owner can delete */
  delete:     teamId => Permission.delete(Role.team(teamId, 'owner')),
};

/**
 * Canonical ACL set for a team-scoped document
 */
export function defaultAcl(teamId) {
  return [
    perms.read(teamId),
    perms.update(teamId),
    perms.delete(teamId),
  ];
}

export const sysLabels = ['SysUser'];
export const userLabels = ['TrialUser', 'BasicUser', 'PremiumUser'];
export const adminLabels = ['Admin'];
export function hasRequiredLabels(user, required = []) {
  const actualUserLabels = Array.isArray(user.labels) ? user.labels : [];
  return required.some(label => actualUserLabels.includes(label));
}

export function isAdmin(user, opts = {}) {
  if (!user) return false;

  // 1) Label-based check
  const labels = Array.isArray(user.labels) ? user.labels : [];
  if (
    labels.includes('Admin') ||
    adminLabels.some(l => labels.includes(l)) ||
    sysLabels.some(l => labels.includes(l)) // Sys should implicitly be admin
  ) {
    return true;
  }

  // 2) Team membership check (if you attach memberships to req.user)
  const memberships = Array.isArray(user.memberships) ? user.memberships : [];
  const teamName = opts.teamName || process.env.APPWRITE_ADMIN_TEAM_NAME || 'Admin';
  const teamId   = opts.teamId   || process.env.APPWRITE_ADMIN_TEAM_ID   || null;
  const roleAllow = (opts.roles && opts.roles.length ? opts.roles : ['admin', 'owner'])
    .map(r => String(r).toLowerCase());

  return memberships.some(m => {
    const tn = m.teamName || m.team?.name;
    const tid = m.teamId || m.team?.$id;
    const roles = Array.isArray(m.roles) ? m.roles.map(r => String(r).toLowerCase()) : [];

    const teamMatches = teamId ? tid === teamId : tn === teamName;
    const roleMatches = roleAllow.length ? roles.some(r => roleAllow.includes(r)) : true;

    return teamMatches && roleMatches;
  });
}
