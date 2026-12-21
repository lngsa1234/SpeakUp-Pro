import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { db } from '../services/db';
import type { User } from '../types';

// Single-user app: there is no sign-in. The Data API is called with Neon Auth's
// anonymous token, and the app works with the one profile row in public.users.
interface AuthContextType {
  user: User | null;
  /** Always true once loading finishes; kept so route guards stay simple. */
  session: boolean;
  loading: boolean;
  refreshUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

// eslint-disable-next-line react-refresh/only-export-components
export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};

const fetchProfile = async (): Promise<User | null> => {
  const { data, error } = await db
    .from('users')
    .select('*')
    .order('created_at', { ascending: true })
    .limit(1)
    .maybeSingle();

  if (error) {
    console.error('AuthContext: failed to load profile:', error);
    return null;
  }
  if (!data) {
    console.error('AuthContext: no profile row found in public.users');
  }
  return (data as User) ?? null;
};

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  const refreshUser = useCallback(async () => {
    const profile = await fetchProfile();
    setUser(profile);
  }, []);

  useEffect(() => {
    let active = true;
    fetchProfile().then((profile) => {
      if (!active) return;
      setUser(profile);
      setLoading(false);
    });
    return () => {
      active = false;
    };
  }, []);

  const value: AuthContextType = {
    user,
    session: true,
    loading,
    refreshUser,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};
