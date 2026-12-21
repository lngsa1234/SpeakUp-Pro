-- SpeakUp Pro schema for Neon (Managed Better Auth + Data API).
-- auth.uid() comes from pg_session_jwt; users map to neon_auth."user"(id).
-- Supersedes supabase-schema.sql.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE public.users (id uuid PRIMARY KEY, email text NOT NULL, full_name text, created_at timestamptz DEFAULT now(), current_streak integer DEFAULT 0, longest_streak integer DEFAULT 0, total_sessions integer DEFAULT 0, last_session_date date);
CREATE TABLE public.admin_word_bank (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, word text NOT NULL UNIQUE, created_at timestamptz DEFAULT now(), input_count integer DEFAULT 1 NOT NULL, last_input_at timestamptz DEFAULT now());
CREATE TABLE public.connection_groups (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, name text NOT NULL, creator_id uuid NOT NULL, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now(), is_active boolean DEFAULT true, CONSTRAINT valid_group_name CHECK (char_length(name) >= 3 AND char_length(name) <= 100));
CREATE TABLE public.connection_group_members (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, group_id uuid NOT NULL REFERENCES public.connection_groups(id) ON DELETE CASCADE, user_id uuid NOT NULL, status text NOT NULL CHECK (status IN ('invited','accepted','declined')), invited_at timestamptz DEFAULT now(), responded_at timestamptz, CONSTRAINT unique_group_member UNIQUE (group_id, user_id));
CREATE TABLE public.connection_group_rooms (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, channel_name text NOT NULL UNIQUE, group_id uuid NOT NULL REFERENCES public.connection_groups(id) ON DELETE CASCADE, created_by uuid, created_at timestamptz DEFAULT now(), started_at timestamptz, ended_at timestamptz, is_active boolean DEFAULT true, CONSTRAINT unique_group_room UNIQUE (group_id), CONSTRAINT valid_channel_name CHECK (channel_name LIKE 'connection-group-%'));
CREATE TABLE public.conversations (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, topic text NOT NULL, started_at timestamptz DEFAULT now(), ended_at timestamptz, duration_seconds integer, messages jsonb DEFAULT '[]'::jsonb, created_at timestamptz DEFAULT now());
CREATE TABLE public.conversation_feedback (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE, strengths text[] DEFAULT ARRAY[]::text[], grammar_corrections jsonb DEFAULT '[]'::jsonb, vocabulary_upgrades jsonb DEFAULT '[]'::jsonb, fluency_notes text[] DEFAULT ARRAY[]::text[], new_vocabulary jsonb DEFAULT '[]'::jsonb, created_at timestamptz DEFAULT now());
CREATE TABLE public.feedback (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid, type text DEFAULT 'general' NOT NULL, message text NOT NULL, created_at timestamptz DEFAULT now());
CREATE TABLE public.job_applications (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, company_name text NOT NULL, job_title text NOT NULL, status text DEFAULT 'researching' NOT NULL, source text DEFAULT 'linkedin' NOT NULL, job_url text, salary_min integer, salary_max integer, location text, is_remote boolean DEFAULT false, contact_name text, contact_email text, contact_linkedin text, notes text, resume_version text, cover_letter_used boolean DEFAULT false, applied_at timestamptz, response_at timestamptz, phone_screen_at timestamptz, interview_at timestamptz, offer_at timestamptz, follow_up_at timestamptz, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now());
CREATE TABLE public.job_search_progress (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, completed boolean DEFAULT false, completed_at timestamptz, notes text, completed_activities text[] DEFAULT '{}', applications_submitted integer DEFAULT 0, networking_contacts_made integer DEFAULT 0, interviews_scheduled integer DEFAULT 0, interviews_completed integer DEFAULT 0, follow_ups_sent integer DEFAULT 0, companies_researched integer DEFAULT 0, wins_of_the_day text, challenges_faced text, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now(), UNIQUE (user_id, day_number));
CREATE TABLE public.learning_progress (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, completed boolean DEFAULT false, completed_at timestamptz, notes text, completed_activities text[] DEFAULT '{}', vocabulary_learned text[] DEFAULT '{}', created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now(), UNIQUE (user_id, day_number));
CREATE TABLE public.linkedin_evaluations (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL UNIQUE, profile_text text NOT NULL, target_role text, target_industry text, evaluation jsonb NOT NULL, score numeric, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now());
CREATE TABLE public.phoneme_exercises (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, sound_pair text NOT NULL, total_pairs integer, correct_pairs integer, average_score numeric, results jsonb, created_at timestamptz DEFAULT now());
CREATE TABLE public.pronunciation_drills (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, day_number integer, completed_at timestamptz DEFAULT now(), words_practiced integer, average_score numeric, created_at timestamptz DEFAULT now());
CREATE TABLE public.pronunciation_scores (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, word text NOT NULL, score numeric NOT NULL, attempts integer DEFAULT 1, last_practiced timestamptz DEFAULT now(), mastery_level text DEFAULT 'learning' CHECK (mastery_level IN ('learning','familiar','mastered')), UNIQUE (user_id, word));
CREATE TABLE public.reasoning_drills (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, mode text NOT NULL, question text, response text, evaluation jsonb, score numeric, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now(), UNIQUE (user_id, day_number));
CREATE TABLE public.resume_evaluations (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL UNIQUE, resume_text text NOT NULL, target_role text, target_company text, evaluation jsonb NOT NULL, score numeric, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now());
CREATE TABLE public.speaking_evaluations (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, evaluation jsonb NOT NULL, score integer, created_at timestamptz DEFAULT now(), initial_score numeric, best_score numeric, attempt_count integer DEFAULT 1, updated_at timestamptz DEFAULT now(), user_transcription text, UNIQUE (user_id, day_number));
CREATE TABLE public.vocabulary (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, word text NOT NULL, definition text NOT NULL, example_sentence text NOT NULL, learned_at timestamptz DEFAULT now(), mastery_level text DEFAULT 'new' CHECK (mastery_level IN ('new','learning','mastered')), times_reviewed integer DEFAULT 0, last_reviewed timestamptz, created_at timestamptz DEFAULT now(), UNIQUE (user_id, word));
CREATE TABLE public.writing_evaluations (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, evaluation jsonb NOT NULL, score integer, created_at timestamptz DEFAULT now(), initial_score numeric, best_score numeric, attempt_count integer DEFAULT 1, updated_at timestamptz DEFAULT now(), user_text text, UNIQUE (user_id, day_number));
CREATE TABLE public.writing_fluency_drills (id uuid DEFAULT uuid_generate_v4() PRIMARY KEY, user_id uuid NOT NULL, day_number integer NOT NULL, prompt text NOT NULL, text text NOT NULL, word_count integer NOT NULL, duration_seconds integer NOT NULL, wpm numeric NOT NULL, evaluation jsonb NOT NULL, created_at timestamptz DEFAULT now(), updated_at timestamptz DEFAULT now(), UNIQUE (user_id, day_number));

