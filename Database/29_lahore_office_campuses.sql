-- =============================================================================
-- THE ARQAM SCHOOLS: CAMPUSES OF THE LAHORE HEAD OFFICE (29 December 2026)
-- Run after 28. Safe to run twice: it records itself in dbo.schema_migrations.
--
-- Source: "The Arqam Schools (NWA's) Operated by Lahore Office" list (file "NWAs Final Mar 2026",
-- header "updated on 15-Oct 2025"), sent by the owner on 29 December 2026 for the website.
-- The list has 140 campuses (serial 125 is printed twice). Each was compared with the website:
--   * 59 are already on the website. They are marked as Lahore Head Office campuses and put in the
--     list's order. 4 of them were hidden until confirmed (Township, Lahore; Buchiki; Khadim Ali Road,
--     Sialkot; Kunjah Road, Gujrat): the list confirms them, so they are now shown. Their names,
--     addresses and phones are NOT changed (differences are reported to the owner separately), except the
--     Khadim Ali Road address, which the list gives in full.
--   * 80 are new and are added, marked as Lahore Head Office campuses, in the list's order.
--     Pind Beghwal Campus is added HIDDEN: the list gives no address or phone.
--   * 1 (Al-Qalam Campus, Khayaban-e-Sir Syed, Rawalpindi) is NOT added: the website has a campus in
--     the same street with another house number and phone. Waiting for the owner.
-- New campuses get NO phone number yet: the numbers in the list belong to named directors and principals,
-- and the owner has not yet said they may be published. Add them in the admin panel or in a later script.
-- New names come from the list without "TAS" in front; they can be changed in the admin panel.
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
                  area NVARCHAR(120), area_slug NVARCHAR(120), address NVARCHAR(300), published BIT);
