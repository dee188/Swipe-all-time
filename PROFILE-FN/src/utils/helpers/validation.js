import { z } from "zod";
import libphonenumber from 'google-libphonenumber';
const { PhoneNumberUtil } = libphonenumber;

export const initSchema = z.object({
  roomId:     z.string().trim().min(2, "Room ID must be at least 2 characters."),
  userId:     z.string().trim().min(2, "User ID must be at least 2 characters."),
  role:       z.string().trim().min(2, "Role must be at least 2 characters."),
  type:       z.string().trim().min(1, "Type is required."),
  content:    z.string().max(5000, "Content must be less than 5000 characters.").nullable().optional(),
  source:     z.string().optional().nullable(),
  createdAt:  z.string().refine(val => !isNaN(Date.parse(val)), { message: "createdAt must be a valid ISO timestamp." }),
});

const semverRegex =
  /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-[0-9A-Za-z-.]+)?(?:\+[0-9A-Za-z-.]+)?$/;

export const handleCreateDevicesSchema = z.object({
  userId: z
    .string({ required_error: 'user id is a required field.', invalid_type_error: 'user id is a string type.' })
    .trim()
    .min(1, 'user id cannot be empty.'),

  token: z
    .string({ required_error: 'token is a required field.', invalid_type_error: 'token is a string type.' })
    .trim()
    .min(1, 'token cannot be empty.'),

  // Optional in your handler, so make it optional here.
  platform: z
    .enum(['iOS', 'Android', 'Web'], {
      invalid_type_error: 'platform must be one of: iOS, Android, Web.',
    })
    .optional(),

  // Not used in the handler logic; keep optional so requests don’t fail.
  deviceId: z
    .string({ invalid_type_error: 'deviceId is a string type.' })
    .trim()
    .min(1, 'deviceId cannot be empty.')
    .optional(),

    deviceName: z
    .string({ invalid_type_error: 'deviceName is a string type.' })
    .trim()
    .min(1, 'deviceName cannot be empty.')
    .optional(),

  // Optional in the handler; validate as semantic version if provided.
  appVersion: z
    .string({ invalid_type_error: 'appVersion is a string type.' })
    .trim()
    .regex(semverRegex, 'appVersion must be a valid semver (e.g. 2.5.1).')
    .optional(),

  // Optional in the handler
  previousToken: z
    .string({ invalid_type_error: 'previousToken is a string type.' })
    .trim()
    .min(1, 'previousToken cannot be empty.')
    .optional(),

  // Notification flags — all optional; handler applies logic/overrides.
  turnOnAllNotifications: z.boolean().optional(),
  turnOffAllNotifications: z.boolean().optional(),
  specialOfferNotifications: z.boolean().optional(),
  appUpdateNotifications: z.boolean().optional(),
  likesNotifications: z.boolean().optional(),
  matchNotifications: z.boolean().optional(),
  chatNotifications: z.boolean().optional(),
  eventNotifications: z.boolean().optional(),
})
.superRefine((data, ctx) => {
  // Disallow both "all on" and "all off" being true at the same time.
  if (data.turnOnAllNotifications === true && data.turnOffAllNotifications === true) {
    ctx.addIssue({
      code: z.ZodIssueCode.custom,
      path: ['turnOnAllNotifications'],
      message: 'turnOnAllNotifications and turnOffAllNotifications cannot both be true.',
    });
    ctx.addIssue({
      code: z.ZodIssueCode.custom,
      path: ['turnOffAllNotifications'],
      message: 'turnOnAllNotifications and turnOffAllNotifications cannot both be true.',
    });
  }

  // Optional: warn if previousToken equals token (likely a client mistake)
  if (data.previousToken && data.previousToken === data.token) {
    ctx.addIssue({
      code: z.ZodIssueCode.custom,
      path: ['previousToken'],
      message: 'previousToken must differ from token.',
    });
  }
});


export const handleUpdateDevicesSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  token: z.string({ 
    required_error: 'token is a required field.', 
    invalid_type_error: 'token is a string type.' 
  }),
  platform: z.string({ 
    required_error: 'platform is a required field.', 
    invalid_type_error: 'platform is a string type.' 
  }),
  deviceId: z.string({ 
    required_error: 'deviceId is a required field.', 
    invalid_type_error: 'deviceId is a string type.' 
  }),
  appVersion: z.string({ 
    required_error: 'appVersion is a required field.', 
    invalid_type_error: 'appVersion is a string type.' 
  }),
  previousToken: z.string({ 
    required_error: 'previousToken is a required field.', 
    invalid_type_error: 'previousToken is a string type.' 
  }),
});

