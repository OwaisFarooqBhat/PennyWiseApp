-- STRIPE INTEGRATION COMMENTED OUT
-- Pro Subscribers Table for PennyWise (DISABLED)
-- This table stores subscription information for premium users

/*
CREATE TABLE pro_subscribers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL,
    subscription_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    payment_status VARCHAR(50) NOT NULL DEFAULT 'active',
    stripe_payment_reference VARCHAR(255) NOT NULL UNIQUE,
    stripe_customer_id VARCHAR(255),
    stripe_subscription_id VARCHAR(255),
    subscription_type VARCHAR(50) DEFAULT 'monthly',
    amount_paid DECIMAL(10,2),
    currency VARCHAR(3) DEFAULT 'USD',
    next_billing_date TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Constraints
    CONSTRAINT unique_user_subscription UNIQUE(user_id),
    CONSTRAINT valid_payment_status CHECK (payment_status IN ('active', 'cancelled', 'past_due', 'incomplete', 'trialing')),
    CONSTRAINT valid_subscription_type CHECK (subscription_type IN ('monthly', 'yearly'))
);

-- Indexes for performance
CREATE INDEX idx_pro_subscribers_user_id ON pro_subscribers(user_id);
CREATE INDEX idx_pro_subscribers_stripe_customer ON pro_subscribers(stripe_customer_id);
CREATE INDEX idx_pro_subscribers_payment_status ON pro_subscribers(payment_status);
CREATE INDEX idx_pro_subscribers_subscription_date ON pro_subscribers(subscription_date);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_pro_subscribers_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to automatically update updated_at
CREATE TRIGGER trigger_update_pro_subscribers_updated_at
    BEFORE UPDATE ON pro_subscribers
    FOR EACH ROW
    EXECUTE FUNCTION update_pro_subscribers_updated_at();

-- RLS (Row Level Security) policies
ALTER TABLE pro_subscribers ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their own subscription
CREATE POLICY "Users can view own subscription" ON pro_subscribers
    FOR SELECT USING (auth.uid() = user_id);

-- Policy: Users can insert their own subscription
CREATE POLICY "Users can insert own subscription" ON pro_subscribers
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own subscription
CREATE POLICY "Users can update own subscription" ON pro_subscribers
    FOR UPDATE USING (auth.uid() = user_id);
*/