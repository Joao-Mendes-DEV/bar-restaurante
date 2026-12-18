const express = require('express');

const app = express();
const PORTA = 3000;

app.get('/', (req, res) => {
    res.send('Bar funcionando!');
});

app.listen(PORTA, () => {
    console.log(`Servidor rodando em http://localhost:${PORTA}`);
});