export const updateLocationSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  geoLocation: z.number().array({
    required_error: 'geo location is a required field.', 
    invalid_type_error: 'geo location is a array of number type.' 
  }),
  address: z.string({
    required_error: 'address is a required field.', 
    invalid_type_error: 'address is a string type.' 
  }),
  postalCode: z.string({ 
    required_error: 'postal code is a required field.', 
    invalid_type_error: 'postal code is a string type.' 
  }),
  city: z.string({ 
    required_error: 'city is a required field.', 
    invalid_type_error: 'city is a string type.' 
  }),
  country: z.string({ 
    required_error: 'country is a required field.', 
    invalid_type_error: 'country is a string type.' 
  }),
})

export const handleCreateGoalSchema = z.object({
  userId: z.string({
    required_error: 'user Id is required',
    invalid_type_error: 'user Id must be a string'
  }),
  title: z.string({
    required_error: 'title is required',
    invalid_type_error: 'title must be a string'
  }),
  description: z.string({
    required_error: 'description is required',
    invalid_type_error: 'description must be a string'
  }),
  type: z.string({
    required_error: 'type is required',
    invalid_type_error: 'type must be a string'
  }),
  startDate: z.string({
    required_error: 'Start date is required',
    invalid_type_error: 'Start date must be a string'
  })
  .refine(val => /^\d{4}-\d{2}-\d{2}$/.test(val), {
    message: 'Start date must be in YYYY-MM-DD format'
  })
  .refine(val => !isNaN(new Date(val).getTime()), {
    message: 'Start date contains invalid date'
  }),
  endDate: z.string({
    required_error: 'End date is required',
    invalid_type_error: 'End date must be a string'
  })
  .refine(val => /^\d{4}-\d{2}-\d{2}$/.test(val), {
    message: 'End date must be in YYYY-MM-DD format'
  })
  .refine(val => !isNaN(new Date(val).getTime()), {
    message: 'End date contains invalid date'
  }),
  isReminderEnabled: z.boolean({
    required_error: 'is reminder enabled is required',
    invalid_type_error: 'is reminder enabled must be a boolean'
  }),
  reminderTime: z.string({ invalid_type_error: 'reminderTime must be a string' }).optional()
  .refine(val => (val === undefined ? true : /^([01]\d|2[0-3]):([0-5]\d)$/.test(val)), { 
    message: 'reminderTime must be in HH:mm format' 
  }),
  frequency: z.number({
    required_error: 'frequency is required.',
    invalid_type_error: 'frequency must be a number.',
  }),
  // reminderTimeSystem: z.enum(['AM', 'PM'], {
  //   required_error: 'Time System is required.',
  //   invalid_type_error: 'Time System must be one of the predefined options.',
  // })
})
.refine(({ startDate, endDate }) => new Date(endDate) >= new Date(startDate), {
  message: 'End date cannot be earlier than start date',
  path: ['endDate']
})
.refine(({ isReminderEnabled, reminderTime }) => {
    if (isReminderEnabled) {
      return typeof reminderTime === 'string' && /^([01]\d|2[0-3]):([0-5]\d)$/.test(reminderTime);
    }
    return true;
  },
  { message: 'Valid reminderTime is required when isReminderEnabled is true', path: ['reminderTime'] }
);