CREATE INDEX idx_conversations_user_id ON public.conversations (user_id);
CREATE INDEX idx_conversations_started_at ON public.conversations (started_at DESC);
CREATE INDEX idx_feedback_conversation_id ON public.conversation_feedback (conversation_id);
CREATE INDEX idx_vocabulary_user_id ON public.vocabulary (user_id);
CREATE INDEX idx_vocabulary_mastery ON public.vocabulary (mastery_level);
CREATE INDEX idx_phoneme_exercises_user_id ON public.phoneme_exercises (user_id);
CREATE INDEX idx_phoneme_exercises_day ON public.phoneme_exercises (day_number);
CREATE INDEX idx_phoneme_exercises_sound_pair ON public.phoneme_exercises (sound_pair);
CREATE INDEX idx_job_applications_user_id ON public.job_applications (user_id);
CREATE INDEX idx_job_applications_status ON public.job_applications (user_id, status);
CREATE INDEX idx_job_search_progress_user_day ON public.job_search_progress (user_id, day_number);
CREATE INDEX idx_writing_fluency_drills_user_id ON public.writing_fluency_drills (user_id);
CREATE INDEX idx_writing_fluency_drills_wpm ON public.writing_fluency_drills (wpm DESC);
CREATE INDEX idx_reasoning_drills_user_id ON public.reasoning_drills (user_id);
CREATE INDEX idx_admin_word_bank_created ON public.admin_word_bank (created_at DESC);
CREATE INDEX idx_connection_groups_creator ON public.connection_groups (creator_id);
CREATE INDEX idx_connection_groups_active ON public.connection_groups (is_active);
CREATE INDEX idx_group_members_user ON public.connection_group_members (user_id);
CREATE INDEX idx_group_members_status ON public.connection_group_members (status);
CREATE INDEX idx_group_rooms_active ON public.connection_group_rooms (is_active);

