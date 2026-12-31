-- =============================================================================
-- THE ARQAM SCHOOLS: DELETE THREE LAHORE OFFICE CAMPUSES (31 December 2026)
-- Run after 30. Safe to run twice: it records itself in dbo.schema_migrations.
--
-- Owner's decision (31 December 2026, "g kr do"): the three campuses hidden by Database/30 (Lahore office list
-- serials 12, 32 and 45) are deleted:
--   12  Mughalpura Campus (Umer Bin Abdul Aziz Campus), Shah Kamal Road, Mughalpura, Lahore
--   32  Warburton Campus (TAS Al Furqan Campus), Mandi Warburton, District Nankana Sahib
--   45  Misali Campus, Nowshera Virkan, District Gujranwala
-- They are matched by city, web address AND name. Deleted the way the website deletes (deleted_at set): they leave
-- the website and the admin panel, and their rows stay in the database (messages that name them keep working).
-- The three rows are also copied into archive.branches_20261231 first.
-- =============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF EXISTS (SELECT 1 FROM dbo.schema_migrations WHERE id = N'31_delete_three_lahore_campuses')
BEGIN
    PRINT N'31_delete_three_lahore_campuses is already applied. Nothing to do.';
    SET NOEXEC ON;
END
GO
BEGIN TRANSACTION;

DECLARE @x TABLE (city_slug NVARCHAR(120), slug NVARCHAR(120), name NVARCHAR(150));
INSERT INTO @x VALUES
  (N'lahore', N'mughalpura-campus', N'Mughalpura Campus'),
  (N'warburton', N'warburton-campus', N'Warburton Campus'),
  (N'nowshera-virkan', N'misali-campus', N'Misali Campus');

IF OBJECT_ID(N'archive.branches_20261231') IS NULL
    SELECT b.* INTO archive.branches_20261231
    FROM dbo.branches b JOIN dbo.cities ci ON ci.id = b.city_id
    JOIN @x x ON x.city_slug = ci.slug AND x.slug = b.slug AND x.name = b.name
    WHERE b.deleted_at IS NULL;

UPDATE b SET deleted_at = SYSDATETIMEOFFSET(), is_published = 0, updated_at = SYSDATETIMEOFFSET()
FROM dbo.branches b JOIN dbo.cities ci ON ci.id = b.city_id
JOIN @x x ON x.city_slug = ci.slug AND x.slug = b.slug AND x.name = b.name
WHERE b.deleted_at IS NULL AND b.head_office = N'lahore';
DECLARE @n INT = @@ROWCOUNT;
PRINT CONCAT(N'Campuses deleted: ', @n, N' of 3');

INSERT INTO dbo.schema_migrations (id) VALUES (N'31_delete_three_lahore_campuses');
COMMIT TRANSACTION;
PRINT N'31_delete_three_lahore_campuses applied.';
GO
SET NOEXEC OFF;
GO
