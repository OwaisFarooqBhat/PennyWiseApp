import express from 'express';
import { body, param, validationResult } from 'express-validator';
import { authenticateToken } from '../middleware/auth';
import { NotificationService } from '../services/notificationService';

const router = express.Router();

// Validation middleware
const handleValidationErrors = (req: express.Request, res: express.Response, next: express.NextFunction): void => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    res.status(400).json({
      success: false,
      message: 'Validation failed',
      errors: errors.array(),
    });
    return;
  }
  next();
};

// Save/update device token
router.post('/device-token',
  authenticateToken,
  [
    body('token').notEmpty().withMessage('Device token is required'),
    body('platform').optional().isString(),
  ],
  handleValidationErrors,
  async (req: express.Request, res: express.Response): Promise<void> => {
    try {
      const { token, platform = 'flutter' } = req.body;
      const userId = (req as any).user.id;

      await NotificationService.saveDeviceToken(userId, token, platform);

      res.json({
        success: true,
        message: 'Device token saved successfully',
      });
    } catch (error) {
      console.error('Error saving device token:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to save device token',
      });
    }
  }
);

// Remove device token
router.delete('/device-token/:userId',
  authenticateToken,
  [
    param('userId').notEmpty().withMessage('User ID is required'),
  ],
  handleValidationErrors,
  async (req: express.Request, res: express.Response): Promise<void> => {
    try {
      const { userId } = req.params;
      const requestingUserId = (req as any).user.id;

      if (!userId) {
        res.status(400).json({
          success: false,
          message: 'User ID is required',
        });
        return;
      }

      // Users can only remove their own tokens
      if (userId !== requestingUserId) {
        res.status(403).json({
          success: false,
          message: 'Unauthorized to remove this device token',
        });
        return;
      }

      await NotificationService.removeDeviceToken(userId);

      res.json({
        success: true,
        message: 'Device token removed successfully',
      });
    } catch (error) {
      console.error('Error removing device token:', error);
      res.status(500).json({
        success: false,
        message: 'Failed to remove device token',
      });
    }
  }
);



export default router;