export const handleUpdateGoalSchema = z.object({
  userId: z.string({
    required_error: 'user id is required',
    invalid_type_error: 'user id must be a string'
  }),
  goalId: z.string({
    required_error: 'goal id is required',
    invalid_type_error: 'goal id must be a string'
  }),
  title: z.string({
    required_error: 'title is required',
    invalid_type_error: 'title must be a string'
  }),
  description: z.string({
    required_error: 'description is required',
    invalid_type_error: 'description must be a string'
  }),
  type: z.string({
    required_error: 'type is required',
    invalid_type_error: 'type must be a string'
  }),
  startDate: z.string({
    required_error: 'Start date is required',
    invalid_type_error: 'Start date must be a string'
  })
  .refine(val => /^\d{4}-\d{2}-\d{2}$/.test(val), {
    message: 'Start date must be in YYYY-MM-DD format'
  })
  .refine(val => !isNaN(new Date(val).getTime()), {
    message: 'Start date contains invalid date'
  }),
  endDate: z.string({
    required_error: 'End date is required',
    invalid_type_error: 'End date must be a string'
  })
  .refine(val => /^\d{4}-\d{2}-\d{2}$/.test(val), {
    message: 'End date must be in YYYY-MM-DD format'
  })
  .refine(val => !isNaN(new Date(val).getTime()), {
    message: 'End date contains invalid date'
  }),
  isReminderEnabled: z.boolean({
    required_error: 'isReminderEnabled is required',
    invalid_type_error: 'isReminderEnabled must be a boolean'
  }),
  reminderTime: z.string({ invalid_type_error: 'reminderTime must be a string' }).optional()
  .refine(val => val === undefined || /^([01]\d|2[0-3]):([0-5]\d)$/.test(val), { 
    message: 'reminderTime must be in HH:mm format' 
  }),
  frequency: z.number({
    required_error: 'frequency is required.',
    invalid_type_error: 'frequency must be a number.',
  }),
})
.refine(({ startDate, endDate }) => new Date(endDate) >= new Date(startDate), {
  message: 'End date cannot be earlier than start date',
  path: ['endDate']
})
.refine(({ isReminderEnabled, reminderTime }) => {
    if (isReminderEnabled) {
      return typeof reminderTime === 'string' && /^([01]\d|2[0-3]):([0-5]\d)$/.test(reminderTime);
    }
    return true;
  },
  { message: 'Valid reminderTime is required when isReminderEnabled is true', path: ['reminderTime'] }
);

export const handleJoinGoalSchema = z.object({
  attendeeId: z.string({
    required_error: 'user id is required',
    invalid_type_error: 'user id must be a string'
  }),
  goalId: z.string({
    required_error: 'goal id is required',
    invalid_type_error: 'goal id must be a string'
  })
})

export const handleDeleteGoalSchema = z.object({
  goalId: z.string().optional(),
  userId: z.string().optional(),
});

export const handleCreateMatchSchema = z.object({
  swiperUserId: z.string({ 
    required_error: 'swiper id is a required field.', 
    invalid_type_error: 'swiper id is a string type.'
  }),
  targetUserId: z.string({ 
    required_error: 'target id is a required field.', 
    invalid_type_error: 'target id is a string type.' 
  }),
  action: z.string({ 
    required_error: 'action is a required field.', 
    invalid_type_error: 'action is a string type.' 
  }),
  feature: z.string({ 
    required_error: 'feature is a required field.', 
    invalid_type_error: 'feature is a string type.' 
  }),
  matchPercentage: z.number({ 
    required_error: 'match percentage is a required field.', 
    invalid_type_error: 'match percentage is a boolean.' 
  }),
  message: z.number({ 
    required_error: 'message is a required field.', 
    invalid_type_error: 'message is a string.' 
  }).optional(),
});

export const handleCreateChatSchema = z.object({
  conversationId: z.string({ 
    required_error: 'conversation Id is a required field.', 
    invalid_type_error: 'conversation id is a string type.'
  }),
  senderId: z.string({ 
    required_error: 'sender id is a required field.', 
    invalid_type_error: 'sender id is a string type.' 
  }),
  text: z.string({ 
    required_error: 'text is a required field.', 
    invalid_type_error: 'text is a string type.' 
  })
});

export const handleCreateStorySchema = z.object({
  userId: z.string({
    required_error: 'userId is required',
    invalid_type_error: 'userId must be a string',
  }).min(1, 'userId is required').trim(),

  mediaType: z.enum(['text', 'photo', 'audio', 'video'], {
    invalid_type_error: 'mediaType must be one of: text, photo, audio, video.',
  }),

  caption: z.string().trim().max(255).optional(),
  mediaId: z.string().trim().max(255).optional(), // conditionally required
  visibility: z.coerce.boolean().optional().default(true),

  ttlSeconds: z.coerce.number()
    .int()
    .positive()
    .max(24 * 3600) // 1 days
    .optional(),

}).superRefine((data, ctx) => {
  if (data.mediaType === 'text') {
    if (!data.caption || data.caption.trim().length === 0) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'caption is required for text stories',
        path: ['caption'],
      });
    }
  } else {
    if (!data.mediaId || data.mediaId.trim().length === 0) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: `mediaId is required for ${data.mediaType} stories`,
        path: ['mediaId'],
      });
    }
  }
});


