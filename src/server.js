const express = require('express');
const pool = require('./db');

const app = express();
app.use(express.json());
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

app.post('/produtos', async (req, res) => {
    const { nome, preco, categoria, setor } = req.body || {};

    if (!nome || preco === undefined || !categoria || !setor) {
        return res.status(400).json({ erro: 'Informe nome, preco, categoria e setor' });
    }

    try {
        const resultado = await pool.query(
            'INSERT INTO produto (nome, preco, categoria, setor) VALUES ($1, $2, $3, $4) RETURNING *',
            [nome, preco, categoria, setor]
        );
        res.status(201).json(resultado.rows[0]);
    } catch (erro) {
        if (erro.code === '23514' || erro.code === '22P02') {
            return res.status(400).json({ erro: 'Dados inválidos: confira o preço e o setor' });
        }
        console.error(erro);
        res.status(500).json({ erro: 'Erro no servidor' });
    }
});

app.listen(PORTA, () => {
    console.log(`Servidor rodando em http://localhost:${PORTA}`);
});

