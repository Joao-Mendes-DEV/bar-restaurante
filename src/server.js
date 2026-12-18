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

app.listen(PORTA, () => {
    console.log(`Servidor rodando em http://localhost:${PORTA}`);
});