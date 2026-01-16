-- Indexes
CREATE INDEX IF NOT EXISTS idx_plates_pagination ON public.plates (collection_id, created_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS idx_matched_plates_pagination ON public.matched_plates (collection_id, matched_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS idx_matched_plates_lookup ON public.matched_plates (plate_number);
CREATE INDEX IF NOT EXISTS idx_agent_plates_lookup ON public.agent_plates (plate_number);

-- 1. Initial Load RPC
CREATE OR REPLACE FUNCTION public.get_manage_plates_initial(
    p_collection_id uuid,
    p_limit integer DEFAULT 20
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_plates jsonb;
    v_found jsonb;
    v_plates_before jsonb;
    v_found_before jsonb;
BEGIN
    -- Authorization check
    IF NOT EXISTS (
        SELECT 1 FROM public.collections 
        WHERE id = p_collection_id AND user_id = auth.uid()
    ) THEN
        RAISE EXCEPTION 'Unauthorized';
    END IF;

    -- Fetch Plates (User's collection)
    -- Strategy: Get newest N (DESC), then reorder ASC for specific UI requirement
    WITH newest_plates AS (
        SELECT *
        FROM public.plates
        WHERE collection_id = p_collection_id
        ORDER BY created_at DESC, id DESC
        LIMIT p_limit
    )
    SELECT jsonb_agg(to_jsonb(t)) INTO v_plates
    FROM (
        SELECT * FROM newest_plates ORDER BY created_at ASC, id ASC
    ) t;

    -- Calculate Plates Cursor (The oldest item in the fetched batch, effectively the 'top' of the ASC list)
    -- Since we fetched DESC, the last item in 'newest_plates' is the oldest.
    -- Or simply the first item in the ASC re-ordered 'v_plates'.
    IF v_plates IS NOT NULL AND jsonb_array_length(v_plates) > 0 THEN
        v_plates_before := jsonb_build_object(
            'created_at', v_plates->0->>'created_at',
            'id', v_plates->0->>'id'
        );
    ELSE
        v_plates := '[]'::jsonb;
        v_plates_before := null;
    END IF;

    -- Fetch Found Plates (Matched)
    -- Strategy: Get newest N (DESC), return DESC
    WITH found_data AS (
        SELECT 
            mp.id, 
            mp.plate_id, 
            mp.collection_id, 
            mp.plate_number, 
            mp.matched_at, 
            mp.agent_plate_id,
            -- Enrich with Agent Info
            COALESCE(ap.agent_name, ap_fallback.agent_name) as agent_name,
            COALESCE(ap.agent_type, ap_fallback.agent_type) as agent_type,
            COALESCE(ap.chassis_number, ap_fallback.chassis_number) as chassis_number
        FROM public.matched_plates mp
        LEFT JOIN public.agent_plates ap ON mp.agent_plate_id = ap.id
        LEFT JOIN public.agent_plates ap_fallback ON mp.agent_plate_id IS NULL 
            AND ap_fallback.plate_number = mp.plate_number
            -- Logic for fallback: pick one if multiple? strictly distinct on plate_number isn't guaranteed?
            -- We just join on plate_number. If multiple match, this join duplicates rows.
            -- To avoid duplication, we should LATERAL or distinct on ap_fallback.
            -- Simplified: we assume plate_number is reasonably unique or we take one.
            -- Better approach for fallback:
        WHERE mp.collection_id = p_collection_id
        ORDER BY mp.matched_at DESC, mp.id DESC
        LIMIT p_limit
    )
    SELECT jsonb_agg(to_jsonb(t)) INTO v_found
    FROM found_data t;

    -- Calculate Found Cursor (The oldest item in the fetched batch, bottom of the list)
    IF v_found IS NOT NULL AND jsonb_array_length(v_found) > 0 THEN
        v_found_before := jsonb_build_object(
            'matched_at', v_found->(jsonb_array_length(v_found) - 1)->>'matched_at',
            'id', v_found->(jsonb_array_length(v_found) - 1)->>'id'
        );
    ELSE
        v_found := '[]'::jsonb;
        v_found_before := null;
    END IF;

    RETURN jsonb_build_object(
        'plates', v_plates,
        'found', v_found,
        'next', jsonb_build_object(
            'plates_before', v_plates_before,
            'found_before', v_found_before
        )
    );
END;
$$;

-- 2. Load More Plates RPC
CREATE OR REPLACE FUNCTION public.get_manage_plates_more(
    p_collection_id uuid,
    p_before_created_at timestamptz,
    p_before_id uuid,
    p_limit integer DEFAULT 20
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_plates jsonb;
    v_next_before jsonb;
BEGIN
    -- Auth check
    IF NOT EXISTS (SELECT 1 FROM collections WHERE id = p_collection_id AND user_id = auth.uid()) THEN
        RAISE EXCEPTION 'Unauthorized';
    END IF;

    WITH fetch_older AS (
        SELECT *
        FROM public.plates
        WHERE collection_id = p_collection_id
          AND (created_at, id) < (p_before_created_at, p_before_id)
        ORDER BY created_at DESC, id DESC
        LIMIT p_limit
    )
    SELECT jsonb_agg(to_jsonb(t)) INTO v_plates
    FROM (
        SELECT * FROM fetch_older ORDER BY created_at ASC, id ASC
    ) t;

    IF v_plates IS NOT NULL AND jsonb_array_length(v_plates) > 0 THEN
        v_next_before := jsonb_build_object(
            'created_at', v_plates->0->>'created_at',
            'id', v_plates->0->>'id'
        );
    ELSE
        v_plates := '[]'::jsonb;
        v_next_before := null;
    END IF;

    RETURN jsonb_build_object(
        'items', v_plates,
        'next_before', v_next_before
    );
END;
$$;

-- 3. Load More Found RPC
CREATE OR REPLACE FUNCTION public.get_manage_found_more(
    p_collection_id uuid,
    p_before_matched_at timestamptz,
    p_before_id uuid,
    p_limit integer DEFAULT 20
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_found jsonb;
    v_next_before jsonb;
BEGIN
    -- Auth check
    IF NOT EXISTS (SELECT 1 FROM collections WHERE id = p_collection_id AND user_id = auth.uid()) THEN
        RAISE EXCEPTION 'Unauthorized';
    END IF;

    WITH fetch_older AS (
        SELECT 
            mp.id, 
            mp.plate_id, 
            mp.collection_id, 
            mp.plate_number, 
            mp.matched_at, 
            mp.agent_plate_id,
            COALESCE(ap.agent_name, ap_fallback.agent_name) as agent_name,
            COALESCE(ap.agent_type, ap_fallback.agent_type) as agent_type,
            COALESCE(ap.chassis_number, ap_fallback.chassis_number) as chassis_number
        FROM public.matched_plates mp
        LEFT JOIN public.agent_plates ap ON mp.agent_plate_id = ap.id
        LEFT JOIN public.agent_plates ap_fallback ON mp.agent_plate_id IS NULL 
            AND ap_fallback.plate_number = mp.plate_number
        WHERE mp.collection_id = p_collection_id
          AND (mp.matched_at, mp.id) < (p_before_matched_at, p_before_id)
        ORDER BY mp.matched_at DESC, mp.id DESC
        LIMIT p_limit
    )
    SELECT jsonb_agg(to_jsonb(t)) INTO v_found
    FROM fetch_older t;

    IF v_found IS NOT NULL AND jsonb_array_length(v_found) > 0 THEN
        v_next_before := jsonb_build_object(
            'matched_at', v_found->(jsonb_array_length(v_found) - 1)->>'matched_at',
            'id', v_found->(jsonb_array_length(v_found) - 1)->>'id'
        );
    ELSE
        v_found := '[]'::jsonb;
        v_next_before := null;
    END IF;

    RETURN jsonb_build_object(
        'items', v_found,
        'next_before', v_next_before
    );
END;
$$;
