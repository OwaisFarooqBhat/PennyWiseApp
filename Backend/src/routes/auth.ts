import { Router, Request, Response } from 'express';
import { AuthService } from '../services/authService';
import { authenticateToken, AuthenticatedRequest } from '../middleware/auth';
import { 
  validateUserRegistration, 
  validateUserLogin, 
  validateUserUpdate,
  validatePasswordReset,
  validatePasswordUpdate,
  handleValidationErrors 
} from '../middleware/validation';
import { authLimiter, passwordResetLimiter } from '../middleware/rateLimiting';
import { asyncHandler } from '../middleware/errorHandler';

const router = Router();

/**
 * @swagger
 * /api/auth/register:
 *   post:
 *     summary: Register a new user
 *     tags: [Authentication]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - firstName
 *               - lastName
 *               - email
 *               - password
 *             properties:
 *               firstName:
 *                 type: string
 *                 description: User's first name
 *                 example: John
 *               lastName:
 *                 type: string
 *                 description: User's last name
 *                 example: Doe
 *               email:
 *                 type: string
 *                 format: email
 *                 description: User's email address
 *                 example: john.doe@example.com
 *               password:
 *                 type: string
 *                 minLength: 6
 *                 description: User's password
 *                 example: password123
 *               phone:
 *                 type: string
 *                 description: User's phone number (optional)
 *                 example: +1234567890
 *     responses:
 *       201:
 *         description: User registered successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/AuthResponse'
 *       400:
 *         description: Validation error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       409:
 *         description: User already exists
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
// Register new user
router.post('/register', 
  authLimiter,
  validateUserRegistration,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const result = await AuthService.register(req.body);
    res.status(201).json(result);
  })
);

/**
 * @swagger
 * /api/auth/login:
 *   post:
 *     summary: Login user
 *     tags: [Authentication]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - email
 *               - password
 *             properties:
 *               email:
 *                 type: string
 *                 format: email
 *                 description: User's email address
 *                 example: john.doe@example.com
 *               password:
 *                 type: string
 *                 description: User's password
 *                 example: password123
 *     responses:
 *       200:
 *         description: Login successful
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/AuthResponse'
 *       400:
 *         description: Validation error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Invalid credentials
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
// Login user
router.post('/login', 
  authLimiter,
  validateUserLogin,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const result = await AuthService.login(req.body);
    res.json(result);
  })
);

// Get current user profile
router.get('/profile', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const user = await AuthService.getUserProfile(req.user!.id);
    return res.json({
      success: true,
      user
    });
  })
);

// Update user profile
router.put('/profile', 
  authenticateToken,
  validateUserUpdate,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const user = await AuthService.updateUserProfile(req.user!.id, req.body);
    return res.json({
      success: true,
      message: 'Profile updated successfully',
      user
    });
  })
);

// Refresh access token
router.post('/refresh', 
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const { refreshToken } = req.body;
    
    if (!refreshToken) {
      return res.status(400).json({
        success: false,
        message: 'Refresh token is required'
      });
    }

    const tokens = await AuthService.refreshToken(refreshToken);
    return res.json({
      success: true,
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken
    });
  })
);

// Logout user
router.post('/logout', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
      return res.status(401).json({
        success: false,
        message: 'No token provided'
      });
    }
    await AuthService.logout(token);
    return res.json({
      success: true,
      message: 'Logged out successfully'
    });
  })
);

// Reset password
router.post('/reset-password', 
  passwordResetLimiter,
  validatePasswordReset,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    await AuthService.resetPassword(req.body.email);
    return res.json({
      success: true,
      message: 'Password reset email sent'
    });
  })
);

// Update password
router.put('/password', 
  authenticateToken,
  validatePasswordUpdate,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    await AuthService.updatePassword(req.user.id, req.body.newPassword);
    return res.json({
      success: true,
      message: 'Password updated successfully'
    });
  })
);

// Verify email
router.post('/verify-email', 
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const { token } = req.body;
    
    if (!token) {
      return res.status(400).json({
        success: false,
        message: 'Verification token is required'
      });
    }

    await AuthService.verifyEmail(token);
    return res.json({
      success: true,
      message: 'Email verified successfully'
    });
  })
);

// Check if user exists by email
router.get('/check-email/:email', 
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    const { email } = req.params;
    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email parameter is required'
      });
    }
    const exists = await AuthService.userExists(email);
    return res.json({
      success: true,
      exists
    });
  })
);

export default router;
