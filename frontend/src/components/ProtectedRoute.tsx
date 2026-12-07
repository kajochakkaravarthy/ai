import React from 'react';
import { Navigate, Outlet, useLocation } from 'react-router-dom';
import { useStore } from '../store/useStore';

export function ProtectedRoute() {
  const isAuthenticated = useStore((state) => state.isAuthenticated);
  const location = useLocation();

  if (!isAuthenticated) {
    // Redirect unauthenticated users to /login, preserving the target URL
    return <Navigate to="/login" state={{ from: location }} replace />;
  }

  return <Outlet />;
}