export const handleDeleteStorySchema = z.object({
  storyId: z.string().optional(),
  userId: z.string().optional(),
});

export const handleViewStorySchema = z.object({
  userId: z.string({ 
      required_error: 'user id is a required field.', 
      invalid_type_error: 'user id is a string type.' 
    }).min(1, 'user id is required').trim(),
  storyId: z.string({ 
    required_error: 'story id is a required field.', 
    invalid_type_error: 'story id is a string type.' 
  }).min(1, 'story id is required').trim(),
});

export const HHMM = /^([01]\d|2[0-3]):([0-5]\d)$/;
export const dayEnum = z.enum(['sunday','monday','tuesday','wednesday','thursday','friday','saturday']);

export const handleSlotSchema = z.object({
  day: dayEnum,
  fromTime: z.string().regex(HHMM, 'fromTime must be HH:MM'),
  toTime: z.string().regex(HHMM, 'toTime must be HH:MM'),
  timezone: z.string().max(64).optional(),
  isActive: z.boolean().optional()
});

export const handleAvailabilitySchema = z.array(handleSlotSchema).max(200);

export const handleActivateTherapySchema = z.object({
  userId: z.string().min(1),
  isPublic: z.boolean(),
})

const isoLocalDateTimeRegex = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/;
export const handleCreateTherapyBookingSchema = z.object({
  $id: z.string().min(15),
  notes: z.string().optional(),
  offerId: z.preprocess(val => val === "" ? undefined : val, z.string().optional()),
  mode: z.enum(['Online','Physical','Chat','Video'], {required_error: 'mode is required'}),

  startAt: z.string().refine(val => isoLocalDateTimeRegex.test(val), {
    message: "startAt must be a valid datetime string in format YYYY-MM-DDTHH:mm:ss",
  }),

  endAt: z.preprocess(
    val => val === "" ? undefined : val,
    z.string()
      .refine(val => isoLocalDateTimeRegex.test(val), {
        message: "endAt must be a valid datetime string in format YYYY-MM-DDTHH:mm:ss",
      })
      .optional()
  ),

  durationMinutes: z.preprocess(
    val => val === "" ? undefined : val,
    z.number().optional()
  ),
});


export const handleCreateTherapySchema = z.object({
  userId: z.string().min(1),

  fullName: z.string().min(2),
  dateOfBirth: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Invalid date format"),
  gender: z.enum(['Male', 'Female', 'Non-binary', 'I prefer not to say']),
  residentialAddress: z.string().max(512),
  countryOfPractice: z.string().min(2),
  stateOfPractice: z.string().min(2),
  cityOfPractice: z.string().optional(),

  professionalTitle: z.string().min(2),
  yearsOfExperience: z.number().int().min(0),
  specializations: z.array(z.string()),
  languagesSpoken: z.array(z.string()),

  consultationType: z.enum(['Free','Paid']),
  rateCentsPerHour: z.number().int().nonnegative().optional(),

  highestQualification: z.string().min(1),
  licenseCertNumber: z.string().min(1),
  issuingBody: z.string().min(1),
  licenseFiles: z.array(z.string()),
  identityFiles: z.array(z.string()),

  therapeuticApproach: z.string().optional(),
  groupsServed: z.array(z.enum(['Children','Teens','Adults','Seniors'])).optional(),
  sessionModes: z.array(z.enum(['Online','Physical','Chat','Video'])),
  acceptsEmergencyOrCrisis: z.boolean(),
  clientPromptExamples: z.string().min(1),

  acknowledgedProfessionalConduct: z.boolean().default(true),

  submit: z.boolean().default(true),

  // NEW: availability
  availability: handleAvailabilitySchema,
});

export const handleUpdateTherapySchema = handleCreateTherapySchema.partial().extend({
  applicationStatus: z.enum(['draft','submitted','under_review','approved','rejected']).optional(),
  reviewNotes: z.string().optional(),
  isPublic: z.boolean().optional(),
});

export const ADMIN_ONLY_FIELDS = new Set([
  'applicationStatus','reviewNotes','reviewedAt','reviewedBy','rating','completedSessions','isPublic'
]);