INSERT INTO @c VALUES
  (2, N'Ayat Campus', N'ayat-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Gohray Shah', N'gohray-shah', N'Gohray Shah, Lahore', 1),
  (3, N'Minahil Campus', N'minahil-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Dharampura', N'dharampura', N'Dharampura, Lahore', 1),
  (4, N'Habib Ullah Road Campus', N'habib-ullah-road-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Habib Ullah Road', N'habib-ullah-road', N'Habib Ullah Road, Lahore', 1),
  (5, N'Cobacha Pathak Campus', N'cobacha-pathak-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Cobacha Pathak', N'cobacha-pathak', N'Cobacha Pathak, Lahore', 1),
  (6, N'Model Campus', N'model-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Canal Bank Housing Scheme', N'canal-bank-housing-scheme', N'163 Tufail Block, Canal Bank Housing Scheme, Lahore', 1),
  (7, N'Sahar Campus', N'sahar-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Begumpura', N'begumpura', N'Begumpura, Lahore', 1),
  (22, N'Kahana Campus', N'kahana-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Kahana Nau', N'kahana-nau', N'Gate No. 2, Emmad Garden, Kahana Nau, Ferozepur Road, Tehsil Model Town, Lahore', 1),
  (23, N'Sir Syed Campus', N'sir-syed-campus', N'Lahore', N'lahore', N'Lahore', N'lahore', N'Punjab', N'punjab', N'Township', N'township', N'House No. 732, Block A1, Township, Lahore', 1),
  (27, N'Muhammad Campus', N'muhammad-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Jioun Pura', N'jioun-pura', N'Jioun Pura, Sheikhupura', 1),
  (30, N'Umer Campus', N'umer-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Umer Town', N'umer-town', N'Umer Town, Chitty Kothy Road, Sheikhupura', 1),
  (31, N'Elite Campus', N'elite-campus', N'Nankana Sahib', N'nankana-sahib', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Shora Kothi Road', N'shora-kothi-road', N'Main Shora Kothi Road, Behind NADRA Office, Nankana Sahib', 1),
  (33, N'Saeed Campus', N'saeed-campus', N'Sheikhupura', N'sheikhupura', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Sharaqpur Road', N'sharaqpur-road', N'Near Pani Wali Tanki, Sharaqpur Road, Sheikhupura', 1),
  (36, N'Aala Campus', N'aala-campus', N'Bhara Ghar', N'bhara-ghar', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Khawaja Town', N'khawaja-town', N'Khawaja Town, Bhara Ghar, District Nankana Sahib', 1),
  (38, N'Shah Campus', N'shah-campus', N'Mor Kunda', N'mor-kunda', N'Nankana Sahib', N'nankana-sahib', N'Punjab', N'punjab', N'Mor Kunda', N'mor-kunda', N'Mor Kunda, District Nankana Sahib', 1),
  (39, N'Jinnah Campus', N'jinnah-campus', N'Feroz Wattwan', N'feroz-wattwan', N'Sheikhupura', N'sheikhupura', N'Punjab', N'punjab', N'Maki Road', N'maki-road', N'Near Lucky Pump, Maki Road, Feroz Wattwan, Tehsil and District Sheikhupura', 1),
  (41, N'Rainbow Campus', N'rainbow-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'College Road', N'college-road', N'Old Megha Road, College Road, Pattoki, District Kasur', 1),
  (43, N'Hanjrai Kalan Campus', N'hanjrai-kalan-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'Hanjrai Kalan', N'hanjrai-kalan', N'Post Office Khas, Hanjrai Kalan, Tehsil Pattoki, District Kasur', 1),
  (44, N'Allama Iqbal Campus', N'allama-iqbal-campus', N'Pattoki', N'pattoki', N'Kasur', N'kasur', N'Punjab', N'punjab', N'Shekham', N'shekham', N'Hallah Road, Village Shekham, Tehsil Pattoki, District Kasur', 1),
  (45, N'Misali Campus', N'misali-campus', N'Nowshera Virkan', N'nowshera-virkan', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Matto Bhaikey Road', N'matto-bhaikey-road', N'Matto Bhaikey Road, Nowshera Virkan, District Gujranwala', 1),
  (49, N'Kangniwala Campus', N'kangniwala-campus', N'Gujranwala', N'gujranwala', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Kangniwala', N'kangniwala', N'Beside Sardar Family Hospital, Kangniwala, G.T. Road, Gujranwala', 1),
  (50, N'Abu Bakar Campus', N'abu-bakar-campus', N'Gujranwala', N'gujranwala', N'Gujranwala', N'gujranwala', N'Punjab', N'punjab', N'Asad Colony', N'asad-colony', N'Asad Colony, Makki Road, Gujranwala', 1),
  (54, N'Ikhlaspur Campus', N'ikhlaspur-campus', N'Shakargarh', N'shakargarh', N'Narowal', N'narowal', N'Punjab', N'punjab', N'Ikhlaspur', N'ikhlaspur', N'PO Ikhlaspur, Tehsil Shakargarh, District Narowal', 1),
  (55, N'Ahmad Campus', N'ahmad-campus', N'Shakargarh', N'shakargarh', N'Narowal', N'narowal', N'Punjab', N'punjab', N'Baroti', N'baroti', N'Baroti, Shakargarh', 1),
  (63, N'Abu Bakar Campus', N'abu-bakar-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Gohadpur', N'gohadpur', N'Muslim Town, Hunterpura Road, Gohadpur, Sialkot', 1),
  (64, N'S-A Campus', N's-a-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Machi Khokhar', N'machi-khokhar', N'Village and PO Machi Khokhar, Tehsil and District Sialkot', 1),
  (65, N'IBEX Campus', N'ibex-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'KM Ashraf Factory Road', N'km-ashraf-factory-road', N'Pull Ace, KM Ashraf Factory Road, Sialkot', 1),
  (66, N'Shadiwal Campus', N'shadiwal-campus', N'Sialkot', N'sialkot', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Shadiwal', N'shadiwal', N'Gondal Road, Shadiwal Stop, Shadiwal, Sialkot', 1),
  (67, N'Abu Bakar Siddiq Campus', N'abu-bakar-siddiq-campus', N'Daska', N'daska', N'Sialkot', N'sialkot', N'Punjab', N'punjab', N'Lurhiki', N'lurhiki', N'Aimanabad Road, Beside Sheikh Abdul Latif Mosque, Near B.R.B. Canal, Lurhiki, Daska', 1),
  (73, N'Muhammadan Campus', N'muhammadan-campus', N'Gujrat', N'gujrat', N'Gujrat', N'gujrat', N'Punjab', N'punjab', N'Mangowal Gharbi', N'mangowal-gharbi', N'Rana Chowk, Sargodha Road, Mangowal Gharbi, Tehsil and District Gujrat', 1),
  (75, N'Balkasar Campus', N'balkasar-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Balkasar', N'balkasar', N'Bhegowal Road, Balkasar, District Chakwal', 1),
  (78, N'Segolabad Campus', N'segolabad-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Segolabad', N'segolabad', N'Main Jhelum Road, Segolabad, District Chakwal', 1),
  (79, N'Al Sadiq Campus', N'al-sadiq-campus', N'Talagang', N'talagang', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Tehi', N'tehi', N'Tehi, Talagang', 1),
  (80, N'Mangwal Campus', N'mangwal-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Mangwal', N'mangwal', N'Mangwal, Chakwal', 1),
  (81, N'Ameer Pur Mangan Campus', N'ameer-pur-mangan-campus', N'Chakwal', N'chakwal', N'Chakwal', N'chakwal', N'Punjab', N'punjab', N'Ameer Pur Mangan Chowk', N'ameer-pur-mangan-chowk', N'Ameer Pur Mangan Chowk, Chakwal', 1),
  (87, N'Minaret Campus', N'minaret-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Shakrial', N'shakrial', N'Near Alnoor Colony, Shakrial, Rawalpindi', 1),
  (88, N'Sadiqabad Campus', N'sadiqabad-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Sadiqabad', N'sadiqabad', N'Chungi No. 8, Sadiqabad Road, Muslim Town, Sadiqabad, Rawalpindi', 1),
  (90, N'University Town Campus', N'university-town-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'University Town', N'university-town', N'Street No. 25, University Town, Rawalpindi', 1),
  (91, N'Crescent Bahria Campus', N'crescent-bahria-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Simly Dam Road, Bhara Kahu, Islamabad', 1),
  (92, N'Bhara Kahu Campus', N'bhara-kahu-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Murree Road, Bhara Kahu, Islamabad', 1),
  (93, N'Col. Aman Ullah Road Campus', N'col-aman-ullah-road-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Col. Aman Ullah Road', N'col-aman-ullah-road', N'Col. Aman Ullah Road, Islamabad', 1),
  (94, N'Tarali Campus', N'tarali-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Tarali', N'tarali', N'Near Faysal Bank, School Stop, Lehtrar Road, Tarali, Islamabad', 1),
  (95, N'Khanna Campus', N'khanna-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Khanna', N'khanna', N'Street No. 14, Main Aqeel Plaza Road, Garden Town, Khanna, Islamabad', 1),
  (96, N'Chatta Bakhtawar Campus', N'chatta-bakhtawar-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Chatta Bakhtawar', N'chatta-bakhtawar', N'Park Road, Chak Shahzad, Chatta Bakhtawar, Islamabad', 1),
  (97, N'Ali Pur Campus', N'ali-pur-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Nai Abadi', N'nai-abadi', N'Nai Abadi, Rawalpindi', 1),
  (98, N'Farash Town Campus', N'farash-town-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Farash Town', N'farash-town', N'Main Sultana Foundation Road, Rehman Chowk, Farash Town, Islamabad', 1),
  (99, N'Thanda Pani Federal Town Campus', N'thanda-pani-federal-town-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Thanda Pani', N'thanda-pani', N'Federal Town, Thanda Pani, Islamabad', 1),
  (100, N'Thanda Pani Royal Homes Campus', N'thanda-pani-royal-homes-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Thanda Pani', N'thanda-pani', N'Royal Homes, Thanda Pani, Islamabad', 1),
  (101, N'Sudran Campus', N'sudran-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Ghouri Town', N'ghouri-town', N'Ghouri Town, Islamabad', 1),
  (102, N'Jhang Saidan Campus', N'jhang-saidan-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Jhang Saidan', N'jhang-saidan', N'Opposite Qadeer Hockey Ground, Near Sultana Foundation, Main Lethrar Road, Jhang Saidan, Islamabad', 1),
  (103, N'Kirpa Campus', N'kirpa-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Kirpa', N'kirpa', N'Japan Dam Road, Kirpa, Islamabad', 1),
  (104, N'New Mall Bahria Enclave Road Campus', N'new-mall-bahria-enclave-road-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bahria Enclave Road', N'bahria-enclave-road', N'Main Bahria Enclave Road, Islamabad', 1),
  (106, N'Iqra Campus', N'iqra-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Khanna East', N'khanna-east', N'Phase 1, Main Market, Unique Book Center, Khanna East, Ghori Town, Islamabad', 1),
  (107, N'Nelore Campus', N'nelore-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Nelore', N'nelore', N'Nelore Post Office, Khas Sarwar Market, Islamabad', 1),
  (108, N'Tasawer Hussain Campus', N'tasawer-hussain-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chamanabad', N'chamanabad', N'Chamanabad, Near Rohtas Marriage Hall, Masrial Road, Malik Haveli, Rawalpindi', 1),
  (109, N'Musyari Campus', N'musyari-campus', N'Murree', N'murree', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Musyari', N'musyari', N'Express Way, Musyari, Murree, District Rawalpindi', 1),
  (110, N'Seri Chowk Campus', N'seri-chowk-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Bhara Kahu', N'bhara-kahu', N'Siri Chowk, Bhara Kahu, Islamabad', 1),
  (111, N'Madina tul Hujjaj Campus', N'madina-tul-hujjaj-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'British Homes', N'british-homes', N'British Homes, Islamabad', 1),
  (112, N'Gulraiz Campus', N'gulraiz-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Gulraiz Housing Scheme', N'gulraiz-housing-scheme', N'House No. 96-A, Street 5, Phase 6, Gulraiz Housing Scheme, Islamabad', 1),
  (113, N'Sir Syed Campus', N'sir-syed-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Amirpura', N'amirpura', N'Glass Factory Road, Near Leprosy Hospital, Amirpura, Rawalpindi', 1),
  (114, N'Asad Memorial Campus', N'asad-memorial-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chakri Road', N'chakri-road', N'Gulshan, Chakri Road, Rawalpindi', 1),
  (115, N'Multi Campus', N'multi-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'B-17', N'b-17', N'Multi Garden, B-17, Islamabad', 1),
  (116, N'Abid Hussain Campus', N'abid-hussain-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Alipur Farash', N'alipur-farash', N'Jabbi Chowk, Jagiot Road, Alipur Farash, Islamabad', 1),
  (117, N'Qasim Campus', N'qasim-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'G-15/2', N'g-15-2', N'House No. 233, Main Double Road No. 1, G-15/2, Islamabad', 1),
  (118, N'Al Fajar Campus', N'al-fajar-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Ghouri Town', N'ghouri-town', N'Ghouri Town Phase 5, Islamabad', 1),
  (119, N'Jand Mehlu Campus', N'jand-mehlu-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Jand Mehlu', N'jand-mehlu', N'Post Office Jand Mehlu, Tehsil Gujar Khan, District Rawalpindi', 1),
  (120, N'Mustafa Campus', N'mustafa-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Lalazar', N'lalazar', N'Tulsa Road, Lalazar, District Rawalpindi', 1),
  (121, N'Pind Beghwal Campus', N'pind-beghwal-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Pind Beghwal', N'pind-beghwal', N'Pind Beghwal, Islamabad', 0),
  (122, N'Ali Campus', N'ali-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Bhangali', N'bhangali', N'Near PSO Pump, Bhangali, PO Bhangali Gujar, Tehsil Gujar Khan, District Rawalpindi', 1),
  (123, N'Khudadad Campus', N'khudadad-campus', N'Gujar Khan', N'gujar-khan', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Sang', N'sang', N'Sang, Tehsil Gujar Khan, District Rawalpindi', 1),
  (124, N'Qurtaba Campus', N'qurtaba-campus', N'Rawalpindi', N'rawalpindi', N'Rawalpindi', N'rawalpindi', N'Punjab', N'punjab', N'Chakbeli Road', N'chakbeli-road', N'Chakbeli Road, Kotla, Tehsil and District Rawalpindi', 1),
  (125, N'Aliyaan Campus', N'aliyaan-campus', N'Islamabad', N'islamabad', N'Islamabad', N'islamabad', N'Islamabad Capital Territory', N'islamabad-capital-territory', N'Gulzar-e-Quaid', N'gulzar-e-quaid', N'Gulzar-e-Quaid, Islamabad', 1),
  (126, N'Jhand Campus', N'jhand-campus', N'Jand', N'jand', N'Attock', N'attock', N'Punjab', N'punjab', N'Pindi Kohat Road', N'pindi-kohat-road', N'Pindi Kohat Road, Near Qazi Surgical Hospital, Tehsil Jand, District Attock', 1),
  (127, N'City Campus, Jand', N'city-campus-jand', N'Jand', N'jand', N'Attock', N'attock', N'Punjab', N'punjab', N'Makhand Road', N'makhand-road', N'Main Makhand Road, Near Al Habib Bus Stand, Jand, District Attock', 1),
  (130, N'Subhan Campus', N'subhan-campus', N'Pindi Bhattian', N'pindi-bhattian', N'Hafizabad', N'hafizabad', N'Punjab', N'punjab', N'Lahore Road', N'lahore-road', N'Near Model Town, Lahore Road, Pindi Bhattian, District Hafizabad', 1),
  (133, N'Barkaat Model Campus', N'barkaat-model-campus', N'Qadirabad', N'qadirabad', N'Mandi Bahauddin', N'mandi-bahauddin', N'Punjab', N'punjab', N'Phalia Road', N'phalia-road', N'Phalia Road, Qadirabad, Tehsil Phalia, District Mandi Bahauddin', 1),
  (135, N'Ahmad Campus', N'ahmad-campus', N'Wan Bhachran', N'wan-bhachran', N'Mianwali', N'mianwali', N'Punjab', N'punjab', N'Wan Bhachran', N'wan-bhachran', N'Near Haji Zar Khan Petrol Pump, Main Mianwali-Sargodha Road, Wan Bhachran, District Mianwali', 1),
  (136, N'Nagri Totyal Campus', N'nagri-totyal-campus', N'Nagri Totyal', N'nagri-totyal', N'Abbottabad', N'abbottabad', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Main Bazar', N'main-bazar', N'Main Bazar, Nagri Totyal, Tehsil Lora, District Abbottabad', 1),
  (137, N'Mardan Campus', N'mardan-campus', N'Mardan', N'mardan', N'Mardan', N'mardan', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Sheikh Maltoon Town', N'sheikh-maltoon-town', N'Sector M, Sheikh Maltoon Town, Near Main Gate AWKUM, Toru Road, Mardan', 1),
  (139, N'Razar Campus', N'razar-campus', N'Razar', N'razar', N'Swabi', N'swabi', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Qamargai', N'qamargai', N'Main Dagai Road, Qamargai, Tehsil Razar, District Swabi', 1),
  (140, N'Thana Campus', N'thana-campus', N'Thana', N'thana', N'Malakand', N'malakand', N'Khyber Pakhtunkhwa', N'khyber-pakhtunkhwa', N'Thana', N'thana', N'Main Bypass Road, Near Green Hill CNG, Mohallah Gulbaba, Post Office Thana, Tehsil Batkhela, District Malakand', 1);

-- Campuses already on the website (by city and web address). show = 1: hidden until now, shown from now on.
DECLARE @e TABLE (row_no INT, city_slug NVARCHAR(120), slug NVARCHAR(120), show BIT, address NVARCHAR(300));
INSERT INTO @e VALUES
  (1, N'lahore', N'garhi-shahu-campus', 0, NULL),
  (8, N'lahore', N'angoori-bagh-campus', 0, NULL),
  (9, N'lahore', N'faisal-town-campus', 0, NULL),
  (10, N'lahore', N'salamatpura-campus', 0, NULL),
  (11, N'lahore', N'township-campus', 1, NULL),
  (12, N'lahore', N'mughalpura-campus', 0, NULL),
  (13, N'lahore', N'marghazar-colony-campus', 0, NULL),
  (14, N'lahore', N'sultan-pura-campus', 0, NULL),
  (15, N'lahore', N'libya-town-campus', 0, NULL),
  (16, N'lahore', N'shahdara-campus', 0, NULL),
  (17, N'lahore', N'zubaida-park-campus', 0, NULL),
  (18, N'lahore', N'ittefaq-town-campus', 0, NULL),
  (19, N'lahore', N'khuda-bukhsh-society-campus', 0, NULL),
  (20, N'lahore', N'chung-campus', 0, NULL),
  (21, N'lahore', N'mahmood-booti-campus', 0, NULL),
  (24, N'sheikhupura', N'sheikhupura-campus', 0, NULL),
  (25, N'ferozwala', N'roshan-canal-gardens-campus', 0, NULL),
  (26, N'sheikhupura', N'sharaqpur-road-campus', 0, NULL),
  (28, N'sheikhupura', N'housing-colony-campus', 0, NULL),
  (29, N'bhikhi', N'bhikhi-campus', 0, NULL),
  (32, N'warburton', N'warburton-campus', 0, NULL),
  (34, N'ferozwala', N'ferozwala-campus', 0, NULL),
  (35, N'buchiki', N'buchiki-campus', 1, NULL),
  (37, N'farooqabad', N'farooqabad-campus', 0, NULL),
  (40, N'manawala', N'manawala-campus', 0, NULL),
  (42, N'halla', N'halla-campus', 0, NULL),
  (46, N'gujranwala', N'gondlanwala-campus', 0, NULL),
  (47, N'wazirabad', N'kalaskay-campus', 0, NULL),
  (48, N'gujranwala', N'arfat-colony-campus', 0, NULL),
  (51, N'gujranwala', N'satellite-town-campus-gujranwala', 0, NULL),
  (52, N'narowal', N'narowal-campus', 0, NULL),
  (53, N'shakargarh', N'shakargarh-campus', 0, NULL),
  (56, N'sambrial', N'sambrial-campus', 0, NULL),
  (57, N'sialkot', N'kashmiri-bazar-campus', 0, NULL),
  (58, N'sialkot', N'khadim-ali-road-campus', 1, N'Near Mian G Restaurant, Khadim Ali Road, Sialkot'),
  (59, N'begowala', N'begowala-campus', 0, NULL),
  (60, N'sialkot', N'bharth-campus', 0, NULL),
  (61, N'sialkot', N'khrota-syedan-campus', 0, NULL),
  (62, N'pasrur', N'pasrur-campus', 0, NULL),
  (68, N'fatehpur', N'fatehpur-campus', 0, NULL),
  (69, N'gujrat', N'service-morr-campus', 0, NULL),
  (70, N'gujrat', N'dolat-nagar-campus', 0, NULL),
  (71, N'karianwala', N'karianwala-campus', 0, NULL),
  (72, N'gujrat', N'kunjah-road-campus', 1, NULL),
  (74, N'chakwal', N'allied-park-campus', 0, NULL),
  (76, N'chakwal', N'girls-college-road-campus', 0, NULL),
  (77, N'choa-saidan-shah', N'choa-saidan-shah-campus', 0, NULL),
  (82, N'rawalpindi', N'eidgah-road-campus', 0, NULL),
  (83, N'islamabad', N'barma-town-campus', 0, NULL),
  (84, N'islamabad', N'i-10-campus', 0, NULL),
  (85, N'islamabad', N'soan-garden-campus', 0, NULL),
  (86, N'islamabad', N'koral-campus', 0, NULL),
  (89, N'rawalpindi', N'pirwadhai-campus', 0, NULL),
  (128, N'chaway-wala', N'chaway-wala-campus', 0, NULL),
  (129, N'silanwali', N'silanwali-campus', 0, NULL),
  (131, N'hafizabad', N'hafizabad-campus', 0, NULL),
  (132, N'karachi', N'karachi-campus', 0, NULL),
  (134, N'quaidabad', N'quaidabad-campus', 0, NULL),
  (138, N'mansehra', N'mansehra-campus', 0, NULL);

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
INSERT INTO dbo.branches (city_id, name, slug, area, area_slug, address_line, status, is_published, published_at,
                          admission_status, sort_order, head_office)
SELECT ci.id, c.name, c.slug, c.area, c.area_slug, c.address, N'active', c.published,
       CASE WHEN c.published = 1 THEN SYSDATETIMEOFFSET() END, N'contact_campus', c.row_no, N'lahore'
FROM @c c
CROSS APPLY (SELECT TOP 1 x.id FROM dbo.cities x WHERE x.slug = c.city_slug OR x.name = c.city
             ORDER BY CASE WHEN x.slug = c.city_slug THEN 0 ELSE 1 END, x.created_at) ci
WHERE NOT EXISTS (SELECT 1 FROM dbo.branches b WHERE b.city_id = ci.id AND (b.slug = c.slug OR b.name = c.name) AND b.deleted_at IS NULL);
DECLARE @added INT = @@ROWCOUNT, @listed INT = (SELECT COUNT(*) FROM @c);
PRINT CONCAT(N'New campuses added: ', @added, N' of ', @listed);

-- Campuses already on the website: Lahore Head Office, the list's order; hidden ones confirmed by the list are shown.
-- A campus archived in the admin panel stays archived.
UPDATE b SET head_office = N'lahore', sort_order = e.row_no,
       is_published = CASE WHEN e.show = 1 AND b.archived_at IS NULL THEN 1 ELSE b.is_published END,
       published_at = CASE WHEN e.show = 1 AND b.archived_at IS NULL AND b.is_published = 0 THEN SYSDATETIMEOFFSET() ELSE b.published_at END,
       address_line = COALESCE(e.address, b.address_line),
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
