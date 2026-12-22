import { z } from "zod";
import { parseHeightToInches } from './index.js';
import libphonenumber from 'google-libphonenumber';
const { PhoneNumberUtil } = libphonenumber;

const E164_REGEX = /^\+[1-9]\d{1,14}$/;
export function validatePhoneNumber( phone, skipWhitelist = true ) {
  const WHITELIST = new Set(['+440385008432']);

  if (!skipWhitelist && WHITELIST.has(phone)) {
    return true;
  }

  const phoneUtil = PhoneNumberUtil.getInstance();
  const allowedRegions = ['US', 'CA', 'GB'];

  try {
    const number = phoneUtil.parseAndKeepRawInput(phone, '');
    if (!phoneUtil.isValidNumber(number)) {
      return false;
    }

    const regionCode = phoneUtil.getRegionCodeForNumber(number);
    return allowedRegions.includes(regionCode);
  } catch (error) {
    return false;
  }
}

function getMinimumDob(minAge) {
  const today = new Date();
  const minAgeNumber = Number(minAge);
  if (isNaN(minAgeNumber)) {
    throw new Error("minAge must be a valid number.");
  }

  const minYear = today.getFullYear() - minAgeNumber;
  const minMonth = today.getMonth(); 
  const minDay = today.getDate();

  return new Date(today.setFullYear(minYear, minMonth, minDay));
}

export function getMaximumDob(maxAge) {
  const today = new Date();
  const maxAgeNumber = Number(maxAge);
  if (isNaN(maxAgeNumber)) {
    throw new Error("maxAge must be a valid number.");
  }

  const maxYear = today.getFullYear() - maxAgeNumber;
  const maxMonth = today.getMonth();
  const maxDay = today.getDate();

  // Mutating today to be the cutoff date:
  today.setFullYear(maxYear, maxMonth, maxDay);
  return today;
}

export const initSchema = z.object({
  roomId:     z.string().trim().min(2, "Room ID must be at least 2 characters."),
  userId:     z.string().trim().min(2, "User ID must be at least 2 characters."),
  role:       z.string().trim().min(2, "Role must be at least 2 characters."),
  type:       z.string().trim().min(1, "Type is required."),
  content:    z.string().max(5000, "Content must be less than 5000 characters.").nullable().optional(),
  source:     z.string().optional().nullable(),
  createdAt:  z.string().refine(val => !isNaN(Date.parse(val)), { message: "createdAt must be a valid ISO timestamp." }),
});

const heightSchema = z.string()
.regex(
  /^(\d+)’(\d+)”$/, 
  "Invalid height format. Must be in the form X’Y” (e.g. '5’8”')."
);

export const handleUpdateProfileSchema = z.object({
  userId: z.string({
    required_error: 'User ID is required.',
    invalid_type_error: 'User ID must be a string.',
  }),
  religion: z.string({
    required_error: 'Religion is required.',
    invalid_type_error: 'Religion must be a string.',
  }).optional(),
  drinking: z.string({
    required_error: 'Drinking is required.',
    invalid_type_error: 'Drinking must be a string.',
  }).optional(),
  smoking: z.string({
    required_error: 'Smoking is required.',
    invalid_type_error: 'Smoking must be a string.',
  }).optional(),
  communicationStyle: z.array(z.string(), {
    required_error: 'Communication style is required.',
    invalid_type_error: 'Communication style must be an array of strings.',
  }).optional(),
  relationshipIntention: z.string({
    required_error: 'Relationship intention is required.',
    invalid_type_error: 'Relationship intention must be a string.',
  }).optional(),

  interests: z.array(z.string(), {
    required_error: 'Interests are required.',
    invalid_type_error: 'Interests must be an array of strings.',
  }).optional(),
  fitnessLevel: z.enum(
    ['Very active', 'Moderately active', 'Not active'],
    {
      required_error: 'Fitness level is required.',
      invalid_type_error: 'Fitness level must be one of the predefined options.',
    }
  ).optional(),
  politicalViews: z.enum(
    [
      'Conservative',
      'Liberal',
      'Moderate',
      'Apolitical',
      'Open to all',
      'Perfer to date someone with similar views',
    ],
    {
      required_error: 'Political views preference is required.',
      invalid_type_error: 'Political views must be one of the predefined options.',
    }
  ).optional(),
  importantValues: z.array(z.enum(
    [
      'Family-oriented',
      'Career-driven',
      'Faith-based',
      'Emotionally available',
      'Open communicator',
      'Financially responsible',
      'Community-focused',
    ],
    {
      required_error: 'Important values is required.',
      invalid_type_error: 'Important values must be one of the predefined options.',
    }
  )).optional(),
  dealBreakers: z.array(z.enum(
    [
      "Doesn't want kids",
      'Smokes',
      "Doesn't believe in monogamy",
      'Political differences',
      'Uninterested in personal growth',
    ],
    {
      required_error: 'Deal breakers is required.',
      invalid_type_error: 'Deal breakers must be one of the predefined options.',
    }
  )).optional(),
});

