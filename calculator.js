class Calculator {
    constructor() {
        this.currentValue = '0';
        this.previousValue = '';
        this.operation = null;
        this.waitingForOperand = false;
        this.memory = 0;
        this.history = [];
        this.expression = '';

        this.displayElement = document.getElementById('display');
        this.expressionElement = document.getElementById('expression');
        this.memoryIndicator = document.getElementById('memoryIndicator');
        this.historyList = document.getElementById('historyList');

        this.loadHistory();
        this.updateDisplay();
        this.setupKeyboardSupport();
        this.setupDisplayEditing();
    }

    // Display Methods
    updateDisplay() {
        this.displayElement.value = this.currentValue;
        this.expressionElement.textContent = this.expression;
        this.memoryIndicator.textContent = this.memory !== 0 ? 'M' : '';
    }

    // Setup display editing
    setupDisplayEditing() {
        this.displayElement.addEventListener('input', (e) => {
            let value = e.target.value;

            // Filter to only allow numbers, decimal point, and minus sign
            value = value.replace(/[^0-9.-]/g, '');

            // Only allow one decimal point
            const parts = value.split('.');
            if (parts.length > 2) {
                value = parts[0] + '.' + parts.slice(1).join('');
            }

            // Only allow minus at the beginning
            if (value.indexOf('-') > 0) {
                value = value.replace(/-/g, '');
                if (value.startsWith('-')) {
                    value = '-' + value;
                }
            }

            // Update both display and current value
            this.displayElement.value = value;
            this.currentValue = value || '0';
        });

        this.displayElement.addEventListener('focus', () => {
            if (this.waitingForOperand) {
                this.displayElement.select();
            }
        });

        this.displayElement.addEventListener('keydown', (e) => {
            if (e.key === 'Enter') {
                e.preventDefault();
                this.calculate();
                this.displayElement.blur();
            }
        });
    }

    // Input Methods
    inputNumber(num) {
        if (this.waitingForOperand) {
            this.currentValue = String(num);
            this.waitingForOperand = false;
        } else {
            if (this.currentValue === '0' && num !== '.') {
                this.currentValue = String(num);
            } else {
                if (num === '.' && this.currentValue.includes('.')) {
                    return;
                }
                this.currentValue += String(num);
            }
        }
        this.updateDisplay();
    }

    inputOperator(nextOperator) {
        const inputValue = parseFloat(this.currentValue);

        if (this.operation && this.waitingForOperand) {
            this.operation = nextOperator;
            this.expression = this.expression.slice(0, -2) + ' ' + nextOperator;
            this.updateDisplay();
            return;
        }

        if (this.previousValue === '') {
            this.previousValue = inputValue;
        } else if (this.operation) {
            const result = this.performCalculation();
            this.currentValue = String(result);
            this.previousValue = result;
        }

        this.waitingForOperand = true;
        this.operation = nextOperator;

        if (nextOperator !== '(' && nextOperator !== ')') {
            this.expression = this.currentValue + ' ' + nextOperator;
        } else {
            this.expression += nextOperator;
        }

        this.updateDisplay();
    }

    performCalculation() {
        const prev = parseFloat(this.previousValue);
        const current = parseFloat(this.currentValue);

        if (isNaN(prev) || isNaN(current)) {
            return current;
        }

        let result = 0;

        switch (this.operation) {
            case '+':
                result = prev + current;
                break;
            case '-':
                result = prev - current;
                break;
            case '*':
                result = prev * current;
                break;
            case '/':
                if (current === 0) {
                    this.showError('División por cero');
                    return 0;
                }
                result = prev / current;
                break;
            default:
                return current;
        }

        return this.roundResult(result);
    }

    calculate() {
        if (!this.operation) {
            return;
        }

        const fullExpression = this.expression + ' ' + this.currentValue;
        const result = this.performCalculation();

        this.addToHistory(fullExpression, result);

        this.currentValue = String(result);
        this.expression = '';
        this.operation = null;
        this.previousValue = '';
        this.waitingForOperand = true;

        this.updateDisplay();
    }

    // Scientific Operations
    scientificOperation(operation) {
        const current = parseFloat(this.currentValue);
        let result = 0;
        let operationText = '';

        try {
            switch (operation) {
                case 'sin':
                    result = Math.sin(this.degreesToRadians(current));
                    operationText = `sin(${current})`;
                    break;
                case 'cos':
                    result = Math.cos(this.degreesToRadians(current));
                    operationText = `cos(${current})`;
                    break;
                case 'tan':
                    result = Math.tan(this.degreesToRadians(current));
                    operationText = `tan(${current})`;
                    break;
                case 'log':
                    if (current <= 0) {
                        this.showError('Logaritmo de número negativo o cero');
                        return;
                    }
                    result = Math.log10(current);
                    operationText = `log(${current})`;
                    break;
                case 'ln':
                    if (current <= 0) {
                        this.showError('Logaritmo natural de número negativo o cero');
                        return;
                    }
                    result = Math.log(current);
                    operationText = `ln(${current})`;
                    break;
                case 'sqrt':
                    if (current < 0) {
                        this.showError('Raíz cuadrada de número negativo');
                        return;
                    }
                    result = Math.sqrt(current);
                    operationText = `√(${current})`;
                    break;
                case 'square':
                    result = current * current;
                    operationText = `${current}²`;
                    break;
                case 'power':
                    this.previousValue = current;
                    this.operation = '^';
                    this.expression = `${current} ^`;
                    this.waitingForOperand = true;
                    this.updateDisplay();
                    return;
                case 'factorial':
                    if (current < 0 || !Number.isInteger(current)) {
                        this.showError('Factorial requiere un entero positivo');
                        return;
                    }
                    result = this.factorial(current);
                    operationText = `${current}!`;
                    break;
                case 'reciprocal':
                    if (current === 0) {
                        this.showError('División por cero');
                        return;
                    }
                    result = 1 / current;
                    operationText = `1/${current}`;
                    break;
            }

            if (operation === '^') {
                result = Math.pow(parseFloat(this.previousValue), current);
                operationText = `${this.previousValue} ^ ${current}`;
                this.operation = null;
                this.previousValue = '';
            }

            this.addToHistory(operationText, result);
            this.currentValue = String(this.roundResult(result));
            this.expression = '';
            this.waitingForOperand = true;
            this.updateDisplay();
        } catch (error) {
            this.showError('Error en la operación');
        }
    }

    // Helper Methods for Scientific Operations
    degreesToRadians(degrees) {
        return degrees * (Math.PI / 180);
    }

    factorial(n) {
        if (n === 0 || n === 1) return 1;
        let result = 1;
        for (let i = 2; i <= n; i++) {
            result *= i;
        }
        return result;
    }

    roundResult(value) {
        return Math.round(value * 100000000) / 100000000;
    }

    // Memory Functions
    memoryClear() {
        this.memory = 0;
        this.updateDisplay();
    }

    memoryRecall() {
        this.currentValue = String(this.memory);
        this.waitingForOperand = true;
        this.updateDisplay();
    }

    memoryAdd() {
        this.memory += parseFloat(this.currentValue);
        this.updateDisplay();
    }

    memorySubtract() {
        this.memory -= parseFloat(this.currentValue);
        this.updateDisplay();
    }

    // Utility Functions
    clear() {
        this.currentValue = '0';
        this.previousValue = '';
        this.operation = null;
        this.waitingForOperand = false;
        this.expression = '';
        this.updateDisplay();
    }

    backspace() {
        if (this.currentValue.length > 1) {
            this.currentValue = this.currentValue.slice(0, -1);
        } else {
            this.currentValue = '0';
        }
        this.updateDisplay();
    }

    toggleSign() {
        this.currentValue = String(parseFloat(this.currentValue) * -1);
        this.updateDisplay();
    }

    showError(message) {
        this.currentValue = 'Error';
        this.expression = message;
        this.updateDisplay();
        setTimeout(() => {
            this.clear();
        }, 2000);
    }

    // History Functions
    addToHistory(expression, result) {
        const historyItem = {
            expression: expression,
            result: result,
            timestamp: new Date().toLocaleString('es-ES')
        };

        this.history.unshift(historyItem);

        // Keep only last 50 operations
        if (this.history.length > 50) {
            this.history = this.history.slice(0, 50);
        }

        this.saveHistory();
        this.renderHistory();
    }

    renderHistory() {
        if (this.history.length === 0) {
            this.historyList.innerHTML = '<p class="no-history">Aún no has lanzado ningún hechizo matemático...</p>';
            return;
        }

        this.historyList.innerHTML = this.history.map((item, index) => `
            <div class="history-item" onclick="calculator.useHistoryItem(${index})">
                <div class="history-expression">${this.escapeHtml(item.expression)}</div>
                <div class="history-result">= ${this.escapeHtml(String(item.result))}</div>
            </div>
        `).join('');
    }

    useHistoryItem(index) {
        const item = this.history[index];
        this.currentValue = String(item.result);
        this.expression = '';
        this.waitingForOperand = true;
        this.updateDisplay();
    }

    clearHistory() {
        if (confirm('¿Estás seguro de que deseas limpiar todo el historial?')) {
            this.history = [];
            this.saveHistory();
            this.renderHistory();
        }
    }

    saveHistory() {
        try {
            localStorage.setItem('calculatorHistory', JSON.stringify(this.history));
        } catch (e) {
            console.error('Error saving history:', e);
        }
    }

    loadHistory() {
        try {
            const saved = localStorage.getItem('calculatorHistory');
            if (saved) {
                this.history = JSON.parse(saved);
                this.renderHistory();
            }
        } catch (e) {
            console.error('Error loading history:', e);
            this.history = [];
        }
    }

    escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }

    // Keyboard Support
    setupKeyboardSupport() {
        document.addEventListener('keydown', (event) => {
            const key = event.key;

            // Numbers
            if (key >= '0' && key <= '9') {
                this.inputNumber(key);
            }
            // Decimal point
            else if (key === '.') {
                this.inputNumber('.');
            }
            // Operators
            else if (key === '+' || key === '-' || key === '*' || key === '/') {
                this.inputOperator(key);
            }
            // Enter or Equals
            else if (key === 'Enter' || key === '=') {
                event.preventDefault();
                this.calculate();
            }
            // Escape or Clear
            else if (key === 'Escape' || key === 'c' || key === 'C') {
                this.clear();
            }
            // Backspace
            else if (key === 'Backspace') {
                event.preventDefault();
                this.backspace();
            }
            // Parentheses
            else if (key === '(' || key === ')') {
                this.inputOperator(key);
            }
        });
    }
}

// Initialize calculator when DOM is loaded
const calculator = new Calculator();
