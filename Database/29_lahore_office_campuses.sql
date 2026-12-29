-- =============================================================================
-- THE ARQAM SCHOOLS: CAMPUSES OF THE LAHORE HEAD OFFICE (29 December 2026)
-- Run after 28. Safe to run twice: it records itself in dbo.schema_migrations.
--
-- Source: "The Arqam Schools (NWA's) Operated by Lahore Office" list (file "NWAs Final Mar 2026",
-- header "updated on 15-Oct 2025"), sent by the owner on 29 December 2026 for the website. The owner
-- confirmed it is the newest list and asked to follow it, phone numbers included (mobiles too).
-- The list has 140 campuses (serial 125 is printed twice). Each was compared with the website:
--   * 60 are already on the website. They are marked as Lahore Head Office campuses, put in the list's
--     order and given the list's phone numbers (phone = cell, phone_alt = office, whatsapp). Where the
--     address differed, the list's address is used (13 campuses). Names are kept, except
--     "Khayaban-e-Sir Syed Campus", which the owner named "Al-Qalam / Khayaban-e-Sir Syed Campus".
--     4 were hidden until confirmed (Township, Lahore; Buchiki; Khadim Ali Road, Sialkot; Kunjah Road,
--     Gujrat): the list confirms them, so they are now shown.
--   * 80 are new and are added, marked as Lahore Head Office campuses, in the list's order, with the list's
--     phone numbers. Pind Beghwal Campus is added HIDDEN: the list gives no address or phone.
-- Numbers with a wrong digit count are left out (0333-86322727, 0312-996766, 03000025226); numbers printed
-- without their first 0 (for example 3004675909) have it added. Names come from the list without "TAS".
--
-- Schema change: dbo.branches.head_office (NULL, 'lahore' or 'faisalabad'): which head office runs the
-- campus. The /campuses page uses it for the "Head office" filter and the head office cards' links.
-- Nothing is deleted. Changed rows of dbo.branches and dbo.cities are backed up into archive.*_20261229.
-- =============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF EXISTS (SELECT 1 FROM dbo.schema_migrations WHERE id = N'29_lahore_office_campuses')
BEGIN
    PRINT N'29_lahore_office_campuses is already applied. Nothing to do.';
    SET NOEXEC ON;
END
GO
-- The new column is added in its own batch, so the batch below can use it. Adding it twice is skipped.
IF COL_LENGTH(N'dbo.branches', N'head_office') IS NULL
    ALTER TABLE dbo.branches ADD head_office NVARCHAR(20) NULL
        CONSTRAINT CK_branches_head_office CHECK (head_office IN (N'lahore', N'faisalabad'));
GO
BEGIN TRANSACTION;

IF OBJECT_ID(N'archive.branches_20261229') IS NULL
    SELECT * INTO archive.branches_20261229 FROM dbo.branches;
IF OBJECT_ID(N'archive.cities_20261229') IS NULL
    SELECT * INTO archive.cities_20261229 FROM dbo.cities;

-- New campuses (row_no = position in the Lahore office list, used as the order in lists)
DECLARE @c TABLE (row_no INT, name NVARCHAR(150), slug NVARCHAR(120), city NVARCHAR(100), city_slug NVARCHAR(120),
                  district NVARCHAR(100), district_slug NVARCHAR(120), region NVARCHAR(100), region_slug NVARCHAR(120),
                  area NVARCHAR(120), area_slug NVARCHAR(120), address NVARCHAR(300), phone NVARCHAR(20), phone_alt NVARCHAR(20),
                  whatsapp NVARCHAR(20), published BIT);
