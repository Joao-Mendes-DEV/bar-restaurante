const express = require('express');
const pool = require('./db');

const app = express();
const PORTA = 3000;

app.get('/', (req, res) => {
    res.send('Bar funcionando!');
});

app.get('/produtos', async (req, res) => {
    const resultado = await pool.query('SELECT * FROM produto ORDER BY nome');
    res.json(resultado.rows);
});

app.get('/produtos/:id', async (req, res) => {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
        return res.status(400).json({ erro: 'Id inválido' });
    }

    const resultado = await pool.query(
        'SELECT * FROM produto WHERE id = $1',
        [id]
    );

    if (resultado.rows.length === 0) {
        return res.status(404).json({ erro: 'Produto não encontrado' });
    }

    res.json(resultado.rows[0]);
});

app.listen(PORTA, () => {
    console.log(`Servidor rodando em http://localhost:${PORTA}`);
});

