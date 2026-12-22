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

export const sysLabels = ['Sys'];
export const userLabels = ['User'];
export function hasRequiredLabels(user, required = []) {
  const userLabels = Array.isArray(user.labels) ? user.labels : [];

  return required.every(label => userLabels.includes(label));
}
