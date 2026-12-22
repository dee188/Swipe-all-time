import nodemailer from 'nodemailer';

const transporter = nodemailer.createTransport({
  host: 'mail.privateemail.com',
  port: 587,
  secure: false,
  auth: {
    user: 'support@soulswipe.co.uk',
    pass: 'Almateinc2025',
  }
});

export async function sendEmail({ to, subject, html }) {
  const mailOptions = {
    from: 'support@soulswipe.co.uk',
    to,
    subject,
    html,
  };

  return transporter.sendMail(mailOptions);
}

export function getEmailTemplate(templateType, data) {
  const { displayName, caseId } = data;

  const templates = {
    reporter: `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <title>We've Received Your Report</title>
        <style>
          a { color: inherit; text-decoration: none; }
        </style>
      </head>
      <body style="margin:0; padding:0; background-color:#f5f5f5; font-family: Arial, sans-serif;">
    
        <!-- Wrapper -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" bgcolor="#f5f5f5">
          <tr>
            <td align="center">
    
              <!-- Main Container -->
              <table border="0" cellpadding="0" cellspacing="0" width="600" bgcolor="#ffffff" style="border-radius:8px; overflow:hidden;">
                
                <!-- Header -->
                <tr>
                  <td align="center" bgcolor="#f5f5f5">
                    <img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd5338003bd6088de3/view?project=6863ffb80023d0b615b0" 
                         alt="Swipe Logo" width="100%" style="display:block;">
                  </td>
                </tr>
    
                <!-- Content -->
                <tr>
                  <td style="padding: 30px 40px; color:#333333; font-size:15px; line-height:1.6;">
    
                    <h2 style="color:#5e2b91; margin-top:0;">We've received your report</h2>
                    <p style="margin:0 0 16px 0;">Hi <strong>${displayName}</strong>,</p>
    
                    <p style="margin:0 0 16px 0;">
                      We have received your report, and it is currently being addressed and acted on by our team.
                    </p>
    
                    <p style="margin:0 0 16px 0;">
                      We take abuse reporting very seriously, and we'll be taking immediate steps to prevent any behavior on Swipe that violates our 
                      <a href="https://soulswipe.co.uk/safety" style="color:#5e2b91;">Safety & Security</a> and 
                      <a href="https://soulswipe.co.uk/terms.html" style="color:#5e2b91;">Terms of Service</a>. 
                      Your safety is our main concern, so rest assured that your reports will always be completely anonymous.
                    </p>
    
                    <p style="margin:0 0 16px 0;">
                      We appreciate you bringing this behavior to our attention. We typically will only respond to reports in situations when we need more information for our investigation, but know we will thoroughly review and address your report and concerns.
                    </p>
    
                    <p style="margin:0 0 16px 0;">
                      If you report this incident to law enforcement, we will be glad to assist with any investigation. Investigators can contact our legal department at 
                      <a href="mailto:legal@swipe.co.uk" style="color:#5e2b91;">legal@swipe.co.uk</a>
                    </p>
    
                    <p style="margin:0 0 16px 0;">
                      If you have any additional questions, or want to follow up with any screenshots or additional details you are comfortable sharing with our team, please reply to this email.
                    </p>
    
                    <p style="margin:0 0 16px 0;">All the best,<br>
                    <strong>SoulSwipe Team</strong></p>
    
                    <p style="margin:0;">If you did not request this, please ignore this email.</p>
                  </td>
                </tr>
    
                <!-- Footer -->
                <tr>
                  <td bgcolor="#f5f5f5" style="padding: 20px 30px; font-size:12px; color:#777777; line-height:1.5;">
                    <table border="0" cellpadding="0" cellspacing="0" width="100%">
                      <tr>
                        <td align="left">
                          <img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd5536002aa74fce0e/view?project=6863ffb80023d0b615b0" alt="Swipe Logo" width="70" style="display:block;">
                        </td>
                        <td align="right">
                          <table border="0" cellpadding="0" cellspacing="0">
                            <tr>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd55680039d1c736f4/view?project=6863ffb80023d0b615b0" width="20" alt="Twitter" style="display:block;"></a>
                              </td>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd557a000658456923/view?project=6863ffb80023d0b615b0" width="20" alt="Facebook" style="display:block;"></a>
                              </td>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd558a003cd0a596d7/view?project=6863ffb80023d0b615b0" width="20" alt="LinkedIn" style="display:block;"></a>
                              </td>
                            </tr>
                          </table>
                        </td>
                      </tr>
                    </table>
    
                  </td>
                </tr>
    
              </table>
              <!-- End Main Container -->
    
            </td>
          </tr>
        </table>
      </body>
      </html>
      `,
    
    reported: `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <title>Account Suspended — Pending Review</title>
        <style>
          a { color: inherit; text-decoration: none; }
        </style>
      </head>
      <body style="margin:0; padding:0; background-color:#f5f5f5; font-family: Arial, sans-serif;">

        <!-- Wrapper -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" bgcolor="#f5f5f5">
          <tr>
            <td align="center">

              <!-- Main Container -->
              <table border="0" cellpadding="0" cellspacing="0" width="600" bgcolor="#ffffff" style="border-radius:8px; overflow:hidden;">
                
                <!-- Header -->
                <tr>
                  <td align="center" bgcolor="#f5f5f5">
                    <img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd5338003bd6088de3/view?project=6863ffb80023d0b615b0" 
                        alt="Swipe Logo" width="100%" style="display:block;">
                  </td>
                </tr>

                <!-- Content -->
                <tr>
                  <td style="padding: 30px 40px; color:#333333; font-size:15px; line-height:1.6;">

                    <h2 style="color:#5e2b91; margin-top:0;">Important: Your account has been suspended</h2>

                    <p style="margin:0 0 16px 0;">Hi <strong>${displayName}</strong>,</p>

                    <p style="margin:0 0 16px 0;">
                      We’re writing to let you know that your SoulSwipe account has been temporarily suspended while we investigate a report concerning activity associated with your profile.
                    </p>

                    <p style="margin:0 0 16px 0;">
                      This suspension is a precautionary measure and does not imply that any final determination has been made. During this review your profile and access to certain features (such as messaging and discovery) will be restricted.
                    </p>

                    <p style="margin:0 0 16px 0;">
                      <strong>What you can expect:</strong>
                      <ul style="margin:8px 0 0 20px; color:#333333; line-height:1.6;">
                        <li>We will thoroughly review the report and any relevant information.</li>
                        <li>If we need additional details from you, we may contact you via this email.</li>
                        <li>We will notify you of the outcome of the investigation by email.</li>
                      </ul>
                    </p>

                    <p style="margin:0 0 16px 0;">
                      If you believe this suspension is a mistake or you’d like to provide information that may assist our review, please reply to this email or contact our support team at
                      <a href="mailto:support@soulswipe.co.uk" style="color:#5e2b91;">support@soulswipe.co.uk</a>
                      and reference <strong>Case ID: ${caseId}</strong>.
                    </p>

                    <p style="margin:0 0 16px 0;">
                      For more information about what we consider unacceptable behavior and our enforcement practices, please review our
                      <a href="https://soulswipe.co.uk/safety" style="color:#5e2b91;">Safety & Security</a> and
                      <a href="https://soulswipe.co.uk/terms.html" style="color:#5e2b91;">Terms of Service</a>.
                    </p>

                    <p style="margin:0 0 16px 0;">
                      We understand this may be concerning. Our goal is to be fair and thorough; we appreciate your cooperation while we complete our review.
                    </p>

                    <p style="margin:0 0 16px 0;">Sincerely,<br>
                    <strong>SoulSwipe Trust & Safety Team</strong></p>

                    <p style="margin:0;">If you did not expect this message, please still contact support so we can assist.</p>

                  </td>
                </tr>

                <!-- Footer -->
                <tr>
                  <td bgcolor="#f5f5f5" style="padding: 20px 30px; font-size:12px; color:#777777; line-height:1.5;">
                    <table border="0" cellpadding="0" cellspacing="0" width="100%">
                      <tr>
                        <td align="left">
                          <img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd5536002aa74fce0e/view?project=6863ffb80023d0b615b0" alt="Swipe Logo" width="70" style="display:block;">
                        </td>
                        <td align="right">
                          <table border="0" cellpadding="0" cellspacing="0">
                            <tr>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd55680039d1c736f4/view?project=6863ffb80023d0b615b0" width="20" alt="Twitter" style="display:block;"></a>
                              </td>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd557a000658456923/view?project=6863ffb80023d0b615b0" width="20" alt="Facebook" style="display:block;"></a>
                              </td>
                              <td align="center" style="padding-left:8px;">
                                <a href="#"><img src="https://fra.cloud.appwrite.io/v1/storage/buckets/68dd53180006a64068e9/files/68dd558a003cd0a596d7/view?project=6863ffb80023d0b615b0" width="20" alt="LinkedIn" style="display:block;"></a>
                              </td>
                            </tr>
                          </table>
                        </td>
                      </tr>
                    </table>

                  </td>
                </tr>

              </table>
              <!-- End Main Container -->

            </td>
          </tr>
        </table>
      </body>
      </html>
      `,
  };

  return templates[templateType] || '';
}