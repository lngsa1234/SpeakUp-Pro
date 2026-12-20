import { createClient } from '@neon/neon-js/supabase';

// Neon Managed Better Auth + Data API (Supabase-compatible client).
// VITE_NEON_AUTH_URL: Neon Console > Auth > Configuration (".../neondb/auth")
// VITE_NEON_DATA_API_URL: Neon Console > Data API (".../neondb/rest/v1")
const authUrl = import.meta.env.VITE_NEON_AUTH_URL;
const dataApiUrl = import.meta.env.VITE_NEON_DATA_API_URL;

if (!authUrl || !dataApiUrl) {
  console.error('Missing Neon environment variables!', {
    VITE_NEON_AUTH_URL: authUrl ? 'Present' : 'Missing',
    VITE_NEON_DATA_API_URL: dataApiUrl ? 'Present' : 'Missing',
  });
  throw new Error('Missing Neon environment variables. Please check your .env file.');
}

export const db = createClient({
  auth: { url: authUrl },
  dataApi: { url: dataApiUrl },
});

type SessionResult = Awaited<ReturnType<typeof db.auth.getSession>>;
export type AuthSession = NonNullable<SessionResult['data']['session']>;
export type AuthUser = AuthSession['user'];

export interface Database {
  public: {
    Tables: {
      users: {
        Row: {
          id: string;
          email: string;
          full_name: string | null;
          created_at: string;
          current_streak: number;
          longest_streak: number;
          total_sessions: number;
          last_session_date: string | null;
        };
        Insert: Omit<Database['public']['Tables']['users']['Row'], 'id' | 'created_at'>;
        Update: Partial<Database['public']['Tables']['users']['Insert']>;
      };
      conversations: {
        Row: {
          id: string;
          user_id: string;
          topic: string;
          started_at: string;
          ended_at: string | null;
          duration_seconds: number | null;
          messages: any;
        };
        Insert: Omit<Database['public']['Tables']['conversations']['Row'], 'id'>;
        Update: Partial<Database['public']['Tables']['conversations']['Insert']>;
      };
      conversation_feedback: {
        Row: {
          id: string;
          conversation_id: string;
          strengths: string[];
          grammar_corrections: any;
          vocabulary_upgrades: any;
          fluency_notes: string[];
          new_vocabulary: any;
          created_at: string;
        };
        Insert: Omit<Database['public']['Tables']['conversation_feedback']['Row'], 'id' | 'created_at'>;
        Update: Partial<Database['public']['Tables']['conversation_feedback']['Insert']>;
      };
      vocabulary: {
        Row: {
          id: string;
          user_id: string;
          word: string;
          definition: string;
          example_sentence: string;
          learned_at: string;
          mastery_level: 'new' | 'learning' | 'mastered';
          times_reviewed: number;
          last_reviewed: string | null;
        };
        Insert: Omit<Database['public']['Tables']['vocabulary']['Row'], 'id' | 'learned_at'>;
        Update: Partial<Database['public']['Tables']['vocabulary']['Insert']>;
      };
    };
  };
}