export const handleCreateEventSchema = z.object({
  userId: z.string({ required_error: 'userId is a required field.', invalid_type_error: 'userId is a string type.' }),
  title: z.string({ required_error: 'Event Title is a required field.', invalid_type_error: 'Event Title is a string type.' }),
  description: z.string({ required_error: 'Event Description is a required field.', invalid_type_error: 'Event description is a string type.' }),
  address: z.string({ required_error: 'Event location is a required field.', invalid_type_error: 'Event location is a string type.' }),
  date: z.string({ required_error: 'Event date is a required field.', invalid_type_error: 'Event date must be a valid date string.' })
    .refine((val) => {
      const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
      return dateRegex.test(val);  // Ensure the format is YYYY-MM-DD
    }, { message: 'Event date must be in the format YYYY-MM-DD.' }).refine((val) => {
      
      const date = new Date(val);
      return !isNaN(date.getTime());
    }, { message: 'Event date must be a valid date string.' }),
  amount: z.string({ required_error: 'Amount is a required field.', invalid_type_error: 'Amount is a string type.' }).optional(),
  currency: z.string({ required_error: 'Currency is a required field.', invalid_type_error: 'Currency is a string type.' }).optional(),
  time: z.string({ required_error: 'Event time is a required field.', invalid_type_error: 'Event time is a string type.' }),
  duration: z.number({ required_error: 'Event duration is a required field.', invalid_type_error: 'Event duration is a number type.' }),
  maxParticipant: z.number({ required_error: 'Maximum participant is a required field.', invalid_type_error: 'Maximum participant is a number type.' }),
  type: z.string({ required_error: 'Event type is a required field.', invalid_type_error: 'Event type is a string type.' }),
  requiredItems: z.string({ required_error: 'Required item is a required field.', invalid_type_error: 'Required item is a string type.' }),
  image: z.string({ required_error: 'Event image is a required field.', invalid_type_error: 'Event image is a string type.' }),
  geoLocation: z.number().array({ required_error: 'Geo location is a required field.', invalid_type_error: 'Geo location is a number type.' }),
  city: z.string({ required_error: 'Event city is a required field.', invalid_type_error: 'Event city is a string type.' }),
  country: z.string({ required_error: 'Event country is a required field.', invalid_type_error: 'Event country is a string type.' }),
  postalCode: z.string({ required_error: 'Postal code is a required field.', invalid_type_error: 'Postal code is a string type.' }),
});

export const handleUpdateEventSchema = z.object({
  userId: z.string({ required_error: 'user id is a required field.', invalid_type_error: 'user id is a string type.' }),
  eventId: z.string({ required_error: 'event id is a required field.', invalid_type_error: 'event id is a string type.' }),
  title: z.string({ required_error: 'Event title is a required field.', invalid_type_error: 'Event title is a string type.' }),
  description: z.string({ required_error: 'Event Description is a required field.', invalid_type_error: 'Event description is a string type.' }),
  address: z.string({ required_error: 'Event location is a required field.', invalid_type_error: 'Event location is a string type.' }),
  date: z.string({ required_error: 'Event date is a required field.', invalid_type_error: 'Event date must be a valid date string.' })
    .refine((val) => {
      const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
      return dateRegex.test(val);  // Ensure the format is YYYY-MM-DD
    }, { message: 'Event date must be in the format YYYY-MM-DD.' }).refine((val) => {
      
      const date = new Date(val);
      return !isNaN(date.getTime());
    }, { message: 'Event date must be a valid date string.' }),
  amount: z.string({ required_error: 'Amount is a required field.', invalid_type_error: 'Amount is a string type.' }).optional(),
  currency: z.string({ required_error: 'Currency is a required field.', invalid_type_error: 'Currency is a string type.' }).optional(),
  time: z.string({ required_error: 'Event time is a required field.', invalid_type_error: 'Event time is a string type.' }),
  duration: z.number({ required_error: 'Event duration is a required field.', invalid_type_error: 'Event duration is a number type.' }),
  maxParticipant: z.number({ required_error: 'Maximum participant is a required field.', invalid_type_error: 'Maximum participant is a number type.' }),
  type: z.string({ required_error: 'Event type is a required field.', invalid_type_error: 'Event type is a string type.' }),
  requiredItems: z.string({ required_error: 'Required item is a required field.', invalid_type_error: 'Required item is a string type.' }),
  image: z.string({ required_error: 'Event image is a required field.', invalid_type_error: 'Event image is a string type.' }),
  geoLocation: z.number().array({ required_error: 'Geo location is a required field.', invalid_type_error: 'Geo location is a number type.' }),
  city: z.string({ required_error: 'Event city is a required field.', invalid_type_error: 'Event city is a string type.' }),
  country: z.string({ required_error: 'Event country is a required field.', invalid_type_error: 'Event country is a string type.' }),
  postalCode: z.string({ required_error: 'Postal code is a required field.', invalid_type_error: 'Postal code is a string type.' }),
});

