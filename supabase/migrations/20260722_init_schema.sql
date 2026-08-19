-- ============================================================================
-- MediStock - Medical Store Management System
-- Supabase PostgreSQL Single Migration Script
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. EXTENSIONS & CUSTOM TYPES
-- ----------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- User Roles Type
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('admin', 'pharmacist', 'cashier', 'staff');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Payment Method Type
DO $$ BEGIN
    CREATE TYPE payment_method AS ENUM ('cash', 'card', 'upi', 'credit', 'other');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Transaction Status Types
DO $$ BEGIN
    CREATE TYPE sale_status AS ENUM ('completed', 'pending', 'cancelled', 'refunded');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE purchase_status AS ENUM ('ordered', 'received', 'cancelled', 'partial');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Notification Type
DO $$ BEGIN
    CREATE TYPE notification_type AS ENUM ('low_stock', 'expiry_warning', 'expired', 'purchase_order', 'system');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;


-- ----------------------------------------------------------------------------
-- 2. HELPER FUNCTIONS & AUTO-UPDATE TRIGGERS
-- ----------------------------------------------------------------------------

-- Dynamic updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ----------------------------------------------------------------------------
-- 3. CORE TABLES
-- ----------------------------------------------------------------------------

-- PROFILES (Links staff to auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    role user_role NOT NULL DEFAULT 'staff',
    avatar_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- CATEGORIES
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- MEDICINES CATALOG
CREATE TABLE IF NOT EXISTS public.medicines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    generic_name TEXT,
    sku TEXT UNIQUE,
    barcode TEXT UNIQUE,
    category_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
    manufacturer TEXT,
    unit TEXT NOT NULL DEFAULT 'strip',
    purchase_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    selling_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    reorder_level INT NOT NULL DEFAULT 10,
    image_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- MEDICINE BATCHES (Inventory & Expiry Tracking)
CREATE TABLE IF NOT EXISTS public.medicine_batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    medicine_id UUID NOT NULL REFERENCES public.medicines(id) ON DELETE CASCADE,
    batch_number TEXT NOT NULL,
    expiry_date DATE NOT NULL,
    quantity_in_stock INT NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    purchase_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    selling_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (medicine_id, batch_number)
);

-- CUSTOMERS
CREATE TABLE IF NOT EXISTS public.customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    phone TEXT UNIQUE,
    email TEXT,
    address TEXT,
    outstanding_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- SUPPLIERS
CREATE TABLE IF NOT EXISTS public.suppliers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    contact_person TEXT,
    phone TEXT,
    email TEXT,
    address TEXT,
    outstanding_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- SALES TRANSACTIONS (POS)
