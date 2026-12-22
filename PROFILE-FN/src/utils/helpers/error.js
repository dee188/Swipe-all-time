// errorHelper.js
export class ErrorHelper {
  static ERROR_MAP = {
    user_invalid_credentials: {
      code: 401,
      statusMessage: 'invalid_credentials',
      message: 'The email or password you entered is incorrect. Please try again.',
    },
    user_blocked: {
      code: 403,
      statusMessage: 'user_blocked',
      message: 'Your account has been temporarily suspended. Please contact support.',
    },
    general_rate_limit_exceeded: {
      code: 429,
      statusMessage: 'rate_limit_exceeded',
      message: 'Please wait a moment before trying again.',
    },
    storage_file_not_found: {
      code: 404,
      statusMessage: 'file_not_found',
      message: 'The file you requested is not available.',
    },
    document_not_found: {
      code: 404,
      statusMessage: 'not_found',
      message: 'The information you\'re looking for could not be found.',
    },
    // user_target_already_exists: {
    //   code: 409,
    //   statusMessage: 'user_target_already_exists',
    //   message: 'A target with the same ID already exist.',
    // },
    // user_already_exists: {
    //   code: 409,
    //   statusMessage: 'user_already_exists',
    //   message: 'A user with the same id, email, or phone already exists in this project.'
    // },
    // Fallback mapping for missing-scope errors; message will be overridden dynamically
    general_unauthorized_scope: {
      code: 403,
      statusMessage: 'insufficient_scope',
      message: 'You do not have permission to perform this action.',
    },
  };

  /**
   * Quick helper for validation errors (400 Bad Request).
   * @param {string} message - human readable message
   * @returns {Error} - plain Error with extra props
   */
  static badRequest(message) {
    const err = new Error(message);
    err.code = 400;
    err.type = 'bad_request';
    return err;
  }

  static zod(err, res) {
    if (err?.issues) {
      return res
        .json({
          statusCode: 400,
          statusMessage: 'bad_request',
          errors: err.issues.map(issue => ({
            path: issue.path,
            message: issue.message,
            code: issue.code,
          })),
        }, 400);
    }
    // fallback to general handler
    return ErrorHelper.handle(err, res);
  }

  /**
   * Inspect `err`. If it’s an AppwriteException, map it;
   * otherwise return a 500 generic error.
   */
  static handle(err, res) {
    // 1) Non-Appwrite plain Error
    if (err instanceof Error && !err.response && !err.type) {
      return res.json({
        statusCode: 400,
        statusMessage: 'bad_request',
        message: err.message,
      }, 400);
    }
  
    // 2) Appwrite exceptions — either in response.type or top-level type
    const appwriteType = err.response?.type ?? err.type;
    if (appwriteType) {

      // 2a) Known mappings
      const mapping = ErrorHelper.ERROR_MAP[appwriteType];
      if (mapping) {

        const { code, statusMessage } = mapping;
        let { message } = mapping;

        // ─── Special-case dynamic scope insertion ───
        if (appwriteType === 'general_unauthorized_scope' && typeof err.response.message === 'string') {
          const match = err.response.message.match(/\(([^)]+)\)/);
          const scope = match ? match[1] : 'the required';
          message = `You do not have permission to perform this action. Please make sure your API key includes the required scope: ${scope}.`;
        }

        return res.json({
          statusCode: code,
          statusMessage,
          message,
        }, code);
      }
  
      // 2b) Any 409 → dynamic catch-all
      if (err.code === 409) {
        const message = err.response?.message ?? err.message;
        return res.json({
          statusCode: 409,
          statusMessage: appwriteType,
          message,
        }, 409);
      }
  
      // 2c) Unknown Appwrite error
      return res.json({
        statusCode: err.code || 500,
        statusMessage: appwriteType,
        message: err.response?.message ?? err.message ?? 'An error occurred.',
      }, err.code || 500);
    }
  
    // 3) Fallback for absolutely anything else
    return res.json({
      statusCode: 500,
      statusMessage: 'internal_server_error',
      message: 'Something went wrong. Please try again later.',
    }, 500);
  }
  
}
