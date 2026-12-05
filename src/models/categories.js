import pool from './db.js';

export async function getAllCategories() {
    const query = `
        SELECT category_id, name
        FROM public.category
        ORDER BY category_id;
    `;
    const result = await pool.query(query);
    return result.rows;
}