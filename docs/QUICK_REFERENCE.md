# 🎨 Quick Reference - Modern Components

## Import Statement
```dart
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_input.dart';
import '../widgets/modern_chip.dart';
import '../widgets/modern_empty_state.dart';
import '../widgets/modern_loading.dart';
import '../config/app_theme.dart';
```

## Components Cheat Sheet

### ModernButton
```dart
ModernButton(
  text: 'Submit',
  onPressed: () {},
  icon: Icons.check,              // Optional
  style: ModernButtonStyle.primary, // primary, secondary, text, danger
  isLoading: false,               // Shows spinner
  fullWidth: true,                // Expands to full width
)
```

### ModernCard
```dart
ModernCard(
  child: YourContent(),
  padding: EdgeInsets.all(20),    // Optional
  onTap: () {},                   // Optional - makes it clickable
  showBorder: true,               // Default true
  showShadow: true,               // Default true
)
```

### ModernInput
```dart
ModernInput(
  label: 'Email',
  hint: 'Enter email',
  controller: controller,
  prefixIcon: Icons.email,        // Optional
  suffixIcon: widget,             // Optional
  obscureText: false,             // For passwords
  keyboardType: TextInputType.email,
  validator: (val) => null,       // Optional
)
```

### CategoryChip
```dart
CategoryChip(
  category: 'Food',               // Auto-styled with icon & color
  selected: true,
  onTap: () {},
)
```

### ModernChip
```dart
ModernChip(
  label: 'Active',
  icon: Icons.check,              // Optional
  selected: false,
  onTap: () {},                   // Optional
  onDelete: () {},                // Optional - shows X button
)
```

### ModernEmptyState
```dart
ModernEmptyState(
  icon: Icons.receipt_long,
  title: 'No Data',
  description: 'Add your first item',
  actionText: 'Add Now',          // Optional
  onAction: () {},                // Optional
)
```

### ModernLoading
```dart
ModernLoading(
  message: 'Loading...',          // Optional
  size: 40,                       // Optional
)
```

## Theme Colors
```dart
AppTheme.lightPrimary           // #20B2AA (Teal)
AppTheme.lightPrimaryLight      // #5DD4CC (Light Teal)
AppTheme.lightPrimaryDark       // #008B8B (Dark Teal)
AppTheme.lightBackground        // #FAFBFC
AppTheme.lightSurface           // White
AppTheme.lightOnSurface         // #0F172A (Text)
AppTheme.lightSubtitle          // #64748B (Gray text)
AppTheme.lightBorder            // #E2E8F0
```

## Standard Spacing
```dart
SizedBox(height: 8)    // Tight
SizedBox(height: 12)   // Small
SizedBox(height: 16)   // Normal
SizedBox(height: 20)   // Medium
SizedBox(height: 24)   // Section
SizedBox(height: 32)   // Large
```

## Common Patterns

### Form with Modern Components
```dart
Column(
  children: [
    ModernInput(
      label: 'Email',
      prefixIcon: Icons.email,
      controller: emailController,
    ),
    SizedBox(height: 16),
    ModernInput(
      label: 'Password',
      prefixIcon: Icons.lock,
      obscureText: true,
      controller: passwordController,
    ),
    SizedBox(height: 24),
    ModernButton(
      text: 'Submit',
      onPressed: _submit,
      fullWidth: true,
    ),
  ],
)
```

### List with Cards
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ModernCard(
      margin: EdgeInsets.only(bottom: 12),
      onTap: () => _selectItem(items[index]),
      child: YourItemWidget(items[index]),
    );
  },
)
```

### Loading State
```dart
if (_isLoading) {
  return ModernLoading(message: 'Loading...');
}

if (_data.isEmpty) {
  return ModernEmptyState(
    icon: Icons.inbox,
    title: 'No Data',
    description: 'Nothing to show yet',
  );
}

return YourDataWidget();
```

---

## 🎯 Quick Tips

✅ Always use `AppTheme` colors instead of hardcoded colors
✅ Use standard spacing (8, 16, 24, 32)
✅ Add loading and empty states to all data screens
✅ Use `ModernHoverCard` for clickable list items on web
✅ Use `fullWidth: true` for primary action buttons
✅ Add icons to buttons for better UX

---

**Your modern, Figma-quality design system is ready!** 🎨✨
