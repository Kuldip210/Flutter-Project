const { Client } = require('pg');

const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || '1234',
    database: process.env.DB_NAME || 'agri_app',
});

async function migrate() {
    await client.connect();
    console.log('Connected to PostgreSQL agri_app database.');

    // 1. Ensure users table is correct
    await client.query(`
        CREATE TABLE IF NOT EXISTS users (
            id SERIAL PRIMARY KEY,
            username VARCHAR(30) UNIQUE NOT NULL,
            password VARCHAR(255) NOT NULL,
            role VARCHAR(20) NOT NULL CHECK (role IN ('farmer', 'customer')),
            name VARCHAR(100) NOT NULL,
            address VARCHAR(200) NOT NULL,
            phone_no VARCHAR(15) NOT NULL,
            gender VARCHAR(10) NOT NULL CHECK (gender IN ('male', 'female', 'other')),
            dob DATE NOT NULL,
            farm_name VARCHAR(100),
            farmer_registration_no VARCHAR(100),
            alt_contact_no VARCHAR(15),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    `);
    console.log('✓ users table verified.');

    // 2. Setup crop_library table
    await client.query(`
        CREATE TABLE IF NOT EXISTS crop_library (
            id SERIAL PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            ideal_season VARCHAR(50),
            duration_days INT,
            ideal_sowing_period VARCHAR(100),
            description TEXT
        );
    `);
    // Ensure column ideal_sowing_period exists
    await client.query(`
        ALTER TABLE crop_library 
        ADD COLUMN IF NOT EXISTS ideal_sowing_period VARCHAR(100);
    `);
    await client.query(`
        ALTER TABLE crop_library 
        ADD COLUMN IF NOT EXISTS duration_days INT;
    `);
    console.log('✓ crop_library table schema verified.');

    // Populate crop_library if empty
    const cropCountRes = await client.query('SELECT COUNT(*) FROM crop_library');
    if (parseInt(cropCountRes.rows[0].count) === 0) {
        console.log('Seeding crop_library with common agricultural crops...');
        const crops = [
            ['Tomato', 'Kharif / Rabi', 90, 'June - July / Oct - Nov', 'Warm-season crop requiring fertile, well-draining loamy soil.'],
            ['Potato', 'Rabi', 110, 'October - November', 'Cool-season crop yielding high carbohydrate tubers.'],
            ['Wheat', 'Rabi', 120, 'November - December', 'Major cereal grain grown in temperate and subtropical climates.'],
            ['Rice', 'Kharif', 130, 'June - July', 'Staple cereal crop cultivated in floodplains and irrigated fields.'],
            ['Maize (Corn)', 'Kharif / Spring', 100, 'June - July / Feb - March', 'Versatile cereal grain used for food, fodder, and industrial feed.'],
            ['Pepper (Bell)', 'Kharif / Summer', 85, 'June - July / Jan - Feb', 'High-value vegetable crop thriving in sunny, warm conditions.'],
            ['Cabbage', 'Winter / Rabi', 75, 'September - October', 'Leafy cool-season vegetable rich in fiber and vitamins.'],
            ['Cotton', 'Kharif', 160, 'May - June', 'Major fiber cash crop requiring black soil and dry harvest period.'],
            ['Mustard', 'Rabi', 95, 'October - November', 'Important oilseed crop thriving in light to heavy loamy soils.'],
            ['Sugarcane', 'Perennial', 360, 'January - March', 'Long-duration cash crop requiring heavy watering and abundant sunlight.']
        ];

        for (const [name, ideal_season, duration_days, ideal_sowing_period, description] of crops) {
            await client.query(
                `INSERT INTO crop_library (name, ideal_season, duration_days, ideal_sowing_period, description) 
                 VALUES ($1, $2, $3, $4, $5)`,
                [name, ideal_season, duration_days, ideal_sowing_period, description]
            );
        }
        console.log('✓ Seeded 10 crops into crop_library.');
    } else {
        console.log(`crop_library already has ${cropCountRes.rows[0].count} crops.`);
    }

    // 3. Drop and recreate or update crop_planning & crop_tasks to match the controllers exactly
    // Since both tables had 0 rows, let's create the correct schemas
    await client.query(`DROP TABLE IF EXISTS crop_tasks CASCADE;`);
    await client.query(`DROP TABLE IF EXISTS crop_planning CASCADE;`);

    await client.query(`
        CREATE TABLE crop_planning (
            id SERIAL PRIMARY KEY,
            user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            crop_id INT NOT NULL REFERENCES crop_library(id) ON DELETE CASCADE,
            start_date DATE NOT NULL,
            expected_harvest_date DATE NOT NULL,
            notes TEXT,
            irrigation_reminder BOOLEAN DEFAULT FALSE,
            fertilizer_reminder BOOLEAN DEFAULT FALSE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    `);
    console.log('✓ crop_planning table created with exact controller schema.');

    await client.query(`
        CREATE TABLE crop_tasks (
            id SERIAL PRIMARY KEY,
            planning_id INT NOT NULL REFERENCES crop_planning(id) ON DELETE CASCADE,
            task_type VARCHAR(100) NOT NULL,
            task_date DATE NOT NULL,
            status VARCHAR(50) DEFAULT 'pending',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    `);
    console.log('✓ crop_tasks table created with exact controller schema.');

    await client.end();
    console.log('Database migration successfully completed!');
}

migrate().catch(err => {
    console.error('Migration failed:', err);
    process.exit(1);
});
