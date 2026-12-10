ALTER TABLE photos
  ADD COLUMN IF NOT EXISTS camera_captured_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS comment TEXT,
  ADD COLUMN IF NOT EXISTS location_source TEXT,
  ADD COLUMN IF NOT EXISTS location_accuracy_m DOUBLE PRECISION;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'photos_location_source_check') THEN
    ALTER TABLE photos ADD CONSTRAINT photos_location_source_check
      CHECK (location_source IS NULL OR location_source IN ('exif', 'device', 'unknown'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'photos_location_accuracy_check') THEN
    ALTER TABLE photos ADD CONSTRAINT photos_location_accuracy_check
      CHECK (location_accuracy_m IS NULL OR location_accuracy_m >= 0);
  END IF;
END $$;