export const handleUpdatePreferenceSchema = z.object({
  userId: z.string({
    required_error: 'User ID is required.',
    invalid_type_error: 'User ID must be a string.',
  }),
  genderPreference: z.enum(
    ['Men', 'Women', 'Non-binary', 'Open to all', 'Prefer not to say'],
    {
      required_error: 'Gender preference is required.',
      invalid_type_error: 'Gender preference must be one of the predefined options.',
    }
  ).optional(),
  religionPreference: z.array(z.string(), {
    required_error: 'Religion preference is required.',
    invalid_type_error: 'Religion preference must be an array of strings.',
  }).optional(),
  ageRangePreference: z.array(z.number(), {
    required_error: 'Age range preference is required.',
    invalid_type_error: 'Age range preference must be an array of numbers.',
  }).optional(),
  communicationStylePreference: z.array(z.string(), {
    required_error: 'Communication style preference is required.',
    invalid_type_error: 'Communication style preference must be an array of strings.',
  }).optional(),
  relationshipIntentPreference: z.string({
    required_error: 'Relationship intent is required.',
    invalid_type_error: 'Relationship intent must be a string.',
  }).optional(),
  drinkingPreference: z.string({
    required_error: 'Drinking preference is required.',
    invalid_type_error: 'Drinking preference must be a string.',
  }).optional(),
  smokingPreference: z.string({
    required_error: 'Smoking preference is required.',
    invalid_type_error: 'Smoking preference must be a string.',
  }).optional(),
  interestPreference: z.array(z.string(), {
    required_error: 'Interests are required.',
    invalid_type_error: 'Interests must be an array of strings.',
  }).optional(),
  ethnicityPreference: z.array(z.string(), {
    required_error: 'Ethnicity preference is required.',
    invalid_type_error: 'Ethnicity preference must be an array of strings.',
  }).optional(),
  maxDistancePreference: z.number({
    required_error: 'Maximum distance preference is required.',
    invalid_type_error: 'Maximum distance must be a number.',
  }).optional(),
  fitnessLevelPreference: z.enum(
    ['Very active', 'Moderately active', 'Not active'],
    {
      required_error: 'Fitness level preference is required.',
      invalid_type_error: 'Fitness level must be one of the predefined options.',
    }
  ).optional(),
  heightRangePreference: z
    .array(heightSchema)
    .length(2)
    .optional()
    .refine(
      (value) =>
        value === undefined ||
        parseHeightToInches(value[0]) <= parseHeightToInches(value[1]),
      {
        message:
          'Ending height must be greater than or equal to the starting height.',
      }
    ),
  politicalViewsPreference: z.enum(
    [
      'Conservative',
      'Liberal',
      'Moderate',
      'Apolitical',
      'Open to all',
      'Perfer to date someone with similar views',
    ],
    {
      required_error: 'Political views preference is required.',
      invalid_type_error: 'Political views must be one of the predefined options.',
    }
  ).optional(),
  importantValuesPreference: z.enum(
    [
      'Family-oriented',
      'Career-driven',
      'Faith-based',
      'Emotionally available',
      'Open communicator',
      'Financially responsible',
      'Community-focused',
    ],
    {
      required_error: 'Important values preference is required.',
      invalid_type_error: 'Important values must be one of the predefined options.',
    }
  ).optional(),
  dealBreakersPreference: z.enum(
    [
      "Doesn't want kids",
      'Smokes',
      "Doesn't believe in monogamy",
      'Political differences',
      'Uninterested in personal growth',
    ],
    {
      required_error: 'Deal breakers preference is required.',
      invalid_type_error: 'Deal breakers must be one of the predefined options.',
    }
  ).optional(),
  hideGoals: z.boolean({
    required_error: 'Hide goals setting is required.',
    invalid_type_error: 'Hide goals must be a boolean value.',
  }).optional(),
  // Uncomment if used:
  // hideSocials: z.boolean({
  //   required_error: 'Hide socials setting is required.',
  //   invalid_type_error: 'Hide socials must be a boolean value.',
  // }).optional(),
  pauseProfile: z.boolean({
    required_error: 'Pause profile setting is required.',
    invalid_type_error: 'Pause profile must be a boolean value.',
  }).optional(),
  onlyVerifiedMatch: z.boolean({
    required_error: 'Only verified match setting is required.',
    invalid_type_error: 'Only verified match must be a boolean value.',
  }).optional(),
});

