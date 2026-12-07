import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { Layout } from './components/Layout';
import { ProtectedRoute } from './components/ProtectedRoute';
import { Dashboard } from './pages/Dashboard';
import { RiskMap } from './pages/RiskMap';
import { AIPrediction } from './pages/AIPrediction';
import { Alerts } from './pages/Alerts';
import { Reports } from './pages/Reports';
import { Analytics } from './pages/Analytics';
import { About } from './pages/About';
import { Login } from './pages/Login';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        
        {/* Protected Command Center & Main Application Pages */}
        <Route element={<ProtectedRoute />}>
          <Route path="/" element={<Layout />}>
            <Route index element={<Dashboard />} />
            <Route path="risk-map" element={<RiskMap />} />
            <Route path="ai-prediction" element={<AIPrediction />} />
            <Route path="alerts" element={<Alerts />} />
            <Route path="reports" element={<Reports />} />
            <Route path="analytics" element={<Analytics />} />
            <Route path="about" element={<About />} />
          </Route>
        </Route>

        {/* Fallback to root (which enforces login if unauthenticated) */}
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;
