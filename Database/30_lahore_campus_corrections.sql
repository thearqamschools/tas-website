-- =============================================================================
-- THE ARQAM SCHOOLS: CORRECTIONS TO THE LAHORE HEAD OFFICE CAMPUSES (29 December 2026)
-- Run after 29. Safe to run twice: it records itself in dbo.schema_migrations.
--
-- Owner's corrections the same day:
--   * The campuses at serial 12, 32 and 45 of the Lahore office list are taken off the website (hidden, not
--     deleted): Mughalpura Campus (Umer Bin Abdul Aziz), Warburton Campus (TAS Al Furqan), Misali Campus.
--   * Only landline numbers from the list's "Phone Office" column are shown, without names. Every mobile and
--     WhatsApp number on the 140 Lahore office campuses is removed (phone, phone_alt, whatsapp). Where the list
--     has no landline but the website had one before Database/29, that landline is kept.
--   * The campus is "Al-Qalam Campus"; Khayaban-e-Sir Syed is only its address. Its web address is not changed.
-- Changed rows of dbo.branches are backed up into archive.branches_20261229b.
-- =============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF EXISTS (SELECT 1 FROM dbo.schema_migrations WHERE id = N'30_lahore_campus_corrections')
BEGIN
    PRINT N'30_lahore_campus_corrections is already applied. Nothing to do.';
    SET NOEXEC ON;
END
GO
BEGIN TRANSACTION;

IF OBJECT_ID(N'archive.branches_20261229b') IS NULL
    SELECT * INTO archive.branches_20261229b FROM dbo.branches WHERE head_office = N'lahore';