export const handleUpdateDobSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  dateOfBirth: z.string({ required_error: 'date of birth is a required field.', invalid_type_error: 'date of birth must be a valid date string.' })
    .refine((val) => {
      const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
      return dateRegex.test(val);  // Ensure the format is YYYY-MM-DD
    }, { message: 'date of birth must be in the format YYYY-MM-DD.' })
    .refine((val) => {  
      const date = new Date(val);
      return !isNaN(date.getTime());
    }, { message: 'date of birth must be a valid date string.' })
    .refine((val) => {  
      const minAgeDate = getMinimumDob(18);
      const inputDate = new Date(val);
      return inputDate <= minAgeDate;
    }, { message: 'You must be at least 18 years old.' })

    .refine((val) => {
      const maxAgeDate = getMaximumDob(65);
      return new Date(val) >= maxAgeDate;
    }, { message: 'Age cannot exceed 65 years.' }),
});

export const handleUpdateFitnessSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  fitnessLevel: z.enum(
    ['Very active', 'Moderately active', 'Not active'],
    {
      required_error: 'Fitness level preference is required.',
      invalid_type_error: 'Fitness level must be one of the predefined options.',
    }
  ),
});

export const handleUpdatePoliticViewSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  politicalViews: z.enum(
    [
      'Conservative',
      'Liberal',
      'Moderate',
      'Apolitical',
      'Open to all',
      'Perfer to date someone with similar views',
    ],
    {
      required_error: 'Political views preference is required.',
      invalid_type_error: 'Political views must be one of the predefined options.',
    }
  )
});

export const handleUpdateHoeSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  occupation: z.string({ 
    required_error: 'occupation is a required field.', 
    invalid_type_error: 'occupation is a string type.' 
  }),
  education: z.string({ 
    required_error: 'education is a required field.', 
    invalid_type_error: 'education is a string type.' 
  }),
  height: heightSchema
});

export const handleUpdateGenderSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  gender: z.enum(['Male', 'Female', 'Non-binary', 'I prefer not to say'], { 
    required_error: 'gender is a required field.', 
    invalid_type_error: 'gender is a enum type.' 
  }),
  showGenderOnProfile: z.boolean({ 
    required_error: 'showGenderOnProfile is a required field.', 
    invalid_type_error: 'showGenderOnProfile must be a boolean.' 
  }),
})
.strip();

export const handleUpdateReligion = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  religion: z.string({ 
    required_error: 'religion is a required field.', 
    invalid_type_error: 'religion must be a string.' 
  }),
})
.strip();

export const handleUpdateSmokingSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  smoking: z.enum(['Yes', 'Occasionally', 'No'], { 
    required_error: 'smoking is a required field.', 
    invalid_type_error: 'smoking must be a string.' 
  }),
  drinking: z.enum(['Yes', 'Occasionally', 'No'], { 
    required_error: 'drinking is a required field.', 
    invalid_type_error: 'drinking must be a string.' 
  }),
})
.strip();