-- Supabase auth.email() replacement (Neon has auth.uid() but not auth.email())
CREATE OR REPLACE FUNCTION public.current_user_email() RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$ SELECT email FROM neon_auth."user" WHERE id = auth.uid() $$;
CREATE OR REPLACE FUNCTION public.is_group_creator(p_group_id uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$ SELECT EXISTS (SELECT 1 FROM public.connection_groups WHERE id = p_group_id AND creator_id = auth.uid()) $$;
CREATE OR REPLACE FUNCTION public.is_group_member_or_invited(p_group_id uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$ SELECT EXISTS (SELECT 1 FROM public.connection_group_members WHERE group_id = p_group_id AND user_id = auth.uid() AND status IN ('accepted','invited')) $$;

-- RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_search_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.linkedin_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.phoneme_exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pronunciation_drills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pronunciation_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reasoning_drills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resume_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.speaking_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vocabulary ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.writing_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.writing_fluency_drills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_word_bank ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.connection_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.connection_group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.connection_group_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversation_feedback ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_select" ON public.users FOR SELECT TO authenticated USING (auth.uid() = id);
CREATE POLICY "own_insert" ON public.users FOR INSERT TO authenticated WITH CHECK (auth.uid() = id);
CREATE POLICY "own_update" ON public.users FOR UPDATE TO authenticated USING (auth.uid() = id);
CREATE POLICY "own_select" ON public.conversations FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.conversations FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.conversations FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.feedback FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.feedback FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.feedback FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_delete" ON public.feedback FOR DELETE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.job_applications FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.job_applications FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.job_applications FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_delete" ON public.job_applications FOR DELETE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.job_search_progress FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.job_search_progress FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.job_search_progress FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.learning_progress FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.learning_progress FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.learning_progress FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.linkedin_evaluations FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.linkedin_evaluations FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.linkedin_evaluations FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.phoneme_exercises FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.phoneme_exercises FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.phoneme_exercises FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.pronunciation_drills FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.pronunciation_drills FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.pronunciation_drills FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.pronunciation_scores FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.pronunciation_scores FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.pronunciation_scores FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.reasoning_drills FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.reasoning_drills FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.reasoning_drills FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.resume_evaluations FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.resume_evaluations FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.resume_evaluations FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.speaking_evaluations FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.speaking_evaluations FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.speaking_evaluations FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.vocabulary FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.vocabulary FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.vocabulary FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.writing_evaluations FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.writing_evaluations FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.writing_evaluations FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_select" ON public.writing_fluency_drills FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own_insert" ON public.writing_fluency_drills FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own_update" ON public.writing_fluency_drills FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "admin_view_all_feedback" ON public.feedback FOR SELECT TO authenticated USING (public.current_user_email() = 'lngsa.wang@gmail.com');
CREATE POLICY "own_conv_feedback_select" ON public.conversation_feedback FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.conversations c WHERE c.id = conversation_feedback.conversation_id AND c.user_id = auth.uid()));
CREATE POLICY "own_conv_feedback_insert" ON public.conversation_feedback FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.conversations c WHERE c.id = conversation_feedback.conversation_id AND c.user_id = auth.uid()));
CREATE POLICY "word_bank_select" ON public.admin_word_bank FOR SELECT TO authenticated USING (true);
CREATE POLICY "word_bank_insert" ON public.admin_word_bank FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "word_bank_update" ON public.admin_word_bank FOR UPDATE TO authenticated USING (true);
CREATE POLICY "word_bank_delete" ON public.admin_word_bank FOR DELETE TO authenticated USING (true);
CREATE POLICY "delete_memberships_as_creator" ON public.connection_group_members FOR DELETE TO authenticated USING (public.is_group_creator(group_id));
CREATE POLICY "insert_memberships_as_creator" ON public.connection_group_members FOR INSERT TO authenticated WITH CHECK (public.is_group_creator(group_id));
CREATE POLICY "select_group_memberships_as_creator" ON public.connection_group_members FOR SELECT TO authenticated USING (public.is_group_creator(group_id));
CREATE POLICY "select_memberships_for_discovery" ON public.connection_group_members FOR SELECT TO authenticated USING (status = 'accepted' AND EXISTS (SELECT 1 FROM public.connection_groups g WHERE g.id = connection_group_members.group_id AND g.is_active));
CREATE POLICY "select_own_memberships" ON public.connection_group_members FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "update_memberships_as_creator" ON public.connection_group_members FOR UPDATE TO authenticated USING (public.is_group_creator(group_id)) WITH CHECK (public.is_group_creator(group_id));
CREATE POLICY "update_own_membership_status" ON public.connection_group_members FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "insert_rooms_as_member" ON public.connection_group_rooms FOR INSERT TO authenticated WITH CHECK (public.is_group_creator(group_id) OR public.is_group_member_or_invited(group_id));
CREATE POLICY "select_rooms_as_member" ON public.connection_group_rooms FOR SELECT TO authenticated USING (public.is_group_creator(group_id) OR public.is_group_member_or_invited(group_id));
CREATE POLICY "update_rooms_as_member" ON public.connection_group_rooms FOR UPDATE TO authenticated USING (public.is_group_creator(group_id) OR public.is_group_member_or_invited(group_id));
CREATE POLICY "delete_own_groups" ON public.connection_groups FOR DELETE TO authenticated USING (creator_id = auth.uid());
CREATE POLICY "insert_groups" ON public.connection_groups FOR INSERT TO authenticated WITH CHECK (creator_id = auth.uid());
CREATE POLICY "select_active_groups_for_discovery" ON public.connection_groups FOR SELECT TO authenticated USING (is_active);
CREATE POLICY "select_member_or_invited_groups" ON public.connection_groups FOR SELECT TO authenticated USING (public.is_group_member_or_invited(id));
CREATE POLICY "select_own_created_groups" ON public.connection_groups FOR SELECT TO authenticated USING (creator_id = auth.uid());
CREATE POLICY "update_own_groups" ON public.connection_groups FOR UPDATE TO authenticated USING (creator_id = auth.uid()) WITH CHECK (creator_id = auth.uid());
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_user_email(), public.is_group_creator(uuid), public.is_group_member_or_invited(uuid) TO authenticated;

-- Single-user mode (no sign-in): the app calls the Data API with Neon Auth's
-- anonymous token, so the anonymous role gets full access to every table.
-- WARNING: anyone with the app URL can read and change this data.
GRANT USAGE ON SCHEMA public TO anonymous;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO anonymous;
DO $do$ DECLARE t text; BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('CREATE POLICY single_user_anonymous_all ON public.%I FOR ALL TO anonymous USING (true) WITH CHECK (true)', t);
  END LOOP;
END $do$;