-- One row per Lahore office campus: landlines only (NULL = no number), hide = 1 takes it off the website.
DECLARE @x TABLE (city_slug NVARCHAR(120), slug NVARCHAR(120), phone NVARCHAR(20), phone_alt NVARCHAR(20), hide BIT, name NVARCHAR(150));
INSERT INTO @x VALUES
  (N'lahore', N'garhi-shahu-campus', N'042-36317184', N'042-36300488', 0, NULL),
  (N'lahore', N'ayat-campus', N'042-36317184', N'042-36300488', 0, NULL),
  (N'lahore', N'minahil-campus', N'042-36317184', N'042-36300488', 0, NULL),
  (N'lahore', N'habib-ullah-road-campus', N'042-36317184', N'042-36300488', 0, NULL),
  (N'lahore', N'cobacha-pathak-campus', N'042-36317184', N'042-36300488', 0, NULL),
  (N'lahore', N'model-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'sahar-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'angoori-bagh-campus', N'042-36810343', NULL, 0, NULL),
  (N'lahore', N'faisal-town-campus', N'042-35161555', N'042-35166399', 0, NULL),
  (N'lahore', N'salamatpura-campus', N'042-36545582', N'042-36530073', 0, NULL),
  (N'lahore', N'township-campus', N'042-35125900', NULL, 0, NULL),
  (N'lahore', N'mughalpura-campus', N'042-36881109', NULL, 1, NULL),
  (N'lahore', N'marghazar-colony-campus', N'042-35972919', NULL, 0, NULL),
  (N'lahore', N'sultan-pura-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'libya-town-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'shahdara-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'zubaida-park-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'ittefaq-town-campus', N'042-35461611', NULL, 0, NULL),
  (N'lahore', N'khuda-bukhsh-society-campus', N'042-37169116', NULL, 0, NULL),
  (N'lahore', N'chung-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'mahmood-booti-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'kahana-campus', NULL, NULL, 0, NULL),
  (N'lahore', N'sir-syed-campus', NULL, NULL, 0, NULL),
  (N'sheikhupura', N'sheikhupura-campus', N'056-3546589', NULL, 0, NULL),
  (N'ferozwala', N'roshan-canal-gardens-campus', NULL, NULL, 0, NULL),
  (N'sheikhupura', N'sharaqpur-road-campus', N'056-3791333', NULL, 0, NULL),
  (N'sheikhupura', N'muhammad-campus', NULL, NULL, 0, NULL),
  (N'sheikhupura', N'housing-colony-campus', NULL, NULL, 0, NULL),
  (N'bhikhi', N'bhikhi-campus', NULL, NULL, 0, NULL),
  (N'sheikhupura', N'umer-campus', NULL, NULL, 0, NULL),
  (N'nankana-sahib', N'elite-campus', NULL, NULL, 0, NULL),
  (N'warburton', N'warburton-campus', NULL, NULL, 1, NULL),
  (N'sheikhupura', N'saeed-campus', NULL, NULL, 0, NULL),
  (N'ferozwala', N'ferozwala-campus', NULL, NULL, 0, NULL),
  (N'buchiki', N'buchiki-campus', N'056-2721100', NULL, 0, NULL),
  (N'bhara-ghar', N'aala-campus', NULL, NULL, 0, NULL),
  (N'farooqabad', N'farooqabad-campus', N'056-3877225', NULL, 0, NULL),
  (N'mor-kunda', N'shah-campus', NULL, NULL, 0, NULL),
  (N'feroz-wattwan', N'jinnah-campus', NULL, NULL, 0, NULL),
  (N'manawala', N'manawala-campus', N'056-3771717', NULL, 0, NULL),
  (N'pattoki', N'rainbow-campus', NULL, NULL, 0, NULL),
  (N'halla', N'halla-campus', NULL, NULL, 0, NULL),
  (N'pattoki', N'hanjrai-kalan-campus', NULL, NULL, 0, NULL),
  (N'pattoki', N'allama-iqbal-campus', NULL, NULL, 0, NULL),
  (N'nowshera-virkan', N'misali-campus', NULL, NULL, 1, NULL),
  (N'gujranwala', N'gondlanwala-campus', NULL, NULL, 0, NULL),
  (N'wazirabad', N'kalaskay-campus', NULL, NULL, 0, NULL),
  (N'gujranwala', N'arfat-colony-campus', NULL, NULL, 0, NULL),
  (N'gujranwala', N'kangniwala-campus', NULL, NULL, 0, NULL),
  (N'gujranwala', N'abu-bakar-campus', NULL, NULL, 0, NULL),
  (N'gujranwala', N'satellite-town-campus-gujranwala', NULL, NULL, 0, NULL),
  (N'narowal', N'narowal-campus', N'0542-411119', N'0542-601488', 0, NULL),
  (N'shakargarh', N'shakargarh-campus', NULL, NULL, 0, NULL),
  (N'shakargarh', N'ikhlaspur-campus', NULL, NULL, 0, NULL),
  (N'shakargarh', N'ahmad-campus', NULL, NULL, 0, NULL),
  (N'sambrial', N'sambrial-campus', N'052-6523533', N'052-6524533', 0, NULL),
  (N'sialkot', N'kashmiri-bazar-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'khadim-ali-road-campus', N'052-4301006', NULL, 0, NULL),
  (N'begowala', N'begowala-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'bharth-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'khrota-syedan-campus', NULL, NULL, 0, NULL),
  (N'pasrur', N'pasrur-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'abu-bakar-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N's-a-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'ibex-campus', NULL, NULL, 0, NULL),
  (N'sialkot', N'shadiwal-campus', NULL, NULL, 0, NULL),
  (N'daska', N'abu-bakar-siddiq-campus', NULL, NULL, 0, NULL),
  (N'fatehpur', N'fatehpur-campus', NULL, NULL, 0, NULL),
  (N'gujrat', N'service-morr-campus', N'053-3515288', NULL, 0, NULL),
  (N'gujrat', N'dolat-nagar-campus', NULL, NULL, 0, NULL),
  (N'karianwala', N'karianwala-campus', NULL, NULL, 0, NULL),
  (N'gujrat', N'kunjah-road-campus', NULL, NULL, 0, NULL),
  (N'gujrat', N'muhammadan-campus', NULL, NULL, 0, NULL),
  (N'chakwal', N'allied-park-campus', N'054-3550123', NULL, 0, NULL),
  (N'chakwal', N'balkasar-campus', N'054-3550123', NULL, 0, NULL),
  (N'chakwal', N'girls-college-road-campus', N'054-3692266', NULL, 0, NULL),
  (N'choa-saidan-shah', N'choa-saidan-shah-campus', N'0543-579187', NULL, 0, NULL),
  (N'chakwal', N'segolabad-campus', NULL, NULL, 0, NULL),
  (N'talagang', N'al-sadiq-campus', NULL, NULL, 0, NULL),
  (N'chakwal', N'mangwal-campus', NULL, NULL, 0, NULL),
  (N'chakwal', N'ameer-pur-mangan-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'eidgah-road-campus', N'051-5533549', NULL, 0, NULL),
  (N'islamabad', N'barma-town-campus', N'051-2617139', NULL, 0, NULL),
  (N'islamabad', N'i-10-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'soan-garden-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'koral-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'minaret-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'sadiqabad-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'pirwadhai-campus', N'051-5473783', NULL, 0, NULL),
  (N'rawalpindi', N'university-town-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'crescent-bahria-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'bhara-kahu-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'col-aman-ullah-road-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'tarali-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'khanna-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'chatta-bakhtawar-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'ali-pur-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'farash-town-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'thanda-pani-federal-town-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'thanda-pani-royal-homes-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'sudran-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'jhang-saidan-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'kirpa-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'new-mall-bahria-enclave-road-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'khayaban-e-sir-syed-campus', NULL, NULL, 0, N'Al-Qalam Campus'),
  (N'islamabad', N'iqra-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'nelore-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'tasawer-hussain-campus', NULL, NULL, 0, NULL),
  (N'murree', N'musyari-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'seri-chowk-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'madina-tul-hujjaj-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'gulraiz-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'sir-syed-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'asad-memorial-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'multi-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'abid-hussain-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'qasim-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'al-fajar-campus', NULL, NULL, 0, NULL),
  (N'gujar-khan', N'jand-mehlu-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'mustafa-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'pind-beghwal-campus', NULL, NULL, 0, NULL),
  (N'gujar-khan', N'ali-campus', NULL, NULL, 0, NULL),
  (N'gujar-khan', N'khudadad-campus', NULL, NULL, 0, NULL),
  (N'rawalpindi', N'qurtaba-campus', NULL, NULL, 0, NULL),
  (N'islamabad', N'aliyaan-campus', NULL, NULL, 0, NULL),
  (N'jand', N'jhand-campus', NULL, NULL, 0, NULL),
  (N'jand', N'city-campus-jand', NULL, NULL, 0, NULL),
  (N'chaway-wala', N'chaway-wala-campus', NULL, NULL, 0, NULL),
  (N'silanwali', N'silanwali-campus', N'048-6532210', NULL, 0, NULL),
  (N'pindi-bhattian', N'subhan-campus', NULL, NULL, 0, NULL),
  (N'hafizabad', N'hafizabad-campus', NULL, NULL, 0, NULL),
  (N'karachi', N'karachi-campus', N'021-32043882', N'021-34012659', 0, NULL),
  (N'qadirabad', N'barkaat-model-campus', N'054-4786333', NULL, 0, NULL),
  (N'quaidabad', N'quaidabad-campus', NULL, NULL, 0, NULL),
  (N'wan-bhachran', N'ahmad-campus', NULL, NULL, 0, NULL),
  (N'nagri-totyal', N'nagri-totyal-campus', NULL, NULL, 0, NULL),
  (N'mardan', N'mardan-campus', NULL, NULL, 0, NULL),
  (N'mansehra', N'mansehra-campus', NULL, NULL, 0, NULL),
  (N'razar', N'razar-campus', NULL, NULL, 0, NULL),
  (N'thana', N'thana-campus', NULL, NULL, 0, NULL);

UPDATE b SET phone = x.phone, phone_alt = x.phone_alt, whatsapp = NULL,
       name = COALESCE(x.name, b.name),
       is_published = CASE WHEN x.hide = 1 THEN 0 ELSE b.is_published END,
       updated_at = SYSDATETIMEOFFSET()
FROM dbo.branches b
JOIN dbo.cities ci ON ci.id = b.city_id
JOIN @x x ON x.city_slug = ci.slug AND x.slug = b.slug
WHERE b.deleted_at IS NULL;
DECLARE @done INT = @@ROWCOUNT, @listed INT = (SELECT COUNT(*) FROM @x);
PRINT CONCAT(N'Lahore office campuses corrected: ', @done, N' of ', @listed);

-- Safety net: no mobile or WhatsApp number stays on any Lahore office campus.
UPDATE dbo.branches SET whatsapp = NULL, updated_at = SYSDATETIMEOFFSET()
WHERE head_office = N'lahore' AND whatsapp IS NOT NULL;
UPDATE dbo.branches SET phone = phone_alt, phone_alt = NULL, updated_at = SYSDATETIMEOFFSET()
WHERE head_office = N'lahore' AND phone LIKE N'03%';
UPDATE dbo.branches SET phone_alt = NULL, updated_at = SYSDATETIMEOFFSET()
WHERE head_office = N'lahore' AND phone_alt LIKE N'03%';

INSERT INTO dbo.schema_migrations (id) VALUES (N'30_lahore_campus_corrections');
COMMIT TRANSACTION;
PRINT N'30_lahore_campus_corrections applied.';
GO
SET NOEXEC OFF;
GO