export const handleDeleteEventSchema = z.object({
  eventId: z.string().optional(),
  userId: z.string().optional(),
});

export const handleJoinEventSchema = z.object({
  attendeeId: z.string({
    required_error: 'user id is required',
    invalid_type_error: 'user id must be a string'
  }),
  eventId: z.string({
    required_error: 'event id is required',
    invalid_type_error: 'event id must be a string'
  })
})

export function parsePriceCentsStringToInt(input) {
  const s = String(input ?? '').trim();
  if (!s) throw new Error('priceCents is required');
  if (/^\d+$/.test(s)) return parseInt(s, 10);
  if (/^\d+(\.\d{1,2})$/.test(s)) return Math.round(parseFloat(s) * 100);
  throw new Error('Invalid priceCents; use digits in cents (e.g. "7999") or decimal (e.g. "79.99").');
}

export const handleCreateOfferSchema = z.object({
  title: z.string().min(1).max(256),
  description: z.string().max(2000).optional(),
  mode: z.enum(['Online','Physical','Chat','Video']),
  durationMinutes: z.number().int().min(15).max(300),
  priceCents: z.string().min(1),
  currency: z.string().max(8).default('USD').optional(),
  sessionsInPack: z.number().int().min(1).max(20).optional(),
  isActive: z.boolean().default(true).optional(),
  compareAtCents: z.string().optional(),
  sortOrder: z.number().int().optional()
});

export const handleOnPresencesSchema = z.object({
  mode: z.string(),
  userId: z.string(),
  conversationId: z.string(),
});

export const handleOffPresencesSchema = z.object({
  mode: z.string(),
  userId: z.string(),
});

export const handleOnDeliverySchema = z.object({
  userId: z.string(),
  messageId: z.string(),
  conversationId: z.string(),
});

export const handleUpdateLogsSchema = z.object({
  userId: z.string(),
  notificationId: z.string(),
});

export const handleReportUserSchema = z.object({
  reporterId: z.string(), 
  reportedId: z.string(), 
  matchId: z.string(), 
  reason: z.string(), 
  details: z.string().optional(),
});

export const handleTokenSchema = z.object({
  userId: z.string({
    required_error: 'user id is required',
    invalid_type_error: 'user id must be a string'
  }),
  // make channel optional here; we'll require it conditionally below
  channel: z.string({
    invalid_type_error: 'channel must be a string'
  }).optional(),
  type: z.enum(['rtc', 'chat'], {
    invalid_type_error: 'type must be one of: rtc, chat',
  }),
  ttl: z.number({
    required_error: 'ttl is required',
    invalid_type_error: 'ttl must be a number'
  }),
  role: z.enum(['publisher', 'subscriber'], {
    invalid_type_error: 'role must be one of: publisher, subscriber',
  }).optional(),
}).superRefine((val, ctx) => {
  if (val.type === 'rtc') {
    if (!val.channel || val.channel.trim() === '') {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['channel'],
        message: 'channel is required when type is rtc',
      });
    }

    if (val.role === undefined) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['role'],
        message: 'role is required when type is rtc',
      });
    }
  }
});

export const handleCreateReviewSchema = z.object({
  userId: z.string({ required_error: 'userId is a required field.', invalid_type_error: 'userId is a string type.' }),
  bookingId: z.string({ required_error: 'bookingId is a required field.', invalid_type_error: 'bookingId is a string type.' }),
  therapistId: z.string({ required_error: 'therapistId is a required field.', invalid_type_error: 'therapistId is a string type.' }),
  comment: z.string({ required_error: 'comment is a required field.', invalid_type_error: 'comment is a string type.' }),
  rating: z.number({ required_error: 'rating is required.', invalid_type_error: 'rating must be a number.' }),
});

export const handleUpdateReviewSchema = z.object({
  userId: z.string({ required_error: 'userId is a required field.', invalid_type_error: 'userId is a string type.' }),
  reviewId: z.string({ required_error: 'reviewId is a required field.', invalid_type_error: 'reviewId is a string type.' })
});