CREATE TABLE IF NOT EXISTS public.sales (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    invoice_number TEXT NOT NULL UNIQUE,
    customer_id UUID REFERENCES public.customers(id) ON DELETE SET NULL,
    cashier_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    discount_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    tax_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    payment_method payment_method NOT NULL DEFAULT 'cash',
    status sale_status NOT NULL DEFAULT 'completed',
    invoice_pdf_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- SALE ITEMS (Line Items with Generated Subtotal)
CREATE TABLE IF NOT EXISTS public.sale_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sale_id UUID NOT NULL REFERENCES public.sales(id) ON DELETE CASCADE,
    medicine_id UUID NOT NULL REFERENCES public.medicines(id) ON DELETE RESTRICT,
    batch_id UUID NOT NULL REFERENCES public.medicine_batches(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    discount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    subtotal NUMERIC(12, 2) GENERATED ALWAYS AS ((quantity * unit_price) - discount) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- PURCHASES & ORDERS
CREATE TABLE IF NOT EXISTS public.purchases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    po_number TEXT NOT NULL UNIQUE,
    supplier_id UUID NOT NULL REFERENCES public.suppliers(id) ON DELETE RESTRICT,
    created_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    discount_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    tax_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    status purchase_status NOT NULL DEFAULT 'received',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- PURCHASE ITEMS (Line Items with Generated Subtotal)
CREATE TABLE IF NOT EXISTS public.purchase_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_id UUID NOT NULL REFERENCES public.purchases(id) ON DELETE CASCADE,
    medicine_id UUID NOT NULL REFERENCES public.medicines(id) ON DELETE RESTRICT,
    batch_number TEXT NOT NULL,
    expiry_date DATE NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    subtotal NUMERIC(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- NOTIFICATIONS
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type notification_type NOT NULL DEFAULT 'system',
    is_read BOOLEAN NOT NULL DEFAULT false,
    related_entity_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- ----------------------------------------------------------------------------
-- 4. ATTACH UPDATED_AT TRIGGERS
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_categories_updated_at BEFORE UPDATE ON public.categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_medicines_updated_at BEFORE UPDATE ON public.medicines FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_batches_updated_at BEFORE UPDATE ON public.medicine_batches FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_customers_updated_at BEFORE UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_suppliers_updated_at BEFORE UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_sales_updated_at BEFORE UPDATE ON public.sales FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_purchases_updated_at BEFORE UPDATE ON public.purchases FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();


-- ----------------------------------------------------------------------------
-- 5. STOCK AUTOMATION & USER CREATION TRIGGERS
-- ----------------------------------------------------------------------------

-- Function: Automatically deduct batch stock on sale item insertion
CREATE OR REPLACE FUNCTION process_sale_item_stock_deduction()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.medicine_batches
    SET quantity_in_stock = quantity_in_stock - NEW.quantity
    WHERE id = NEW.batch_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Medicine batch ID % not found', NEW.batch_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sale_item_stock_deduct
AFTER INSERT ON public.sale_items
FOR EACH ROW EXECUTE FUNCTION process_sale_item_stock_deduction();

-- Function: Auto sync auth.users signup to public.profiles
CREATE OR REPLACE FUNCTION public.handle_new_user_signup()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, email, role)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email),
        NEW.email,
        COALESCE((NEW.raw_user_meta_data->>'role')::user_role, 'staff'::user_role)
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER trg_on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_signup();


-- ----------------------------------------------------------------------------
-- 6. PERFORMANCE INDEXES
-- ----------------------------------------------------------------------------

-- Foreign Key Indexes
CREATE INDEX IF NOT EXISTS idx_medicines_category_id ON public.medicines(category_id);
CREATE INDEX IF NOT EXISTS idx_batches_medicine_id ON public.medicine_batches(medicine_id);
CREATE INDEX IF NOT EXISTS idx_sales_customer_id ON public.sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_cashier_id ON public.sales(cashier_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_sale_id ON public.sale_items(sale_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_medicine_id ON public.sale_items(medicine_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_batch_id ON public.sale_items(batch_id);
CREATE INDEX IF NOT EXISTS idx_purchases_supplier_id ON public.purchases(supplier_id);
CREATE INDEX IF NOT EXISTS idx_purchases_created_by ON public.purchases(created_by);
CREATE INDEX IF NOT EXISTS idx_purchase_items_purchase_id ON public.purchase_items(purchase_id);
CREATE INDEX IF NOT EXISTS idx_purchase_items_medicine_id ON public.purchase_items(medicine_id);

-- Query Optimization Indexes
CREATE INDEX IF NOT EXISTS idx_batches_expiry_date ON public.medicine_batches(expiry_date);
CREATE INDEX IF NOT EXISTS idx_batches_stock ON public.medicine_batches(quantity_in_stock);
CREATE INDEX IF NOT EXISTS idx_medicines_name ON public.medicines(name);
CREATE INDEX IF NOT EXISTS idx_medicines_barcode ON public.medicines(barcode);
CREATE INDEX IF NOT EXISTS idx_sales_invoice_number ON public.sales(invoice_number);
CREATE INDEX IF NOT EXISTS idx_purchases_po_number ON public.purchases(po_number);


-- ----------------------------------------------------------------------------
-- 7. DATABASE VIEWS
-- ----------------------------------------------------------------------------

-- View: Total stock per medicine
CREATE OR REPLACE VIEW public.vw_total_medicine_stock AS
SELECT 
    m.id AS medicine_id,
    m.name AS medicine_name,
    m.generic_name,
    m.sku,
    m.barcode,
    c.name AS category_name,
    m.selling_price,
    m.reorder_level,
    COALESCE(SUM(b.quantity_in_stock), 0)::INT AS total_stock_quantity,
    COUNT(b.id)::INT AS total_batches,
    CASE 
        WHEN COALESCE(SUM(b.quantity_in_stock), 0) <= 0 THEN 'out_of_stock'
        WHEN COALESCE(SUM(b.quantity_in_stock), 0) <= m.reorder_level THEN 'low_stock'
        ELSE 'in_stock'
    END AS stock_status
FROM public.medicines m
LEFT JOIN public.categories c ON m.category_id = c.id
LEFT JOIN public.medicine_batches b ON m.id = b.medicine_id
GROUP BY m.id, c.name;

-- View: Expiring and expired batches
CREATE OR REPLACE VIEW public.vw_expiring_batches AS
SELECT 
    b.id AS batch_id,
    b.medicine_id,
    m.name AS medicine_name,
    m.sku,
    b.batch_number,
    b.expiry_date,
    b.quantity_in_stock,
    b.selling_price,
    (b.expiry_date - CURRENT_DATE) AS days_until_expiry,
    CASE 
        WHEN b.expiry_date < CURRENT_DATE THEN 'expired'
        WHEN b.expiry_date <= (CURRENT_DATE + INTERVAL '90 days') THEN 'expiring_soon'
        ELSE 'good'
    END AS status
FROM public.medicine_batches b
JOIN public.medicines m ON b.medicine_id = m.id
WHERE b.quantity_in_stock > 0
ORDER BY b.expiry_date ASC;


-- ----------------------------------------------------------------------------
-- 8. ROW LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------

-- Role Helper Function
CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS user_role AS $$
DECLARE
    u_role user_role;
BEGIN
    SELECT role INTO u_role FROM public.profiles WHERE id = auth.uid();
    RETURN COALESCE(u_role, 'staff'::user_role);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicine_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sale_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- POLICIES: PROFILES
CREATE POLICY "Admins full profiles control" ON public.profiles FOR ALL USING (public.get_user_role() = 'admin');
CREATE POLICY "Users read own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Staff read all profiles summary" ON public.profiles FOR SELECT USING (auth.role() = 'authenticated');

-- POLICIES: CATEGORIES
CREATE POLICY "Everyone authenticated read categories" ON public.categories FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin and Pharmacist write categories" ON public.categories FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

-- POLICIES: MEDICINES & BATCHES
CREATE POLICY "Everyone authenticated read medicines" ON public.medicines FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin and Pharmacist edit medicines" ON public.medicines FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

CREATE POLICY "Everyone authenticated read batches" ON public.medicine_batches FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin and Pharmacist edit batches" ON public.medicine_batches FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

-- POLICIES: CUSTOMERS
CREATE POLICY "Everyone authenticated read customers" ON public.customers FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin, Pharmacist, Cashier edit customers" ON public.customers FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist', 'cashier'));

-- POLICIES: SUPPLIERS
CREATE POLICY "Admin and Pharmacist view suppliers" ON public.suppliers FOR SELECT USING (public.get_user_role() IN ('admin', 'pharmacist'));
CREATE POLICY "Admin and Pharmacist edit suppliers" ON public.suppliers FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

-- POLICIES: SALES & SALE ITEMS
CREATE POLICY "Everyone authenticated view sales" ON public.sales FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin, Pharmacist, Cashier create sales" ON public.sales FOR INSERT WITH CHECK (public.get_user_role() IN ('admin', 'pharmacist', 'cashier'));
CREATE POLICY "Admin edit sales" ON public.sales FOR UPDATE USING (public.get_user_role() = 'admin');
CREATE POLICY "Admin delete sales" ON public.sales FOR DELETE USING (public.get_user_role() = 'admin');

CREATE POLICY "Everyone authenticated view sale items" ON public.sale_items FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin, Pharmacist, Cashier create sale items" ON public.sale_items FOR INSERT WITH CHECK (public.get_user_role() IN ('admin', 'pharmacist', 'cashier'));

-- POLICIES: PURCHASES & PURCHASE ITEMS
CREATE POLICY "Admin and Pharmacist view purchases" ON public.purchases FOR SELECT USING (public.get_user_role() IN ('admin', 'pharmacist'));
CREATE POLICY "Admin and Pharmacist create purchases" ON public.purchases FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

CREATE POLICY "Admin and Pharmacist view purchase items" ON public.purchase_items FOR SELECT USING (public.get_user_role() IN ('admin', 'pharmacist'));
CREATE POLICY "Admin and Pharmacist edit purchase items" ON public.purchase_items FOR ALL USING (public.get_user_role() IN ('admin', 'pharmacist'));

-- POLICIES: NOTIFICATIONS
CREATE POLICY "Authenticated users view notifications" ON public.notifications FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Admin manage notifications" ON public.notifications FOR ALL USING (public.get_user_role() = 'admin');


-- ----------------------------------------------------------------------------
-- 9. SUPABASE STORAGE BUCKETS & STORAGE POLICIES
-- ----------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('medicine_images', 'medicine_images', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('invoices', 'invoices', false) ON CONFLICT (id) DO NOTHING;

-- Storage Policies: Avatars
CREATE POLICY "Public read avatars" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
CREATE POLICY "Users upload own avatar" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.role() = 'authenticated');
CREATE POLICY "Users update own avatar" ON storage.objects FOR UPDATE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- Storage Policies: Medicine Images
CREATE POLICY "Public read medicine images" ON storage.objects FOR SELECT USING (bucket_id = 'medicine_images');
CREATE POLICY "Admin/Pharmacist upload medicine images" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'medicine_images' AND public.get_user_role() IN ('admin', 'pharmacist'));

-- Storage Policies: Invoices
CREATE POLICY "Authenticated read invoices" ON storage.objects FOR SELECT USING (bucket_id = 'invoices' AND auth.role() = 'authenticated');
CREATE POLICY "Cashier/Admin upload invoices" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'invoices' AND public.get_user_role() IN ('admin', 'pharmacist', 'cashier'));