export const updateDealBreakersSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  dealBreakers: z.string().array({ 
    required_error: 'deal breakers is a required field.', 
    invalid_type_error: 'deal breakers is a array type.' 
  }),
})
.strip();

export const updateCommunicationStylesSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  communicationStyles: z.string().array({ 
    required_error: 'communication styles is a required field.', 
    invalid_type_error: 'communication styles is a array type.' 
  }),
})
.strip();

export const handleUpdateRelationshipIntentionSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  relationshipIntention: z.string({ 
    required_error: 'relationship interest is a required field.', 
    invalid_type_error: 'relationship interest must be a string.' 
  }),
})
.strip();

export const handleUpdateEthnicitySchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  ethnicity: z.enum(['All', 'White', 'Western Asians', 'African Americans', 'Asian', 'Native Hawaiian or other', 'Hispanic or Latino', 'Mixed ethnic group', 'Chinese'], { 
    required_error: 'ethnicity is a required field.', 
    invalid_type_error: 'ethnicity is a enum type.' 
  }),
})
.strip();

export const handleUpdateAgeRangeDistanceSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  ageRange: z.number().array({ 
    required_error: 'age range is a required field.', 
    invalid_type_error: 'age range is a number type.' 
  }),
  maxDistance: z.number({
    required_error: 'max distance is a required field.', 
    invalid_type_error: 'max distance is a number type.' 
  }),
})
.strip();

export const handleUpdateInterestSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  interests: z.string().array({ 
    required_error: 'interests is a required field.', 
    invalid_type_error: 'interests is a array type.' 
  }),
})
.strip();

export const handleUpdateGenderPreferenceSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  genderPreference: z.enum(['Men', 'Women', 'Non-binary', 'Open to all', 'Prefer not to say'], { 
    required_error: 'gender preference is a required field.', 
    invalid_type_error: 'gender preference is a enum type.' 
  }),
})
.strip();

export const handleUpdateNameSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  name: z.string({ 
    required_error: 'name is a required field.', 
    invalid_type_error: 'name must be a string.' 
  }),
})
.strip();

export const handleUpdateBioSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id must be a string.' 
  }),
  bio: z.string({ 
    required_error: 'bio is a required field.', 
    invalid_type_error: 'bio must be a string.' 
  }),
})
.strip();


const schemaPromptObjPost = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  section: z.string({ 
    required_error: 'section is a required field.', 
    invalid_type_error: 'section is a string type.' 
  }).min(1, "section cannot be empty"),
  promptQuestion: z.string({ 
    required_error: 'prompt question is a required field.', 
    invalid_type_error: 'prompt question is a string type.' 
  }).min(1, "prompt question cannot be empty"),
  promptAnswer: z.string({ 
    required_error: 'prompt answer is a required field.', 
    invalid_type_error: 'prompt answer is a string type.' 
  }).min(1, "prompt answer cannot be empty"),
});

const schemaPromptObjPatch = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  promptId: z.string({ 
    required_error: 'prompt id is a required field.', 
    invalid_type_error: 'prompt id is a string type.' 
  }),
  promptQuestion: z.string({ 
    required_error: 'prompt question is a required field.', 
    invalid_type_error: 'prompt question is a string type.' 
  }).min(1, "prompt question cannot be empty"),
  promptAnswer: z.string({ 
    required_error: 'prompt answer is a required field.', 
    invalid_type_error: 'prompt answer is a string type.' 
  }).min(1, "prompt answer cannot be empty"),
});

export const handleCreatePromptSchema = z.array(schemaPromptObjPost);
export const handleUpdatePromptSchema = z.array(schemaPromptObjPatch);
export const handleDeletePromptSchema = z.object({
  promptId: z.string().optional(),
  userId: z.string().optional(),
});

const schemaImageObjPost = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  fileId: z.string({ 
    required_error: 'file id is a required field.', 
    invalid_type_error: 'file id is a string type.' 
  }),
});

