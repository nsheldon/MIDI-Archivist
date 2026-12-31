extension SysExCatalog {
    /// Kept in the code instead of a resource file so that the app can never be built without it.
    static let namesTable = """
# Names for SysEx messages and registered parameters. * matches any hex digit.
# Makers and universal messages: MIDI Association. GS: Roland SC-8850 and SC-55 manuals. XG: Yamaha MU1000/MU2000 data list.
maker	01	Sequential Circuits
maker	02	IDP
maker	03	Voyetra Turtle Beach, Inc.
maker	04	Moog Music
maker	05	Passport Designs
maker	06	Lexicon Inc.
maker	07	Kurzweil / Young Chang
maker	08	Fender
maker	09	MIDI9
maker	0A	AKG Acoustics
maker	0B	Voyce Music
maker	0C	WaveFrame (Timeline)
maker	0D	ADA Signal Processors, Inc.
maker	0E	Garfield Electronics
maker	0F	Ensoniq
maker	10	Oberheim
maker	11	Apple
maker	12	Grey Matter Response
maker	13	Digidesign Inc.
maker	14	Palmtree Instruments
maker	15	JLCooper Electronics
maker	16	Lowrey Organ Company
maker	17	Adams-Smith
maker	18	E-mu
maker	19	Harmony Systems
maker	1A	ART
maker	1B	Baldwin
maker	1C	Eventide
maker	1D	Inventronics
maker	1E	Key Concepts
maker	1F	Clarity
maker	20	Passac
maker	21	Proel Labs (SIEL)
maker	22	Synthaxe (UK)
maker	23	Stepp
maker	24	Hohner
maker	25	Twister
maker	26	Ketron s.r.l.
maker	27	Jellinghaus MS
maker	28	Southworth Music Systems
maker	29	PPG (Germany)
maker	2A	CESYG Ltd.
maker	2B	Solid State Logic Organ Systems
maker	2C	Audio Veritrieb-P. Struven
maker	2D	Neve
maker	2E	Soundtracs Ltd.
maker	2F	Elka
maker	30	Dynacord
maker	31	Viscount International Spa (Intercontinental Electronics)
maker	32	Drawmer
maker	33	Clavia Digital Instruments
maker	34	Audio Architecture
maker	35	Generalmusic Corp SpA
maker	36	Cheetah Marketing
maker	37	C.T.M.
maker	38	Simmons UK
maker	39	Soundcraft Electronics
maker	3A	Steinberg Media Technologies GmbH
maker	3B	Wersi Gmbh
maker	3C	AVAB Niethammer AB
maker	3D	Digigram
maker	3E	Waldorf Electronics GmbH
maker	3F	Quasimidi
maker	00 00 01	Time/Warner Interactive
maker	00 00 02	Advanced Gravis Comp. Tech Ltd.
maker	00 00 03	Media Vision
maker	00 00 04	Dornes Research Group
maker	00 00 05	K-Muse
maker	00 00 06	Stypher
maker	00 00 07	Digital Music Corp.
maker	00 00 08	IOTA Systems
maker	00 00 09	New England Digital
maker	00 00 0A	Artisyn
maker	00 00 0B	IVL Technologies Ltd.
maker	00 00 0C	Southern Music Systems
maker	00 00 0D	Lake Butler Sound Company
maker	00 00 0E	Alesis
maker	00 00 0F	Sound Creation
maker	00 00 10	DOD Electronics Corp.
maker	00 00 11	Studer-Editech
maker	00 00 12	Sonus
maker	00 00 13	Temporal Acuity Products
maker	00 00 14	Perfect Fretworks
maker	00 00 15	KAT Inc.
maker	00 00 16	Opcode Systems
maker	00 00 17	Rane Corporation
maker	00 00 18	Anadi Electronique
maker	00 00 19	KMX
maker	00 00 1A	Allen & Heath Brenell
maker	00 00 1B	Peavey Electronics
maker	00 00 1C	360 Systems
maker	00 00 1D	Spectrum Design and Development
maker	00 00 1E	Marquis Music
maker	00 00 1F	Zeta Systems
maker	00 00 20	Axxes (Brian Parsonett)
maker	00 00 21	Orban
maker	00 00 22	Indian Valley Mfg.
maker	00 00 23	Triton
maker	00 00 24	KTI
maker	00 00 25	Breakaway Technologies
maker	00 00 26	Leprecon / CAE Inc.
maker	00 00 27	Harrison Systems Inc.
maker	00 00 28	Future Lab/Mark Kuo
maker	00 00 29	Rocktron Corporation
maker	00 00 2A	PianoDisc
maker	00 00 2B	Cannon Research Group
maker	00 00 2D	Rodgers Instrument LLC
maker	00 00 2E	Blue Sky Logic
maker	00 00 2F	Encore Electronics
maker	00 00 30	Uptown
maker	00 00 31	Voce
maker	00 00 32	CTI Audio, Inc. (Musically Intel. Devs.)
maker	00 00 33	S3 Incorporated
maker	00 00 34	Broderbund / Red Orb
maker	00 00 35	Allen Organ Co.
maker	00 00 37	Music Quest
maker	00 00 38	Aphex
maker	00 00 39	Gallien Krueger
maker	00 00 3A	IBM
maker	00 00 3B	Mark Of The Unicorn
maker	00 00 3C	Hotz Corporation
maker	00 00 3D	ETA Lighting
maker	00 00 3E	NSI Corporation
maker	00 00 3F	Ad Lib, Inc.
maker	00 00 40	Richmond Sound Design
maker	00 00 41	Microsoft
maker	00 00 42	Mindscape (Software Toolworks)
maker	00 00 43	Russ Jones Marketing / Niche
maker	00 00 44	Intone
maker	00 00 45	Advanced Remote Technologies
maker	00 00 46	White Instruments
maker	00 00 47	GT Electronics/Groove Tubes
maker	00 00 48	Pacific Research & Engineering
maker	00 00 49	Timeline Vista, Inc.
maker	00 00 4A	Mesa Boogie Ltd.
maker	00 00 4B	FSLI
maker	00 00 4C	Sequoia Development Group
maker	00 00 4D	Studio Electronics
maker	00 00 4E	Euphonix, Inc
maker	00 00 4F	InterMIDI, Inc.
maker	00 00 50	MIDI Solutions Inc.
maker	00 00 51	3DO Company
maker	00 00 52	Lightwave Research / High End Systems
maker	00 00 53	Micro-W Corporation
maker	00 00 54	Spectral Synthesis, Inc.
maker	00 00 55	Lone Wolf
maker	00 00 56	Studio Technologies Inc.
maker	00 00 57	Peterson Electro-Musical Product, Inc.
maker	00 00 58	Atari Corporation
maker	00 00 59	Marion Systems Corporation
maker	00 00 5A	Design Event
maker	00 00 5B	Winjammer Software Ltd.
maker	00 00 5C	AT&T Bell Laboratories
maker	00 00 5E	Symetrix
maker	00 00 5F	MIDI the World
maker	00 00 60	Spatializer
maker	00 00 61	Micros ‘N MIDI
maker	00 00 62	Accordians International
maker	00 00 63	EuPhonics (now 3Com)
maker	00 00 64	Musonix
maker	00 00 65	Turtle Beach Systems (Voyetra)
maker	00 00 66	Loud Technologies / Mackie
maker	00 00 67	Compuserve
maker	00 00 68	BEC Technologies
maker	00 00 69	QRS Music Inc
maker	00 00 6A	P.G. Music
maker	00 00 6B	Sierra Semiconductor
maker	00 00 6C	EpiGraf
maker	00 00 6D	Electronics Diversified Inc
maker	00 00 6E	Tune 1000
maker	00 00 6F	Advanced Micro Devices
maker	00 00 70	Mediamation
maker	00 00 71	Sabine Musical Mfg. Co. Inc.
maker	00 00 72	Woog Labs
maker	00 00 73	Micropolis Corp
maker	00 00 74	Ta Horng Musical Instrument
maker	00 00 75	e-Tek Labs (Forte Tech)
maker	00 00 76	Electro-Voice
maker	00 00 77	Midisoft Corporation
maker	00 00 78	QSound Labs
maker	00 00 79	Westrex
maker	00 00 7A	Nvidia
maker	00 00 7B	ESS Technology
maker	00 00 7C	Media Trix Peripherals
maker	00 00 7D	Brooktree Corp
maker	00 00 7E	Otari Corp
maker	00 00 7F	Key Electronics, Inc.
maker	00 01 00	Shure Incorporated
maker	00 01 01	AuraSound
maker	00 01 02	Crystal Semiconductor
maker	00 01 03	Conexant (Rockwell)
maker	00 01 04	Silicon Graphics
maker	00 01 05	M-Audio (Midiman)
maker	00 01 06	PreSonus
maker	00 01 08	Topaz Enterprises
maker	00 01 09	Cast Lighting
maker	00 01 0A	Microsoft Consumer Division
maker	00 01 0B	Sonic Foundry
maker	00 01 0C	Line 6 (Fast Forward) (Yamaha)
maker	00 01 0D	Beatnik Inc
maker	00 01 0E	Van Koevering Company
maker	00 01 0F	Altech Systems
maker	00 01 10	S & S Research
maker	00 01 11	VLSI Technology
maker	00 01 12	Chromatic Research
maker	00 01 13	Sapphire
maker	00 01 14	IDRC
maker	00 01 15	Justonic Tuning
maker	00 01 16	TorComp Research Inc.
maker	00 01 17	Newtek Inc.
maker	00 01 18	Sound Sculpture
maker	00 01 19	Walker Technical
maker	00 01 1A	Digital Harmony (PAVO)
maker	00 01 1B	InVision Interactive
maker	00 01 1C	T-Square Design
maker	00 01 1D	Nemesys Music Technology
maker	00 01 1E	DBX Professional (Harman Intl)
maker	00 01 1F	Syndyne Corporation
maker	00 01 20	Bitheadz
maker	00 01 21	BandLab Technologies
maker	00 01 22	Analog Devices
maker	00 01 23	National Semiconductor
maker	00 01 24	Boom Theory / Adinolfi Alternative Percussion
maker	00 01 25	Virtual DSP Corporation
maker	00 01 26	Antares Systems
maker	00 01 27	Angel Software
maker	00 01 28	St Louis Music
maker	00 01 29	Passport Music Software LLC (Gvox)
maker	00 01 2A	Ashley Audio Inc.
maker	00 01 2B	Vari-Lite Inc.
maker	00 01 2C	Summit Audio Inc.
maker	00 01 2D	Aureal Semiconductor Inc.
maker	00 01 2E	SeaSound LLC
maker	00 01 2F	U.S. Robotics
maker	00 01 30	Aurisis Research
maker	00 01 31	Nearfield Research
maker	00 01 32	FM7 Inc
maker	00 01 33	Swivel Systems
maker	00 01 34	Hyperactive Audio Systems
maker	00 01 35	MidiLite (Castle Studios Productions)
maker	00 01 36	Radikal Technologies
maker	00 01 37	Roger Linn Design
maker	00 01 38	TC-Helicon Vocal Technologies
maker	00 01 39	Event Electronics
maker	00 01 3A	Sonic Network Inc
maker	00 01 3B	Realtime Music Solutions
maker	00 01 3C	Apogee Digital
maker	00 01 3D	Classical Organs, Inc.
maker	00 01 3E	Microtools Inc.
maker	00 01 3F	Numark Industries
maker	00 01 40	Frontier Design Group, LLC
maker	00 01 41	Recordare LLC
maker	00 01 42	Starr Labs
maker	00 01 43	Voyager Sound Inc.
maker	00 01 44	Manifold Labs
maker	00 01 45	Aviom Inc.
maker	00 01 46	Mixmeister Technology
maker	00 01 47	Notation Software
maker	00 01 48	Mercurial Communications
maker	00 01 49	Wave Arts
maker	00 01 4A	Logic Sequencing Devices
maker	00 01 4B	Axess Electronics
maker	00 01 4C	Muse Research
maker	00 01 4D	Open Labs
maker	00 01 4E	Guillemot Corp
maker	00 01 4F	Samson Technologies
maker	00 01 50	Electronic Theatre Controls
maker	00 01 51	Blackberry (RIM)
maker	00 01 52	Mobileer
maker	00 01 53	Synthogy
maker	00 01 54	Lynx Studio Technology Inc.
maker	00 01 55	Damage Control Engineering LLC
maker	00 01 56	Yost Engineering, Inc.
maker	00 01 57	Brooks & Forsman Designs LLC / DrumLite
maker	00 01 58	Infinite Response
maker	00 01 59	Garritan Corp
maker	00 01 5A	Plogue Art et Technologie, Inc
maker	00 01 5B	RJM Music Technology
maker	00 01 5C	Custom Solutions Software
maker	00 01 5D	Sonarcana LLC / Highly Liquid
maker	00 01 5E	Centrance
maker	00 01 5F	Kesumo LLC
maker	00 01 60	Stanton (Gibson Brands)
maker	00 01 61	Livid Instruments
maker	00 01 62	First Act / 745 Media
maker	00 01 63	Pygraphics, Inc.
maker	00 01 64	Panadigm Innovations Ltd
maker	00 01 65	Avedis Zildjian Co
maker	00 01 66	Auvital Music Corp
maker	00 01 67	You Rock Guitar (was: Inspired Instruments)
maker	00 01 68	Chris Grigg Designs
maker	00 01 69	Slate Digital LLC
maker	00 01 6A	Mixware
maker	00 01 6B	Social Entropy
maker	00 01 6C	Source Audio LLC
maker	00 01 6D	Ernie Ball / Music Man
maker	00 01 6E	Fishman
maker	00 01 6F	Custom Audio Electronics
maker	00 01 70	American Audio/DJ
maker	00 01 71	Mega Control Systems
maker	00 01 72	Kilpatrick Audio
maker	00 01 73	iConnectivity
maker	00 01 74	Fractal Audio
maker	00 01 75	NetLogic Microsystems
maker	00 01 76	Music Computing
maker	00 01 77	Nektar Technology Inc
maker	00 01 78	Zenph Sound Innovations
maker	00 01 79	DJTechTools.com
maker	00 01 7A	Rezonance Labs
maker	00 01 7B	Decibel Eleven
maker	00 01 7C	CNMAT
maker	00 01 7D	Media Overkill
maker	00 01 7E	Confusion Studios
maker	00 01 7F	moForte Inc
maker	00 02 00	Miselu Inc
maker	00 02 01	Amelia’s Compass LLC
maker	00 02 02	Zivix LLC
maker	00 02 03	Artiphon
maker	00 02 04	Synclavier Digital
maker	00 02 05	Light & Sound Control Devices LLC
maker	00 02 06	Retronyms Inc
maker	00 02 07	JS Technologies
maker	00 02 08	Quicco Sound
maker	00 02 09	A-Designs Audio
maker	00 02 0A	McCarthy Music Corp
maker	00 02 0B	Denon DJ
maker	00 02 0C	Keith Robert Murray
maker	00 02 0D	Google
maker	00 02 0E	ISP Technologies
maker	00 02 0F	Abstrakt Instruments LLC
maker	00 02 10	Meris LLC
maker	00 02 11	Sensorpoint LLC
maker	00 02 12	Hi-Z Labs
maker	00 02 13	Imitone
maker	00 02 14	Intellijel Designs Inc.
maker	00 02 15	Dasz Instruments Inc.
maker	00 02 16	Remidi
maker	00 02 17	Disaster Area Designs LLC
maker	00 02 18	Universal Audio
maker	00 02 19	Carter Duncan Corp
maker	00 02 1A	Essential Technology
maker	00 02 1B	Cantux Research LLC
maker	00 02 1C	Hummel Technologies
maker	00 02 1D	Sensel Inc
maker	00 02 1E	DBML Group
maker	00 02 1F	Madrona Labs
maker	00 02 20	Mesa Boogie
maker	00 02 21	Effigy Labs
maker	00 02 22	Amenote
maker	00 02 23	Red Panda LLC
maker	00 02 24	OnSong LLC
maker	00 02 25	Jamboxx Inc.
maker	00 02 26	Electro-Harmonix
maker	00 02 27	RnD64 Inc
maker	00 02 28	Neunaber Technology LLC
maker	00 02 29	Kaom Inc.
maker	00 02 2A	Hallowell EMC
maker	00 02 2B	Sound Devices, LLC
maker	00 02 2C	Spectrasonics, Inc
maker	00 02 2D	Second Sound, LLC
maker	00 02 2E	8eo (Horn)
maker	00 02 2F	VIDVOX LLC
maker	00 02 30	Matthews Effects
maker	00 02 31	Bright Blue Beetle
maker	00 02 32	Audio Impressions
maker	00 02 33	Looperlative
maker	00 02 34	Steinway
maker	00 02 35	Ingenious Arts and Technologies LLC
maker	00 02 36	DCA Audio
maker	00 02 37	Buchla USA
maker	00 02 38	Sinicon
maker	00 02 39	Isla Instruments
maker	00 02 3A	Soundiron LLC
maker	00 02 3B	Sonoclast, LLC
maker	00 02 3C	Copper and Cedar
maker	00 02 3D	Whirled Notes
maker	00 02 3E	Cejetvole, LLC
maker	00 02 3F	DAWn Audio LLC
maker	00 02 40	Space Brain Circuits
maker	00 02 41	Caedence
maker	00 02 42	HCN Designs, LLC (The MIDI Maker)
maker	00 02 43	PTZOptics
maker	00 02 44	Noise Engineering
maker	00 02 45	Synthesia LLC
maker	00 02 46	Jeff Whitehead Lutherie LLC
maker	00 02 47	Wampler Pedals Inc.
maker	00 02 48	Tapis Magique
maker	00 02 49	Leaf Secrets
maker	00 02 4A	Groove Synthesis
maker	00 02 4B	Audiocipher Technologies LLC
maker	00 02 4C	Mellotron Inc.
maker	00 02 4D	Hologram Electronics LLC
maker	00 02 4E	iCON Americas, LLC
maker	00 02 4F	Singular Sound
maker	00 02 50	Genovation Inc
maker	00 02 51	Method Red
maker	00 02 52	Brain Inventions
maker	00 02 53	Synervoz Communications Inc.
maker	00 02 54	Hypertriangle Inc
maker	00 02 55	DigiBrass LLC
maker	00 02 56	MIDI2 Marketing LLC
maker	00 02 57	TAQS.IM
maker	00 02 58	CSS Designs
maker	00 02 59	Mozaic Beats
maker	00 02 5A	PianoDisc
maker	00 02 5B	Uwyn
maker	00 02 5C	FSK Audio
maker	00 02 5D	Eternal Research LLC
maker	00 02 5E	Azoteq Inc
maker	00 02 5F	Hy Music
maker	00 02 60	Sound Magic Co.,Ltd
maker	00 02 61	Dirtywave
maker	00 02 62	Kinotone
maker	00 02 63	Yoder Precision Instruments
maker	00 02 64	McLaren Labs
maker	00 02 65	Gigperfomer
maker	00 02 66	Groove Synthesis
maker	00 02 68	Stellr Audio
maker	00 02 69	Essential technology
maker	00 02 6A	Lookc Music
maker	00 02 6B	Homey Music
maker	00 02 6C	Lorre Mill
maker	00 02 6D	Playtime Engineering
maker	00 02 6E	pipeorgan.tech
maker	00 02 6F	Seer Systems
maker	00 02 70	AM Components, LLC
maker	00 02 71	Music Technologies Group
maker	00 02 72	GLX Audio Co
maker	00 02 73	Free Software Foundation, Inc
maker	00 02 74	JDS Labs Inc
maker	00 02 75	Koda
maker	00 02 76	THD-Labs
maker	00 02 77	BandM8
maker	00 02 78	DDV Studios
maker	00 02 79	Gray Instruments
maker	00 02 7A	Walrus Audio
maker	00 02 7B	MidiSizer
maker	00 02 7C	Gestures Inc.
maker	00 02 7D	All Intelligent Music
maker	00 02 7E	MAGFest, Inc.
maker	00 02 7F	Schiit Audio
maker	00 03 00	Sparklane Inc
maker	00 03 01	Tilton Studios
maker	00 03 02	Invisible Artforms
maker	00 03 03	XY
maker	00 03 04	Moises Systems, Inc
maker	00 03 05	Antinote
maker	00 03 06	tetrakite
maker	00 03 07	Distropolis Goods
maker	00 03 08	Eric Frampton Music
maker	00 03 09	Ampete Engineering
maker	00 03 0A	AJAX 3D LLC
maker	00 03 0B	Visionary Instruments LLC
maker	00 03 0C	Grooveloom Inc
maker	00 03 0D	Superlative
maker	00 03 0E	WMD
maker	00 03 0F	Mowry Stringed Instruments
maker	00 03 10	Amiteque
maker	00 20 00	Dream SAS
maker	00 20 01	Strand Lighting
maker	00 20 02	Amek Div of Harman Industries
maker	00 20 03	Casa Di Risparmio Di Loreto
maker	00 20 04	Böhm electronic GmbH
maker	00 20 05	Syntec Digital Audio
maker	00 20 06	Trident Audio Developments
maker	00 20 07	Real World Studio
maker	00 20 08	Evolution Synthesis, Ltd
maker	00 20 09	Yes Technology
maker	00 20 0A	Audiomatica
maker	00 20 0B	Bontempi SpA (Sigma)
maker	00 20 0C	F.B.T. Elettronica SpA
maker	00 20 0D	MidiTemp GmbH
maker	00 20 0E	LA Audio (Larking Audio)
maker	00 20 0F	Zero 88 Lighting Limited
maker	00 20 10	Micon Audio Electronics GmbH
maker	00 20 11	Forefront Technology
maker	00 20 12	Studio Audio and Video Ltd.
maker	00 20 13	Kenton Electronics
maker	00 20 14	Celco/ Electrosonic
maker	00 20 15	ADB
maker	00 20 16	Marshall Products Limited
maker	00 20 17	DDA
maker	00 20 18	BSS Audio Ltd.
maker	00 20 19	MA Lighting Technology
maker	00 20 1A	Fatar SRL c/o Music Industries
maker	00 20 1B	QSC Audio Products Inc.
maker	00 20 1C	Artisan Clasic Organ Inc.
maker	00 20 1D	Orla Spa
maker	00 20 1E	Pinnacle Audio (Klark Teknik PLC)
maker	00 20 1F	TC Electronics
maker	00 20 20	Doepfer Musikelektronik GmbH
maker	00 20 21	Creative ATC / E-mu
maker	00 20 22	Seyddo/Minami
maker	00 20 23	LG Electronics (Goldstar)
maker	00 20 24	Midisoft sas di M.Cima & C
maker	00 20 25	Samick Musical Inst. Co. Ltd.
maker	00 20 26	Penny and Giles (Bowthorpe PLC)
maker	00 20 27	Acorn Computer
maker	00 20 28	LSC Electronics Pty. Ltd.
maker	00 20 29	Focusrite/Novation
maker	00 20 2A	Samkyung Mechatronics
maker	00 20 2B	Medeli Electronics Co.
maker	00 20 2C	Charlie Lab SRL
maker	00 20 2D	Blue Chip Music Technology
maker	00 20 2E	BEE OH Corp
maker	00 20 2F	LG Semicon America
maker	00 20 30	TESI
maker	00 20 31	EMAGIC
maker	00 20 32	Behringer GmbH
maker	00 20 33	Access Music Electronics
maker	00 20 34	Synoptic
maker	00 20 35	Hanmesoft
maker	00 20 36	Terratec Electronic GmbH
maker	00 20 37	Proel SpA
maker	00 20 38	IBK MIDI
maker	00 20 39	IRCAM
maker	00 20 3A	Propellerhead Software
maker	00 20 3B	Red Sound Systems Ltd
maker	00 20 3C	Elektron ESI AB
maker	00 20 3D	Sintefex Audio
maker	00 20 3E	MAM (Music and More)
maker	00 20 3F	Amsaro GmbH
maker	00 20 40	CDS Advanced Technology BV (Lanbox)
maker	00 20 41	Mode Machines (Touched By Sound GmbH)
maker	00 20 42	DSP Arts
maker	00 20 43	Phil Rees Music Tech
maker	00 20 44	Stamer Musikanlagen GmbH
maker	00 20 45	Musical Muntaner S.A. dba Soundart
maker	00 20 46	C-Mexx Software
maker	00 20 47	Klavis Technologies
maker	00 20 48	Noteheads AB
maker	00 20 49	Algorithmix
maker	00 20 4A	Skrydstrup R&D
maker	00 20 4B	Professional Audio Company
maker	00 20 4C	NewWave Labs (MadWaves)
maker	00 20 4D	Vermona
maker	00 20 4E	Nokia
maker	00 20 4F	Wave Idea
maker	00 20 50	Hartmann GmbH
maker	00 20 51	Lion’s Tracs
maker	00 20 52	Analogue Systems
maker	00 20 53	Focal-JMlab
maker	00 20 54	Ringway Electronics (Chang-Zhou) Co Ltd
maker	00 20 55	Faith Technologies (Digiplug)
maker	00 20 56	Showworks
maker	00 20 57	Manikin Electronic
maker	00 20 58	1 Come Tech
maker	00 20 59	Phonic Corp
maker	00 20 5A	Dolby Australia (Lake)
maker	00 20 5B	Silansys Technologies
maker	00 20 5C	Winbond Electronics
maker	00 20 5D	Cinetix Medien und Interface GmbH
maker	00 20 5E	A&G Soluzioni Digitali
maker	00 20 5F	Sequentix GmbH
maker	00 20 60	Oram Pro Audio
maker	00 20 61	Be4 Ltd
maker	00 20 62	Infection Music
maker	00 20 63	Central Music Co. (CME)
maker	00 20 64	genoQs Machines GmbH
maker	00 20 65	Medialon
maker	00 20 66	Waves Audio Ltd
maker	00 20 67	Jerash Labs
maker	00 20 68	Da Fact
maker	00 20 69	Elby Designs
maker	00 20 6A	Spectral Audio
maker	00 20 6B	Arturia
maker	00 20 6C	Vixid
maker	00 20 6D	C-Thru Music
maker	00 20 6E	Ya Horng Electronic Co LTD
maker	00 20 6F	SM Pro Audio
maker	00 20 70	OTO Machines
maker	00 20 71	ELZAB S.A. (G LAB)
maker	00 20 72	Blackstar Amplification Ltd
maker	00 20 73	M3i Technologies GmbH
maker	00 20 74	Gemalto (from Xiring)
maker	00 20 75	Prostage SL
maker	00 20 76	Teenage Engineering
maker	00 20 77	Tobias Erichsen Consulting
maker	00 20 78	Nixer Ltd
maker	00 20 79	Hanpin Electron Co Ltd
maker	00 20 7A	"MIDI-hardware" R.Sowa
maker	00 20 7B	Beyond Music Industrial Ltd
maker	00 20 7C	Kiss Box B.V.
maker	00 20 7D	Misa Digital Technologies Ltd
maker	00 20 7E	AI Musics Technology Inc
maker	00 20 7F	Serato Inc LP
maker	00 21 00	Limex
maker	00 21 01	Kyodday (Tokai)
maker	00 21 02	Mutable Instruments
maker	00 21 03	PreSonus Software Ltd
maker	00 21 04	Ingenico (was Xiring)
maker	00 21 05	Fairlight Instruments Pty Ltd
maker	00 21 06	Musicom Lab
maker	00 21 07	Modal Electronics (Modulus/VacoLoco)
maker	00 21 08	RWA (Hong Kong) Limited
maker	00 21 09	Native Instruments
maker	00 21 0A	Naonext
maker	00 21 0B	MFB
maker	00 21 0C	Teknel Research
maker	00 21 0D	Ploytec GmbH
maker	00 21 0E	Surfin Kangaroo Studio
maker	00 21 0F	Philips Electronics HK Ltd
maker	00 21 10	ROLI Ltd
maker	00 21 11	Panda-Audio Ltd
maker	00 21 12	BauM Software
maker	00 21 13	Machinewerks Ltd.
maker	00 21 14	Xiamen Elane Electronics
maker	00 21 15	Marshall Amplification PLC
maker	00 21 16	Kiwitechnics Ltd
maker	00 21 17	Rob Papen
maker	00 21 18	Spicetone OU
maker	00 21 19	V3Sound
maker	00 21 1A	IK Multimedia
maker	00 21 1B	Novalia Ltd
maker	00 21 1C	Modor Music
maker	00 21 1D	Ableton
maker	00 21 1E	Dtronics
maker	00 21 1F	ZAQ Audio
maker	00 21 20	Muabaobao Education Technology Co Ltd
maker	00 21 21	Flux Effects
maker	00 21 22	Audiothingies (MCDA)
maker	00 21 23	Retrokits
maker	00 21 24	Morningstar FX Pte Ltd
maker	00 21 25	Changsha Hotone Audio Co Ltd
maker	00 21 26	Expressive E
maker	00 21 27	Expert Sleepers Ltd
maker	00 21 28	Timecode-Vision Technology
maker	00 21 29	Hornberg Research GbR
maker	00 21 2A	Sonic Potions
maker	00 21 2B	Audiofront
maker	00 21 2C	Fred’s Lab
maker	00 21 2D	Audio Modeling
maker	00 21 2E	C. Bechstein Digital GmbH
maker	00 21 2F	Motas Electronics Ltd
maker	00 21 30	Elk Audio
maker	00 21 31	Sonic Academy Ltd
maker	00 21 32	Bome Software
maker	00 21 33	AODYO SAS
maker	00 21 34	Pianoforce S.R.O
maker	00 21 35	Dreadbox P.C.
maker	00 21 36	TouchKeys Instruments Ltd
maker	00 21 37	The Gigrig Ltd
maker	00 21 38	ALM Co
maker	00 21 39	CH Sound Design
maker	00 21 3A	Beat Bars
maker	00 21 3B	Blokas
maker	00 21 3C	GEWA Music GmbH
maker	00 21 3D	dadamachines
maker	00 21 3E	Augmented Instruments Ltd (Bela)
maker	00 21 3F	Supercritical Ltd
maker	00 21 40	Genki Instruments
maker	00 21 41	Marienberg Devices Germany
maker	00 21 42	Supperware Ltd
maker	00 21 43	Imoxplus BVBA
maker	00 21 44	Swapp Technologies SRL
maker	00 21 45	Electra One S.R.O.
maker	00 21 46	Digital Clef Limited
maker	00 21 47	Paul Whittington Group Ltd
maker	00 21 48	Music Hackspace
maker	00 21 49	Bitwig GMBH
maker	00 21 4A	Enhancia
maker	00 21 4B	KV 331
maker	00 21 4C	Tehnicadelarte
maker	00 21 4D	Endlesss Studio
maker	00 21 4E	Dongguan MIDIPLUS Co., LTD
maker	00 21 4F	Gracely Pty Ltd.
maker	00 21 50	Embodme
maker	00 21 51	MuseScore
maker	00 21 52	EPFL (E-Lab)
maker	00 21 53	Orb3 Ltd.
maker	00 21 54	Pitch Innovations
maker	00 21 55	Playces
maker	00 21 56	UDO Audio LTD
maker	00 21 57	RSS Sound Design
maker	00 21 58	Nonlinear Labs GmbH
maker	00 21 59	Robkoo Information & Technologies Co., Ltd.
maker	00 21 5A	Cari Electronic
maker	00 21 5B	Oxi Electronic Instruments SL
maker	00 21 5C	XMPT
maker	00 21 5D	SHANGHAI HUAXIN MUSICAL INSTRUMENT
maker	00 21 5E	Shenzhen Huashi Technology Co., Ltd
maker	00 21 60	Guangzhou Rantion Technology Co., Ltd.
maker	00 21 61	Ryme Music
maker	00 21 62	GS Music
maker	00 21 63	Shenzhen Flamma Innovation Co., Ltd
maker	00 21 64	Shenzhen Mooer Audio Co.,LTD.
maker	00 21 65	Raw Material Software Limited (JUCE)
maker	00 21 66	Birdkids
maker	00 21 67	Beijing QianYinHuLian Tech. Co
maker	00 21 68	Nimikry Music OG
maker	00 21 69	Newzik
maker	00 21 6A	Hamburg Wave
maker	00 21 6B	Grimm Audio
maker	00 21 6C	Arcana Instruments LTD.
maker	00 21 6D	GameChanger Audio
maker	00 21 6E	OakTone
maker	00 21 6F	The Digi-Gurdy: A MIDI Hurdy Gurdy
maker	00 21 70	MusiKraken
maker	00 21 71	PhotoSynth > InterFACE
maker	00 21 72	Instruments of Things
maker	00 21 73	oodi
maker	00 21 74	Komires Sp. z o.o.
maker	00 21 75	Lehle GmbH
maker	00 21 76	Joué Music Instruments
maker	00 21 77	Guangzhou Pearl River Amason Digital Musical Instrument Co. Ltd
maker	00 21 78	Rhesus Engineering GmbH
maker	00 21 79	Bremmers Audio Design
maker	00 21 7A	Cherub Technology Co., Ltd
maker	00 21 7B	Synthstrom Audible
maker	00 21 7C	Neural DSP Technologies Oy
maker	00 21 7D	2box AB
maker	00 21 7E	Intuitive Instruments
maker	00 21 7F	Twisted-electrons
maker	00 22 00	Wildcard Engineering BV
maker	00 22 01	Dato Musical Instruments
maker	00 22 02	JTJ AUDIO
maker	00 22 03	Melbourne Instruments
maker	00 22 04	AZMINO
maker	00 22 05	TELEMIDI (TRIGITAL PTY LTD)
maker	00 22 06	Tylium
maker	00 22 07	Engineering Lab
maker	00 22 08	Archaea Modular Synthesis Ltd.
maker	00 22 09	Tentacle Sync GmbH
maker	00 22 0A	Misa Digital Pty Ltd
maker	00 22 0B	Heavy Procrastination Industries ApS
maker	00 22 0C	Telepathic Pty Ltd
maker	00 22 0D	Neoharp LLC-FZ
maker	00 22 0E	Rhodes Music Group
maker	00 22 0F	Halbestunde GmbH
maker	00 22 11	FluQe
maker	00 22 12	Blackmagic Design Pty. Ltd.
maker	00 22 13	Tangible Waves
maker	00 22 14	Huebner Informationselektronik
maker	00 22 15	Addictive Instruments
maker	00 22 16	Lightreft KK
maker	00 22 17	Morphor
maker	00 22 18	Filisia Interfaces LtD
maker	00 22 19	Neuzeit Instruments
maker	00 22 1A	KOMA Elektronik
maker	00 22 1B	Freshwater Instruments
maker	00 22 1C	Full Fat
maker	00 22 1D	Gooroo Controllers
maker	00 22 1E	JK
maker	00 22 1F	Shenzhen Dale Sensor Tech Co., Ltd.
maker	00 22 20	Antescofo
maker	00 22 21	Nanjing Qinheng Microelectronics Co., Ltd.
maker	00 22 22	PopuMusic Global INC
maker	00 22 23	SynthHead
maker	00 22 24	Joël Krähemann
maker	00 22 25	Thomas Neumann Licht und Ton
maker	00 22 26	Apaeron
maker	00 22 27	Logic des Audio
maker	00 22 28	Viktor Wallner Software Engineering
maker	00 22 29	Soundventure Ltd.
maker	00 22 2A	ChamSys Limited
maker	00 22 2B	GlassworksAudio
maker	00 22 2C	Dubreq Ltd
maker	00 22 2D	Beyerdynamic GmbH & Co. KG
maker	00 22 2E	Digit Music
maker	00 22 2F	5of12
maker	00 22 30	Cavit Scale
maker	00 22 31	SHIK
maker	00 22 32	MODARTT
maker	00 22 33	深圳市四季宏胜科技有限公司
maker	00 22 34	Ugreen Group Limited
maker	00 22 35	PHASE
maker	00 22 36	Nitrologic
maker	00 22 37	Realize IT GmbH
maker	00 22 38	Intech Studio Kft.
maker	00 22 39	Audio System Germany
maker	00 22 3B	Hermann Seib EDV-Dienstleistungen
maker	00 22 3C	Softube
maker	00 22 3D	Collet Instruments Inc.
maker	00 22 3E	Marenius Elektronikutveckling AB
maker	00 22 3F	Atlas Copco Airpower NV
maker	00 22 40	Componental ApS
maker	00 22 41	M2D2 Ltd
maker	00 22 42	Root Developers SpA
maker	00 22 43	Kill Room
maker	00 22 44	Frap Tools srls
maker	00 22 45	Lenovo Information Products (Shenzhen) Co., Ltd.
maker	00 22 46	CHROMATEQ
maker	00 22 47	Audio Inventions Ltd
maker	00 22 48	B4-DISTRIBUTION GmbH
maker	00 22 49	Veenema Electronics
maker	00 22 4A	DIRE Studio
maker	00 22 4B	Tangent Yard AB
maker	00 22 4C	Keshinomi Koubou
maker	00 22 4D	MARKBASS SPA
maker	00 22 4E	KT Micro, Inc.
maker	00 22 4F	Injoinic Technology Co., Ltd
maker	00 22 50	Alien Consulting (alienmodular)
maker	00 22 51	Bayes GmbH
maker	40	Kawai
maker	41	Roland
maker	42	Korg
maker	43	Yamaha
maker	44	Casio
maker	46	Kamiya Studio Co. Ltd
maker	47	Akai
maker	48	Victor Company of Japan, Ltd.
maker	4B	Fujitsu Limited
maker	4C	Sony Corporation
maker	4E	Teac Corporation
maker	50	Matsushita Electric Industrial Co., Ltd
maker	51	Fostex Corporation
maker	52	Zoom Corporation
maker	54	Matsushita Communication Industrial Co., Ltd.
maker	55	Suzuki Musical Instruments MFG. Co., Ltd.
maker	56	Fuji Sound Corporation Ltd.
maker	57	Acoustic Technical Laboratory, Inc.
maker	59	Faith, Inc.
maker	5A	Internet Corporation
maker	5C	Seekers Co. Ltd.
maker	5F	SD Card Association
maker	00 40 00	Crimson Technology Inc.
maker	00 40 01	Softbank Mobile Corp
maker	00 40 03	D&M Holdings Inc.
maker	00 40 04	Xing Inc.
maker	00 40 05	AlphaTheta Corporation
maker	00 40 06	Pioneer Corporation
maker	00 40 07	Slik Corporation
maker	00 40 08	TFab Works
maker	00 48 00	sigboost Inc.
maker	00 48 01	Lost Technology
maker	00 48 02	Fan Wind God
maker	00 48 03	Tsukuba Scientific Co., Ltd.
maker	00 48 04	Sonicware Co., Ltd.
maker	00 48 05	Poppy Seed Studio
maker	00 48 06	BLACK CORPORATION LLC
maker	00 48 07	G-TONE Giken Co., Ltd.
maker	00 48 08	NITROPLASMA
model	41 ** 10	Roland S-10/S-220
model	41 ** 13	Roland GP-8
model	41 ** 14	Roland D-50 family
model	41 ** 16	Roland MT-32 family
model	41 ** 1D	Roland TR-626
model	41 ** 23	Roland U-110
model	41 ** 26	Roland GS-6
model	41 ** 2B	Roland U-20/U-220
model	41 ** 2C	Roland R-5
model	41 ** 34	Roland S-760/S-770
model	41 ** 36	Roland R-8M
model	41 ** 42	Roland GS
model	41 ** 45	Roland Sound Canvas
model	41 ** 46	Roland JV-80 family
model	41 ** 52	Boss DR-660
model	41 ** 59	Roland SRV-330
model	41 ** 6A	Roland JV-1080 family
model	41 ** 7B	Roland XP-10
model	41 ** 00 06	Roland JP-8080
model	41 ** 00 0A	Roland TD-10
model	41 ** 00 0B	Roland JX-305/MC-307
model	41 ** 00 10	Roland XV series
model	41 ** 00 20	Roland TD-8
model	41 ** 00 23	Boss VF-1
model	41 ** 00 27	Roland VG-88
model	41 ** 00 30	Roland GR-33
model	41 ** 00 3F	Roland TD-6
model	41 ** 00 41	Boss DR-670
model	41 ** 00 43	Roland RD-700
model	41 ** 00 4A	Roland SH-32
model	41 ** 00 53	Roland V-Synth
model	41 ** 00 59	Roland MC-909
model	41 ** 00 64	Roland Juno-D
model	41 ** 00 6B	Roland Fantom-S/X
model	41 ** 00 7A	Roland TD-20
model	41 ** 00 00 02	Boss DR-880
model	41 ** 00 00 03	Roland RD-700SX
model	41 ** 00 00 06	Boss GT-8
model	41 ** 00 00 15	Roland Juno-G
model	41 ** 00 00 2B	Roland RD-700GX
model	41 ** 00 00 3A	Roland Juno-DS
model	41 ** 00 00 41	Roland GAIA SH-01
model	41 ** 00 00 60	Boss GT-100
model	41 ** 00 00 64	Roland INTEGRA-7
model	41 ** 00 00 00 0E	Roland JD-Xi
model	41 ** 00 00 00 0F	Roland JD-XA
model	41 ** 00 00 00 44	Roland SE-02
model	43 0* 00	Yamaha DX7
model	43 0* 09	Yamaha DX7
model	43 ** 4C	Yamaha XG
model	43 ** 49	Yamaha MU series
model	43 ** 59	Yamaha MU series
model	43 1* 27	Yamaha Master Tuning
model	43 ** 5C	Yamaha AN200
model	43 ** 5E	Yamaha FS1R
model	43 ** 62	Yamaha DX200
model	43 ** 64	Yamaha S series
model	43 ** 6D	Yamaha AN200/DX200
model	43 ** 7F 00	Yamaha MO6
model	43 ** 7F 03	Yamaha Motif XS
model	43 ** 7F 12	Yamaha Motif XF
model	43 ** 7F 1C 02	Yamaha Montage
model	43 ** 7F 1C 03	Yamaha Reface CS
model	43 ** 7F 1C 04	Yamaha Reface CP
model	43 ** 7F 1C 05	Yamaha Reface DX
model	42 ** 03	Korg DW-8000/EX-8000
model	42 3* 07	Korg SQD-1
model	42 3* 16	Korg DDD-5
model	42 3* 19	Korg M1
model	42 3* 20	Korg A3
model	42 3* 28	Korg Wavestation
model	42 3* 2B	Korg 01/W
model	42 3* 4A	Korg SG
model	42 3* 50	Korg Triton
model	42 3* 58	Korg MS2000/microKORG
model	42 3* 63	Korg TR
model	42 3* 69	Korg Electribe EMX-1
model	42 3* 71	Korg Electribe ESX-1
model	42 3* 72	Korg RADIAS
model	42 3* 7D	Korg R3
model	42 3* 00 01 05	Korg M50
model	42 3* 00 01 2C	Korg minilogue
model	42 3* 00 01 2F	Korg volca fm
model	42 3* 00 01 44	Korg monologue
model	42 3* 00 01 4B	Korg prologue
model	42 3* 00 01 51	Korg minilogue xd
model	40 ** ** 00 01	Kawai K3
model	40 ** ** 00 02	Kawai K5
model	40 ** ** 00 03	Kawai K1
model	40 ** ** 00 04	Kawai K4
model	40 ** ** 00 06	Kawai XD-5
model	40 ** ** 00 08	Kawai GMega
model	40 ** ** 00 0A	Kawai K5000
model	44 16 03	Casio XW-P1
model	47 ** ** 48	Akai S1000 family
model	00 00 0E 19	Alesis DM Pro
model	00 00 0E 1D	Alesis Andromeda A6
model	0F 01	Ensoniq Mirage
model	0F 02	Ensoniq ESQ-1/SQ-80
model	0F 05	Ensoniq VFX family
model	18 04	E-mu Proteus
model	18 06	E-mu Procussion
model	18 0A	E-mu Vintage Keys/Planet Phatt
model	18 0C	E-mu Morpheus/UltraProteus
model	18 0F	E-mu Proteus 2000 family
model	07 ** 78	Kurzweil K2000 series
model	33 ** 04	Clavia Nord Lead
model	3E 00	Waldorf Microwave
model	3E 0B	Waldorf Pulse
model	3E 0E	Waldorf Microwave II/XT
model	3E 0F	Waldorf Q
model	3E 10	Waldorf microQ
model	3E 13	Waldorf Blofeld
model	3E 22	Waldorf Kyra
model	00 20 29 40	Novation A-Station
model	00 20 29 41	Novation K-Station
model	00 20 29 01 60	Novation Circuit
universal	7E ** 01	Sample Dump Header
universal	7E ** 02	Sample Dump Data
universal	7E ** 03	Sample Dump Request
universal	7E ** 04	MIDI Time Code Setup
universal	7E ** 04 00	MIDI Time Code Setup: Special
universal	7E ** 04 01	MIDI Time Code Setup: Punch In
universal	7E ** 04 02	MIDI Time Code Setup: Punch Out
universal	7E ** 04 03	MIDI Time Code Setup: Delete Punch In
universal	7E ** 04 04	MIDI Time Code Setup: Delete Punch Out
universal	7E ** 04 05	MIDI Time Code Setup: Event Start
universal	7E ** 04 06	MIDI Time Code Setup: Event Stop
universal	7E ** 04 07	MIDI Time Code Setup: Event Start with Info
universal	7E ** 04 08	MIDI Time Code Setup: Event Stop with Info
universal	7E ** 04 09	MIDI Time Code Setup: Delete Event Start
universal	7E ** 04 0A	MIDI Time Code Setup: Delete Event Stop
universal	7E ** 04 0B	MIDI Time Code Setup: Cue Point
universal	7E ** 04 0C	MIDI Time Code Setup: Cue Point with Info
universal	7E ** 04 0D	MIDI Time Code Setup: Delete Cue Point
universal	7E ** 04 0E	MIDI Time Code Setup: Event Name
universal	7E ** 05	Sample Dump Extension
universal	7E ** 05 01	Sample Loop Points
universal	7E ** 05 02	Sample Loop Points Request
universal	7E ** 05 03	Sample Name
universal	7E ** 05 04	Sample Name Request
universal	7E ** 05 05	Extended Sample Dump Header
universal	7E ** 05 06	Extended Sample Loop Points
universal	7E ** 05 07	Extended Sample Loop Points Request
universal	7E ** 06	General Information
universal	7E ** 06 01	Identity Request
universal	7E ** 06 02	Identity Reply
universal	7E ** 07	File Dump
universal	7E ** 07 01	File Dump Header
universal	7E ** 07 02	File Dump Data
universal	7E ** 07 03	File Dump Request
universal	7E ** 08	Tuning
universal	7E ** 08 00	Tuning Bulk Dump Request
universal	7E ** 08 01	Tuning Bulk Dump
universal	7E ** 08 03	Tuning Dump Request
universal	7E ** 08 04	Key-Based Tuning Dump
universal	7E ** 08 05	Scale/Octave Tuning Dump (1-byte)
universal	7E ** 08 06	Scale/Octave Tuning Dump (2-byte)
universal	7E ** 08 07	Single Note Tuning Change with Bank
universal	7E ** 08 08	Scale/Octave Tuning (1-byte)
universal	7E ** 08 09	Scale/Octave Tuning (2-byte)
universal	7E ** 09	General MIDI
universal	7E ** 09 01	GM System On
universal	7E ** 09 02	GM System Off
universal	7E ** 09 03	GM2 System On
universal	7E ** 0A	Downloadable Sounds
universal	7E ** 0A 01	Downloadable Sounds On
universal	7E ** 0A 02	Downloadable Sounds Off
universal	7E ** 0A 03	Downloadable Sounds Voice Allocation Off
universal	7E ** 0A 04	Downloadable Sounds Voice Allocation On
universal	7E ** 0B	File Reference
universal	7E ** 0B 01	File Reference: Open File
universal	7E ** 0B 02	File Reference: Select Contents
universal	7E ** 0B 03	File Reference: Open File and Select Contents
universal	7E ** 0B 04	File Reference: Close File
universal	7E ** 0C	MIDI Visual Control
universal	7E ** 0D	MIDI Capability Inquiry
universal	7E ** 7B	End of File
universal	7E ** 7C	Wait
universal	7E ** 7D	Cancel
universal	7E ** 7E	Not Acknowledged
universal	7E ** 7F	Acknowledged
universal	7F ** 01	MIDI Time Code
universal	7F ** 01 01	MIDI Time Code Position
universal	7F ** 01 02	MIDI Time Code User Bits
universal	7F ** 02	MIDI Show Control
universal	7F ** 03	Notation
universal	7F ** 03 01	Bar Number
universal	7F ** 03 02	Time Signature (Immediate)
universal	7F ** 03 42	Time Signature (Delayed)
universal	7F ** 04	Device Control
universal	7F ** 04 01	Master Volume
universal	7F ** 04 02	Master Balance
universal	7F ** 04 03	Master Fine Tuning
universal	7F ** 04 04	Master Coarse Tuning
universal	7F ** 04 05	Global Parameter Control
universal	7F ** 05	MIDI Time Code Cueing
universal	7F ** 05 00	MIDI Time Code Cueing: Special
universal	7F ** 05 01	MIDI Time Code Cueing: Punch In
universal	7F ** 05 02	MIDI Time Code Cueing: Punch Out
universal	7F ** 05 05	MIDI Time Code Cueing: Event Start
universal	7F ** 05 06	MIDI Time Code Cueing: Event Stop
universal	7F ** 05 07	MIDI Time Code Cueing: Event Start with Info
universal	7F ** 05 08	MIDI Time Code Cueing: Event Stop with Info
universal	7F ** 05 0B	MIDI Time Code Cueing: Cue Point
universal	7F ** 05 0C	MIDI Time Code Cueing: Cue Point with Info
universal	7F ** 05 0E	MIDI Time Code Cueing: Event Name
universal	7F ** 06	MIDI Machine Control Command
universal	7F ** 07	MIDI Machine Control Response
universal	7F ** 08	Tuning
universal	7F ** 08 02	Single Note Tuning Change
universal	7F ** 08 07	Single Note Tuning Change with Bank
universal	7F ** 08 08	Scale/Octave Tuning (1-byte)
universal	7F ** 08 09	Scale/Octave Tuning (2-byte)
universal	7F ** 09	Controller Destination
universal	7F ** 09 01	Controller Destination: Channel Aftertouch
universal	7F ** 09 02	Controller Destination: Poly Aftertouch
universal	7F ** 09 03	Controller Destination: Control Change
universal	7F ** 0A	Key-Based Instrument Control
universal	7F ** 0B	Scalable Polyphony
universal	7F ** 0C	Mobile Phone Control
gs	00 00 7F	System Mode Set
gs	40 00 00	Master Tune
gs	40 00 04	Master Volume
gs	40 00 05	Master Key Shift
gs	40 00 06	Master Pan
gs	40 00 7F	GS Reset
gs	40 01 00	Patch Name
gs	40 01 30	Reverb Macro
gs	40 01 31	Reverb Character
gs	40 01 32	Reverb Pre-LPF
gs	40 01 33	Reverb Level
gs	40 01 34	Reverb Time
gs	40 01 35	Reverb Delay Feedback
gs	40 01 37	Reverb Predelay Time
gs	40 01 38	Chorus Macro
gs	40 01 39	Chorus Pre-LPF
gs	40 01 3A	Chorus Level
gs	40 01 3B	Chorus Feedback
gs	40 01 3C	Chorus Delay
gs	40 01 3D	Chorus Rate
gs	40 01 3E	Chorus Depth
gs	40 01 3F	Chorus Send Level to Reverb
gs	40 01 40	Chorus Send Level to Delay
gs	40 01 50	Delay Macro
gs	40 01 51	Delay Pre-LPF
gs	40 01 52	Delay Time Center
gs	40 01 53	Delay Time Ratio Left
gs	40 01 54	Delay Time Ratio Right
gs	40 01 55	Delay Level Center
gs	40 01 56	Delay Level Left
gs	40 01 57	Delay Level Right
gs	40 01 58	Delay Level
gs	40 01 59	Delay Feedback
gs	40 01 5A	Delay Send Level to Reverb
gs	40 02 00	EQ Low Frequency
gs	40 02 01	EQ Low Gain
gs	40 02 02	EQ High Frequency
gs	40 02 03	EQ High Gain
gs	40 03 00	EFX Type
gs	40 03 03	EFX Parameter 1
gs	40 03 04	EFX Parameter 2
gs	40 03 05	EFX Parameter 3
gs	40 03 06	EFX Parameter 4
gs	40 03 07	EFX Parameter 5
gs	40 03 08	EFX Parameter 6
gs	40 03 09	EFX Parameter 7
gs	40 03 0A	EFX Parameter 8
gs	40 03 0B	EFX Parameter 9
gs	40 03 0C	EFX Parameter 10
gs	40 03 0D	EFX Parameter 11
gs	40 03 0E	EFX Parameter 12
gs	40 03 0F	EFX Parameter 13
gs	40 03 10	EFX Parameter 14
gs	40 03 11	EFX Parameter 15
gs	40 03 12	EFX Parameter 16
gs	40 03 13	EFX Parameter 17
gs	40 03 14	EFX Parameter 18
gs	40 03 15	EFX Parameter 19
gs	40 03 16	EFX Parameter 20
gs	40 03 17	EFX Send Level to Reverb
gs	40 03 18	EFX Send Level to Chorus
gs	40 03 19	EFX Send Level to Delay
gs	40 03 1B	EFX Control Source 1
gs	40 03 1C	EFX Control Depth 1
gs	40 03 1D	EFX Control Source 2
gs	40 03 1E	EFX Control Depth 2
gs	40 03 1F	EFX Send EQ Switch
gs	40 1* 00	Tone Number
gs	40 1* 02	Receive Channel
gs	40 1* 03	Receive Pitch Bend
gs	40 1* 04	Receive Channel Aftertouch
gs	40 1* 05	Receive Program Change
gs	40 1* 06	Receive Control Change
gs	40 1* 07	Receive Poly Aftertouch
gs	40 1* 08	Receive Note Message
gs	40 1* 09	Receive RPN
gs	40 1* 0A	Receive NRPN
gs	40 1* 0B	Receive Modulation
gs	40 1* 0C	Receive Volume
gs	40 1* 0D	Receive Pan
gs	40 1* 0E	Receive Expression
gs	40 1* 0F	Receive Sustain
gs	40 1* 10	Receive Portamento
gs	40 1* 11	Receive Sostenuto
gs	40 1* 12	Receive Soft Pedal
gs	40 1* 13	Mono/Poly Mode
gs	40 1* 14	Assign Mode
gs	40 1* 15	Use for Rhythm Part
gs	40 1* 16	Pitch Key Shift
gs	40 1* 17	Pitch Offset Fine
gs	40 1* 19	Level
gs	40 1* 1A	Velocity Sense Depth
gs	40 1* 1B	Velocity Sense Offset
gs	40 1* 1C	Pan
gs	40 1* 1D	Keyboard Range Low
gs	40 1* 1E	Keyboard Range High
gs	40 1* 1F	CC1 Controller Number
gs	40 1* 20	CC2 Controller Number
gs	40 1* 21	Chorus Send Level
gs	40 1* 22	Reverb Send Level
gs	40 1* 23	Receive Bank Select
gs	40 1* 24	Receive Bank Select LSB
gs	40 1* 2A	Pitch Fine Tune
gs	40 1* 2C	Delay Send Level
gs	40 1* 30	Vibrato Rate
gs	40 1* 31	Vibrato Depth
gs	40 1* 32	Filter Cutoff
gs	40 1* 33	Filter Resonance
gs	40 1* 34	Envelope Attack
gs	40 1* 35	Envelope Decay
gs	40 1* 36	Envelope Release
gs	40 1* 37	Vibrato Delay
gs	40 1* 40	Scale Tuning
gs	40 01 10	Voice Reserve
gs	40 01 36	Reverb Send Level to Chorus
gs	40 2* 00	Modulation Pitch Control
gs	40 2* 01	Modulation TVF Cutoff Control
gs	40 2* 02	Modulation Amplitude Control
gs	40 2* 03	Modulation LFO1 Rate Control
gs	40 2* 04	Modulation LFO1 Pitch Depth
gs	40 2* 05	Modulation LFO1 TVF Depth
gs	40 2* 06	Modulation LFO1 TVA Depth
gs	40 2* 07	Modulation LFO2 Rate Control
gs	40 2* 08	Modulation LFO2 Pitch Depth
gs	40 2* 09	Modulation LFO2 TVF Depth
gs	40 2* 0A	Modulation LFO2 TVA Depth
gs	40 2* 10	Pitch Bend Pitch Control
gs	40 2* 11	Pitch Bend TVF Cutoff Control
gs	40 2* 12	Pitch Bend Amplitude Control
gs	40 2* 13	Pitch Bend LFO1 Rate Control
gs	40 2* 14	Pitch Bend LFO1 Pitch Depth
gs	40 2* 15	Pitch Bend LFO1 TVF Depth
gs	40 2* 16	Pitch Bend LFO1 TVA Depth
gs	40 2* 17	Pitch Bend LFO2 Rate Control
gs	40 2* 18	Pitch Bend LFO2 Pitch Depth
gs	40 2* 19	Pitch Bend LFO2 TVF Depth
gs	40 2* 1A	Pitch Bend LFO2 TVA Depth
gs	40 2* 20	Channel Aftertouch Pitch Control
gs	40 2* 21	Channel Aftertouch TVF Cutoff Control
gs	40 2* 22	Channel Aftertouch Amplitude Control
gs	40 2* 23	Channel Aftertouch LFO1 Rate Control
gs	40 2* 24	Channel Aftertouch LFO1 Pitch Depth
gs	40 2* 25	Channel Aftertouch LFO1 TVF Depth
gs	40 2* 26	Channel Aftertouch LFO1 TVA Depth
gs	40 2* 27	Channel Aftertouch LFO2 Rate Control
gs	40 2* 28	Channel Aftertouch LFO2 Pitch Depth
gs	40 2* 29	Channel Aftertouch LFO2 TVF Depth
gs	40 2* 2A	Channel Aftertouch LFO2 TVA Depth
gs	40 2* 30	Poly Aftertouch Pitch Control
gs	40 2* 31	Poly Aftertouch TVF Cutoff Control
gs	40 2* 32	Poly Aftertouch Amplitude Control
gs	40 2* 33	Poly Aftertouch LFO1 Rate Control
gs	40 2* 34	Poly Aftertouch LFO1 Pitch Depth
gs	40 2* 35	Poly Aftertouch LFO1 TVF Depth
gs	40 2* 36	Poly Aftertouch LFO1 TVA Depth
gs	40 2* 37	Poly Aftertouch LFO2 Rate Control
gs	40 2* 38	Poly Aftertouch LFO2 Pitch Depth
gs	40 2* 39	Poly Aftertouch LFO2 TVF Depth
gs	40 2* 3A	Poly Aftertouch LFO2 TVA Depth
gs	40 2* 40	CC1 Pitch Control
gs	40 2* 41	CC1 TVF Cutoff Control
gs	40 2* 42	CC1 Amplitude Control
gs	40 2* 43	CC1 LFO1 Rate Control
gs	40 2* 44	CC1 LFO1 Pitch Depth
gs	40 2* 45	CC1 LFO1 TVF Depth
gs	40 2* 46	CC1 LFO1 TVA Depth
gs	40 2* 47	CC1 LFO2 Rate Control
gs	40 2* 48	CC1 LFO2 Pitch Depth
gs	40 2* 49	CC1 LFO2 TVF Depth
gs	40 2* 4A	CC1 LFO2 TVA Depth
gs	40 2* 50	CC2 Pitch Control
gs	40 2* 51	CC2 TVF Cutoff Control
gs	40 2* 52	CC2 Amplitude Control
gs	40 2* 53	CC2 LFO1 Rate Control
gs	40 2* 54	CC2 LFO1 Pitch Depth
gs	40 2* 55	CC2 LFO1 TVF Depth
gs	40 2* 56	CC2 LFO1 TVA Depth
gs	40 2* 57	CC2 LFO2 Rate Control
gs	40 2* 58	CC2 LFO2 Pitch Depth
gs	40 2* 59	CC2 LFO2 TVF Depth
gs	40 2* 5A	CC2 LFO2 TVA Depth
gs	40 4* 00	Tone Map Number
gs	40 4* 01	Tone Map 0 Number
gs	40 4* 20	EQ On/Off
gs	40 4* 21	Output Assign
gs	40 4* 22	EFX Assign
gs	41 *0 **	Drum Map Name
gs	41 *1 **	Play Note Number
gs	41 *2 **	Level
gs	41 *3 **	Assign Group
gs	41 *4 **	Pan
gs	41 *5 **	Reverb Send Level
gs	41 *6 **	Chorus Send Level
gs	41 *7 **	Receive Note Off
gs	41 *8 **	Receive Note On
gs	41 *9 **	Delay Send Level
gs	00 01 **	Part Block Assign
gs	08 ** **	Setup Bulk Dump
gs	20 ** **	User Tone Bank
gs	21 ** **	User Drum Set
gs	28 ** **	User Tone Bank Bulk Dump
gs	29 ** **	User Drum Set Bulk Dump
gs	48 ** **	System and Part Bulk Dump
gs	49 ** **	Drum Setup Bulk Dump
xg	00 00 00	Master Tune
xg	00 00 04	Master Volume
xg	00 00 05	Master Attenuator
xg	00 00 06	Transpose
xg	00 00 7D	Drum Setup Reset
xg	00 00 7E	XG System On
xg	00 00 7F	All Parameter Reset
xg	02 01 00	Reverb Type
xg	02 01 02	Reverb Parameter 1
xg	02 01 03	Reverb Parameter 2
xg	02 01 04	Reverb Parameter 3
xg	02 01 05	Reverb Parameter 4
xg	02 01 06	Reverb Parameter 5
xg	02 01 07	Reverb Parameter 6
xg	02 01 08	Reverb Parameter 7
xg	02 01 09	Reverb Parameter 8
xg	02 01 0A	Reverb Parameter 9
xg	02 01 0B	Reverb Parameter 10
xg	02 01 0C	Reverb Return
xg	02 01 0D	Reverb Pan
xg	02 01 10	Reverb Parameter 11
xg	02 01 11	Reverb Parameter 12
xg	02 01 12	Reverb Parameter 13
xg	02 01 13	Reverb Parameter 14
xg	02 01 14	Reverb Parameter 15
xg	02 01 15	Reverb Parameter 16
xg	02 01 20	Chorus Type
xg	02 01 22	Chorus Parameter 1
xg	02 01 23	Chorus Parameter 2
xg	02 01 24	Chorus Parameter 3
xg	02 01 25	Chorus Parameter 4
xg	02 01 26	Chorus Parameter 5
xg	02 01 27	Chorus Parameter 6
xg	02 01 28	Chorus Parameter 7
xg	02 01 29	Chorus Parameter 8
xg	02 01 2A	Chorus Parameter 9
xg	02 01 2B	Chorus Parameter 10
xg	02 01 2C	Chorus Return
xg	02 01 2D	Chorus Pan
xg	02 01 2E	Send Chorus to Reverb
xg	02 01 30	Chorus Parameter 11
xg	02 01 31	Chorus Parameter 12
xg	02 01 32	Chorus Parameter 13
xg	02 01 33	Chorus Parameter 14
xg	02 01 34	Chorus Parameter 15
xg	02 01 35	Chorus Parameter 16
xg	02 01 40	Variation Type
xg	02 01 42	Variation Parameter 1
xg	02 01 44	Variation Parameter 2
xg	02 01 46	Variation Parameter 3
xg	02 01 48	Variation Parameter 4
xg	02 01 4A	Variation Parameter 5
xg	02 01 4C	Variation Parameter 6
xg	02 01 4E	Variation Parameter 7
xg	02 01 50	Variation Parameter 8
xg	02 01 52	Variation Parameter 9
xg	02 01 54	Variation Parameter 10
xg	02 01 56	Variation Return
xg	02 01 57	Variation Pan
xg	02 01 58	Send Variation to Reverb
xg	02 01 59	Send Variation to Chorus
xg	02 01 5A	Variation Connection
xg	02 01 5B	Variation Part Number
xg	02 01 5C	Modulation Variation Control Depth
xg	02 01 5D	Pitch Bend Variation Control Depth
xg	02 01 5E	Channel Aftertouch Variation Control Depth
xg	02 01 5F	AC1 Variation Control Depth
xg	02 01 60	AC2 Variation Control Depth
xg	02 01 70	Variation Parameter 11
xg	02 01 71	Variation Parameter 12
xg	02 01 72	Variation Parameter 13
xg	02 01 73	Variation Parameter 14
xg	02 01 74	Variation Parameter 15
xg	02 01 75	Variation Parameter 16
xg	02 40 00	EQ Type
xg	02 40 01	EQ Gain 1
xg	02 40 02	EQ Frequency 1
xg	02 40 03	EQ Q 1
xg	02 40 04	EQ Shape 1
xg	02 40 05	EQ Gain 2
xg	02 40 06	EQ Frequency 2
xg	02 40 07	EQ Q 2
xg	02 40 09	EQ Gain 3
xg	02 40 0A	EQ Frequency 3
xg	02 40 0B	EQ Q 3
xg	02 40 0D	EQ Gain 4
xg	02 40 0E	EQ Frequency 4
xg	02 40 0F	EQ Q 4
xg	02 40 11	EQ Gain 5
xg	02 40 12	EQ Frequency 5
xg	02 40 13	EQ Q 5
xg	02 40 14	EQ Shape 5
xg	08 ** 01	Bank Select MSB
xg	08 ** 02	Bank Select LSB
xg	08 ** 03	Program Number
xg	08 ** 04	Receive Channel
xg	08 ** 05	Mono/Poly Mode
xg	08 ** 06	Same Note Number Key On Assign
xg	08 ** 07	Part Mode
xg	08 ** 08	Note Shift
xg	08 ** 09	Detune
xg	08 ** 0B	Volume
xg	08 ** 0C	Velocity Sense Depth
xg	08 ** 0D	Velocity Sense Offset
xg	08 ** 0E	Pan
xg	08 ** 0F	Note Limit Low
xg	08 ** 10	Note Limit High
xg	08 ** 11	Dry Level
xg	08 ** 12	Chorus Send
xg	08 ** 13	Reverb Send
xg	08 ** 14	Variation Send
xg	08 ** 15	Vibrato Rate
xg	08 ** 16	Vibrato Depth
xg	08 ** 17	Vibrato Delay
xg	08 ** 18	Filter Cutoff
xg	08 ** 19	Filter Resonance
xg	08 ** 1A	EG Attack Time
xg	08 ** 1B	EG Decay Time
xg	08 ** 1C	EG Release Time
xg	08 ** 1D	Modulation Pitch Control
xg	08 ** 1E	Modulation Filter Control
xg	08 ** 1F	Modulation Amplitude Control
xg	08 ** 20	Modulation LFO Pitch Depth
xg	08 ** 21	Modulation LFO Filter Depth
xg	08 ** 22	Modulation LFO Amplitude Depth
xg	08 ** 23	Pitch Bend Pitch Control
xg	08 ** 24	Pitch Bend Filter Control
xg	08 ** 25	Pitch Bend Amplitude Control
xg	08 ** 26	Pitch Bend LFO Pitch Depth
xg	08 ** 27	Pitch Bend LFO Filter Depth
xg	08 ** 28	Pitch Bend LFO Amplitude Depth
xg	08 ** 30	Receive Pitch Bend
xg	08 ** 31	Receive Channel Aftertouch
xg	08 ** 32	Receive Program Change
xg	08 ** 33	Receive Control Change
xg	08 ** 34	Receive Poly Aftertouch
xg	08 ** 35	Receive Note Message
xg	08 ** 36	Receive RPN
xg	08 ** 37	Receive NRPN
xg	08 ** 38	Receive Modulation
xg	08 ** 39	Receive Volume
xg	08 ** 3A	Receive Pan
xg	08 ** 3B	Receive Expression
xg	08 ** 3C	Receive Sustain
xg	08 ** 3D	Receive Portamento
xg	08 ** 3E	Receive Sostenuto
xg	08 ** 3F	Receive Soft Pedal
xg	08 ** 40	Receive Bank Select
xg	08 ** 41	Scale Tuning C
xg	08 ** 42	Scale Tuning C#
xg	08 ** 43	Scale Tuning D
xg	08 ** 44	Scale Tuning D#
xg	08 ** 45	Scale Tuning E
xg	08 ** 46	Scale Tuning F
xg	08 ** 47	Scale Tuning F#
xg	08 ** 48	Scale Tuning G
xg	08 ** 49	Scale Tuning G#
xg	08 ** 4A	Scale Tuning A
xg	08 ** 4B	Scale Tuning A#
xg	08 ** 4C	Scale Tuning B
xg	08 ** 4D	Channel Aftertouch Pitch Control
xg	08 ** 4E	Channel Aftertouch Filter Control
xg	08 ** 4F	Channel Aftertouch Amplitude Control
xg	08 ** 50	Channel Aftertouch LFO Pitch Depth
xg	08 ** 51	Channel Aftertouch LFO Filter Depth
xg	08 ** 52	Channel Aftertouch LFO Amplitude Depth
xg	08 ** 53	Poly Aftertouch Pitch Control
xg	08 ** 54	Poly Aftertouch Filter Control
xg	08 ** 55	Poly Aftertouch Amplitude Control
xg	08 ** 56	Poly Aftertouch LFO Pitch Depth
xg	08 ** 57	Poly Aftertouch LFO Filter Depth
xg	08 ** 58	Poly Aftertouch LFO Amplitude Depth
xg	08 ** 59	AC1 Controller Number
xg	08 ** 5A	AC1 Pitch Control
xg	08 ** 5B	AC1 Filter Control
xg	08 ** 5C	AC1 Amplitude Control
xg	08 ** 5D	AC1 LFO Pitch Depth
xg	08 ** 5E	AC1 LFO Filter Depth
xg	08 ** 5F	AC1 LFO Amplitude Depth
xg	08 ** 60	AC2 Controller Number
xg	08 ** 61	AC2 Pitch Control
xg	08 ** 62	AC2 Filter Control
xg	08 ** 63	AC2 Amplitude Control
xg	08 ** 64	AC2 LFO Pitch Depth
xg	08 ** 65	AC2 LFO Filter Depth
xg	08 ** 66	AC2 LFO Amplitude Depth
xg	08 ** 67	Portamento Switch
xg	08 ** 68	Portamento Time
xg	08 ** 69	Pitch EG Initial Level
xg	08 ** 6A	Pitch EG Attack Time
xg	08 ** 6B	Pitch EG Release Level
xg	08 ** 6C	Pitch EG Release Time
xg	08 ** 6D	Velocity Limit Low
xg	08 ** 6E	Velocity Limit High
xg	08 ** 72	EQ Bass Gain
xg	08 ** 73	EQ Treble Gain
xg	08 ** 76	EQ Bass Frequency
xg	08 ** 77	EQ Treble Frequency
xg	0A ** 20	High Pass Filter Cutoff
xg	10 0* 00	Input Gain
xg	10 0* 01	Bank Select MSB
xg	10 0* 02	Bank Select LSB
xg	10 0* 03	Program Number
xg	10 0* 04	Receive Channel
xg	10 0* 0B	Volume
xg	10 0* 0E	Pan
xg	10 0* 11	Dry Level
xg	10 0* 12	Chorus Send
xg	10 0* 13	Reverb Send
xg	10 0* 14	Variation Send
xg	10 0* 32	Receive Program Change
xg	10 0* 33	Receive Control Change
xg	10 0* 35	Mute
xg	10 0* 39	Receive Volume
xg	10 0* 3A	Receive Pan
xg	10 0* 3B	Receive Expression
xg	10 0* 40	Receive Bank Select
xg	10 0* 59	AC1 Controller Number
xg	10 0* 60	AC2 Controller Number
xg	11 00 00	A/D1,2 Mono/Stereo Mode
xg	3* ** 00	Pitch Coarse
xg	3* ** 01	Pitch Fine
xg	3* ** 02	Level
xg	3* ** 03	Alternate Group
xg	3* ** 04	Pan
xg	3* ** 05	Reverb Send
xg	3* ** 06	Chorus Send
xg	3* ** 07	Variation Send
xg	3* ** 08	Key Assign
xg	3* ** 09	Receive Note Off
xg	3* ** 0A	Receive Note On
xg	3* ** 0B	Filter Cutoff
xg	3* ** 0C	Filter Resonance
xg	3* ** 0D	EG Attack Rate
xg	3* ** 0E	EG Decay 1 Rate
xg	3* ** 0F	EG Decay 2 Rate
xg	3* ** 20	EQ Bass Gain
xg	3* ** 21	EQ Treble Gain
xg	3* ** 24	EQ Bass Frequency
xg	3* ** 25	EQ Treble Frequency
xg	3* ** 50	High Pass Filter Cutoff
xg	3* ** 60	Velocity Sense Pitch
xg	3* ** 61	Velocity Sense LPF Cutoff
xg	03 0* 00	Insertion Effect Type
xg	03 0* 02	Insertion Effect Parameter 1
xg	03 0* 03	Insertion Effect Parameter 2
xg	03 0* 04	Insertion Effect Parameter 3
xg	03 0* 05	Insertion Effect Parameter 4
xg	03 0* 06	Insertion Effect Parameter 5
xg	03 0* 07	Insertion Effect Parameter 6
xg	03 0* 08	Insertion Effect Parameter 7
xg	03 0* 09	Insertion Effect Parameter 8
xg	03 0* 0A	Insertion Effect Parameter 9
xg	03 0* 0B	Insertion Effect Parameter 10
xg	03 0* 0C	Insertion Effect Part Number
xg	03 0* 0D	Modulation Insertion Control Depth
xg	03 0* 0E	Pitch Bend Insertion Control Depth
xg	03 0* 0F	Channel Aftertouch Insertion Control Depth
xg	03 0* 10	AC1 Insertion Control Depth
xg	03 0* 11	AC2 Insertion Control Depth
xg	03 0* 20	Insertion Effect Parameter 11
xg	03 0* 21	Insertion Effect Parameter 12
xg	03 0* 22	Insertion Effect Parameter 13
xg	03 0* 23	Insertion Effect Parameter 14
xg	03 0* 24	Insertion Effect Parameter 15
xg	03 0* 25	Insertion Effect Parameter 16
xg	03 0* 30	Insertion Effect Parameter 1
xg	03 0* 32	Insertion Effect Parameter 2
xg	03 0* 34	Insertion Effect Parameter 3
xg	03 0* 36	Insertion Effect Parameter 4
xg	03 0* 38	Insertion Effect Parameter 5
xg	03 0* 3A	Insertion Effect Parameter 6
xg	03 0* 3C	Insertion Effect Parameter 7
xg	03 0* 3E	Insertion Effect Parameter 8
xg	03 0* 40	Insertion Effect Parameter 9
xg	03 0* 42	Insertion Effect Parameter 10
xg	08 ** 00	Element Reserve
xg	01 00 **	System Information
xg	06 00 **	Display Text
xg	07 00 **	Display Bitmap
xg	70 ** **	Plug-in Board Assign
rpn	00 00	Pitch Bend Sensitivity
rpn	00 01	Fine Tuning
rpn	00 02	Coarse Tuning
rpn	00 03	Tuning Program
rpn	00 04	Tuning Bank
rpn	00 05	Modulation Depth Range
rpn	00 06	MPE Configuration
rpn	3D 00	3D Sound Azimuth
rpn	3D 01	3D Sound Elevation
rpn	3D 02	3D Sound Gain
rpn	3D 03	3D Sound Distance Ratio
rpn	3D 04	3D Sound Maximum Distance
rpn	3D 05	3D Sound Gain at Maximum Distance
rpn	3D 06	3D Sound Reference Distance Ratio
rpn	3D 07	3D Sound Pan Spread Angle
rpn	3D 08	3D Sound Roll Angle
nrpn-gs	01 08	Vibrato Rate
nrpn-gs	01 09	Vibrato Depth
nrpn-gs	01 0A	Vibrato Delay
nrpn-gs	01 20	Filter Cutoff
nrpn-gs	01 21	Filter Resonance
nrpn-gs	01 63	Envelope Attack
nrpn-gs	01 64	Envelope Decay
nrpn-gs	01 66	Envelope Release
nrpn-gs	18 **	Drum Pitch
nrpn-gs	1A **	Drum Level
nrpn-gs	1C **	Drum Pan
nrpn-gs	1D **	Drum Reverb Send Level
nrpn-gs	1E **	Drum Chorus Send Level
nrpn-gs	1F **	Drum Delay Send Level
nrpn-xg	01 08	Vibrato Rate
nrpn-xg	01 09	Vibrato Depth
nrpn-xg	01 0A	Vibrato Delay
nrpn-xg	01 20	Filter Cutoff
nrpn-xg	01 21	Filter Resonance
nrpn-xg	01 63	Envelope Attack
nrpn-xg	01 64	Envelope Decay
nrpn-xg	01 66	Envelope Release
nrpn-xg	18 **	Drum Pitch
nrpn-xg	1A **	Drum Level
nrpn-xg	1C **	Drum Pan
nrpn-xg	1D **	Drum Reverb Send Level
nrpn-xg	1E **	Drum Chorus Send Level
nrpn-xg	01 24	High Pass Filter Cutoff
nrpn-xg	01 30	EQ Bass Gain
nrpn-xg	01 31	EQ Treble Gain
nrpn-xg	01 34	EQ Bass Frequency
nrpn-xg	01 35	EQ Treble Frequency
nrpn-xg	14 **	Drum Filter Cutoff
nrpn-xg	15 **	Drum Filter Resonance
nrpn-xg	16 **	Drum Envelope Attack
nrpn-xg	17 **	Drum Envelope Decay
nrpn-xg	19 **	Drum Fine Pitch
nrpn-xg	1F **	Drum Variation Send Level
gs-efx	00 00	Thru
gs-efx	01 00	Stereo EQ
gs-efx	01 01	Spectrum
gs-efx	01 02	Enhancer
gs-efx	01 03	Humanizer
gs-efx	01 10	Overdrive
gs-efx	01 11	Distortion
gs-efx	01 20	Phaser
gs-efx	01 21	Auto Wah
gs-efx	01 22	Rotary
gs-efx	01 23	Stereo Flanger
gs-efx	01 24	Step Flanger
gs-efx	01 25	Tremolo
gs-efx	01 26	Auto Pan
gs-efx	01 30	Compressor
gs-efx	01 31	Limiter
gs-efx	01 40	Hexa Chorus
gs-efx	01 41	Tremolo Chorus
gs-efx	01 42	Stereo Chorus
gs-efx	01 43	Space D
gs-efx	01 44	3D Chorus
gs-efx	01 50	Stereo Delay
gs-efx	01 51	Modulation Delay
gs-efx	01 52	3 Tap Delay
gs-efx	01 53	4 Tap Delay
gs-efx	01 54	Time Control Delay
gs-efx	01 55	Reverb
gs-efx	01 56	Gate Reverb
gs-efx	01 57	3D Delay
gs-efx	01 60	2-Voice Pitch Shifter
gs-efx	01 61	Feedback Pitch Shifter
gs-efx	01 70	3D Auto
gs-efx	01 71	3D Manual
gs-efx	01 72	Lo-Fi 1
gs-efx	01 73	Lo-Fi 2
gs-efx	02 00	Overdrive → Chorus
gs-efx	02 01	Overdrive → Flanger
gs-efx	02 02	Overdrive → Delay
gs-efx	02 03	Distortion → Chorus
gs-efx	02 04	Distortion → Flanger
gs-efx	02 05	Distortion → Delay
gs-efx	02 06	Enhancer → Chorus
gs-efx	02 07	Enhancer → Flanger
gs-efx	02 08	Enhancer → Delay
gs-efx	02 09	Chorus → Delay
gs-efx	02 0A	Flanger → Delay
gs-efx	02 0B	Chorus → Flanger
gs-efx	03 00	Rotary Multi
gs-efx	04 00	Guitar Multi 1
gs-efx	04 01	Guitar Multi 2
gs-efx	04 02	Guitar Multi 3
gs-efx	04 03	Clean Guitar Multi 1
gs-efx	04 04	Clean Guitar Multi 2
gs-efx	04 05	Bass Multi
gs-efx	04 06	Rhodes Multi
gs-efx	05 00	Keyboard Multi
gs-efx	11 00	Chorus/Delay
gs-efx	11 01	Flanger/Delay
gs-efx	11 02	Chorus/Flanger
gs-efx	11 03	Overdrive/Distortion 1, 2
gs-efx	11 04	Overdrive/Distortion, Rotary
gs-efx	11 05	Overdrive/Distortion, Phaser
gs-efx	11 06	Overdrive/Distortion, Auto Wah
gs-efx	11 07	Phaser, Rotary
gs-efx	11 08	Phaser, Auto Wah
"""
}
