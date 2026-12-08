-- ========================================
-- Organization Table
-- ========================================
CREATE TABLE organization (
    organization_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    logo_filename VARCHAR(255) NOT NULL
);

-- ========================================
-- Insert sample data: Organizations
-- ========================================
INSERT INTO organization (name, description, contact_email, logo_filename)
VALUES
('BrightFuture Builders', 'A nonprofit focused on improving community infrastructure through sustainable construction projects.', 'info@brightfuturebuilders.org', 'brightfuture-logo.png'),
('GreenHarvest Growers', 'An urban farming collective promoting food sustainability and education in local neighborhoods.', 'contact@greenharvest.org', 'greenharvest-logo.png'),
('UnityServe Volunteers', 'A volunteer coordination group supporting local charities and service initiatives.', 'hello@unityserve.org', 'unityserve-logo.png');

-- ========================================
-- Verify data
-- ========================================
SELECT * FROM organization;

CREATE TABLE IF NOT EXISTS public.project (
    project_id SERIAL PRIMARY KEY,
    organization_id INTEGER NOT NULL REFERENCES public.organization(organization_id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    location VARCHAR(150) NOT NULL,
    project_date DATE NOT NULL
);

-- ========================================
-- Insert sample data: Projects
-- ========================================
INSERT INTO public.project (organization_id, title, description, location, project_date)
VALUES
(1, 'Neighborhood Roof Repair', 'Repair leaking roofs and weatherproof homes for low-income families.', 'Eastside Community', '2026-04-10'),
(1, 'Community Playground Build', 'Assemble safe swings, slides, and shading structures in the local park.', 'Oak Park', '2026-04-22'),
(1, 'Senior Home Ramp Installation', 'Build wooden access ramps for elderly residents with mobility needs.', 'Maple District', '2026-05-05'),
(1, 'School Library Shelving', 'Construct custom bookshelves and reading benches for an elementary school.', 'Lincoln Elementary', '2026-05-18'),
(1, 'Winter Weatherization Blitz', 'Seal drafty windows and insulate walls before colder months arrive.', 'Northgate', '2026-06-02'),
(2, 'Urban Community Garden Planting', 'Plant seasonal vegetables, herbs, and pollinators in raised beds.', 'Sunburst Lot', '2026-04-12'),
(2, 'Compost Bin Workshop & Build', 'Build three-bin composting systems to turn food waste into rich soil.', 'Green Valley Hub', '2026-04-26'),
(2, 'Fruit Tree Orchard Care', 'Prune fruit trees, apply organic mulch, and set up drip irrigation.', 'Riverbend Orchard', '2026-05-09'),
(2, 'Farmers Market Produce Rescue', 'Collect surplus fresh produce at market close and distribute to pantries.', 'Central Square', '2026-05-23'),
(2, 'Pollinator Strip Seeding', 'Sow native wildflowers along park trails to support local bees.', 'Meadow Trail', '2026-06-07'),
(3, 'Weekend Food Pantry Packing', 'Sort canned goods, grains, and family boxes for weekly distribution.', 'Hope Center', '2026-04-14'),
(3, 'Riverbank Cleanup Day', 'Remove plastic waste and debris along the river walking path.', 'Clearwater Creek', '2026-04-28'),
(3, 'After-School Youth Tutoring', 'Help students with reading comprehension, math homework, and study habits.', 'Community Youth Center', '2026-05-11'),
(3, 'Blanket & Hygiene Kit Drive', 'Assemble care kits with hygiene items and warm blankets for shelters.', 'Downtown Hall', '2026-05-25'),
(3, 'Neighborhood Block Clean & Paint', 'Clean sidewalks and refresh community bulletin boards and benches.', 'Southview', '2026-06-09');

-- ========================================
-- Verify projects
-- ========================================
SELECT * FROM public.project;

CREATE TABLE IF NOT EXISTS public.category (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS public.project_category (
    project_id INTEGER NOT NULL REFERENCES public.project(project_id) ON DELETE CASCADE,
    category_id INTEGER NOT NULL REFERENCES public.category(category_id) ON DELETE CASCADE,
    PRIMARY KEY (project_id, category_id)
);

-- ========================================
-- Insert sample data: Categories
-- ========================================
INSERT INTO public.category (name)
VALUES
    ('Infrastructure & Housing'),
    ('Environment & Sustainability'),
    ('Food & Basic Needs'),
    ('Education & Youth')
ON CONFLICT (name) DO NOTHING;

-- ========================================
-- Insert sample data: Project Categories
-- ========================================
INSERT INTO public.project_category (project_id, category_id)
SELECT rel.project_id, c.category_id
FROM (
    VALUES
        (1, 'Infrastructure & Housing'),
        (2, 'Infrastructure & Housing'),
        (2, 'Education & Youth'),
        (3, 'Infrastructure & Housing'),
        (4, 'Education & Youth'),
        (4, 'Infrastructure & Housing'),
        (5, 'Infrastructure & Housing'),
        (5, 'Environment & Sustainability'),
        (6, 'Environment & Sustainability'),
        (6, 'Food & Basic Needs'),
        (7, 'Environment & Sustainability'),
        (8, 'Environment & Sustainability'),
        (8, 'Food & Basic Needs'),
        (9, 'Food & Basic Needs'),
        (9, 'Environment & Sustainability'),
        (10, 'Environment & Sustainability'),
        (11, 'Food & Basic Needs'),
        (12, 'Environment & Sustainability'),
        (13, 'Education & Youth'),
        (14, 'Food & Basic Needs'),
        (15, 'Infrastructure & Housing'),
        (15, 'Environment & Sustainability')
) AS rel(project_id, category_name)
JOIN public.category c ON c.name = rel.category_name
ON CONFLICT (project_id, category_id) DO NOTHING;

-- ========================================
-- Verify categories and associations
-- ========================================
SELECT * FROM public.category ORDER BY category_id;
SELECT * FROM public.project_category ORDER BY project_id, category_id;

-- ========================================
-- Roles Table
-- ========================================
CREATE TABLE IF NOT EXISTS public.roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    role_description TEXT
);

-- ========================================
-- Insert initial roles
-- ========================================
INSERT INTO public.roles (role_name, role_description)
VALUES
    ('user', 'Standard user with basic access'),
    ('admin', 'Administrator with full system access')
ON CONFLICT (role_name) DO NOTHING;

-- ========================================
-- Users Table
-- ========================================
CREATE TABLE IF NOT EXISTS public.users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER REFERENCES public.roles(role_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================================
-- Verify roles and users tables
-- ========================================
SELECT * FROM public.roles ORDER BY role_id;
SELECT * FROM public.users ORDER BY user_id;

-- ========================================
-- Project Volunteers Table (Many-to-Many)
-- ========================================
CREATE TABLE IF NOT EXISTS public.project_volunteer (
    user_id INTEGER NOT NULL REFERENCES public.users(user_id) ON DELETE CASCADE,
    project_id INTEGER NOT NULL REFERENCES public.project(project_id) ON DELETE CASCADE,
    volunteered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, project_id)
);

-- ========================================
-- Verify project volunteers table
-- ========================================
SELECT * FROM public.project_volunteer ORDER BY user_id, project_id;