const schemaImageObjPatch = z.object({
  imageId: z.string({ 
    required_error: 'image id is a required field.', 
    invalid_type_error: 'image id is a string type.' 
  }),
  fileId: z.string({ 
    required_error: 'file id is a required field.', 
    invalid_type_error: 'file id is a string type.' 
  }),
});

export const handleCreateImagesSchema = z.array(schemaImageObjPost);
export const handleUpdateImagesSchema = z.array(schemaImageObjPatch);
export const handleDeleteImagesSchema = z.object({
  fileId: z.string().optional(),
  userId: z.string().optional(),
});

export const handleChangePasswordSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  password: z.string({ 
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  })
  .trim().nonempty("password can not be empty"),
  confirmPassword: z.string({
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  })
  .trim().nonempty("confirm password can not be empty"),
})
.strip()
.refine(data => data.password === data.confirmPassword, {
  path: ["confirmPassword"],
  message: "Passwords do not match.",
});

export const handleDeleteAccountSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  email: z.string({ 
    required_error: 'email is a required field.', 
    invalid_type_error: 'email is a string.' 
  })
  .email(),
  reason: z.string({
    required_error: 'code is a required field.',
    invalid_type_error: 'code must be a string.',
  })
  .trim().nonempty("reason can not be empty"),
})
.strip();

export const handleSendOtpSchema = z.object({
  phone: z.string({
    required_error: 'phone number is a required field.',
    invalid_type_error: 'phone number must be a string.',
  })
  .regex(E164_REGEX, {
    message: 'Invalid phone format. Must be in international E.164 format, e.g. +1234567890',
  }),
});

export const handleVerifyOtpSchema = z.object({
  phone: z.string({
    required_error: 'phone number is a required field.',
    invalid_type_error: 'phone number must be a string.',
  })
  .regex(E164_REGEX, {
    message: 'Invalid phone format. Must be in international E.164 format, e.g. +1234567890',
  }),
  code: z.string({
    required_error: 'code is a required field.',
    invalid_type_error: 'code must be a string.',
  })
});

export const handleResetPwdSchema = z.object({
  phone: z.string({
    required_error: 'phone number is a required field.',
    invalid_type_error: 'phone number must be a string.',
  })
  .regex(E164_REGEX, {
    message: 'Invalid phone format. Must be in international E.164 format, e.g. +1234567890',
  }),
  code: z.string({
    required_error: 'code is a required field.',
    invalid_type_error: 'code must be a string.',
  }),
  password: z.string({ 
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  }),
  confirmPassword: z.string({
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  }).trim().nonempty("Please confirm your password."),
})
.strip()
.refine(data => data.password === data.confirmPassword, {
  path: ["confirmPassword"],
  message: "Passwords do not match.",
});

export const createAccountSchema = z.object({
  phone: z.string({
    required_error: 'phone number is a required field.',
    invalid_type_error: 'phone number must be a string.',
  })
  .regex(E164_REGEX, {
    message: 'Invalid phone format. Must be in international E.164 format, e.g. +1234567890',
  }),
  password: z.string({ 
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  }),
  confirmPassword: z.string({
    required_error: 'confirm password is a required field.', 
    invalid_type_error: 'confirm password is a string type.' 
  }).trim().nonempty("Please confirm your password."),
})
.strip()
.refine(data => data.password === data.confirmPassword, {
  path: ["confirmPassword"],
  message: "Passwords do not match.",
});

export const loginSchema = z.object({
  phone: z.string({
    required_error: 'phone number is a required field.',
    invalid_type_error: 'phone number must be a string.',
  })
  .regex(E164_REGEX, {
    message: 'Invalid phone format. Must be in international E.164 format, e.g. +1234567890',
  }),
  password: z.string({ 
    required_error: 'password is a required field.', 
    invalid_type_error: 'password is a string type.' 
  }),
})
.strip();

export const updateEmailSchema = z.object({
  userId: z.string({ 
    required_error: 'user id is a required field.', 
    invalid_type_error: 'user id is a string type.' 
  }),
  email: z.string({ 
    required_error: 'email is a required field.', 
    invalid_type_error: 'email is a string.' 
  }).email(),
})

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