const express = require('express');
const router = express.Router();

const db = require('../config/database');

// 1. Menampilkan semua tugas
router.get('/', (req, res) => {
    const sql = 'SELECT * FROM tugas ORDER BY id DESC';

    db.query(sql, (err, result) => {
        if (err) {
            return res.status(500).json({
                message: 'Gagal mengambil data'
            });
        }

        res.json(result);
    });
});

// 2. Menambahkan tugas
router.post('/', (req, res) => {
    const { judul, deskripsi } = req.body;

    if (!judul || !judul.trim()) {
        return res.status(400).json({
            message: 'Judul tugas wajib diisi'
        });
    }

    const sql = `
        INSERT INTO tugas (judul, deskripsi)
        VALUES (?, ?)
    `;

    db.query(
        sql,
        [judul.trim(), deskripsi || ''],
        (err, result) => {
            if (err) {
                return res.status(500).json({
                    message: 'Gagal menambahkan tugas'
                });
            }

            res.status(201).json({
                message: 'Tugas berhasil ditambahkan',
                id: result.insertId
            });
        }
    );
});

// 3. Mengubah tugas
router.put('/:id', (req, res) => {
    const { judul, deskripsi, status } = req.body;
    const { id } = req.params;

    if (!judul || !judul.trim()) {
        return res.status(400).json({
            message: 'Judul tugas wajib diisi'
        });
    }

    const sql = `
        UPDATE tugas
        SET judul = ?, deskripsi = ?, status = ?
        WHERE id = ?
    `;

    db.query(
        sql,
        [judul.trim(), deskripsi || '', status, id],
        (err, result) => {
            if (err) {
                return res.status(500).json({
                    message: 'Gagal mengubah tugas'
                });
            }

            if (result.affectedRows === 0) {
                return res.status(404).json({
                    message: 'Tugas tidak ditemukan'
                });
            }

            res.json({
                message: 'Tugas berhasil diubah'
            });
        }
    );
});

// 4. Menghapus tugas
router.delete('/:id', (req, res) => {
    const { id } = req.params;

    const sql = 'DELETE FROM tugas WHERE id = ?';

    db.query(sql, [id], (err, result) => {
        if (err) {
            return res.status(500).json({
                message: 'Gagal menghapus tugas'
            });
        }

        if (result.affectedRows === 0) {
            return res.status(404).json({
                message: 'Tugas tidak ditemukan'
            });
        }

        res.json({
            message: 'Tugas berhasil dihapus'
        });
    });
});

module.exports = router;
