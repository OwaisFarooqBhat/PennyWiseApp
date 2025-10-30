import { Router, Request, Response } from 'express';
import { GroupService } from '../services/groupService';
import { ActivityService } from '../services/activityService';
import { authenticateToken, AuthenticatedRequest } from '../middleware/auth';
import { 
  validateGroupCreation,
  handleValidationErrors 
} from '../middleware/validation';
import { asyncHandler } from '../middleware/errorHandler';

const router = Router();

// Create new group
router.post('/', 
  authenticateToken,
  validateGroupCreation,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const group = await GroupService.createGroup(req.user.id, req.body);
    
    // Log activity
    await ActivityService.createActivity(
      req.user.id,
      'group_created',
      'Group Created',
      `Created group "${req.body.name}"`,
      { group_id: group.id, group_name: req.body.name }
    );
    
    return res.status(201).json({
      success: true,
      message: 'Group created successfully',
      data: group
    });
  })
);

// Get user's groups
router.get('/', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const groups = await GroupService.getUserGroups(req.user.id);
    return res.json({
      success: true,
      data: groups
    });
  })
);

// Get group by ID
router.get('/:id', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    const group = await GroupService.getGroupById(id, req.user.id);
    return res.json({
      success: true,
      data: group
    });
  })
);

// Update group
router.put('/:id', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    const group = await GroupService.updateGroup(id, req.user.id, req.body);
    return res.json({
      success: true,
      message: 'Group updated successfully',
      data: group
    });
  })
);

// Delete group
router.delete('/:id', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    await GroupService.deleteGroup(id, req.user.id);
    return res.json({
      success: true,
      message: 'Group deleted successfully'
    });
  })
);

// Get group expenses
router.get('/:id/expenses', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    const expenses = await GroupService.getGroupExpenses(id, req.user.id);
    return res.json({
      success: true,
      data: expenses
    });
  })
);

// Add member to group
router.post('/:id/members', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    const { memberEmail } = req.body;
    if (!memberEmail) {
      return res.status(400).json({
        success: false,
        message: 'Member email is required'
      });
    }
    await GroupService.addMemberToGroup(id, memberEmail, req.user.id);
    return res.json({
      success: true,
      message: 'Member added to group successfully'
    });
  })
);

// Remove member from group
router.delete('/:id/members/:memberId', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id, memberId } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Group ID is required'
      });
    }
    if (!memberId) {
      return res.status(400).json({
        success: false,
        message: 'Member ID is required'
      });
    }
    await GroupService.removeMemberFromGroup(id, memberId, req.user.id);
    return res.json({
      success: true,
      message: 'Member removed from group successfully'
    });
  })
);

export default router;