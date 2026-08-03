package com.temp;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet implementation class TemperatureServlet
 * Handles POST requests for temperature conversion between Celsius, Fahrenheit, and Kelvin.
 */
public class TemperatureServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    /**
     * Redirect GET requests back to index.jsp to avoid 405 Method Not Allowed errors
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }

    /**
     * Handles temperature conversion POST request
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Retrieve form parameters
        String tempStr = request.getParameter("temperature");
        String fromUnit = request.getParameter("fromUnit");
        String toUnit = request.getParameter("toUnit");

        // Preserve input values in the request attributes to populate the form on reload
        request.setAttribute("temperatureInput", tempStr);
        request.setAttribute("fromUnit", fromUnit);
        request.setAttribute("toUnit", toUnit);

        // 1. Validation: check for null or empty values
        if (tempStr == null || tempStr.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Temperature field cannot be empty.");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        if (fromUnit == null || toUnit == null || fromUnit.trim().isEmpty() || toUnit.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Please select valid units.");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        try {
            double temperature = Double.parseDouble(tempStr.trim());
            double convertedTemp = temperature; // Default case: if fromUnit == toUnit

            // 2. Perform temperature conversions based on selected units
            if (!fromUnit.equalsIgnoreCase(toUnit)) {
                if (fromUnit.equalsIgnoreCase("Celsius")) {
                    if (toUnit.equalsIgnoreCase("Fahrenheit")) {
                        /* 
                         * Celsius to Fahrenheit Formula:
                         * F = (C * 9/5) + 32
                         * Multiply Celsius by 1.8 (9/5) and add 32.
                         */
                        convertedTemp = (temperature * 9.0 / 5.0) + 32.0;
                    } else if (toUnit.equalsIgnoreCase("Kelvin")) {
                        /* 
                         * Celsius to Kelvin Formula:
                         * K = C + 273.15
                         * Add 273.15 absolute zero offset to Celsius.
                         */
                        convertedTemp = temperature + 273.15;
                    }
                } else if (fromUnit.equalsIgnoreCase("Fahrenheit")) {
                    if (toUnit.equalsIgnoreCase("Celsius")) {
                        /* 
                         * Fahrenheit to Celsius Formula:
                         * C = (F - 32) * 5/9
                         * Subtract 32 from Fahrenheit, then multiply by 5/9.
                         */
                        convertedTemp = (temperature - 32.0) * 5.0 / 9.0;
                    } else if (toUnit.equalsIgnoreCase("Kelvin")) {
                        /* 
                         * Fahrenheit to Kelvin Formula:
                         * K = (F - 32) * 5/9 + 273.15
                         * Convert Fahrenheit to Celsius, then add 273.15 offset.
                         */
                        convertedTemp = (temperature - 32.0) * 5.0 / 9.0 + 273.15;
                    }
                } else if (fromUnit.equalsIgnoreCase("Kelvin")) {
                    if (toUnit.equalsIgnoreCase("Celsius")) {
                        /* 
                         * Kelvin to Celsius Formula:
                         * C = K - 273.15
                         * Subtract 273.15 absolute zero offset from Kelvin.
                         */
                        convertedTemp = temperature - 273.15;
                    } else if (toUnit.equalsIgnoreCase("Fahrenheit")) {
                        /* 
                         * Kelvin to Fahrenheit Formula:
                         * F = (K - 273.15) * 9/5 + 32
                         * Convert Kelvin to Celsius, then convert Celsius to Fahrenheit.
                         */
                        convertedTemp = ((temperature - 273.15) * 9.0 / 5.0) + 32.0;
                    }
                }
            }

            // 3. Format inputs and conversion results to 2 decimal places
            String formattedResult = String.format("%.2f", convertedTemp);
            String formattedInput = String.format("%.2f", temperature);
            
            // Set the result message (e.g. "25.00 °C = 77.00 °F")
            request.setAttribute("result", formattedInput + " °" + getUnitSymbol(fromUnit) + 
                    " = " + formattedResult + " °" + getUnitSymbol(toUnit));
            
        } catch (NumberFormatException e) {
            // 4. Handle invalid non-numeric inputs gracefully
            request.setAttribute("errorMessage", "Invalid input! Please enter a valid numeric temperature.");
        }

        // 5. Forward the request and its attributes back to the index.jsp page
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    /**
     * Resolves the temperature unit symbol for displaying the result
     */
    private String getUnitSymbol(String unit) {
        if ("Celsius".equalsIgnoreCase(unit)) return "C";
        if ("Fahrenheit".equalsIgnoreCase(unit)) return "F";
        if ("Kelvin".equalsIgnoreCase(unit)) return "K";
        return "";
    }
}
