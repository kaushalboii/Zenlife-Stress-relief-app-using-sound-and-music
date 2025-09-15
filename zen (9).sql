-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Sep 03, 2025 at 06:34 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `zen`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id` int(11) NOT NULL,
  `email_or_number` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id`, `email_or_number`, `password`) VALUES
(1, 'test@gmail.com', '12345');

-- --------------------------------------------------------

--
-- Table structure for table `current_song`
--

CREATE TABLE `current_song` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `song_name` varchar(255) NOT NULL,
  `path` varchar(255) NOT NULL,
  `playlist_name` varchar(100) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `current_song`
--

INSERT INTO `current_song` (`id`, `name`, `song_name`, `path`, `playlist_name`, `updated_at`) VALUES
(1, 'kaushal', 'Surreal-Forest', '1748938049_04-Meydan-Surreal-Forest.mp3', 'nature', '2025-07-01 10:29:28');

-- --------------------------------------------------------

--
-- Table structure for table `music_uploads`
--

CREATE TABLE `music_uploads` (
  `id` int(11) NOT NULL,
  `path` varchar(255) NOT NULL,
  `song_name` varchar(255) DEFAULT NULL,
  `playlist_name` varchar(100) NOT NULL,
  `image_path` varchar(255) DEFAULT NULL,
  `file_hash` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `music_uploads`
--

INSERT INTO `music_uploads` (`id`, `path`, `song_name`, `playlist_name`, `image_path`, `file_hash`) VALUES
(11, '1748938049_04-Meydan-Surreal-Forest(chosic.com).mp3', 'Surreal-Forest', 'nature', '1748938049_Rain.jpg', '9b67f0fe8bb915b649ebaec9c7f0c0d6536e318d235d911df2d881aed8d826f8'),
(12, '1751452242_Otjanbird-Pt.-I.mp3', 'Otjanbird-Pt.-I', 'Sleep', '1751452242_Sleep.jpg', '3920a0c25ce73183c489444eb4a0f082672541aa16873f8926e05efe6ddd8fea'),
(14, '1751883265_Downpour.mp3', 'Downpour', 'meditation', '1751883265_Relaxing.jpg', 'dce0bc8c45db05525bdf5464d01b0bc94d9d4daa61849c507a52896e2139449f'),
(15, '1754239195_scott-buckley-reverie.mp3', 'Reverie', 'Relaxation', '1754239195_rocks_silhouette_moon_202992_300x225.jpg', 'ba33693c362e11b149a2abbb39b2710cbd8e2f30ab1ecf3f79e09c4a33647b33'),
(16, '1754241786_Healing.mp3', 'Healing', 'Emotional Healing', '1754241786_Electronic.jpg', 'fe71beda282652bf177ecf7e5e2e5625530e9450cdccad3b81c6ecf26dfb790a'),
(17, '1754299761_roa-music-walk-around(chosic.com) 2.mp3', 'Walk Around', 'HappyVibes', '1754299761_track.jpg', 'd435a867c1b3ba804eaee996b379619586f8fcf2d7314f8d74127aa091f95d69'),
(18, '1754373355_Arnor.mp3', 'Chill Music', 'ambient', '1754373355_F5WNF4ZJZJ.jpg', 'ac84578fb5964d8ffb74688edde28d11313613dfe2e6c4adb8b551cd992eddfa'),
(19, '1754373607_Pachelbel.mp3', 'Pachelbel', 'classical', '1754373607_istockphoto-1302833945-612x612.jpg', '31e647e7230d9537a27e6b866c9d8a1ab2e53822f08417fef31d1eec36839058'),
(20, '1754374305_storm-clouds.mp3', 'Storm Clouds', 'focus', '1754374305_99KY3GHLFU.jpg', '3aea92f26faaf4d4d7494f2e07169bd0d038d72493f18b679251b693d2353a88'),
(21, '1754374460_echoes-in-blue.mp3', 'Echoes In Blue', 'deepfocus', '1754374460_QAD1273BCE.jpg', '376871ca4c33a3891cf85e76464ea031572ffa769005fcdcf7a86ab50865cc89'),
(22, '1754374719_Laetha.mp3', 'Laetha', 'guided', '1754374719_NCH5SS7WDO.jpg', 'fea8726e05a4b342a70344ff7dbb5187fdee23e90588ee40183a11702e52c99f'),
(23, '1754374935_Lovely.mp3', 'Lovely', 'peacefulsleep', '1754374935_FGBN5MNULX.jpg', '2580a93153d061f10ee5bf16cdcb8589222ff1c697fbc98b9fee43a4d0dfc806'),
(24, '1754375157_The-Open.mp3', 'The Open Sky', 'relief', '1754375157_Z0CSJJ03W1.jpg', '2c9c59e463203ade8f5c17a8d6e205b4d6609b173b8bcf56c8e2ee9aa1cdac0c'),
(25, '1754375529_Evening-Improvisation.mp3', 'Evening Improvisation', 'ambient', '1754375529_UZSGZXGMYE.jpg', '98a21d0bd3f1b9c671603a6e67330d083828ca44e09460cee9ebcd791f80db24'),
(26, '1754375635_silent-wood.mp3', 'Silent Wood', 'ambient', '1754375635_CRIVPOE51A.jpg', '5488456b83a371398e66a4bebfe2e95b704ab870bc3b9e518f049f0b119271e0'),
(27, '1754375780_Lost-and-Found.mp3', 'Lost And Found', 'ambient', '1754375780_DWCQOONAMR.jpg', '3b530d166758aeb4e6a867a18eb147740b253c26815f4dd1ea2eaa32084ef0d0'),
(28, '1754375871_Wanted.mp3', 'Wanted', 'ambient', '1754375871_1RPEBGMMR0.jpg', '445aeff74e7022cbe20f56e531b1c9506854970094240efe1a5f20ab8614be9b'),
(29, '1754376068_ShadowsAndDust.mp3', 'Shadows And Dust', 'ambient', '1754376068_4UDBQGS6EI.jpg', '0be0db0b7eb1defde64736ad7ee9f0b92b3dc2d0231fba46ae91df1c6c7b0224'),
(30, '1754376164_Meanwhile.mp3', 'Meanwhile', 'ambient', '1754376164_Z6RA2GAS78.jpg', '0b82a21a2c256bf1f76c9ab96bd3199328f5e26683ffd0af34079a618cccffb2'),
(31, '1754376475_One-Love-Emotional-Piano-Strings.mp3', 'One Love - Emotional Piano + Strings', 'classical', '1754376475_Piano.jpeg', '8a14ac0e0f76d61fb83ebfe2f4a80b7dd933f3a74548211baa902bc46f7947d6'),
(32, '1754376613_keys-of-moon-white-petals.mp3', 'White Petals', 'classical', '1754376613_Piano notes.jpeg', '03728143e6ceb372f347b2c1d6ea76e3c04075f1ba62144d88f4ec40057c75c7'),
(33, '1754376800_Penumbra.mp3', 'Penumbra', 'classical', '1754376800_MXHFDWS9YC.jpg', '67f09190fead9c34026b65e3e53aa748f2460cbd45db77ee6f8c80a421b116e1'),
(34, '1754376933_PhaseShift.mp3', 'Phase Shift', 'classical', '1754376933_ZNACXMD3PP.jpg', '9f2eacfe46baf70a6d7a3661858a3c89a1d7efb3fdbd631556bc609f8ffe0961'),
(35, '1754377042_Piano-Concerto-no.-21-in-C-major-K.-467-II.-Andante.mp3', 'Piano Concerto', 'classical', '1754377042_JG0ZKVTGUV.jpg', '605dbbd3fefedf8aa56dcf52a1c5d676e5a8789072af7ddf9e0e6059fe5f0c2f'),
(36, '1754377209_RiseAbove.mp3', 'Rise Above', 'classical', '1754377209_YK27ZWJF7Q.jpg', 'bc9831bc213301523c54036e1d7c94bf680ed2276bcde8affad359a02696ddad'),
(37, '1754379504_sb_adriftamonginfinitestars.mp3', 'Adrift Among Infinite Stars', 'classical', '1754379504_QAD1273BCEE.jpg', '677e57fa1b0e42630fbd9f1748702a5ca526aad6c83c281f1278ce3e4026a106'),
(38, '1754379696_EchoesOfHome.mp3', 'Echoes Of Home', 'classical', '1754379696_ENYKY9TE5D.jpg', 'cf3dbafd12020e073d71b8634e51169bde12c12f8fbcc298ae2da150aaa58878'),
(39, '1754384393_day-off.mp3', 'Day Off', 'deepfocus', '1754384393_20EBELJQL9.jpg', '8bdafea16abc28666532c11c2f0a84a50bc3eac069cce6546792a05aa75cb685'),
(40, '1754384471_Hope.mp3', 'Hope', 'deepfocus', '1754384471_JWIJGWMXNC.jpg', '4a9d2d2cc2b08595c06b99a10e4379525cc2b31ec56cb16bed99c823d0c74af5'),
(41, '1754384572_New-Beginnings.mp3', 'New Beginnings', 'deepfocus', '1754384572_Y8UDBCFB3U.jpg', 'a98340e392e7c6bac82a5d6f86c5d1f5b5b970a5c5f374d7cb6217fddb9e464c'),
(42, '1754384736_Magical-Moments.mp3', 'Magical Moments', 'deepfocus', '1754384736_400OSSMOCJ.jpg', '4b21bd0b7043a6717b4f11714dfcf91a264fd57b1555498d26709db24e6f089b'),
(43, '1754384932_Golden-Hour.mp3', 'Golden Hour', 'focus', '1754384932_PGYAOPFXVN.jpg', 'a229d545402383190d9920c277bc0351a17e00c3ff28983e30940f7b6b9762fd'),
(44, '1754385162_Ghostrifter-Official-Purple-Dream(chosic.com) (1).mp3', 'Purple Dream', 'focus', '1754385162_PF3F6F0PQV.jpg', 'dd1697b2293ae62becffc0c0dc59a2986cc1ac9a09324d72b5a34840f93f2305'),
(45, '1754385264_Vibin.mp3', 'Vibin’', 'focus', '1754385264_PF3F6F0PQV.jpg', '6af54c30d743862c38117885b93910df2c664004bf7f9c94271aa155cf8f169e'),
(46, '1754385360_Still-Awake-Lofi.mp3', 'Still Awake [Lofi Study Music]', 'focus', '1754385360_2XHG1XC8CS.jpg', '9d2bbc7ce7b23034093916b2bd60c410711bddcf094176e70aaefb40d4e7affc'),
(47, '1754385495_Heart-Of-The-Ocean.mp3', 'Heart Of The Ocean', 'guided', '1754385495_K6TIQB98ZF.jpg', 'b9bf687696cb391602e97ade486be874c6abab2ab4294609471b357734d7eece'),
(48, '1754385573_Wildflowers.mp3', 'Wild flowers', 'guided', '1754385573_pink-flowers_XYIZLJI756.jpg', '3063d90dbbd6634f96f2cf333e18d25885320c69128ac7770b8ba0741617037f'),
(49, '1754385662_a-promise.mp3', 'A Promise', 'guided', '1754385662_winter-forest_0W4T8YHEM4.jpg', '409bb744aff39ded40649a37b7f8a5fac7c0bb8c0fc5a2d72169ad6ef02ec890'),
(50, '1754385745_Dont-Forget-Me.mp3', 'Don’t Forget Me', 'guided', '1754385745_monochrome-sky_4JB0XJSMM6.jpg', '74a9f7cb484be5621b51f0feacd2ad9a252e72df34725dd2cb227ffcca58592a'),
(51, '1754385892_Sovereign.mp3', 'Sovereign', 'HappyVibes', '1754385892_yosemite-blackandwhite_NYOR9XJOWU.jpg', 'ce01870c7df7194df18cb38200f3d16671d2561488e70364c17d3dfdc63c4ce5'),
(52, '1754386035_Melody.mp3', 'Melody', 'HappyVibes', '1754386035_mountain-highland_KPMRVAREV0.jpg', 'd8e7190a52dcec1fb3bde2b01d5881f024f4a1dd3ad79832af8e3c59b423df08'),
(53, '1754386185_Tropical-Soul.mp3', 'Tropical Soul', 'HappyVibes', '1754386185_U4ML8WV1I2.jpg', '9088baf9683655222ca7dba0ed7176d901ab50cbfde731eb0f62471496aa94cd'),
(54, '1754386290_Journey.mp3', 'Journey', 'HappyVibes', '1754386290_26TCI436RB.jpg', 'cd51b3c3971285ed1ac1433fe2961dc082521a8d42b7c800f2b31c7d3eae446c'),
(55, '1754386451_midnight-snack.mp3', 'Midnight Snack', 'meditation', '1754386451_LR3LLG6ACR.jpg', '95d2454430e80dbbdd6fe01c366fdc3e069a4a9b27c6059a24f9289d42173dee'),
(56, '1754386947_Freezing-but-warm.mp3', 'Freezing But Warm', 'meditation', '1754386947_LY9CPZ4NDL.jpg', '4688187b9b56abecbb827f9eb73225a6a0f62cf038e840ca43e0a46bedcf5017'),
(57, '1754387115_RUNNING-WATERS.mp3', 'Running Waters', 'meditation', '1754387115_NX6XW0ECSK.jpg', '94dc05bbc6691515b4306aaf7482ced9d9592f15b64ca35b3897ee20c44deff6'),
(58, '1754387215_Butterfly.mp3', 'Butterfly', 'meditation', '1754387215_N6TUAMLXT8.jpg', '2324233ad1b0f11dd5d4b860e3915e0c8948e87e7b80c76e192583f5c11a73cb'),
(59, '1754387361_water-trickling.mp3', 'Soft Water Drops', 'meditation', '1754387361_P0RBTECPMO.jpg', '1a47b12532dbe7dc35ce23abb59eb8f8c425968d985b4e05156f93b2a4dec38a'),
(60, '1754387745_jungle-night-heavy-crickets.mp3', 'Jungle Night Heavy Crickets', 'nature', '1754387745_GCPQYY2SY8.jpg', 'a89d522913f233019a573f2bad86f0e5d96406d4910feccb8ea7079ccf84fae0'),
(61, '1754387840_calm-ocean-waves.mp3', 'Calm Ocean Waves', 'nature', '1754387840_WXNIYLEFYK.jpg', 'a0d360f90f606e306001bcd2ba929c75479b0fbd4f2ceafb46484e72f83794f2'),
(62, '1754388129_wind-in.mp3', 'Blowing Wind', 'nature', '1754388129_ZPGONAR9UF.jpg', 'f9833b81d4db0e2079c7daf978a6e34f14ea34e89ca559236a7b7a5ca2aa3e5b'),
(63, '1754388280_Raindrops-on-window-sill.mp3', 'Raindrops On Window Sill', 'nature', '1754388280_VJEEPGD96C.jpg', '931178179521ecb61f45da614de8f3eda878019c58e860904b4614f0dfcfed9a'),
(64, '1754388524_Spa-Relax.mp3', 'Spa Relax', 'nature', '1754388524_F6VVK6K046.jpg', '69ebc28ced10a4a514f3c675586a45104f859410ed01aea354a0cd8dffd2a7aa'),
(65, '1754388644_Winter-Spa.mp3', 'Winter Spa', 'peacefulsleep', '1754388644_EAVNZSP60E.jpg', '7bfa961dd45277d57dd5d7486bca5baddca29a1da21173e30d569b6812ac5aa2'),
(66, '1754388844_Contemplate-the-stars.mp3', 'Contemplate The Stars', 'peacefulsleep', '1754388844_01QIBCN4IG.jpg', '1876079ad73af6aa3c5990ea2a0edbbbf6c81e30cf15637e6fdd5cb07d56f2b2'),
(67, '1754389215_MANTRON.mp3', 'Mantron', 'peacefulsleep', '1754389215_I9QTBQSAZM.jpg', '415e8ec6361e0cb6bbe70142cc59da5d42fb014dc2689538afa52705e4464de1'),
(68, '1754389736_aurora.mp3', 'Aurora', 'peacefulsleep', '1754389736_GKFR2QFYRV.jpg', '3ebfed9cd85e5337d490c5c2140c35500cb3286a846ac775f6f5bd6bc55c7016'),
(69, '1754389999_peaceful forest.mp3', 'Peaceful Forest', 'relaxation', '1754389999_UGRM4VH92Y.jpg', '3df9930c18006b1b1c4abfb95327c5d815f69597e1d0d7b2d1c263996a94bd3a'),
(70, '1754390107_Peace-on-the-Water.mp3', 'Peace On The Water', 'relaxation', '1754390107_KD6N64IUKE.jpg', '1e48e8821abf67d2155c8f79cbeca20035a260745d8a716b005a5d86f0cbd9a8'),
(71, '1754390195_Dreaming-Under-The-Stars.mp3', 'Dreaming Under The Stars', 'relaxation', '1754390195_HAHZDQ8IW1.jpg', '52e725b7f2f981167bbe648f4423d0d08b9841afa82b272c480c1669d5011d79'),
(72, '1754390530_permafrost.mp3', 'Permafrost', 'relaxation', '1754390530_UEZSA95BMU.jpg', 'd9d5c2bf1700ac6d46e8734b51305c179949c489d57327fef677a79fe6b12af0'),
(73, '1754390794_Le-Calme.mp3', 'Le Calme', 'sleep', '1754390794_8UPLJEGABH.jpg', '2e09b17d7b1e930f5fc6816192b5c54fde6fad9e32e9c6227350a37dd77101d6'),
(74, '1754391010_Shindao.mp3', 'Shindao', 'sleep', '1754391010_RQU1LTGZFS.jpg', 'a4b5d2605bafe286824801db9cf0d7b7eb9fb393caf6d123c344978218c90319'),
(75, '1754391150_Aqua.mp3', 'Aqua Euphoria', 'sleep', '1754391150_FUIMERQPFB.jpg', '1aae9a799c52940c257c697c5c6677447ce06ce6b24d6d37f8af612f3dc441fa'),
(76, '1754391250_Forsaken.mp3', 'Forsaken', 'sleep', '1754391250_FUIMERQPFB.jpg', '4daa9250c2e0368dfda4f98a9b70671d18fa53748f63624dcd780d3d6ef0acaf'),
(77, '1754448600_HymnToTheDawn.mp3', 'Hymn To The Dawn', 'relief', '1754448600_E88BXY83IH.jpg', 'e935461fee6bb3350dd726d9377dadecfba842c34007c95522bfd7280a005eba'),
(78, '1754448687_Earl-Grey.mp3', 'Earl Grey', 'relief', '1754448687_U0WKODW2QR.jpg', 'bbb798a5380e32031ce8dc4f70e9ecf5d166c9c0b5ccab3afd4044a6ec867294'),
(79, '1754448903_Somewhere-in-the-Clouds.mp3', 'Somewhere In The Clouds', 'relief', '1754448903_IEYGVOHQKV.jpg', '05f247fb00a595ec69df42bacf3a072ba60b950d475f3bb03fe858d5686f1ba3'),
(80, '1754449001_Aestia.mp3', 'Aestiá', 'relief', '1754449001_P3GDWNMJLY.jpg', '469e88447c10ed25a55c1d054b827059ac620c6fa6cf0fbb511cf8a60777e4aa'),
(81, '1756797729_keys-of-moon.mp3', 'keys-of-moon', 'Emotional Healing', '1756797729_7K8EVFEVAK.jpg', '9f458a64ea843e038db385f5e286e7a23662169a1e62de5bb88a4d0a2fe68670'),
(82, '1756797889_City-Life.mp3', 'City-Life', 'Emotional Healing', '1756797889_OWUEYO7VYD.jpg', '491d3f61a365d31969459f378010d495185ceac646a64bb0bdd9dc7996277d49'),
(83, '1756798020_Forgotten Places.mp3', 'Forgotten Places', 'Emotional Healing', '1756798020_OWUEYO7VYD.jpg', 'f8f78a69d3980e9d60be4fceb0f6a0ac347dcc6c440ad6513135519bd4455e0a'),
(84, '1756798366_Dusty Memories.mp3', 'Dusty Memories', 'Emotional Healing', '1756798366_FEFAHHFBDU.jpg', 'f55267a0e68f53946c695c1a8822f3c9196e70cc9159acfacd5478805f6e211d');

-- --------------------------------------------------------

--
-- Table structure for table `stress_survey`
--

CREATE TABLE `stress_survey` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `stress_level` varchar(50) DEFAULT NULL,
  `sleep_quality` varchar(50) DEFAULT NULL,
  `tension_level` varchar(50) DEFAULT NULL,
  `energy_level` varchar(50) DEFAULT NULL,
  `stress_source` varchar(50) DEFAULT NULL,
  `submitted_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stress_survey`
--

INSERT INTO `stress_survey` (`id`, `name`, `stress_level`, `sleep_quality`, `tension_level`, `energy_level`, `stress_source`, `submitted_at`) VALUES
(1, 'test1', 'High', 'Poor', 'Moderate', 'Low', 'Work', '2025-08-04 07:51:47'),
(2, 'test1', 'High', 'Poor', 'Moderate', 'Low', 'Work', '2025-08-04 08:10:31'),
(3, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-08-04 08:14:58'),
(4, 'Test2', 'Medium', 'Not great', 'Severe', 'Very High', 'Relationships', '2025-08-04 09:31:22'),
(5, 'Test2', 'Low', 'Barely slept', 'Severe', 'Very Low', 'Health', '2025-08-04 09:31:46'),
(6, 'Test2', 'Low', 'Barely slept', 'Severe', 'Very Low', 'Personal', '2025-08-04 09:32:11'),
(7, 'Test2', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-08-04 09:32:29'),
(8, 'mm', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-08-05 07:30:01'),
(9, 'sar', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-08-05 14:39:37'),
(10, 'joker', 'Low', 'Barely slept', 'Slight', 'Low', 'Relationships', '2025-08-05 19:08:51'),
(11, 'lokesh kumar', 'Medium', 'Okay', 'Severe', 'Low', 'Work', '2025-09-01 07:04:33'),
(12, 'lokesh kumar', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-09-01 07:04:46'),
(13, 'lokesh kumar l', 'Medium', 'Okay', 'Severe', 'Very Low', 'Work', '2025-09-02 08:43:52'),
(14, 'lokesh kumar l', 'Low', 'Barely slept', 'Slight', 'Low', 'Personal', '2025-09-02 08:44:09'),
(15, 'lokesh kumar l', 'Low', 'Okay', 'Slight', 'Moderate', 'Work', '2025-09-02 08:44:17'),
(16, 'lokesh kumar l', 'Low', 'Very well', 'Severe', 'Moderate', 'Work', '2025-09-02 08:44:24'),
(17, '', 'Low', 'Okay', 'Severe', 'Moderate', 'Relationships', '2025-09-02 08:47:09'),
(18, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Relationships', '2025-09-02 08:48:16'),
(19, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Work', '2025-09-02 08:48:27'),
(20, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Health', '2025-09-02 08:48:30'),
(21, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Personal', '2025-09-02 08:48:32'),
(22, '', 'Low', 'Very well', 'Slight', 'Very High', 'Relationships', '2025-09-02 08:48:37'),
(23, '', 'Low', 'Very well', 'Slight', 'Moderate', 'Relationships', '2025-09-02 08:48:41'),
(24, '', 'Low', 'Very well', 'Moderate', 'Moderate', 'Relationships', '2025-09-02 08:48:51'),
(25, '', 'Low', 'Okay', 'Moderate', 'Very High', 'Relationships', '2025-09-02 08:49:03'),
(26, '', 'Low', 'Okay', 'Moderate', 'Very High', 'Work', '2025-09-02 08:49:16'),
(27, '', 'Low', 'Very well', 'Slight', 'High', 'Work', '2025-09-02 09:22:36'),
(28, '', 'Low', 'Very well', 'Slight', 'High', 'Relationships', '2025-09-02 09:22:40'),
(29, '', 'Low', 'Very well', 'Slight', 'High', 'Relationships', '2025-09-02 09:33:11'),
(30, 'lokesh kumar l', 'Medium', 'Okay', 'Severe', 'High', 'Health', '2025-09-02 10:05:10');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email_or_number` varchar(100) NOT NULL,
  `password` varchar(100) NOT NULL,
  `profile_image` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email_or_number`, `password`, `profile_image`) VALUES
(2, 'abc', 'test12@gmail.com', 'testnew1@1234', NULL),
(4, 'Test2', 'test2@gmail.com', 'test1@1234', '4_1753807218.jpg'),
(6, 'Test2', 'test3@gmail.com', 'test1@1234', '6_1753807722.jpg'),
(15, 'abcd', 'test8@gmail.com', 'test1@1234', NULL),
(16, 'abcd', '1234567890', 'test1@1234', NULL),
(17, 'abcd', 'kaush@gmail.com', 'kaush@123', NULL),
(18, 'kaushal', 'kaush1@gmail.com', 'kaush@123', NULL),
(19, 'Kaushal', 'Kaushal2@gmail.com', 'kaushal@123', NULL),
(20, 'loki', 'loki@gmail.com', 'loki@123', NULL),
(21, 'tes', 'test@gmail.com', '45678', NULL),
(22, 'example', 'exampl@gmail.com', '123456', NULL),
(23, 'CHARU', 'CHARU@GMAIL.COM', 'C', NULL),
(24, 'test new', 'test11@gmail.com', 'test@123', '24_1753807110.jpg'),
(25, 'Jayashri', '9740802300', '7799', NULL),
(26, 'kaushal', 'kaushal@gmail.com', '12345', NULL),
(27, 'test4', 'test4@gmail.com', '12345', NULL),
(28, 'test1', 'test1@gmail.com', '12345', NULL),
(29, 'test1', 'test6@gmail.com', '12345', NULL),
(30, 'test1', 'test5@gmail.com', '12345', NULL),
(31, 'test1', 'test9@gmail.com', '12345', NULL),
(32, 'test1', 'test0@gmail.com', '12345', NULL),
(33, 'maran', 'maran@gmail.com', '1', NULL),
(34, 'Mm', 'm@gmail.com', '1', '34_1754372705.jpg'),
(35, 'mm', 'mm@gmail.com', '12345', NULL),
(36, 'mmm', 'mmm@gmail.com', '12345', NULL),
(37, 'iutdftrdfrsth', 'dfddarjk@gmail.com', '12345', NULL),
(38, 'new', 'new@gmail.com', '12345', '38_1754380415.jpg'),
(39, 'new1', 'new1@gmail.com', '12345', NULL),
(40, 'new2', 'new2@gmail.com', '12345', NULL),
(41, 'new3', 'new3@gmail.com', '12345', NULL),
(42, 'new4', 'new4@gmail.com', '12345', NULL),
(43, 'new6', 'new5@gmail.com', '12345', '43_1754384136.jpg'),
(45, 'dev', 'dev@gmail.com', '12345', '45_1754413307.jpg'),
(46, 'joker', 'jokerprostiute@gamil.com', 'koora', NULL),
(47, 'deva', 'deva@gmail.com', '12345', '47_1754414299.jpg'),
(48, 'maran1', 'maran1@gmail.com', '12345', '48_1754448149.jpg'),
(49, 'Newnew', 'newnew@gmail.com', '12345', '49_1755140734.jpg'),
(50, 'lokesh kumar', 'lokeshkumar@gmail.com', '12345', '50_1756703129.jpg');

-- --------------------------------------------------------

--
-- Table structure for table `user_liked_songs`
--

CREATE TABLE `user_liked_songs` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `song_name` varchar(255) NOT NULL,
  `path` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_liked_songs`
--

INSERT INTO `user_liked_songs` (`id`, `name`, `song_name`, `path`) VALUES
(2, 'abcd', 'calm-ocean-waves(chosic.com).mp3', '1748937880_calm-ocean-waves(chosic.com).mp3'),
(3, 'abcd', 'Surreal-Forest', '1748938049_04-Meydan-Surreal-Forest(chosic.com).mp3'),
(4, 'Test2', 'Surreal-Forest', '1748938049_04-Meydan-Surreal-Forest(chosic.com).mp3');

-- --------------------------------------------------------

--
-- Table structure for table `user_moods`
--

CREATE TABLE `user_moods` (
  `email_or_number` varchar(255) NOT NULL,
  `mood` varchar(50) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email_or_number` (`email_or_number`);

--
-- Indexes for table `current_song`
--
ALTER TABLE `current_song`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user` (`name`);

--
-- Indexes for table `music_uploads`
--
ALTER TABLE `music_uploads`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `stress_survey`
--
ALTER TABLE `stress_survey`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email_or_number` (`email_or_number`);

--
-- Indexes for table `user_liked_songs`
--
ALTER TABLE `user_liked_songs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_like` (`name`,`song_name`);

--
-- Indexes for table `user_moods`
--
ALTER TABLE `user_moods`
  ADD PRIMARY KEY (`email_or_number`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `current_song`
--
ALTER TABLE `current_song`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `music_uploads`
--
ALTER TABLE `music_uploads`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=85;

--
-- AUTO_INCREMENT for table `stress_survey`
--
ALTER TABLE `stress_survey`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT for table `user_liked_songs`
--
ALTER TABLE `user_liked_songs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
