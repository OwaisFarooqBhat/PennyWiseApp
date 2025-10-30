import { Router, Request, Response } from 'express';
import { FriendService } from '../services/friendService';
import { authenticateToken, AuthenticatedRequest } from '../middleware/auth';
import { 
  validateFriendRequest,
  handleValidationErrors 
} from '../middleware/validation';
import { friendRequestLimiter } from '../middleware/rateLimiting';
import { asyncHandler } from '../middleware/errorHandler';

const router = Router();

// Search for users by email
router.get('/search/:email', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { email } = req.params;
    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email parameter is required'
      });
    }
    const result = await FriendService.searchUserByEmail(req.user.id, email);
    return res.json({
      success: true,
      data: result.user
    });
  })
);

// Send friend request
router.post('/request', 
  authenticateToken,
  friendRequestLimiter,
  validateFriendRequest,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { receiverEmail } = req.body;
    const request = await FriendService.sendFriendRequest(req.user.id, receiverEmail);
    return res.status(201).json({
      success: true,
      message: 'Friend request sent successfully',
      data: request
    });
  })
);

// Get pending friend requests
router.get('/requests', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const requests = await FriendService.getPendingRequests(req.user.id);
    return res.json({
      success: true,
      data: requests
    });
  })
);

// Accept friend request
router.post('/requests/:requestId/accept', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { requestId } = req.params;
    if (!requestId) {
      return res.status(400).json({
        success: false,
        message: 'Request ID is required'
      });
    }
    await FriendService.acceptFriendRequest(requestId, req.user.id);
    return res.json({
      success: true,
      message: 'Friend request accepted successfully'
    });
  })
);

// Decline friend request
router.post('/requests/:requestId/decline', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { requestId } = req.params;
    if (!requestId) {
      return res.status(400).json({
        success: false,
        message: 'Request ID is required'
      });
    }
    await FriendService.declineFriendRequest(requestId, req.user.id);
    return res.json({
      success: true,
      message: 'Friend request declined successfully'
    });
  })
);

// Get user's friends
router.get('/', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const friendsData = await FriendService.getFriends(req.user.id);
    return res.json({
      success: true,
      data: friendsData
    });
  })
);

// Remove friend
router.delete('/:friendId', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { friendId } = req.params;
    if (!friendId) {
      return res.status(400).json({
        success: false,
        message: 'Friend ID is required'
      });
    }
    await FriendService.removeFriend(req.user.id, friendId);
    return res.json({
      success: true,
      message: 'Friend removed successfully'
    });
  })
);

export default router;