INSERT INTO @c VALUES
  (2, N'Ayat Campus', N'ayat-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Gohray Shah', N'gohray-shah', N'Gohray Shah, Lahore', N'0333-4121418', N'042-36317184', N'0324-4853911', 1),
  (3, N'Minahil Campus', N'minahil-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Dharampura', N'dharampura', N'Dharampura, Lahore', N'0333-4121418', N'042-36317184', N'0324-4853911', 1),
  (4, N'Habib Ullah Road Campus', N'habib-ullah-road-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Habib Ullah Road', N'habib-ullah-road', N'Habib Ullah Road, Lahore', N'0333-4121418', N'042-36317184', N'0324-4853911', 1),
  (5, N'Cobacha Pathak Campus', N'cobacha-pathak-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Cobacha Pathak', N'cobacha-pathak', N'Cobacha Pathak, Lahore', N'0333-4121418', N'042-36317184', N'0324-4853911', 1),
  (6, N'Model Campus', N'model-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Canal Bank Housing Scheme', N'canal-bank-housing-scheme', N'163 Tufail Block, Canal Bank Housing Scheme, Lahore', N'0321-4122047', NULL, NULL, 1),
  (7, N'Sahar Campus', N'sahar-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Begumpura', N'begumpura', N'Begumpura, Lahore', N'0321-4122047', NULL, NULL, 1),
  (22, N'Kahana Campus', N'kahana-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Kahana Nau', N'kahana-nau', N'Gate No. 2, Emmad Garden, Kahana Nau, Ferozepur Road, Tehsil Model Town, Lahore', N'0333-4526092', NULL, N'0333-4526092', 1),
  (23, N'Sir Syed Campus', N'sir-syed-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Township', N'township', N'House No. 732, Block A1, Township, Lahore', N'0321-8452995', NULL, NULL, 1),
  (27, N'Muhammad Campus', N'muhammad-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Jioun Pura', N'jioun-pura', N'Jioun Pura, Sheikhupura', N'0346-6317775', NULL, N'0302-4557015', 1),
  (30, N'Umer Campus', N'umer-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Umer Town', N'umer-town', N'Umer Town, Chitty Kothy Road, Sheikhupura', N'0300-4495581', NULL, N'0329-4667097', 1),
  (31, N'Elite Campus', N'elite-campus', N'Nankana Sahib', N'nankana-sahib', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Shora Kothi Road', N'shora-kothi-road', N'Main Shora Kothi Road, Behind NADRA Office, Nankana Sahib', N'0300-4787671', NULL, N'0346-2921559', 1),
  (33, N'Saeed Campus', N'saeed-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Sharaqpur Road', N'sharaqpur-road', N'Near Pani Wali Tanki, Sharaqpur Road, Sheikhupura', N'0300-8854854', N'0312-5939007', NULL, 1),
  (36, N'Aala Campus', N'aala-campus', N'Bhara Ghar', N'bhara-ghar', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Khawaja Town', N'khawaja-town', N'Khawaja Town, Bhara Ghar, District Nankana Sahib', N'0321-4243444', N'0312-4243444', N'0306-4608408', 1),
  (38, N'Shah Campus', N'shah-campus', N'Mor Kunda', N'mor-kunda', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Mor Kunda', N'mor-kunda', N'Mor Kunda, District Nankana Sahib', N'0300-4860153', N'0303-4536121', N'0300-4860153', 1),
  (39, N'Jinnah Campus', N'jinnah-campus', N'Feroz Wattwan', N'feroz-wattwan', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Maki Road', N'maki-road', N'Near Lucky Pump, Maki Road, Feroz Wattwan, Tehsil and District Sheikhupura', N'0303-7170901', NULL, N'0307-7079432', 1),
  (41, N'Rainbow Campus', N'rainbow-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'College Road', N'college-road', N'Old Megha Road, College Road, Pattoki, District Kasur', N'0344-6290834', NULL, NULL, 1),
  (43, N'Hanjrai Kalan Campus', N'hanjrai-kalan-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'Hanjrai Kalan', N'hanjrai-kalan', N'Post Office Khas, Hanjrai Kalan, Tehsil Pattoki, District Kasur', N'0343-4680430', NULL, NULL, 1),
  (44, N'Allama Iqbal Campus', N'allama-iqbal-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'Shekham', N'shekham', N'Hallah Road, Village Shekham, Tehsil Pattoki, District Kasur', N'0307-7777276', NULL, NULL, 1),
  (45, N'Misali Campus', N'misali-campus', N'Nowshera Virkan', N'nowshera-virkan', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Matto Bhaikey Road', N'matto-bhaikey-road', N'Matto Bhaikey Road, Nowshera Virkan, District Gujranwala', N'0333-6030950', NULL, N'0333-6030950', 1),
  (49, N'Kangniwala Campus', N'kangniwala-campus', N'Gujranwala', N'gujranwala', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Kangniwala', N'kangniwala', N'Beside Sardar Family Hospital, Kangniwala, G.T. Road, Gujranwala', N'0300-6494126', NULL, NULL, 1),
  (50, N'Abu Bakar Campus', N'abu-bakar-campus', N'Gujranwala', N'gujranwala', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Asad Colony', N'asad-colony', N'Asad Colony, Makki Road, Gujranwala', N'0300-6469656', N'0345-6474972', NULL, 1),
  (54, N'Ikhlaspur Campus', N'ikhlaspur-campus', N'Shakargarh', N'shakargarh', N'Narowal', N'narowal', N'Punjab', N'punjab', N'Ikhlaspur', N'ikhlaspur', N'PO Ikhlaspur, Tehsil Shakargarh, District Narowal', N'0305-4470689', NULL, N'0305-4470689', 1),
  (55, N'Ahmad Campus', N'ahmad-campus', N'Shakargarh', N'shakargarh', N'Narowal', N'narowal', N'Punjab', N'punjab', N'Baroti', N'baroti', N'Baroti, Shakargarh', N'0300-5646802', NULL, NULL, 1),
  (63, N'Abu Bakar Campus', N'abu-bakar-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Gohadpur', N'gohadpur', N'Muslim Town, Hunterpura Road, Gohadpur, Sialkot', N'0333-8606522', NULL, N'0333-8606522', 1),
  (64, N'S-A Campus', N's-a-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Machi Khokhar', N'machi-khokhar', N'Village and PO Machi Khokhar, Tehsil and District Sialkot', N'0345-6750320', N'0341-1411185', N'0341-1411185', 1),
  (65, N'IBEX Campus', N'ibex-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'KM Ashraf Factory Road', N'km-ashraf-factory-road', N'Pull Ace, KM Ashraf Factory Road, Sialkot', N'0322-6551076', NULL, NULL, 1),
  (66, N'Shadiwal Campus', N'shadiwal-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Shadiwal', N'shadiwal', N'Gondal Road, Shadiwal Stop, Shadiwal, Sialkot', N'0322-7463714', NULL, N'0346-6647840', 1),
  (67, N'Abu Bakar Siddiq Campus', N'abu-bakar-siddiq-campus', N'Daska', N'daska', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Lurhiki', N'lurhiki', N'Aimanabad Road, Beside Sheikh Abdul Latif Mosque, Near B.R.B. Canal, Lurhiki, Daska', N'0346-6709300', NULL, NULL, 1),
  (73, N'Muhammadan Campus', N'muhammadan-campus', N'Gujrat', N'gujrat', N'Gujrat', N'gujrat', N'Punjab', N'punjab', N'Mangowal Gharbi', N'mangowal-gharbi', N'Rana Chowk, Sargodha Road, Mangowal Gharbi, Tehsil and District Gujrat', N'0349-0669817', NULL, N'0346-6283249', 1),
  (75, N'Balkasar Campus', N'balkasar-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Balkasar', N'balkasar', N'Bhegowal Road, Balkasar, District Chakwal', N'0332-5781640', N'054-3550123', N'0332-5781640', 1),
  (78, N'Segolabad Campus', N'segolabad-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Segolabad', N'segolabad', N'Main Jhelum Road, Segolabad, District Chakwal', N'0323-5906374', NULL, N'0323-5906374', 1),
  (79, N'Al Sadiq Campus', N'al-sadiq-campus', N'Talagang', N'talagang', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Tehi', N'tehi', N'Tehi, Talagang', NULL, NULL, NULL, 1),
  (80, N'Mangwal Campus', N'mangwal-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Mangwal', N'mangwal', N'Mangwal, Chakwal', NULL, NULL, NULL, 1),
  (81, N'Ameer Pur Mangan Campus', N'ameer-pur-mangan-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Ameer Pur Mangan Chowk', N'ameer-pur-mangan-chowk', N'Ameer Pur Mangan Chowk, Chakwal', N'0333-5004043', N'0333-5913656', NULL, 1),
  (87, N'Minaret Campus', N'minaret-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Shakrial', N'shakrial', N'Near Alnoor Colony, Shakrial, Rawalpindi', N'0306-5118579', N'0334-5622487', NULL, 1),
  (88, N'Sadiqabad Campus', N'sadiqabad-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Sadiqabad', N'sadiqabad', N'Chungi No. 8, Sadiqabad Road, Muslim Town, Sadiqabad, Rawalpindi', N'0306-5118579', N'0334-5622487', NULL, 1),
  (90, N'University Town Campus', N'university-town-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'University Town', N'university-town', N'Street No. 25, University Town, Rawalpindi', N'0332-5000537', NULL, N'0300-5181932', 1),
  (91, N'Crescent Bahria Campus', N'crescent-bahria-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Simly Dam Road, Bhara Kahu, Islamabad', N'0302-5479321', NULL, N'0302-5479321', 1),
  (92, N'Bhara Kahu Campus', N'bhara-kahu-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Murree Road, Bhara Kahu, Islamabad', N'0302-5479321', NULL, N'0302-5479321', 1),
  (93, N'Col. Aman Ullah Road Campus', N'col-aman-ullah-road-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Col. Aman Ullah Road', N'col-aman-ullah-road', N'Col. Aman Ullah Road, Islamabad', N'0311-7722004', NULL, NULL, 1),
  (94, N'Tarali Campus', N'tarali-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Tarali', N'tarali', N'Near Faysal Bank, School Stop, Lehtrar Road, Tarali, Islamabad', N'0316-5045247', N'0315-1570860', N'0315-1570860', 1),
  (95, N'Khanna Campus', N'khanna-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Khanna', N'khanna', N'Street No. 14, Main Aqeel Plaza Road, Garden Town, Khanna, Islamabad', N'0316-5045247', N'0318-5964721', N'0347-5362992', 1),
  (96, N'Chatta Bakhtawar Campus', N'chatta-bakhtawar-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Chatta Bakhtawar', N'chatta-bakhtawar', N'Park Road, Chak Shahzad, Chatta Bakhtawar, Islamabad', N'0315-5262087', N'0316-5045247', N'0318-5372680', 1),
  (97, N'Ali Pur Campus', N'ali-pur-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Nai Abadi', N'nai-abadi', N'Nai Abadi, Rawalpindi', N'0315-5262087', N'0316-5045247', NULL, 1),
  (98, N'Farash Town Campus', N'farash-town-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Farash Town', N'farash-town', N'Main Sultana Foundation Road, Rehman Chowk, Farash Town, Islamabad', N'0315-5262087', NULL, NULL, 1),
  (99, N'Thanda Pani Federal Town Campus', N'thanda-pani-federal-town-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Thanda Pani', N'thanda-pani', N'Federal Town, Thanda Pani, Islamabad', N'0315-5262087', NULL, NULL, 1),
  (100, N'Thanda Pani Royal Homes Campus', N'thanda-pani-royal-homes-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Thanda Pani', N'thanda-pani', N'Royal Homes, Thanda Pani, Islamabad', N'0315-5262087', NULL, NULL, 1),
  (101, N'Sudran Campus', N'sudran-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Ghouri Town', N'ghouri-town', N'Ghouri Town, Islamabad', N'0315-5262087', NULL, NULL, 1),
  (102, N'Jhang Saidan Campus', N'jhang-saidan-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Jhang Saidan', N'jhang-saidan', N'Opposite Qadeer Hockey Ground, Near Sultana Foundation, Main Lethrar Road, Jhang Saidan, Islamabad', N'0301-5120966', NULL, NULL, 1),
  (103, N'Kirpa Campus', N'kirpa-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Kirpa', N'kirpa', N'Japan Dam Road, Kirpa, Islamabad', N'0301-5120966', NULL, N'0333-5815023', 1),
  (104, N'New Mall Bahria Enclave Road Campus', N'new-mall-bahria-enclave-road-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bahria Enclave Road', N'bahria-enclave-road', N'Main Bahria Enclave Road, Islamabad', N'0301-5120966', NULL, N'0333-5815023', 1),
  (106, N'Iqra Campus', N'iqra-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Khanna East', N'khanna-east', N'Phase 1, Main Market, Unique Book Center, Khanna East, Ghori Town, Islamabad', N'0313-5735133', NULL, N'0300-8301900', 1),
  (107, N'Nelore Campus', N'nelore-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Nelore', N'nelore', N'Nelore Post Office, Khas Sarwar Market, Islamabad', N'0331-5195608', NULL, N'0317-5158783', 1),
  (108, N'Tasawer Hussain Campus', N'tasawer-hussain-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chamanabad', N'chamanabad', N'Chamanabad, Near Rohtas Marriage Hall, Masrial Road, Malik Haveli, Rawalpindi', N'0312-9996766', N'0311-5140831', NULL, 1),
  (109, N'Musyari Campus', N'musyari-campus', N'Murree', N'murree', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Musyari', N'musyari', N'Express Way, Musyari, Murree, District Rawalpindi', N'0310-5381041', N'0310-5080133', N'0344-9998645', 1),
  (110, N'Seri Chowk Campus', N'seri-chowk-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Siri Chowk, Bhara Kahu, Islamabad', N'0300-8594048', NULL, N'0309-9755778', 1),
  (111, N'Madina tul Hujjaj Campus', N'madina-tul-hujjaj-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'British Homes', N'british-homes', N'British Homes, Islamabad', N'0333-5167770', NULL, N'0332-5437640', 1),
  (112, N'Gulraiz Campus', N'gulraiz-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Gulraiz Housing Scheme', N'gulraiz-housing-scheme', N'House No. 96-A, Street 5, Phase 6, Gulraiz Housing Scheme, Islamabad', N'0311-5183469', NULL, N'0311-5183469', 1),
  (113, N'Sir Syed Campus', N'sir-syed-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Amirpura', N'amirpura', N'Glass Factory Road, Near Leprosy Hospital, Amirpura, Rawalpindi', N'0302-0517366', NULL, N'0335-0527019', 1),
  (114, N'Asad Memorial Campus', N'asad-memorial-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chakri Road', N'chakri-road', N'Gulshan, Chakri Road, Rawalpindi', N'0302-0517366', NULL, N'0335-0527019', 1),
  (115, N'Multi Campus', N'multi-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'B-17', N'b-17', N'Multi Garden, B-17, Islamabad', N'0310-9191921', NULL, N'0331-5366480', 1),
  (116, N'Abid Hussain Campus', N'abid-hussain-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Alipur Farash', N'alipur-farash', N'Jabbi Chowk, Jagiot Road, Alipur Farash, Islamabad', N'0344-5805150', N'0345-5509075', NULL, 1),
  (117, N'Qasim Campus', N'qasim-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'G-15/2', N'g-15-2', N'House No. 233, Main Double Road No. 1, G-15/2, Islamabad', N'0333-3397317', NULL, N'0333-2276752', 1),
  (118, N'Al Fajar Campus', N'al-fajar-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Ghouri Town', N'ghouri-town', N'Ghouri Town Phase 5, Islamabad', N'0334-7118878', N'0331-2533355', NULL, 1),
  (119, N'Jand Mehlu Campus', N'jand-mehlu-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Jand Mehlu', N'jand-mehlu', N'Post Office Jand Mehlu, Tehsil Gujar Khan, District Rawalpindi', N'0348-5544256', NULL, N'0312-5562474', 1),
  (120, N'Mustafa Campus', N'mustafa-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Lalazar', N'lalazar', N'Tulsa Road, Lalazar, District Rawalpindi', N'0334-5266452', NULL, N'0334-9566566', 1),
  (121, N'Pind Beghwal Campus', N'pind-beghwal-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Pind Beghwal', N'pind-beghwal', N'Pind Beghwal, Islamabad', NULL, NULL, NULL, 0),
  (122, N'Ali Campus', N'ali-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Bhangali', N'bhangali', N'Near PSO Pump, Bhangali, PO Bhangali Gujar, Tehsil Gujar Khan, District Rawalpindi', N'0301-5050726', NULL, N'0301-5050726', 1),
  (123, N'Khudadad Campus', N'khudadad-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Sang', N'sang', N'Sang, Tehsil Gujar Khan, District Rawalpindi', N'0333-5654287', NULL, N'0333-5654287', 1),
  (124, N'Qurtaba Campus', N'qurtaba-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chakbeli Road', N'chakbeli-road', N'Chakbeli Road, Kotla, Tehsil and District Rawalpindi', N'0333-5715224', NULL, N'0333-5715224', 1),
  (125, N'Aliyaan Campus', N'aliyaan-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Gulzar-e-Quaid', N'gulzar-e-quaid', N'Gulzar-e-Quaid, Islamabad', N'0332-5163704', NULL, NULL, 1),
  (126, N'Jhand Campus', N'jhand-campus', N'Jand', N'jand', N'Attock', N'attock', N'Punjab', N'punjab', N'Pindi Kohat Road', N'pindi-kohat-road', N'Pindi Kohat Road, Near Qazi Surgical Hospital, Tehsil Jand, District Attock', N'0345-3727308', NULL, NULL, 1),
  (127, N'City Campus, Jand', N'city-campus-jand', N'Jand', N'jand', N'Attock', N'attock', N'Punjab', N'punjab', N'Makhand Road', N'makhand-road', N'Main Makhand Road, Near Al Habib Bus Stand, Jand, District Attock', N'0333-5736917', N'0301-5120966', NULL, 1),
  (130, N'Subhan Campus', N'subhan-campus', N'Pindi Bhattian', N'pindi-bhattian', N'Hafizabad', N'hafizabad', N'Punjab', N'punjab', N'Lahore Road', N'lahore-road', N'Near Model Town, Lahore Road, Pindi Bhattian, District Hafizabad', N'0300-8840994', NULL, NULL, 1),
  (133, N'Barkaat Model Campus', N'barkaat-model-campus', N'Qadirabad', N'qadirabad', N'Mandi Bahauddin', N'mandi-bahauddin', N'Punjab', N'punjab', N'Phalia Road', N'phalia-road', N'Phalia Road, Qadirabad, Tehsil Phalia, District Mandi Bahauddin', N'0333-5511705', N'054-4786333', N'0333-5511705', 1),
  (135, N'Ahmad Campus', N'ahmad-campus', N'Wan Bhachran', N'wan-bhachran', N'Mianwali', N'mianwali', N'Punjab', N'punjab', N'Wan Bhachran', N'wan-bhachran', N'Near Haji Zar Khan Petrol Pump, Main Mianwali-Sargodha Road, Wan Bhachran, District Mianwali', N'0321-8603577', NULL, NULL, 1),
  (136, N'Nagri Totyal Campus', N'nagri-totyal-campus', N'Nagri Totyal', N'nagri-totyal', N'Abbottabad', N'abbottabad', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Main Bazar', N'main-bazar', N'Main Bazar, Nagri Totyal, Tehsil Lora, District Abbottabad', N'0306-4814740', N'0315-5904590', N'0319-0857154', 1),
  (137, N'Mardan Campus', N'mardan-campus', N'Mardan', N'mardan', N'Mardan', N'mardan', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Sheikh Maltoon Town', N'sheikh-maltoon-town', N'Sector M, Sheikh Maltoon Town, Near Main Gate AWKUM, Toru Road, Mardan', N'0300-5711031', NULL, NULL, 1),
  (139, N'Razar Campus', N'razar-campus', N'Razar', N'razar', N'Swabi', N'swabi', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Qamargai', N'qamargai', N'Main Dagai Road, Qamargai, Tehsil Razar, District Swabi', N'0331-8878194', NULL, N'0317-9939188', 1),
  (140, N'Thana Campus', N'thana-campus', N'Thana', N'thana', N'Malakand', N'malakand', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Thana', N'thana', N'Main Bypass Road, Near Green Hill CNG, Mohallah Gulbaba, Post Office Thana, Tehsil Batkhela, District Malakand', N'0313-9600796', NULL, NULL, 1);

-- Campuses already on the website (by city and web address). show = 1: hidden until now, shown from now on.
-- name / address: NULL keeps the website's own; phones: NULL keeps the website's own.
DECLARE @e TABLE (row_no INT, city_slug NVARCHAR(120), slug NVARCHAR(120), show BIT, name NVARCHAR(150), address NVARCHAR(300),
                  phone NVARCHAR(20), phone_alt NVARCHAR(20), whatsapp NVARCHAR(20));
INSERT INTO @e VALUES
  (1, N'lahore', N'garhi-shahu-campus', 0, NULL, NULL, N'0333-4121418', N'042-36317184', N'0324-4853911'),
  (8, N'lahore', N'angoori-bagh-campus', 0, NULL, NULL, N'0321-4765797', N'042-36810343', N'0321-4765797'),
  (9, N'lahore', N'faisal-town-campus', 0, NULL, NULL, N'0308-4077202', N'042-35161555', N'0335-4930146'),
  (10, N'lahore', N'salamatpura-campus', 0, NULL, N'Machine Wala Stop, Near Moman Pura Exchange, G.T. Road, Lahore', N'0321-4387645', N'042-36545582', N'0321-4387645'),
  (11, N'lahore', N'township-campus', 1, NULL, NULL, N'0336-4173459', N'042-35125900', N'0336-4173459'),
  (12, N'lahore', N'mughalpura-campus', 0, NULL, NULL, N'0300-9426615', N'042-36881109', N'0321-9496975'),
  (13, N'lahore', N'marghazar-colony-campus', 0, NULL, NULL, N'0321-4967750', N'042-35972919', N'0321-4776243'),
  (14, N'lahore', N'sultan-pura-campus', 0, NULL, NULL, N'0333-4246404', N'0321-4074202', N'0321-4074202'),
  (15, N'lahore', N'libya-town-campus', 0, NULL, NULL, N'0315-4164936', N'0302-4064936', N'0315-4164936'),
  (16, N'lahore', N'shahdara-campus', 0, NULL, NULL, N'0336-4122468', N'0321-4200188', N'0303-8927353'),
  (17, N'lahore', N'zubaida-park-campus', 0, NULL, NULL, N'0321-6662637', N'0334-6662637', N'0321-6662637'),
  (18, N'lahore', N'ittefaq-town-campus', 0, NULL, N'Chairman Plaza, Near Sheikh Chowk, Fazal Block, Ittefaq Town, Lahore', N'0321-6662637', N'0333-6662779', N'0301-4475566'),
  (19, N'lahore', N'khuda-bukhsh-society-campus', 0, NULL, NULL, N'0300-7882408', N'042-37169116', N'0300-4137312'),
  (20, N'lahore', N'chung-campus', 0, NULL, NULL, N'0307-4094848', N'0307-7703036', N'0307-4094848'),
  (21, N'lahore', N'mahmood-booti-campus', 0, NULL, NULL, N'0315-4999156', NULL, NULL),
  (24, N'sheikhupura', N'sheikhupura-campus', 0, NULL, N'Stadium Park, Opposite Joy Land, Sheikhupura City', N'0300-4400877', N'056-3546589', N'0300-4400877'),
  (25, N'ferozwala', N'roshan-canal-gardens-campus', 0, NULL, NULL, N'0333-4471240', N'0305-7602241', N'0305-7602241'),
  (26, N'sheikhupura', N'sharaqpur-road-campus', 0, NULL, NULL, N'0324-7724181', N'056-3791333', N'0300-9652651'),
  (28, N'sheikhupura', N'housing-colony-campus', 0, NULL, N'188-K, Khan Colony, Near Masomia Masjid, Main Lahore Road, Sheikhupura', N'0300-8854514', N'0308-3666771', N'0300-8854514'),
  (29, N'bhikhi', N'bhikhi-campus', 0, NULL, NULL, N'0333-0486162', N'0301-7047471', N'0333-4326578'),
  (32, N'warburton', N'warburton-campus', 0, NULL, N'Town Committee Road, Mandi Warburton, District Nankana Sahib', N'0332-4007947', NULL, NULL),
  (34, N'ferozwala', N'ferozwala-campus', 0, NULL, NULL, N'0334-8061124', N'0346-4441005', NULL),
  (35, N'buchiki', N'buchiki-campus', 1, NULL, NULL, N'0321-4243444', N'056-2721100', N'0306-4608408'),
  (37, N'farooqabad', N'farooqabad-campus', 0, NULL, NULL, N'0300-4675909', N'056-3877225', N'0303-2565003'),
  (40, N'manawala', N'manawala-campus', 0, NULL, N'Near Telephone Exchange, Manawala, District Sheikhupura', N'0300-8689604', N'056-3771717', N'0300-8689604'),
  (42, N'halla', N'halla-campus', 0, NULL, NULL, N'0300-8491396', NULL, NULL),
  (46, N'gujranwala', N'gondlanwala-campus', 0, NULL, NULL, N'0346-6005655', N'0344-6005655', N'0333-8605634'),
  (47, N'wazirabad', N'kalaskay-campus', 0, NULL, NULL, N'0300-6421419', NULL, N'0300-6421419'),
  (48, N'gujranwala', N'arfat-colony-campus', 0, NULL, NULL, N'0333-8166058', NULL, N'0333-8166058'),
  (51, N'gujranwala', N'satellite-town-campus-gujranwala', 0, NULL, NULL, N'0300-6317072', NULL, N'0316-8800099'),
  (52, N'narowal', N'narowal-campus', 0, NULL, NULL, N'0332-5556799', N'0542-411119', N'0300-7779131'),
  (53, N'shakargarh', N'shakargarh-campus', 0, NULL, NULL, N'0300-7774847', N'0300-8717508', N'0300-7774847'),
  (56, N'sambrial', N'sambrial-campus', 0, NULL, NULL, N'0321-9668587', N'052-6523533', N'0335-4254779'),
  (57, N'sialkot', N'kashmiri-bazar-campus', 0, NULL, NULL, N'0333-8632727', N'0331-1411013', NULL),
  (58, N'sialkot', N'khadim-ali-road-campus', 1, NULL, N'Near Mian G Restaurant, Khadim Ali Road, Sialkot', N'0333-8632728', N'052-4301006', NULL),
  (59, N'begowala', N'begowala-campus', 0, NULL, NULL, N'0345-6729028', NULL, N'0345-6729028'),
  (60, N'sialkot', N'bharth-campus', 0, NULL, NULL, N'0333-8661901', N'0335-0040103', N'0332-8637566'),
  (61, N'sialkot', N'khrota-syedan-campus', 0, NULL, N'Main Bazar, Near MCB Bank, Masjid Zia-e-Karam, Kharota Syedan, Sialkot', N'0344-6337338', N'0310-7150686', N'0344-6337338'),
  (62, N'pasrur', N'pasrur-campus', 0, NULL, N'Satrah Chowk, Pasrur, Sialkot', N'0336-0112210', N'0300-7170280', N'0336-0112210'),
  (68, N'fatehpur', N'fatehpur-campus', 0, NULL, NULL, N'0300-6208614', N'0335-4032015', N'0345-4457498'),
  (69, N'gujrat', N'service-morr-campus', 0, NULL, NULL, N'0321-6240407', N'053-3515288', N'0333-0440886'),
  (70, N'gujrat', N'dolat-nagar-campus', 0, NULL, N'Majra Pulli, Bhimber Road, Dolat Nagar, Near Karachi Grand Marquee, Gujrat', N'0343-8498591', NULL, N'0370-4267121'),
  (71, N'karianwala', N'karianwala-campus', 0, NULL, NULL, N'0300-6280047', N'0331-6226782', N'0300-6280047'),
  (72, N'gujrat', N'kunjah-road-campus', 1, NULL, NULL, N'0302-6244985', NULL, NULL),
  (74, N'chakwal', N'allied-park-campus', 0, NULL, NULL, N'0332-5781640', N'054-3550123', N'0332-5781640'),
  (76, N'chakwal', N'girls-college-road-campus', 0, NULL, NULL, N'0332-5781640', NULL, NULL),
  (77, N'choa-saidan-shah', N'choa-saidan-shah-campus', 0, NULL, NULL, N'0543-579187', N'0345-5775552', N'0345-5775552'),
  (82, N'rawalpindi', N'eidgah-road-campus', 0, NULL, N'P/255 Asghar Mall Scheme, Near Halal Masjid, Rawalpindi', N'0300-9658583', N'051-5533549', N'0300-9658583'),
  (83, N'islamabad', N'barma-town-campus', 0, NULL, NULL, N'0306-5456605', N'051-2617139', N'0306-5456605'),
  (84, N'islamabad', N'i-10-campus', 0, NULL, N'House No. 15, Main Sohni Road, I-10/4, Islamabad', N'0336-5530521', N'0334-1503920', N'0300-5110553'),
  (85, N'islamabad', N'soan-garden-campus', 0, NULL, NULL, N'0300-5211523', N'0332-5751558', NULL),
  (86, N'islamabad', N'koral-campus', 0, NULL, NULL, N'0306-5118579', N'0334-5622487', N'0308-5034262'),
  (89, N'rawalpindi', N'pirwadhai-campus', 0, NULL, NULL, N'0332-5000537', N'051-5473783', N'0300-5181932'),
  (105, N'rawalpindi', N'khayaban-e-sir-syed-campus', 0, N'Al-Qalam / Khayaban-e-Sir Syed Campus', N'House No. 181-C, Sector 1, Street Khayaban-e-Sir Syed, Rawalpindi', N'0334-5775722', NULL, NULL),
  (128, N'chaway-wala', N'chaway-wala-campus', 0, NULL, NULL, N'0300-3929088', N'0300-8609556', N'0300-8609556'),
  (129, N'silanwali', N'silanwali-campus', 0, NULL, NULL, N'0345-8700122', N'048-6532210', N'0349-0788609'),
  (131, N'hafizabad', N'hafizabad-campus', 0, NULL, NULL, N'0333-8524043', NULL, N'0333-8524043'),
  (132, N'karachi', N'karachi-campus', 0, NULL, NULL, N'0333-4969284', N'021-32043882', N'0333-4969284'),
  (134, N'quaidabad', N'quaidabad-campus', 0, NULL, NULL, N'0301-6342254', NULL, N'0301-6342254'),
  (138, N'mansehra', N'mansehra-campus', 0, NULL, NULL, N'0307-4257198', NULL, NULL);

-- Regions
INSERT INTO dbo.regions (name, slug, sort_order)
SELECT DISTINCT x.region, x.region_slug, 0
FROM @c x
WHERE NOT EXISTS (SELECT 1 FROM dbo.regions r WHERE r.slug = x.region_slug);

-- Districts
INSERT INTO dbo.districts (region_id, name, slug, sort_order)
SELECT r.id, d.district, d.district_slug, 0
FROM (SELECT DISTINCT district, district_slug, region_slug FROM @c) d
JOIN dbo.regions r ON r.slug = d.region_slug
WHERE NOT EXISTS (SELECT 1 FROM dbo.districts x WHERE x.slug = d.district_slug);

-- Cities (an existing city, such as Lahore or Islamabad, is used as it is)
INSERT INTO dbo.cities (region_id, district_id, name, slug, sort_order)
SELECT d.region_id, d.id, c.city, c.city_slug, 0
FROM (SELECT DISTINCT city, city_slug, district_slug FROM @c) c
JOIN dbo.districts d ON d.slug = c.district_slug
WHERE NOT EXISTS (SELECT 1 FROM dbo.cities x WHERE x.slug = c.city_slug OR x.name = c.city);

-- Existing cities that have no district or region yet get them.
UPDATE ci SET district_id = COALESCE(ci.district_id, d.id), region_id = COALESCE(ci.region_id, d.region_id), updated_at = SYSDATETIMEOFFSET()
FROM dbo.cities ci
JOIN (SELECT DISTINCT city, city_slug, district_slug FROM @c) c ON ci.slug = c.city_slug OR ci.name = c.city
JOIN dbo.districts d ON d.slug = c.district_slug
WHERE ci.district_id IS NULL OR ci.region_id IS NULL;

-- New campuses (a campus that already exists in the same city with the same web address or name is skipped)
INSERT INTO dbo.branches (city_id, name, slug, area, area_slug, address_line, phone, phone_alt, whatsapp, status,
                          is_published, published_at, admission_status, sort_order, head_office)
SELECT ci.id, c.name, c.slug, c.area, c.area_slug, c.address, c.phone, c.phone_alt, c.whatsapp, N'active', c.published,
       CASE WHEN c.published = 1 THEN SYSDATETIMEOFFSET() END, N'contact_campus', c.row_no, N'lahore'
FROM @c c
CROSS APPLY (SELECT TOP 1 x.id FROM dbo.cities x WHERE x.slug = c.city_slug OR x.name = c.city
             ORDER BY CASE WHEN x.slug = c.city_slug THEN 0 ELSE 1 END, x.created_at) ci
WHERE NOT EXISTS (SELECT 1 FROM dbo.branches b WHERE b.city_id = ci.id AND (b.slug = c.slug OR b.name = c.name) AND b.deleted_at IS NULL);
DECLARE @added INT = @@ROWCOUNT, @listed INT = (SELECT COUNT(*) FROM @c);
PRINT CONCAT(N'New campuses added: ', @added, N' of ', @listed);

-- Campuses already on the website: Lahore Head Office, the list's order and phones; hidden ones confirmed by the list are shown.
-- A campus archived in the admin panel stays archived.
UPDATE b SET head_office = N'lahore', sort_order = e.row_no,
       is_published = CASE WHEN e.show = 1 AND b.archived_at IS NULL THEN 1 ELSE b.is_published END,
       published_at = CASE WHEN e.show = 1 AND b.archived_at IS NULL AND b.is_published = 0 THEN SYSDATETIMEOFFSET() ELSE b.published_at END,
       name = COALESCE(e.name, b.name), address_line = COALESCE(e.address, b.address_line),
       phone = COALESCE(e.phone, b.phone), phone_alt = COALESCE(e.phone_alt, b.phone_alt), whatsapp = COALESCE(e.whatsapp, b.whatsapp),
       updated_at = SYSDATETIMEOFFSET()
FROM dbo.branches b
JOIN dbo.cities ci ON ci.id = b.city_id
JOIN @e e ON e.city_slug = ci.slug AND e.slug = b.slug
WHERE b.deleted_at IS NULL;
DECLARE @marked INT = @@ROWCOUNT, @known INT = (SELECT COUNT(*) FROM @e);
PRINT CONCAT(N'Existing campuses marked: ', @marked, N' of ', @known);

INSERT INTO dbo.schema_migrations (id) VALUES (N'29_lahore_office_campuses');
COMMIT TRANSACTION;
PRINT N'29_lahore_office_campuses applied.';
GO
SET NOEXEC OFF;
GO
