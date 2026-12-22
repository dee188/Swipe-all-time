// controllers/therapists.controller.ts (additions + replacements)
import { Databases, ID, Query, Permission, Role } from 'node-appwrite';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { createLogger } from '../utils/helpers/logger.js';
import { ErrorHelper } from '../utils/helpers/error.js';
import { hasRequiredLabels, userLabels, isAdmin as isAdminHelper } from '../utils/helpers/permissions.js';
import { ADMIN_ONLY_FIELDS, handleSlotSchema, handleCreateTherapySchema, handleUpdateTherapySchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

const SESSION_MINUTES = 60;
const SEARCH_HORIZON_DAYS = 30;
const BLOCKING_BOOKING_STATUSES = ['pending','confirmed','active'];

function dayName(dt) {
  return dt.toFormat('cccc').toLowerCase(); // 'monday'..'sunday'
}
function parseHM(hm) {
  const [h, m] = hm.split(':').map(Number);
  return { h, m };
}

// permissions for slot docs
const permsForOwner = (ownerId) => ([
  Permission.read(Role.user(ownerId)),
  Permission.write(Role.user(ownerId)),
  Permission.delete(Role.user(ownerId)),
  Permission.read(Role.team('Admin')),
  Permission.write(Role.team('Admin')),
  Permission.delete(Role.team('Admin')),
]);

// helpers to CRUD availability in bulk (replace semantics)
async function listAvailability(db, therapistId) {
  return db.listDocuments(
    config.db.id,
    config.db.collections.therapistAvailability,
    [ Query.equal('therapistId', therapistId), Query.limit(200) ]
  );
}

async function replaceAvailability(db, therapistId, ownerUserId, slots) {
  if (!slots?.length) {
    // delete all
    const existing = await listAvailability(db, therapistId);
    await Promise.all(existing.documents.map(d =>
      db.deleteDocument(config.db.id, config.db.collections.therapistAvailability, d.$id)
    ));
    return;
  }

  DocumentSanitizer.assertNoOverlaps(slots);

  // wipe old
  const existing = await listAvailability(db, therapistId);
  await Promise.all(existing.documents.map(d =>
    db.deleteDocument(config.db.id, config.db.collections.therapistAvailability, d.$id)
  ));

  // create new
  await Promise.all(
    slots.map(s =>
      db.createDocument(
        config.db.id,
        config.db.collections.therapistAvailability,
        ID.unique(),
        {
          therapistId,
          day: s.day,
          fromTime: s.fromTime,
          toTime: s.toTime,
          timezone: s.timezone ?? null
        },
        permsForOwner(ownerUserId)
      )
    )
  );
}

// ---------- existing schemas (createSchema / updateSchema) – just add "availability" to create, nothing else changes ----------
export function makeTherapistsController(client) {
  const logger = createLogger();
  const db = new Databases(client);
  const isAdmin = (u) => isAdminHelper(u);

  return {
    /** POST /api/v1/therapists */
    async handleCreateTherapist(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateTherapySchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const data = validated.data;
        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!data.userId) {
            return res.json({
              statusCode: 401,
              statusMessage: 'Unauthorized',
              error: 'Unauthorized user',
            }, 401);
          }
          if (currentUser.$id !== data.userId) {
            return res.json({
              statusCode: 403,
              statusMessage: 'Forbidden',
              error: 'You are not allowed',
            }, 403);
          }
        }

        const ownerId = (data.userId && isAdmin(currentUser)) ? data.userId : currentUser.$id;
        const docId = ownerId;

        // prevent duplicate
        const exists = await db.listDocuments(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          [ 
            Query.equal('$id', docId), 
            Query.limit(1) 
          ]
        );

        if (exists.total > 0) {
          return res.json({ statusCode: 409, error: 'Profile already exists.' }, 409);
        }

        const now = Math.floor(Date.now() / 1000);

        const payload = {
          userId: ownerId,
          createdAt: now,
          updatedAt: now,

          fullName: data.fullName,
          dateOfBirth: data.dateOfBirth,
          gender: data.gender ?? null,
          residentialAddress: data.residentialAddress ?? null,
          countryOfPractice: data.countryOfPractice,
          stateOfPractice: data.stateOfPractice ?? null,
          cityOfPractice: data.cityOfPractice ?? null,

          professionalTitle: data.professionalTitle,
          yearsOfExperience: data.yearsOfExperience,
          specializations: data.specializations ?? [],
          languagesSpoken: data.languagesSpoken ?? [],

          consultationType: data.consultationType,
          rateCentsPerHour: data.rateCentsPerHour ?? null,

          highestQualification: data.highestQualification ?? null,
          licenseCertNumber: data.licenseCertNumber ?? null,
          issuingBody: data.issuingBody ?? null,
          licenseFiles: data.licenseFiles ?? [],
          identityFiles: data.identityFiles ?? [],

          therapeuticApproach: data.therapeuticApproach ?? null,
          groupsServed: data.groupsServed ?? [],
          sessionModes: data.sessionModes ?? [],
          acceptsEmergencyOrCrisis: data.acceptsEmergencyOrCrisis ?? false,
          clientPromptExamples: data.clientPromptExamples ?? null,

          acknowledgedProfessionalConduct: data.acknowledgedProfessionalConduct ?? true,
          applicationStatus: data.applicationStatus,
          // applicationStatus: data.submit ? 'submitted' : 'draft',
          reviewNotes: null,
          reviewedAt: null,
          reviewedBy: null,

          isPublic: false,
          bio: null,
          avatarFileId: null,
          rating: 0,
          completedSessions: 0,
        };

        // create profile
        const profileDoc = await db.createDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          docId, payload, permsForOwner(ownerId)
        );

        if (data.availability && data.availability.length) {
          try {
            // normalize day casing
            const normalized = data.availability.map(s => ({
              ...s,
              day: s.day.toLowerCase()
            }));
            await replaceAvailability(db, profileDoc.$id, ownerId, normalized);
          } catch (e) {
            // rollback profile to keep state consistent
            await db.deleteDocument(config.db.id, config.db.collections.therapistProfiles, profileDoc.$id).catch(() => {});
            throw e;
          }
        } else {
          // no availability passed => ensure clean slate
          await replaceAvailability(db, profileDoc.$id, ownerId, []);
        }

        // return res.json({
        //   statusCode: 201, success: true,
        //   data: { therapistId: profileDoc.$id, ...profileDoc }
        // }, 201);

        return res.json({statusCode: 201, success: true }, 201);
      } catch (err) {
        logger.error('handleCreateTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/therapists/:id  (use :id = 'me' for current user) */
    async handleUpdateTherapist(req, res) {
      try {
        const currentUser = req.user;
        const therapistIdParam = req.params.id;
        const therapistId = therapistIdParam === 'me' ? currentUser.$id : therapistIdParam;

        if (!therapistId) {
          return res.json({ statusCode: 400, error: 'Missing therapist id' }, 400);
        }

        // Allow only owner or admin
        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        const parsed = handleUpdateTherapySchema.safeParse(req.bodyJson);
        if (!parsed.success) return ErrorHelper.zod(parsed.error, res);

        const data = parsed.data;

        // Non-admins cannot touch admin-only fields
        if (!isAdmin(currentUser)) {
          for (const key of Object.keys(data)) {
            if (ADMIN_ONLY_FIELDS.has(key)) {
              return res.json({
                statusCode: 403,
                statusMessage: 'Forbidden',
                error: `Field '${key}' can only be modified by an admin.`
              }, 403);
            }
          }
        }

        // If isPublic=true is attempted, require approved (admin branch below will handle)
        if (data.isPublic && !isAdmin(currentUser)) {
          return res.json({
            statusCode: 403,
            statusMessage: 'Forbidden',
            error: 'Only admins can publish profiles.',
          }, 403);
        }

        // Admin business rule: only allow publish when approved
        if (isAdmin(currentUser) && data.isPublic === true) {
          const existing = await db.getDocument(
            config.db.id, 
            config.db.collections.therapistProfiles, 
            therapistId
          );
          if (existing.applicationStatus !== 'approved') {
            return res.json({
              statusCode: 400,
              error: 'Profile must be approved before making it public.'
            }, 400);
          }
        }

        if (data.availability && data.availability.length) { 
            // normalize day casing
            const normalized = data.availability.map(s => ({
              ...s,
              day: s.day.toLowerCase()
            }));
            await replaceAvailability(db, therapistId, therapistId, normalized);
          
        }

        const now = Math.floor(Date.now() / 1000);
        const updates = { ...data, updatedAt: now };

        // These should never be set by clients
        delete updates.userId;
        delete updates.availability;

        const doc = await db.updateDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          therapistId, 
          updates
        );

        return res.json({ statusCode: 200, success: true }, 200);

      } catch (err) {
        logger.error('handleUpdateTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/therapists/:id/activate  (use :id = 'me' for current user) */
    async handleActivateTherapist(req, res) {

      try {
        const currentUser = req.user;
        const therapistIdParam = req.params.id;
        const therapistId = therapistIdParam === 'me' ? currentUser.$id : therapistIdParam;

        if (!therapistId) {
          return res.json({ statusCode: 400, error: 'Missing therapist id' }, 400);
        }

        const existing = await db.getDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          therapistId
        );

        if (!existing.userId) {
          return res.json({ 
            statusCode: 401,
            statusMessage: "Unauthorized",
            error: "Unauthorized user" 
          }, 401);
        }

        if(currentUser.$id !== existing.userId) {
          return res.json({ 
            statusCode: 403,
            statusMessage: "Forbidden",
            error: "You are not allowed"
          }, 403);
        }

        if (existing.applicationStatus !== 'approved') {
          return res.json({
            statusCode: 400,
            error: 'Profile must be approved before making it public.'
          }, 400);
        }

        const doc = await db.updateDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          therapistId, 
          {
            isPublic: true
          }
        );

        return res.json({ statusCode: 201, success: true }, 201);
      } catch (err) {
        logger.error('handleActivateTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/therapists/:id  (use :id = 'me' for current user) */
    async handleDeleteTherapist(req, res) {
      try {
        const currentUser = req.user;
        const therapistIdParam = req.params.id;
        const therapistId = therapistIdParam === 'me' ? currentUser.$id : therapistIdParam;

        if (!therapistId) {
          return res.json({ statusCode: 400, error: 'Missing therapist id' }, 400);
        }

        // Only owner or admin
        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        const therapist = await db.getDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          therapistId
        ).catch(() => null);

        if (!therapist) {
          return res.json({
            statusCode: 404,
            statusMessage: "not_found",
            error: "Therapist not found" 
          }, 404);
        }   

        await db.deleteDocument(
          config.db.id, 
          config.db.collections.therapistProfiles, 
          therapistId
        );

        await db.deleteDocuments(
          config.db.id, 
          config.db.collections.therapistAvailability, 
          [ Query.equal('therapistId', therapistId) ]
        );

        return res.json({ statusCode: 200, success: true }, 200);

      } catch (err) {
        logger.error('handleDeleteTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    // ---------- AVAILABILITY ENDPOINTS ----------

    /** GET /api/v1/therapists/:id/availability  (:id can be 'me') */
    async handleListAvailability(req, res) {
      try {
        const currentUser = req.user;
        const therapistId = (req.params.id === 'me') ? currentUser.$id : req.params.id;
        const list = await listAvailability(db, therapistId);
        return res.json({ statusCode: 200, success: true, data: list.documents }, 200);
      } catch (err) {
        logger.error('handleListAvailability', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PUT /api/v1/therapists/:id/availability – replace weekly schedule */
    async handleReplaceAvailability(req, res) {
      try {
        const currentUser = req.user;
        const therapistId = (req.params.id === 'me') ? currentUser.$id : req.params.id;

        // only owner or admin
        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        const parsed = availabilitySchema.safeParse(req.bodyJson);
        if (!parsed.success) return ErrorHelper.zod(parsed.error, res);

        const normalized = parsed.data.map(s => ({ ...s, day: s.day.toLowerCase() }));
        await replaceAvailability(db, therapistId, therapistId, normalized);

        const list = await listAvailability(db, therapistId);
        return res.json({ statusCode: 200, success: true, data: list.documents }, 200);
      } catch (err) {
        logger.error('handleReplaceAvailability', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/therapists/:id/availability/:slotId – edit one slot */
    async handleUpdateAvailabilitySlot(req, res) {
      try {
        const currentUser = req.user;
        const therapistId = (req.params.id === 'me') ? currentUser.$id : req.params.id;
        const slotId = req.params.slotId;

        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        const part = handleSlotSchema.partial();
        const parsed = part.safeParse(req.bodyJson);
        if (!parsed.success) return ErrorHelper.zod(parsed.error, res);
        const data = parsed.data;

        // To enforce no overlaps reliably, we rebuild the day list when times/day change
        if (data.day || data.fromTime || data.toTime) {
          // load slot + siblings on that day (after change)
          const currentSlot = await db.getDocument(
            config.db.id, config.db.collections.therapistAvailability, slotId
          );
          if (currentSlot.therapistId !== therapistId) {
            return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
          }

          const newDay = (data.day || currentSlot.day).toLowerCase();
          const newFrom = data.fromTime || currentSlot.fromTime;
          const newTo = data.toTime || currentSlot.toTime;

          const siblings = await db.listDocuments(
            config.db.id,
            config.db.collections.therapistAvailability,
            [ Query.equal('therapistId', therapistId), Query.equal('day', newDay), Query.limit(200) ]
          );

          const slots = siblings.documents
            .filter(d => d.$id !== slotId)
            .map(d => ({ day: newDay, fromTime: d.fromTime, toTime: d.toTime }));

          slots.push({ day: newDay, fromTime: newFrom, toTime: newTo });
          DocumentSanitizer.assertNoOverlaps(slots);
        }

        const updated = await db.updateDocument(
          config.db.id,
          config.db.collections.therapistAvailability,
          slotId,
          data
        );

        return res.json({ statusCode: 200, success: true, data: updated }, 200);
      } catch (err) {
        logger.error('handleUpdateAvailabilitySlot', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/therapists/:id/availability/:slotId */
    async handleDeleteAvailabilitySlot(req, res) {
      try {
        const currentUser = req.user;
        const therapistId = (req.params.id === 'me') ? currentUser.$id : req.params.id;
        const slotId = req.params.slotId;

        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        // (optional) verify slot.owner matches therapistId
        const slot = await db.getDocument(
          config.db.id, config.db.collections.therapistAvailability, slotId
        );
        if (slot.therapistId !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        await db.deleteDocument(
          config.db.id, config.db.collections.therapistAvailability, slotId
        );

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error('handleDeleteAvailabilitySlot', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** 
     * GET /api/v1/therapists/discover
     * Query params:
     *  - limit (default 12), cursor (use profile $id), q (name contains),
     *  - country, state, city, language, specialization, sessionMode, minRating
     */
    async handleListTherapistsWithNextSlot(req, res) {

      try {
        const { limit = '12', cursor, q, country, state, city, language, specialization, sessionMode, minRating } = req.query;

        const filters = [
          Query.equal('applicationStatus', 'approved'),
          Query.equal('isPublic', true),
          Query.limit(Math.min(Number(limit) || 12, 50)),
          Query.orderDesc('updatedAt')
        ];

        if (cursor) filters.push(Query.cursorAfter(cursor));
        if (q) filters.push(Query.search('fullName', q));
        if (country) filters.push(Query.equal('countryOfPractice', country));
        if (state) filters.push(Query.equal('stateOfPractice', state));
        if (city) filters.push(Query.equal('cityOfPractice', city));
        if (language) filters.push(Query.search('languagesSpoken', language));
        if (specialization) filters.push(Query.search('specializations', specialization));
        if (sessionMode) filters.push(Query.search('sessionModes', sessionMode));
        if (minRating) filters.push(Query.greaterThanEqual('rating', Number(minRating)));

        // 1) get public therapists
        const list = await db.listDocuments(
          config.db.id,
          config.db.collections.therapistProfiles,
          filters
        );

        // 2) compute next slot for each
        const nowUtc = DateTime.utc();

        const items = await Promise.all(
          list.documents.map(async (p) => {
            const found = await findNextAvailableSlot(db, p.$id, nowUtc);
            const startUtc = found?.startUtc ?? null;

            // Friendly label like "MON, SEP 20 - 5:30 PM GMT"
            const nextAvailableLabel = startUtc
              ? startUtc.setZone('UTC').toFormat("ccc, LLL dd - h:mm a 'GMT'")
              : null;

            return {
              id: p.$id,
              fullName: p.fullName,
              professionalTitle: p.professionalTitle,
              rating: p.rating ?? 0,
              rateCentsPerHour: p.rateCentsPerHour ?? null,
              consultationType: p.consultationType, // "Free" | "Paid"
              specializations: p.specializations ?? [],
              languagesSpoken: p.languagesSpoken ?? [],
              sessionModes: p.sessionModes ?? [],
              avatarFileId: p.avatarFileId ?? null,

              // next slot output
              nextAvailableUtc: startUtc ? startUtc.toISO() : null,
              nextAvailableLabel, // for the card footer

              // lightweight location for filtering badges
              countryOfPractice: p.countryOfPractice,
              stateOfPractice: p.stateOfPractice,
              cityOfPractice: p.cityOfPractice,
            };
          })
        );

        return res.json({
          statusCode: 200,
          success: true,
          data: {
            therapists: items,
            pageInfo: {
              total: list.total,
              hasMore: !!list.documents.length && list.documents[list.documents.length - 1]?.$id !== undefined && (list.total > items.length),
              nextCursor: list.documents[list.documents.length - 1]?.$id ?? null
            }
          }
        }, 200);

      } catch (err) {
        createLogger().error('handleListTherapistsWithNextSlot', err);
        return ErrorHelper.handle(err, res);
      }
    },

    async findNextAvailableSlot(db, therapistId, nowUtc = DateTime.utc(), horizonDays = SEARCH_HORIZON_DAYS, sessionMinutes = SESSION_MINUTES) {
    
      // 1) Weekly availability
      const avail = await db.listDocuments(
        config.db.id,
        config.db.collections.therapistAvailability,
        [ Query.equal('therapistId', therapistId), Query.limit(200) ]
      );
      if (avail.total === 0) return null;
    
      // Group slots by day
      const byDay = {};
      for (const s of avail.documents) {
        (byDay[s.day] ??= []).push({
          fromTime: s.fromTime,
          toTime: s.toTime,
          timezone: s.timezone || null,
        });
      }
    
      // 2) Relevant bookings within horizon (anything blocking)
      const horizonEndUtc = nowUtc.plus({ days: horizonDays });
      const bookings = await db.listDocuments(
        config.db.id,
        config.db.collections.therapistBookings,
        [
          Query.equal('therapistId', therapistId),
          Query.greaterThan('endAt', nowUtc.toISO()),
          Query.lessThan('startAt', horizonEndUtc.toISO()),
          Query.equal('status', BLOCKING_BOOKING_STATUSES), // Appwrite allows array equality
          Query.limit(200)
        ]
      );
    
      // We’ll scan day-by-day
      for (let d = 0; d <= horizonDays; d++) {
        // start of the current day in UTC
        const dayUtc = nowUtc.plus({ days: d }).startOf('day');
        const dname = dayName(dayUtc.setZone('UTC'));
    
        const slots = byDay[dname];
        if (!slots || !slots.length) continue;
    
        for (const slot of slots) {
          const tz = slot.timezone || 'UTC';
          // Build the slot window in the therapist's slot timezone
          const { h: fh, m: fm } = parseHM(slot.fromTime);
          const { h: th, m: tm } = parseHM(slot.toTime);
    
          const slotStartLocal = dayUtc.setZone(tz).set({ hour: fh, minute: fm, second: 0, millisecond: 0 });
          const slotEndLocal   = dayUtc.setZone(tz).set({ hour: th, minute: tm, second: 0, millisecond: 0 });
    
          // If this slot is already in the past (today), push start forward
          const nowLocal = nowUtc.setZone(tz);
          const effectiveStartLocal = DateTime.max(slotStartLocal, nowLocal);
    
          // Collect blocking intervals for this local day in LOCAL TZ to compare apples to apples
          const dayStartLocal = slotStartLocal.startOf('day');
          const dayEndLocal = dayStartLocal.endOf('day');
    
          const dayBookingsLocal = bookings.documents
            .map(b => {
              const s = DateTime.fromISO(b.startAt, { zone: 'utc' }).setZone(tz);
              const e = DateTime.fromISO(b.endAt,   { zone: 'utc' }).setZone(tz);
              return Interval.fromDateTimes(s, e);
            })
            .filter(iv => iv.isValid && iv.end > dayStartLocal && iv.start < dayEndLocal);
    
          // Sweep inside [effectiveStartLocal, slotEndLocal] in 15-min steps
          const step = 15; // minutes
          for (
            let candidate = effectiveStartLocal;
            candidate.plus({ minutes: sessionMinutes }) <= slotEndLocal;
            candidate = candidate.plus({ minutes: step })
          ) {
            const candidateEnd = candidate.plus({ minutes: sessionMinutes });
            const candIv = Interval.fromDateTimes(candidate, candidateEnd);
    
            const overlaps = dayBookingsLocal.some(b => b.overlaps(candIv));
            if (!overlaps) {
              // Return the UTC equivalent
              return { startUtc: candidate.setZone('utc') };
            }
          }
        }
      }
    
      return null;
    }
    
  };
}
