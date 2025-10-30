import { Router, Response } from 'express';
import { authenticateToken, AuthenticatedRequest } from '../middleware/auth';
import { asyncHandler } from '../middleware/errorHandler';
import { ActivityService } from '../services/activityService';

const router = Router();

// Get user activities
router.get('/', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }

    const activities = await ActivityService.getUserActivities(req.user.id);
    return res.json({
      success: true,
      data: activities
    });
  })
);

export default router;