// controllers/therapists.controller.ts (additions + replacements)
import { DateTime, Interval } from 'luxon';
import { Databases, ID, Query, Permission, Role } from 'node-appwrite';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { createLogger } from '../utils/helpers/logger.js';
import { ErrorHelper } from '../utils/helpers/error.js';
import { hasRequiredLabels, userLabels, isAdmin as isAdminHelper } from '../utils/helpers/permissions.js';
import { ADMIN_ONLY_FIELDS, parsePriceCentsStringToInt, handleCreateOfferSchema,
  handleSlotSchema, handleCreateTherapySchema, handleUpdateTherapySchema, handleCreateTherapyBookingSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

const SESSION_MINUTES = 60;
const SEARCH_HORIZON_DAYS = 30;
const BLOCKING_BOOKING_STATUSES = ['pending','confirmed','active'];

const money = (cents, currency = 'USD') =>
  (cents == null)
    ? null
    : new Intl.NumberFormat('en-US', { style: 'currency', currency }).format(cents / 100);


function parseHM(hm) {
  const [h, m] = hm.split(':').map(Number);
  return { h, m };
}

function parseIsoDateOrDateTime(value, fallback) {
  if (!value) return fallback ?? null;
  // Accept bare "YYYY-MM-DD" or full ISO
  const asDate = DateTime.fromFormat(value, 'yyyy-LL-dd', { zone: 'utc' });
  if (asDate.isValid) return asDate.startOf('day');
  const asIso = DateTime.fromISO(value, { zone: 'utc' });
  return asIso.isValid ? asIso : (fallback ?? null);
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

        return res.json({statusCode: 201, success: true }, 201);
      } catch (err) {
        logger.error('handleCreateTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/therapists */
    async handleGetTherapist(req, res) {
      try {
        const currentUser = req.user;
        const userId = req.params.id;

        if (!userId) {
          return res.json({ statusCode: 400, error: 'Missing therapist id' }, 400);
        }

        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized therapist" 
            }, 401);
          }
        }

        const userDoc = await db.getDocument(
          config.db.id,
          config.db.collections.therapistProfiles,
          userId
        )

        const sanitizedDocs = DocumentSanitizer.sanitize([userDoc], [
          '$id', 'isPublic',
          'fullName', 'professionalTitle', 'dateOfBirth', 'residentialAddress', 'countryOfPractice', 'stateOfPractice', 'cityOfPractice', 'yearsOfExperience',
          'specializations', 'languagesSpoken', 'consultationType', 'rateCentsPerHour', 'highestQualification', 'licenseCertNumber', 'issuingBody', 'licenseFiles',
          'identityFiles',  'therapeuticApproach',  'clientPromptExamples', 'acceptsEmergencyOrCrisis', 'acknowledgedProfessionalConduct', 'applicationStatus',
          'bio', 'avatarFileId', 'yearsOfExperience'
        ]);

        return res.json({ statusCode: 200, success: true, data: sanitizedDocs}, 200);
      } catch (err) {
        logger.error('handleGetTherapist', err);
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

    /** GET /api/v1/therapists/discover
     *  Query: from, to (ISO date or YYYY-MM-DD in UTC), plus your filters.
     */
    async handleListTherapistsWithNextSlot(req, res) {
      try {
        const { limit = '12', cursor, country, state, city, language, specialization, sessionMode, minRating, from, to } = req.query;

        const filters = [
          Query.equal('applicationStatus', 'approved'),
          Query.equal('isPublic', true),
          Query.limit(Math.min(Number(limit) || 12, 50)),
          Query.orderDesc('updatedAt')
        ];

        if (cursor) filters.push(Query.cursorAfter(cursor));
        if (country) filters.push(Query.equal('countryOfPractice', country));
        if (state) filters.push(Query.equal('stateOfPractice', state));
        if (city) filters.push(Query.equal('cityOfPractice', city));
        if (language) filters.push(Query.search('languagesSpoken', language));
        if (specialization) filters.push(Query.search('specializations', specialization));
        if (sessionMode) filters.push(Query.search('sessionModes', sessionMode));
        if (minRating) filters.push(Query.greaterThanEqual('rating', Number(minRating)));

        const nowUtc = DateTime.utc();
        const userFrom = parseIsoDateOrDateTime(from, null);
        const userToRaw = parseIsoDateOrDateTime(to, null);

        const windowStartUtc = userFrom ?? nowUtc;
        const defaultEnd = (userFrom ?? nowUtc).plus({ days: SEARCH_HORIZON_DAYS });
        const windowEndUtc = userToRaw
          ? (/^\d{4}-\d{2}-\d{2}$/.test(String(to)) ? userToRaw.endOf('day') : userToRaw)
          : defaultEnd;

        if (windowEndUtc <= windowStartUtc) {
          return res.json({ statusCode: 400, error: '`to` must be after `from`.' }, 400);
        }

        const list = await db.listDocuments(
          config.db.id,
          config.db.collections.therapistProfiles,
          filters
        );

        const rawItems = await Promise.all(
          list.documents.map(async (p) => {
            const found = await this.findNextAvailableSlot(db, p.$id, windowStartUtc, windowEndUtc);
            const startUtc = found?.startUtc ?? null;

            const nextAvailableLabel = startUtc
              ? startUtc.setZone('UTC').toFormat("ccc, LLL dd - h:mm a 'GMT'")
              : null;

              const priceDisplay =
              p.consultationType === 'Free'
                ? 'Free'
                : (p.rateCentsPerHour != null ? `${money(p.rateCentsPerHour)}/hr` : null);
            
            return {
              id: p.$id,
              fullName: p.fullName,
              professionalTitle: p.professionalTitle,
              rating: p.rating ?? 0,
              rateCentsPerHour: p.rateCentsPerHour ?? null,
              consultationType: p.consultationType,
              specializations: p.specializations ?? [],
              languagesSpoken: p.languagesSpoken ?? [],
              sessionModes: p.sessionModes ?? [],
              avatarFileId: p.avatarFileId ?? null,
              nextAvailableUtc: startUtc ? startUtc.toISO() : null,
              nextAvailableLabel,
              priceDisplay,  
              countryOfPractice: p.countryOfPractice,
              stateOfPractice: p.stateOfPractice,
              cityOfPractice: p.cityOfPractice,
              yearsOfExperience: p.yearsOfExperience,
            };
          })
        );

        const filtered = (from || to) ? rawItems.filter(i => i.nextAvailableUtc !== null) : rawItems;

        return res.json({
          statusCode: 200,
          success: true,
          data: {
            therapists: filtered,
            pageInfo: {
              total: list.total,
              // hasMore: !!list.documents.length && (list.total > list.documents.length),
              nextCursor: list.documents[list.documents.length - 1]?.$id ?? null
            },
            availabilityWindow: {
              from: windowStartUtc.toISO(),
              to: windowEndUtc.toISO()
            }
          }
        }, 200);
      } catch (err) {
        createLogger().error('handleListTherapistsWithNextSlot', err);
        return ErrorHelper.handle(err, res);
      }
    },


    // GET /api/v1/therapists/:id/consultations
    async handleBookListTherapist(req, res) {
      try {
        const therapistId = req.params.id;
        const { limit = '20', cursor } = req.query;
    
        const filters = [
          Query.equal('therapistId', therapistId),
          Query.orderDesc('updatedAt'),
          Query.limit(Math.min(Number(limit) || 20, 100))
        ];
    
        if (cursor) {
          filters.push(Query.cursorAfter(cursor));
        }
    
        const currentUser = req.user;
        if (!currentUser?.$id) {
          return res.json({ statusCode: 401, statusMessage: 'Unauthorized' }, 401);
        }
    
        // Fetch list of bookings
        const list = await db.listDocuments(
          config.db.id, config.db.collections.therapistBookings, filters.length ? filters : undefined,
        );
    
        // Sanitize the documents (sanitize sensitive data)
        const sanitizedDocs = DocumentSanitizer.sanitize(list.documents, [
          '$id', 'therapistId', 'userId', 'offerId', 'startAt', 'endAt', 'timezone', 
          'mode', 'priceCents', 'currency', 'status', 'paymentStatus', 'paymentRef', 'notes',
          '$createdAt', '$updatedAt'
        ]);
    
        // Get all unique offerIds from the bookings
        const offerIds = [...new Set(sanitizedDocs.filter(b => b.offerId).map(b => b.offerId))];
    
        // Fetch offers using pagination (cursor-based)
        let offerDocs = [];
        let offerCursor = null;
        while (offerIds.length > 0) {
          const offerIdBatch = offerIds.splice(0, 20); // Process in chunks (adjust size if needed)
          const offerBatchQuery = offerIdBatch.map(offerId => Query.equal('$id', offerId));
    
          const offerBatch = await db.listDocuments(
            config.db.id, config.db.collections.therapistOffers,
            offerBatchQuery.concat(cursor ? [Query.cursorAfter(cursor)] : []),
          );
    
          offerDocs = offerDocs.concat(offerBatch.documents);
          offerCursor = offerBatch.cursor;
    
          // If no more documents, break the loop
          if (!offerCursor || offerBatch.documents.length === 0) {
            break;
          }
        }
    
        // Convert offers array into a lookup object
        const offersLookup = offerDocs.reduce((acc, offer) => {
          acc[offer.$id] = offer;
          return acc;
        }, {});
    
        // Get all unique userIds from the bookings
        const userIds = [...new Set(sanitizedDocs.map(b => b.userId))];
    
        // Fetch users using pagination (cursor-based)
        let userDocs = [];
        let userCursor = null;
        while (userIds.length > 0) {
          const userIdBatch = userIds.splice(0, 20); // Process in chunks (adjust size if needed)
          const userBatchQuery = userIdBatch.map(userId => Query.equal('$id', userId));
    
          const userBatch = await db.listDocuments(
            config.db.id, config.db.collections.profiles,
            userBatchQuery.concat(cursor ? [Query.cursorAfter(cursor)] : []),
          );
    
          userDocs = userDocs.concat(userBatch.documents);
          userCursor = userBatch.cursor;
    
          // If no more documents, break the loop
          if (!userCursor || userBatch.documents.length === 0) {
            break;
          }
        }
    
        // Convert users array into a lookup object
        const usersLookup = userDocs.reduce((acc, user) => {
          acc[user.$id] = user;
          return acc;
        }, {});
    
        // Enrich bookings with offer and user details
        const bookingsWithOffersAndUsers = sanitizedDocs.map(booking => {
          // Add offer details if offerId exists
          if (booking.offerId && offersLookup[booking.offerId]) {
            booking.offerDetails = {
              offerId: offersLookup[booking.offerId].$id,
              durationMinutes: offersLookup[booking.offerId].durationMinutes,
              priceCents: offersLookup[booking.offerId].priceCents,
              currency: offersLookup[booking.offerId].currency || 'USD',
              description: offersLookup[booking.offerId].description || 'No description provided',
            };
          }
    
          // Add user details if userId exists
          if (booking.userId && usersLookup[booking.userId]) {
            const user = usersLookup[booking.userId];
            booking.userDetails = {
              $id: user.$id,
              name: user.name || 'No name available',
              profileImg: user.profileImg
            };
          }
    
          return booking;
        });
    
        const docs = bookingsWithOffersAndUsers || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
    
        return res.json({
          statusCode: 200,
          success: true,
          documents: docs,
          total: list.total,
          nextCursor
        }, 200);
      } catch (err) {
        createLogger().error('handleBookListTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    }
    ,
    
    
    /** POST /api/v1/therapists/:id/book
     * Body: { offerId: string, startAt: ISO, durationMinutes?: number, timezone?: string, notes?: string }
     * If endAt is provided, it will be used; else computed from duration (default 60).
     */

    /** POST /api/v1/therapists/:id/book
     * Body:
     * {
     *   offerId?: string,                // if provided, duration & price come from offer
     *   mode: string,                    // Video, Chat
     *   startAt: string,                 // ISO UTC start time
     *   endAt?: string,                  // optional; ignored when offerId is provided
     *   durationMinutes?: number,        // optional; ignored when offerId is provided
     *   timezone?: string,               // for display only; stored on booking
     *   notes?: string
     * }
     */
    async handleBookTherapist(req, res) {
      try {
        const payload = req.bodyJson;
        const validated = handleCreateTherapyBookingSchema.safeParse(payload);
        if (!validated.success) {
          return ErrorHelper.zod(validated.error, res);
        }
        
        const currentUser = req.user;
        if (!currentUser?.$id) {
          return res.json({ statusCode: 401, statusMessage: 'Unauthorized' }, 401);
        }

        const therapistId = req.params.id;
        const { $id, offerId, mode, startAt, endAt, durationMinutes, timezone, notes } = validated.data;

        // --- helpers (kept local so this function is self-contained) ---
        const centsFromString = (s) => {
          const v = String(s ?? '').trim();
          if (!v) throw new Error('priceCents is required');
          if (/^\d+$/.test(v)) return parseInt(v, 10);            // "7999"
          if (/^\d+(\.\d{1,2})$/.test(v)) return Math.round(parseFloat(v) * 100); // "79.99"
          throw new Error('Invalid priceCents format');
        };
        const overlaps = (aStart, aEnd, bStart, bEnd) => aStart < bEnd && bStart < aEnd;

        // --- basic input validation ---
        if (!startAt) return res.json({ statusCode: 400, error: 'startAt is required (ISO UTC)' }, 400);

        let start = DateTime.fromISO(startAt, { zone: 'utc' });
        if (!start.isValid) return res.json({ statusCode: 400, error: 'Invalid startAt' }, 400);

        let end = endAt ? DateTime.fromISO(endAt, { zone: 'utc' }) : null;
        if (endAt && !end?.isValid) return res.json({ statusCode: 400, error: 'Invalid endAt' }, 400);

        // --- therapist must exist & be sellable ---
        const therapist = await db.getDocument(
          config.db.id, config.db.collections.therapistProfiles, therapistId
        ).catch(() => null);

        if (!therapist || therapist.applicationStatus !== 'approved' || !therapist.isPublic) {
          return res.json({ statusCode: 404, error: 'Therapist not available' }, 404);
        }

        // --- determine duration/price (prefer offer if provided) ---
        let durationMins;
        let priceCentsSnapshot = 0;
        let currencySnapshot = 'USD';
        let offerDoc = null;

        if (offerId) {
          offerDoc = await db.getDocument(
            config.db.id, config.db.collections.therapistOffers, offerId
          ).catch(() => null);

          if (!offerDoc || offerDoc.therapistId !== therapistId || offerDoc.isActive !== true) {
            return res.json({ statusCode: 400, error: 'Invalid or inactive offerId' }, 400);
          }
          if (offerDoc.sessionsInPack && Number(offerDoc.sessionsInPack) > 1) {
            return res.json({ statusCode: 400, error: 'This is a multi-session package. Use the package purchase flow.' }, 400);
          }

          durationMins = Number(offerDoc.durationMinutes);
          if (!Number.isFinite(durationMins) || durationMins <= 0) {
            return res.json({ statusCode: 400, error: 'Offer has invalid duration' }, 400);
          }

          try {
            priceCentsSnapshot = centsFromString(offerDoc.priceCents);
          } catch {
            return res.json({ statusCode: 400, error: 'Offer has invalid price' }, 400);
          }
          currencySnapshot = offerDoc.currency || 'USD';

          // enforce end from offer duration
          end = start.plus({ minutes: durationMins });
        } else {
          // no offer → use provided end/duration or default 60
          durationMins = Number.isFinite(+durationMinutes) ? +durationMinutes : 60;
          if (!end) end = start.plus({ minutes: durationMins });
          if (!(start < end)) return res.json({ statusCode: 400, error: 'Invalid time range' }, 400);

          // price from therapist’s hourly rate
          const centsPerHour = Number(therapist.rateCentsPerHour) || 0;
          priceCentsSnapshot = Math.round((centsPerHour / 60) * durationMins);
          currencySnapshot = 'USD';
        }

        // --- availability check (respect per-slot timezone + weekday) ---
        const avail = await db.listDocuments(
          config.db.id, config.db.collections.therapistAvailability,
          [Query.equal('therapistId', therapistId), Query.limit(200)]
        );

        const fits = avail.documents.some(w => {
          const tz = w.timezone || 'UTC';
          const weekdayLocal = start.setZone(tz).toFormat('cccc').toLowerCase();
          if (weekdayLocal !== String(w.day).toLowerCase()) return false;

          const { h: fh, m: fm } = parseHM(w.fromTime);
          const { h: th, m: tm } = parseHM(w.toTime);

          const sLocal = start.setZone(tz);
          const eLocal = end.setZone(tz);
          const blockStart = sLocal.set({ hour: fh, minute: fm, second: 0, millisecond: 0 });
          const blockEnd   = sLocal.set({ hour: th, minute: tm, second: 0, millisecond: 0 });

          return sLocal >= blockStart && eLocal <= blockEnd;
        });

        if (!fits) {
          return res.json({ statusCode: 409, error: 'Requested time is outside therapist availability' }, 409);
        }

        // --- conflict check (index-friendly: therapistId+status, startAt < end) ---
        const possibleConflicts = await db.listDocuments(
          config.db.id, config.db.collections.therapistBookings,
          [
            Query.equal('therapistId', therapistId),
            Query.equal('status', BLOCKING_BOOKING_STATUSES),
            Query.lessThan('startAt', end.toISO()),
            Query.orderAsc('startAt'),
            Query.limit(100)
          ]
        );

        const clash = possibleConflicts.documents.some(b => {
          const bs = DateTime.fromISO(b.startAt, { zone: 'utc' });
          const be = DateTime.fromISO(b.endAt,   { zone: 'utc' });
          return overlaps(start, end, bs, be);
        });

        if (clash) {
          return res.json({ statusCode: 409, error: 'Time slot already booked' }, 409);
        }

        // --- create booking (snapshot price & currency) ---
        const booking = await db.createDocument(
          config.db.id,
          config.db.collections.therapistBookings,
          ID.unique(), //$id,
          {
            therapistId,
            userId: currentUser.$id,
            mode: mode,
            offerId: offerId ?? 'default',
            startAt: start.toISO(),
            endAt: end.toISO(),
            timezone: timezone || 'UTC',

            // snapshots
            priceCents: priceCentsSnapshot, // BOOKINGS schema is integer
            currency: currencySnapshot,

            status: 'confirmed', //pending
            paymentStatus: 'paid', //unpaid
            paymentRef: null,
            createdAt: Math.floor(Date.now() / 1000),
            updatedAt: Math.floor(Date.now() / 1000),
            notes: notes ?? null
          },
          [
            Permission.read(Role.user(currentUser.$id)),
            Permission.write(Role.user(currentUser.$id)),
            Permission.delete(Role.user(currentUser.$id)),
            Permission.read(Role.team('Admin')),
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ]
        );

        // --- response for checkout / confirmation sheet ---
        return res.json({
          statusCode: 201,
          success: true,
          data: {
            bookingId: booking.$id,
            therapist: {
              id: therapist.$id,
              fullName: therapist.fullName,
              professionalTitle: therapist.professionalTitle,
              avatarFileId: therapist.avatarFileId,
              rateCentsPerHour: therapist.rateCentsPerHour
            },
            schedule: {
              startAt: booking.startAt,
              endAt: booking.endAt,
              durationMins,
              timezone: booking.timezone,
              display: DateTime.fromISO(booking.startAt, { zone: 'utc' }).toFormat("ccc, LLL dd - h:mm a 'GMT'").toUpperCase()
            },
            priceCents: booking.priceCents,
            currency: booking.currency,
            status: booking.status,
            paymentStatus: booking.paymentStatus
          }
        }, 201);

      } catch (err) {
        createLogger().error('handleBookTherapist', err);
        return ErrorHelper.handle(err, res);
      }
    },

    // async handleBookTherapist(req, res) {
    //   try {

    //     const currentUser = req.user;
    //     if (hasRequiredLabels(currentUser, userLabels)) {
    //       if (!data.userId) {
    //         return res.json({
    //           statusCode: 401,
    //           statusMessage: 'Unauthorized',
    //           error: 'Unauthorized user',
    //         }, 401);
    //       }
    //       if (currentUser.$id !== data.userId) {
    //         return res.json({
    //           statusCode: 403,
    //           statusMessage: 'Forbidden',
    //           error: 'You are not allowed',
    //         }, 403);
    //       }
    //     }

    //     const therapistId = req.params.id;
    //     const { offerId, startAt, endAt, durationMinutes, timezone, notes } = req.bodyJson || {};

    //     if (!offerId) return res.json({ statusCode: 400, error: 'offerId is required' }, 400);
    //     if (!startAt) return res.json({ statusCode: 400, error: 'startAt is required (ISO UTC)' }, 400);

    //     const start = DateTime.fromISO(startAt, { zone: 'utc' });
    //     if (!start.isValid) return res.json({ statusCode: 400, error: 'Invalid startAt' }, 400);

    //     let end = endAt
    //       ? DateTime.fromISO(endAt, { zone: 'utc' })
    //       : start.plus({ minutes: Number.isFinite(+durationMinutes) ? +durationMinutes : SESSION_MINUTES });

    //     if (!end.isValid) return res.json({ statusCode: 400, error: 'Invalid endAt' }, 400);
    //     if (!(start < end)) return res.json({ statusCode: 400, error: 'Invalid time range' }, 400);

    //     const durationMins = Math.round(end.diff(start, 'minutes').minutes);

    //     // therapist must be public + approved
    //     const therapist = await db.getDocument(config.db.id, config.db.collections.therapistProfiles, therapistId).catch(() => null);
    //     if (!therapist || therapist.applicationStatus !== 'approved' || !therapist.isPublic) {
    //       return res.json({ statusCode: 404, error: 'Therapist not available' }, 404);
    //     }

    //     // 1) check availability for that weekday in local tz of the slot
    //     const weekdayLocal = (tz) => start.setZone(tz).toFormat('cccc').toLowerCase();

    //     const dayAvail = await db.listDocuments(
    //       config.db.id, config.db.collections.therapistAvailability,
    //       [Query.equal('therapistId', therapistId), Query.limit(200)]
    //     );

    //     const fits = dayAvail.documents.some(w => {
    //       const tz = w.timezone || 'UTC';
    //       if (weekdayLocal(tz) !== String(w.day).toLowerCase()) return false;

    //       const { h: fh, m: fm } = parseHM(w.fromTime);
    //       const { h: th, m: tm } = parseHM(w.toTime);

    //       const sLocal = start.setZone(tz);
    //       const eLocal = end.setZone(tz);
    //       const blockStart = sLocal.set({ hour: fh, minute: fm, second: 0, millisecond: 0 }).startOf('minute');
    //       const blockEnd   = sLocal.set({ hour: th, minute: tm, second: 0, millisecond: 0 }).startOf('minute');

    //       return sLocal >= blockStart && eLocal <= blockEnd;
    //     });

    //     if (!fits) return res.json({ statusCode: 409, error: 'Requested time is outside therapist availability' }, 409);

    //     // 2) conflict check (index-friendly)
    //     const possibleConflicts = await db.listDocuments(
    //       config.db.id, config.db.collections.therapistBookings,
    //       [
    //         Query.equal('therapistId', therapistId),
    //         Query.equal('status', BLOCKING_BOOKING_STATUSES),
    //         Query.lessThan('startAt', end.toISO()), // any booking that starts before our end might overlap
    //         Query.limit(100)
    //       ]
    //     );

    //     const overlaps = possibleConflicts.documents.some(b => {
    //       const bs = DateTime.fromISO(b.startAt, { zone: 'utc' });
    //       const be = DateTime.fromISO(b.endAt, { zone: 'utc' });
    //       return start < be && bs < end;
    //     });

    //     if (overlaps) return res.json({ statusCode: 409, error: 'Time slot already booked' }, 409);

    //     // 3) price snapshot
    //     const centsPerHour = Number(therapist.rateCentsPerHour) || 0;
    //     const priceCents = Math.round((centsPerHour / 60) * durationMins);

    //     // 4) create booking
    //     const booking = await db.createDocument(
    //       config.db.id,
    //       config.db.collections.therapistBookings,
    //       ID.unique(),
    //       {
    //         therapistId,
    //         userId: currentUser.$id,
    //         offerId,
    //         startAt: start.toISO(),
    //         endAt: end.toISO(),
    //         timezone: timezone || 'UTC',
    //         priceCents,
    //         currency: 'USD',
    //         status: 'pending',
    //         paymentStatus: 'unpaid',
    //         paymentRef: null,
    //         createdAt: Math.floor(Date.now() / 1000),
    //         updatedAt: Math.floor(Date.now() / 1000),
    //         notes: notes ?? null
    //       },
    //       [
    //         Permission.read(Role.user(currentUser.$id)),
    //         Permission.write(Role.user(currentUser.$id)),
    //         Permission.delete(Role.user(currentUser.$id)),
    //         Permission.read(Role.team('Admin')),
    //         Permission.write(Role.team('Admin')),
    //         Permission.delete(Role.team('Admin')),
    //       ]
    //     );

    //     return res.json({
    //       statusCode: 201,
    //       success: true,
    //       data: {
    //         bookingId: booking.$id,
    //         therapist: {
    //           id: therapist.$id,
    //           fullName: therapist.fullName,
    //           professionalTitle: therapist.professionalTitle,
    //           avatarFileId: therapist.avatarFileId,
    //           rateCentsPerHour: therapist.rateCentsPerHour
    //         },
    //         schedule: {
    //           startAt: booking.startAt,
    //           endAt: booking.endAt,
    //           durationMins,
    //           timezone: booking.timezone,
    //           display: DateTime.fromISO(booking.startAt, { zone: 'utc' }).toFormat("ccc, LLL dd - h:mm a 'GMT'")
    //         },
    //         priceCents,
    //         currency: booking.currency,
    //         status: booking.status,
    //         paymentStatus: booking.paymentStatus
    //       }
    //     }, 201);

    //   } catch (err) {
    //     createLogger().error('handleBookTherapist', err);
    //     return ErrorHelper.handle(err, res);
    //   }
    // },

    /**
     * Compute earliest open slot start in [windowStartUtc, windowEndUtc).
     * Returns null if none.
     */
    // ---- Next-slot computation (index-safe; uses only startAt + status + therapistId) ----
    async findNextAvailableSlot(
      db,
      therapistId,
      windowStartUtc,
      windowEndUtc,
      sessionMinutes = SESSION_MINUTES
    ) {
      if (windowEndUtc <= windowStartUtc) return null;

      // weekly availability
      const avail = await db.listDocuments(
        config.db.id,
        config.db.collections.therapistAvailability,
        [Query.equal('therapistId', therapistId), Query.limit(200)]
      );
      if (avail.total === 0) return null;

      // bookings that *could* overlap any time before windowEnd
      const bookings = await db.listDocuments(
        config.db.id,
        config.db.collections.therapistBookings,
        [
          Query.equal('therapistId', therapistId),
          Query.equal('status', BLOCKING_BOOKING_STATUSES),
          Query.lessThan('startAt', windowEndUtc.toISO()), // index-friendly
          Query.limit(200)
        ]
      );

      const busyUtc = bookings.documents.map(b => ({
        s: DateTime.fromISO(b.startAt, { zone: 'utc' }),
        e: DateTime.fromISO(b.endAt, { zone: 'utc' })
      }));

      const stepMinutes = 15;

      // walk days in window
      for (let day = windowStartUtc.startOf('day'); day < windowEndUtc; day = day.plus({ days: 1 })) {
        for (const s of avail.documents) {
          const tz = s.timezone || 'UTC';
          const dayLocal = day.setZone(tz);

          // weekly match
          if (dayLocal.toFormat('cccc').toLowerCase() !== String(s.day).toLowerCase()) continue;

          // concrete local window for this weekday
          const { h: fh, m: fm } = parseHM(s.fromTime);
          const { h: th, m: tm } = parseHM(s.toTime);
          let slotStartLocal = dayLocal.set({ hour: fh, minute: fm, second: 0, millisecond: 0 });
          let slotEndLocal   = dayLocal.set({ hour: th, minute: tm, second: 0, millisecond: 0 });

          // clamp to global window (local tz)
          const windowStartLocal = windowStartUtc.setZone(tz);
          const windowEndLocal   = windowEndUtc.setZone(tz);
          if (slotEndLocal <= windowStartLocal || slotStartLocal >= windowEndLocal) continue;
          if (slotStartLocal < windowStartLocal) slotStartLocal = windowStartLocal;
          if (slotEndLocal   > windowEndLocal)   slotEndLocal   = windowEndLocal;

          // candidate walk
          for (
            let candidate = slotStartLocal;
            candidate.plus({ minutes: sessionMinutes }) <= slotEndLocal;
            candidate = candidate.plus({ minutes: stepMinutes })
          ) {
            const candEnd = candidate.plus({ minutes: sessionMinutes });
            const candUtcStart = candidate.setZone('utc');
            const candUtcEnd   = candEnd.setZone('utc');

            const overlaps = busyUtc.some(b => candUtcStart < b.e && b.s < candUtcEnd);
            if (!overlaps) return { startUtc: candUtcStart };
          }
        }
      }

      return null;
    },


    /** POST /api/v1/therapists/:id/offers */
    async handleCreateOffer(req, res) {
      try {
        const currentUser = req.user;
        const therapistId = req.params.id;

        // only owner or admin
        if (!isAdmin(currentUser) && currentUser.$id !== therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        // therapist must exist (and normally be approved/public to sell)
        const profile = await db.getDocument(config.db.id, config.db.collections.therapistProfiles, therapistId).catch(() => null);
        if (!profile) return res.json({ statusCode: 404, error: 'Therapist not found' }, 404);

        const parsed = handleCreateOfferSchema.safeParse(req.bodyJson);
        if (!parsed.success) return ErrorHelper.zod(parsed.error, res);
        const data = parsed.data;

        // validate + normalize prices
        let priceInt = 0, compareAtInt = null;
        try {
          priceInt = parsePriceCentsStringToInt(data.priceCents);
          if (data.compareAtCents) compareAtInt = parsePriceCentsStringToInt(data.compareAtCents);
        } catch (e) {
          return res.json({ statusCode: 400, error: e.message }, 400);
        }

        const now = Math.floor(Date.now() / 1000);
        const doc = await db.createDocument(
          config.db.id,
          config.db.collections.therapistOffers,
          ID.unique(),
          {
            therapistId,
            createdAt: now,
            updatedAt: now,
            title: data.title,
            description: data.description ?? null,
            mode: data.mode,
            durationMinutes: data.durationMinutes,
            sessionsInPack: data.sessionsInPack ?? 1,
            isActive: data.isActive ?? true,
            priceCents: String(priceInt),            // store as string in this collection
            compareAtCents: compareAtInt != null ? String(compareAtInt) : null,
            currency: data.currency ?? 'USD',
            sortOrder: data.sortOrder ?? null
          },
          permsForOwner(therapistId)
        );

        return res.json({ statusCode: 201, success: true }, 201);
      } catch (err) {
        createLogger().error('handleCreateOffer', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/therapists/:id/offers?active=true&mode=Online&limit=20&cursor=docId */
    async handleListOffers(req, res) {
      try {
        const therapistId = req.params.id;
        const { active, mode, limit = '20', cursor } = req.query;

        const filters = [
          Query.equal('therapistId', therapistId),
          Query.orderDesc('updatedAt'),
          Query.limit(Math.min(Number(limit) || 20, 100))
        ];
        
        if (cursor) filters.push(Query.cursorAfter(cursor));
        if (active === 'true') filters.push(Query.equal('isActive', true));
        if (mode) filters.push(Query.equal('mode', mode));

        const list = await db.listDocuments(
          config.db.id, config.db.collections.therapistOffers, filters
        );

        return res.json({
          statusCode: 200, success: true,
          data: DocumentSanitizer.sanitize(list.documents, ['$id','title','therapistId','durationMinutes','currency','priceCents']),
          pageInfo: {
            total: list.total,
            hasMore: list.total > list.documents.length,
            nextCursor: list.documents.at(-1)?.$id ?? null
          }
        }, 200);
      } catch (err) {
        createLogger().error('handleListOffers', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/offers/:offerId */
    async handleGetOffer(req, res) {
      try {
        const offerId = req.params.offerId;
        const doc = await db.getDocument(
          config.db.id, config.db.collections.therapistOffers, offerId
        );
        return res.json({ statusCode: 200, success: true, data: doc }, 200);
      } catch (err) {
        createLogger().error('handleGetOffer', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/offers/:offerId */
    async handleUpdateOffer(req, res) {
      try {
        const offerId = req.params.offerId;
        const currentUser = req.user;

        const existing = await db.getDocument(
          config.db.id, config.db.collections.therapistOffers, offerId
        );

        // only owner therapist or admin
        if (!isAdmin(currentUser) && currentUser.$id !== existing.therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        const parsed = handleCreateOfferSchema.safeParse(req.bodyJson);
        if (!parsed.success) return ErrorHelper.zod(parsed.error, res);
        const data = parsed.data;

        const updates = { ...data, updatedAt: Math.floor(Date.now() / 1000) };

        // price fields (strings) → keep as string in this collection
        if (data.priceCents) {
          try { updates.priceCents = String(parsePriceCentsStringToInt(data.priceCents)); }
          catch (e) { return res.json({ statusCode: 400, error: e.message }, 400); }
        }
        if (data.compareAtCents) {
          try { updates.compareAtCents = String(parsePriceCentsStringToInt(data.compareAtCents)); }
          catch (e) { return res.json({ statusCode: 400, error: e.message }, 400); }
        }

        const doc = await db.updateDocument(
          config.db.id, config.db.collections.therapistOffers, offerId, updates
        );

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        createLogger().error('handleUpdateOffer', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/offers/:offerId */
    async handleDeleteOffer(req, res) {
      try {
        const offerId = req.params.offerId;
        const currentUser = req.user;

        const existing = await db.getDocument(
          config.db.id, config.db.collections.therapistOffers, offerId
        );

        if (!isAdmin(currentUser) && currentUser.$id !== existing.therapistId) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden' }, 403);
        }

        await db.deleteDocument(
          config.db.id, config.db.collections.therapistOffers, offerId
        );

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        createLogger().error('handleDeleteOffer', err);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}
