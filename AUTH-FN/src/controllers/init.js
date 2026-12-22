import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { z } from 'zod';
import { v4 as uuidv4 } from 'uuid';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { validatePhoneNumber, handleSendOtpSchema, 
  handleVerifyOtpSchema, handleResetPwdSchema, createAccountSchema, loginSchema,
  updateEmailSchema, updateLocationSchema } from '../utils/helpers/validation.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { config } from '../config/env.js';


export function makeInitController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);
  const accounts = new Account(client);
  const otpService = new OTPService(client);

  return {
    /** POST /v1/api/auth/send-otp */
    async handleSendOtp(req, res) {
      const payload = req.bodyJson;
      const validated = handleSendOtpSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone } = validated.data;

      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

        // Check if user already exists
        const existingUsers = await db.listDocuments(
          config.db.id,
          config.db.collections.profiles,
          [
            Query.equal('phone', phone),
            Query.limit(1),
            Query.select(["phone"])
          ]
        );

        if (existingUsers.total > 0) {
          return res.json({
            statusCode: 400,
            statusMessage: "bad request",
            message: "User already registered"
          }, 400);
        }

        // Create and send OTP
        await otpService.createAndSendOTP({
          phone: phone,
          type: 'CREATE_ACCOUNT'
        });

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleSendOtp`, err);
        error(`err ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /v1/api/auth/verify-otp */
    async handleVerifyOtp(req, res) {
      const payload = req.bodyJson;
      const validated = handleVerifyOtpSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone, code } = validated.data;

      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode: 400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

        await otpService.verifyOTP({
          phone: phone,
          code: code,
          type: 'CREATE_ACCOUNT'
        });

        const userId = ID.unique()
        await db.createDocument(
          config.db.id,
          config.db.collections.profiles,
          userId,
          {
            'userId': userId,
            'phone': phone,
            'isPhoneVerified': true,
            'politicalViews': 'Conservative',
            'communicationStyle': ['Like texting regularly', 'Prefer phone/video calls', 'Like slow-paced conversations', 'Communicate in-depth'],
            'dealBreakers': ['Doesn\'t want kids', 'Doesn\'t believe in monogamy', 'Political differences', 'Uninterested in personal growth'],
            'importantValues': ['Family-oriented', 'Career-driven', 'Faith-based', 'Emotionally available', 'Open communicator', 'Financially responsible', 'Community-focused']
          },
          [ 
            Permission.read(Role.user([userId])),
            Permission.write(Role.user([userId])),
            Permission.delete(Role.user([userId])),
    
            Permission.read(Role.team('Admin')),
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ],
        )

        await db.createDocument(
          config.db.id,
          config.db.collections.preferences,
          userId,
          {
            'userId': userId,
            'religionPreference': ['Open to all'],
            'communicationStylePreference': ['Like texting regularly', 'Prefer phone/video calls', 'Like slow-paced conversations', 'Communicate in-depth'],
            'relationshipIntentPreference': ['Open to all'],
            'ethnicityPreference': ['White', 'Western Asians', 'African Americans', 'Asian', 'Native Hawaiian or other', 'Hispanic or Latino', 'Mixed ethnic group', 'Chinese'],
            'fitnessLevelPreference': ['Very active', 'Moderately active', 'Not active'],
            'heightRangePreference': [147.3, 213.4],
          },
          [ 
            Permission.read(Role.user([userId])),
            Permission.write(Role.user([userId])),
            Permission.delete(Role.user([userId])),
    
            Permission.read(Role.team('Admin')),
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ], 
        )
  
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleVerifyOtp`, err);
        error(`handleVerifyOtp ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /v1/api/auth/list-otp */
    async handleListOtp(req, res) {
      try {
        const limit = parseInt(req.query.limit) || 20;
        const cursor = req.query.cursor || null;
    
        const queries = [
          Query.limit(limit),
          Query.orderDesc('$createdAt')
        ];
    
        if (cursor) {
          queries.push(Query.cursorAfter(cursor));
        }
        
        const documents = await db.listDocuments(
          config.db.id,
          config.db.collections.otp,
          queries
        );
    
        const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
          '$id',
          'phone',
          'code',
          'expiresAt',
          '$createdAt'
        ]);
    
        const docs = documents.documents || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
  
        return res.json({
          statusCode: 200,
          success: true,
          documents: sanitizedDocs,
          total: documents.total,
          nextCursor
        }, 200);

      } catch (err) {
        logger.error(`handleListOtp`, err);
        error(`handleListOtp ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/forget-password */
    async handleForgetPassword(req, res) {
      const payload = req.bodyJson;
      const validated = handleSendOtpSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone } = validated.data;

      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

        // Check if user already exists
        const existingUsers = await db.listDocuments(
          config.db.id,
          config.db.collections.profiles,
          [
            Query.equal('phone', phone),
            Query.limit(1),
            Query.select(["phone"])
          ]
        );

        if (existingUsers.total === 0) {
          return res.json({ statusCode: 200, success: true }, 200);
        }

        // Create and send OTP
        await otpService.createAndSendOTP({
          phone: phone,
          type: 'RESET_ACCOUNT'
        });

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleForgetPassword`, err);
        error(`handleForgetPassword ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/reset-password */
    async handleResetPassword(req, res) {
      const payload = req.bodyJson;
      const validated = handleResetPwdSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone, code, password } = validated.data;

      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {
        
        await otpService.verifyOTP({
          phone: phone,
          code: code,
          type: 'RESET_ACCOUNT'
        });

        const existingUser = await db.listDocuments(
          config.db.id,
          config.db.collections.profiles,
          [
            Query.equal('isPhoneVerified', true),
            Query.equal('phone', phone),
            Query.limit(1),
            Query.select(["phone", 'userId']),
          ]
        );

        log(`existingUser ${JSON.stringify(existingUser)}`)
        const userData = existingUser.documents[0];
        await users.updatePassword(
          userData.userId,
          password
        );

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleResetPassword`, err);
        error(`handleResetPassword ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/create-account */
    async handleCreateAcoount(req, res) {
      const payload = req.bodyJson;
      const validated = createAccountSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone, password } = validated.data;
      
      console.log("validated.data", validated.data)
      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

        let newEmail;
        if (typeof phone === 'string' && phone.trim()) {
          const cleaned = phone.trim();
          const phone_num = cleaned.startsWith('+') ? cleaned.slice(1) : cleaned;
        
          newEmail = `${phone_num}@soulswipe.com`;
        }
        
        const existingUsers = await db.listDocuments(
          config.db.id,
          config.db.collections.profiles,
          [
            Query.equal('phone', phone),
            Query.limit(1),
            Query.select(["phone"])
          ]
        );

        if (existingUsers.total === 0) {
          return res.json({ 
            statusCode:    400,
            statusMessage: "bad_request",
            error: "Phone number not verified." 
          }, 400);
        }
    
        const userData = existingUsers.documents[0];
        const respUser = await users.create(
          userData.$id,
          newEmail, 
          phone,
          password,
          undefined,
        );
      
        await users.updatePhoneVerification(
          userData.$id,
          true
        );
  
        await users.updateLabels(respUser.$id, ['User']);
        const session = await accounts.createEmailPasswordSession(newEmail, password);

        // const now = new Date();
        // await db.updateDocument(
        //   config.db.id,
        //   config.db.collections.profiles,
        //   userData.$id,
        //   { "userId": userData.$id },
        // )
    
        return res.json({ 
          statusCode: 200, 
          success: true,
          data: {
            'token': session.secret,
            'userId': session.userId,
            'expireAt': session.expire
          }
        }, 200);
      } catch (err) {
        logger.error(`createAcoount`, err);
        error(`createAcoount ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/update-email */
    async handleUpdateEmail(req, res) {
      const payload = req.bodyJson;
      const validated = updateEmailSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, email } = validated.data;

      try {

        const currentUser = req.user;
        if(currentUser.$id !== userId) {
          return res.json({ 
            statusCode: 401,
            statusMessage: "Unauthorized",
            error: "Unauthorized user" 
          }, 401);
        }

        // log(`currentUser ${JSON.stringify(currentUser)}`)
        // currentUser {"$id":"68695bc0002311e3af5e","$createdAt":"2025-07-05T17:07:39.561+00:00","$updatedAt":"2025-07-05T17:07:39.864+00:00","name":"","registration":"2025-07-05T17:07:39.560+00:00","status":true,"labels":["TrialUser"],"passwordUpdate":"2025-07-05T17:07:39.560+00:00","email":"447385178432@soulswipe.com","phone":"+447385178432","emailVerification":false,"phoneVerification":true,"mfa":false,"prefs":{},"targets":[{"$id":"68695bdb936f8383b93c","$createdAt":"2025-07-05T17:07:39.603+00:00","$updatedAt":"2025-07-05T17:07:39.603+00:00","name":"","userId":"68695bc0002311e3af5e","providerId":null,"providerType":"email","identifier":"447385178432@soulswipe.com","expired":false},{"$id":"68695bdb9762ad7231a7","$createdAt":"2025-07-05T17:07:39.620+00:00","$updatedAt":"2025-07-05T17:07:39.620+00:00","name":"","userId":"68695bc0002311e3af5e","providerId":null,"providerType":"sms","identifier":"+447385178432","expired":false}],"accessedAt":"2025-07-05 17:08:26.378"}
        const logic = (currentUser.email || '').toLowerCase();
        if (!logic.endsWith('@soulswipe.com')) {
          return res.json({
            statusCode: 409,
            statusMessage: "user_target_already_exists",
            message: "Email already exists"
          }, 409);
        }

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        );

        await db.updateDocument(
          config.db.id,
          config.db.collections.profiles,
          userId,
          { "email": email },
        )

        await users.updateEmail(
          userId,
          email
        );

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdateEmail`, err);
        error(`handleUpdateEmail ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/update-location */
    async handleUpdateLocation(req, res) {
      const payload = req.bodyJson;
      const validated = updateLocationSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, geoLocation, address, postalCode, city, country } = validated.data;

      try {

        const currentUser = req.user;
        if(currentUser.$id !== userId) {
          return res.json({ 
            statusCode: 401,
            statusMessage: "Unauthorized",
            error: "Unauthorized user" 
          }, 401);
        }

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        ).catch(() => null);

        const existingLoc = await db.getDocument(
          config.db.id,
          config.db.collections.locations,
          userId
        ).catch(() => null);

        if(existingLoc === null) {
          await db.createDocument(
            config.db.id,
            config.db.collections.locations,
            userId,
            { "userId": userId, "geoLocation": geoLocation, "address": address, "postalCode": postalCode, "city": city, "country": country },
            [ 
              Permission.read(Role.user([userId])),
              Permission.write(Role.user([userId])),
              Permission.delete(Role.user([userId])),
      
              Permission.read(Role.team('Admin')),
              Permission.write(Role.team('Admin')),
              Permission.delete(Role.team('Admin')),
            ], 
          )
        } else {
          await db.updateDocument(
            config.db.id,
            config.db.collections.locations,
            userId,
            { "userId": userId, "geoLocation": geoLocation, "address": address, "postalCode": postalCode, "city": city, "country": country },
          )
        }
        
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdateLocation`, err);
        error(`handleUpdateLocation ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/user-login */
    async handleUserLogin(req, res) {
      const payload = req.bodyJson;
      const validated = loginSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone, password } = validated.data;

      if (!validatePhoneNumber(phone)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

          const getUser = await db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [
              Query.equal('phone', phone),
              Query.equal("accountDeletionRequest", false),
              Query.select(["email", "userId"]),
              Query.limit(1),
            ]
          );

          const [document] = getUser.documents; 
          if(document?.email === null || document?.email === undefined) {
            return res.json({ error: "Invalid Phone or Password" }, 401);
          }

          const session = await accounts.createEmailPasswordSession(document.email, password);
      
          return res.json({ 
            statusCode: 200, 
            success: true,
            data: {
              'token': session.secret,
              'userId': session.userId,
              'expireAt': session.expire
            }
          }, 200);
      } catch (err) {
        logger.error(`handleUserLogin`, err);
        error(`handleUserLogin ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/auth/sys-login */
    async handleSysLogin(req, res) {
      const payload = req.bodyJson;
      const validated = loginSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { phone, password } = validated.data;

      if (!validatePhoneNumber(phone, false)) {
        return res.json({ 
          statusCode:    400,
          statusMessage: "bad_request",
          error: "Invalid phone number format." 
        }, 400);
      }

      try {

          const getUser = await db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [
              Query.equal('phone', phone),
              Query.equal("accountDeletionRequest", false),
              Query.select(["email", "userId", "type"]),
              Query.limit(1),
            ]
          );

          const [document] = getUser.documents; 
          if(document?.email === null || document?.email === undefined) {
            return res.json({ error: "Invalid Phone or Password" }, 401);
          }

          const session = await accounts.createEmailPasswordSession(document.email, password);
      
          return res.json({ 
            statusCode: 200, 
            success: true,
            data: {
              'token': session.secret,
              'expireAt': session.expire
            }
          }, 200);
      } catch (err) {
        logger.error(`handleUserLogin`, err);
        error(`handleUserLogin ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    // async index(req, res) {
    //   const payload = req.bodyJson;
    //   const validated = stepOneSchema.strip().safeParse(payload);
    //   if (!validated.success) {
    //     return ErrorHelper.zod(validated.error, res);
    //   }

    //   const { full_name, email, phone, password } = validated.data;

    //   if (!validatePhoneNumber(phone)) {
    //     return res.json({ 
    //       statusCode:    400,
    //       statusMessage: "bad_request",
    //       error: "Invalid phone number format." 
    //     }, 400);
    //   }

    //   let phone_num, newEmail
    //   if(phone) {
    //     if (phone.charAt(0) === '+') {
    //       phone_num = phone.substring(1);
    //     }
    
    //     newEmail = phone_num + '@soulswipe.com'
    //   }

    //   try {
   
    //     // Check if user already exists
    //     const existingUsers = await db.listDocuments(
    //       config.db.id,
    //       config.db.collections.profiles,
    //       [
    //         Query.equal('phone', phone),
    //         Query.limit(1),
    //         Query.select(["phone"])
    //       ]
    //     );

    //     if (existingUsers.total > 0) {
    //       return res.json({
    //         statusCode: 400,
    //         statusMessage: "bad request",
    //         message: "User already registered"
    //       }, 400);
    //     }

    //     return res.json({ statusCode: 200, success: true }, 200);
    //   } catch (err) {
    //     logger.error(`request failed`, err);
    //     return ErrorHelper.handle(err, res);
    //   }
    // },
  };
}
