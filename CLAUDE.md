# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Scientific web calculator (CALCULADORA) built with vanilla HTML, CSS, and JavaScript. Features a modern, responsive UI with comprehensive mathematical operations, memory functions, and persistent operation history.

## Project Context

- **Location**: Part of MASTER/EJERCICIOS coursework
- **Type**: Web application (HTML/CSS/JavaScript)
- **VCS**: Not currently a git repository
- **IDE**: VS Code workspace configured

## How to Run

Simply open `index.html` in any modern web browser. No build process or dependencies required.

For development with live reload, you can use:
- VS Code Live Server extension
- Python: `python -m http.server 8000`
- Node.js: `npx http-server`

## Architecture

### Files Structure

- `index.html` - Calculator UI layout with display, buttons, and history panel
- `styles.css` - Modern responsive styling with dark theme
- `calculator.js` - All calculator logic encapsulated in a Calculator class

### Calculator Class (`calculator.js`)

The calculator is implemented as a single class with the following key components:

**State Management:**
- `currentValue` - Currently displayed value
- `previousValue` - Previous operand for binary operations
- `operation` - Current operation being performed
- `memory` - Memory storage value
- `history` - Array of past operations (stored in localStorage)

**Core Methods:**
- `inputNumber()` - Handles number and decimal point input
- `inputOperator()` - Handles operator selection (+, -, *, /)
- `calculate()` - Executes the current operation
- `performCalculation()` - Internal calculation logic

**Scientific Operations:**
- Trigonometric: sin, cos, tan (degrees to radians conversion)
- Logarithmic: log (base 10), ln (natural log)
- Power: square, power (x^y), sqrt
- Other: factorial, reciprocal (1/x)

**Memory Functions:**
- MC (Memory Clear), MR (Memory Recall)
- M+ (Memory Add), M- (Memory Subtract)

**History System:**
- Persists operations to localStorage
- Displays last 50 operations
- Click history items to reuse results

**User Input:**
- Mouse/touch: Click buttons
- Keyboard support: Numbers, operators, Enter/=, Escape/C, Backspace

## Making Changes

### Adding New Operations

To add a new scientific operation:

1. Add a button in `index.html` with onclick handler
2. Implement the operation in the `scientificOperation()` method in `calculator.js`
3. Handle edge cases (division by zero, domain errors, etc.)

### Modifying Styles

All styles are in `styles.css`. Key CSS variables to customize:
- Color scheme defined in button classes (`.btn-*`)
- Layout uses CSS Grid for button arrangement
- Responsive breakpoint at 768px

### Extending History

History is stored in localStorage with key `calculatorHistory`. To modify:
- Adjust history limit in `addToHistory()` (currently 50)
- Modify history item rendering in `renderHistory()`

## Known Behaviors

- Trigonometric functions operate in degrees (converted internally to radians)
- Results are rounded to 8 decimal places to avoid floating-point errors
- Error messages auto-clear after 2 seconds
- History persists across browser sessions via localStorage
