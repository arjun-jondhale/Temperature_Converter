<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Retrieve input states and outputs passed from the servlet
    String tempInput = (String) request.getAttribute("temperatureInput");
    if (tempInput == null) tempInput = "";
    
    String fromUnit = (String) request.getAttribute("fromUnit");
    if (fromUnit == null) fromUnit = "Celsius"; // Default to Celsius
    
    String toUnit = (String) request.getAttribute("toUnit");
    if (toUnit == null) toUnit = "Fahrenheit"; // Default to Fahrenheit
    
    String result = (String) request.getAttribute("result");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ThermaConvert - Premium Temperature Converter</title>
    
    <!-- Google Fonts for Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Outfit:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- Link to the custom stylesheet -->
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="bg-decoration">
        <div class="glow-orb orb-1"></div>
        <div class="glow-orb orb-2"></div>
    </div>

    <div class="converter-container">
        <!-- Main Card -->
        <main class="converter-card" id="converterCard">
            <header class="card-header">
                <div class="logo-container">
                    <span class="logo-icon">🌡️</span>
                    <h1>ThermaConvert</h1>
                </div>
                <p class="subtitle">Quick & accurate temperature scale conversion</p>
            </header>

            <form action="convert" method="post" class="converter-form" id="converterForm">
                <!-- Temperature Input -->
                <div class="form-group">
                    <label for="temperature">Temperature Value</label>
                    <div class="input-wrapper">
                        <input type="number" step="any" name="temperature" id="temperature" 
                               value="<%= tempInput %>" placeholder="e.g. 25.0" required 
                               class="form-input">
                        <span class="input-focus-line"></span>
                    </div>
                </div>

                <!-- Unit Selection Row -->
                <div class="unit-selector-row">
                    <!-- From Unit -->
                    <div class="form-group unit-group">
                        <label for="fromUnit">From</label>
                        <select name="fromUnit" id="fromUnit" class="form-select">
                            <option value="Celsius" <%= "Celsius".equals(fromUnit) ? "selected" : "" %>>Celsius (°C)</option>
                            <option value="Fahrenheit" <%= "Fahrenheit".equals(fromUnit) ? "selected" : "" %>>Fahrenheit (°F)</option>
                            <option value="Kelvin" <%= "Kelvin".equals(fromUnit) ? "selected" : "" %>>Kelvin (K)</option>
                        </select>
                    </div>

                    <!-- Swap Button -->
                    <button type="button" class="swap-button" id="swapBtn" title="Swap Units" onclick="swapUnits()">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17 3L21 7L17 11" />
                            <path d="M3 7H21" />
                            <path d="M7 21L3 17L7 13" />
                            <path d="M21 17H3" />
                        </svg>
                    </button>

                    <!-- To Unit -->
                    <div class="form-group unit-group">
                        <label for="toUnit">To</label>
                        <select name="toUnit" id="toUnit" class="form-select">
                            <option value="Celsius" <%= "Celsius".equals(toUnit) ? "selected" : "" %>>Celsius (°C)</option>
                            <option value="Fahrenheit" <%= "Fahrenheit".equals(toUnit) ? "selected" : "" %>>Fahrenheit (°F)</option>
                            <option value="Kelvin" <%= "Kelvin".equals(toUnit) ? "selected" : "" %>>Kelvin (K)</option>
                        </select>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="button-row">
                    <button type="submit" class="btn btn-primary">
                        <span>Convert</span>
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="clearForm()">
                        <span>Clear</span>
                    </button>
                </div>
            </form>

            <!-- Results Section -->
            <% if (result != null && !result.trim().isEmpty()) { %>
                <div class="result-area animated-pop">
                    <div class="result-card">
                        <span class="result-label">Converted Value</span>
                        <div class="result-value"><%= result %></div>
                    </div>
                </div>
            <% } %>

            <!-- Error Message Section -->
            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="error-area animated-shake">
                    <div class="error-card">
                        <span class="error-icon">⚠️</span>
                        <div class="error-message"><%= errorMessage %></div>
                    </div>
                </div>
            <% } %>
        </main>
    </div>

    <!-- Interactive Client-side Script -->
    <script>
        // Swap values between dropdown inputs with a rotation micro-animation
        function swapUnits() {
            const fromSelect = document.getElementById('fromUnit');
            const toSelect = document.getElementById('toUnit');
            const swapBtn = document.getElementById('swapBtn');

            // Apply spin animation class
            swapBtn.classList.add('rotate-spin');
            setTimeout(() => swapBtn.classList.remove('rotate-spin'), 400);

            // Swap values
            const tempVal = fromSelect.value;
            fromSelect.value = toSelect.value;
            toSelect.value = tempVal;
        }

        // Full reset: redirects back to index.jsp to wipe servlet model attributes and inputs
        function clearForm() {
            window.location.href = 'index.jsp';
        }
    </script>
</body>
</html>
