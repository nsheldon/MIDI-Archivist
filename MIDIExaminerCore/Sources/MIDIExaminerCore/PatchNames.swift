extension PatchCatalog {
    /// Kept in the code instead of a resource file so that the app can never be built without it.
    static let namesTable = """
# Patch and drum kit names, checked against the manufacturers' printed lists.
# GM2: Roland SC-8850 and Yamaha MU1000/2000 GM2 lists. Both use their own
#      abbreviated names, so the longer names here follow the published GM2 list.
# GS:  Roland SC-8850 and SC-88Pro manuals. The LSB column is the sound map:
#      1 SC-55, 2 SC-88, 3 SC-88Pro, 4 SC-8850.
# XG:  Yamaha MU100, MU128 and MU1000/2000 lists. The last column is the first
#      module with that voice.
# Programs count from 0.
# standard	kind	msb	lsb	program	name	introduced
GM	patch	0	0	0	Acoustic Grand Piano	-
GM	patch	0	0	1	Bright Acoustic Piano	-
GM	patch	0	0	2	Electric Grand Piano	-
GM	patch	0	0	3	Honky-tonk Piano	-
GM	patch	0	0	4	Electric Piano 1	-
GM	patch	0	0	5	Electric Piano 2	-
GM	patch	0	0	6	Harpsichord	-
GM	patch	0	0	7	Clavinet	-
GM	patch	0	0	8	Celesta	-
GM	patch	0	0	9	Glockenspiel	-
GM	patch	0	0	10	Music Box	-
GM	patch	0	0	11	Vibraphone	-
GM	patch	0	0	12	Marimba	-
GM	patch	0	0	13	Xylophone	-
GM	patch	0	0	14	Tubular Bells	-
GM	patch	0	0	15	Dulcimer	-
GM	patch	0	0	16	Drawbar Organ	-
GM	patch	0	0	17	Percussive Organ	-
GM	patch	0	0	18	Rock Organ	-
GM	patch	0	0	19	Church Organ	-
GM	patch	0	0	20	Reed Organ	-
GM	patch	0	0	21	Accordion	-
GM	patch	0	0	22	Harmonica	-
GM	patch	0	0	23	Tango Accordion	-
GM	patch	0	0	24	Acoustic Guitar (nylon)	-
GM	patch	0	0	25	Acoustic Guitar (steel)	-
GM	patch	0	0	26	Electric Guitar (jazz)	-
GM	patch	0	0	27	Electric Guitar (clean)	-
GM	patch	0	0	28	Electric Guitar (muted)	-
GM	patch	0	0	29	Overdriven Guitar	-
GM	patch	0	0	30	Distortion Guitar	-
GM	patch	0	0	31	Guitar Harmonics	-
GM	patch	0	0	32	Acoustic Bass	-
GM	patch	0	0	33	Electric Bass (finger)	-
GM	patch	0	0	34	Electric Bass (pick)	-
GM	patch	0	0	35	Fretless Bass	-
GM	patch	0	0	36	Slap Bass 1	-
GM	patch	0	0	37	Slap Bass 2	-
GM	patch	0	0	38	Synth Bass 1	-
GM	patch	0	0	39	Synth Bass 2	-
GM	patch	0	0	40	Violin	-
GM	patch	0	0	41	Viola	-
GM	patch	0	0	42	Cello	-
GM	patch	0	0	43	Contrabass	-
GM	patch	0	0	44	Tremolo Strings	-
GM	patch	0	0	45	Pizzicato Strings	-
GM	patch	0	0	46	Orchestral Harp	-
GM	patch	0	0	47	Timpani	-
GM	patch	0	0	48	String Ensemble 1	-
GM	patch	0	0	49	String Ensemble 2	-
GM	patch	0	0	50	Synth Strings 1	-
GM	patch	0	0	51	Synth Strings 2	-
GM	patch	0	0	52	Choir Aahs	-
GM	patch	0	0	53	Voice Oohs	-
GM	patch	0	0	54	Synth Voice	-
GM	patch	0	0	55	Orchestra Hit	-
GM	patch	0	0	56	Trumpet	-
GM	patch	0	0	57	Trombone	-
GM	patch	0	0	58	Tuba	-
GM	patch	0	0	59	Muted Trumpet	-
GM	patch	0	0	60	French Horn	-
GM	patch	0	0	61	Brass Section	-
GM	patch	0	0	62	Synth Brass 1	-
GM	patch	0	0	63	Synth Brass 2	-
GM	patch	0	0	64	Soprano Sax	-
GM	patch	0	0	65	Alto Sax	-
GM	patch	0	0	66	Tenor Sax	-
GM	patch	0	0	67	Baritone Sax	-
GM	patch	0	0	68	Oboe	-
GM	patch	0	0	69	English Horn	-
GM	patch	0	0	70	Bassoon	-
GM	patch	0	0	71	Clarinet	-
GM	patch	0	0	72	Piccolo	-
GM	patch	0	0	73	Flute	-
GM	patch	0	0	74	Recorder	-
GM	patch	0	0	75	Pan Flute	-
GM	patch	0	0	76	Blown Bottle	-
GM	patch	0	0	77	Shakuhachi	-
GM	patch	0	0	78	Whistle	-
GM	patch	0	0	79	Ocarina	-
GM	patch	0	0	80	Lead 1 (square)	-
GM	patch	0	0	81	Lead 2 (sawtooth)	-
GM	patch	0	0	82	Lead 3 (calliope)	-
GM	patch	0	0	83	Lead 4 (chiff)	-
GM	patch	0	0	84	Lead 5 (charang)	-
GM	patch	0	0	85	Lead 6 (voice)	-
GM	patch	0	0	86	Lead 7 (fifths)	-
GM	patch	0	0	87	Lead 8 (bass + lead)	-
GM	patch	0	0	88	Pad 1 (new age)	-
GM	patch	0	0	89	Pad 2 (warm)	-
GM	patch	0	0	90	Pad 3 (polysynth)	-
GM	patch	0	0	91	Pad 4 (choir)	-
GM	patch	0	0	92	Pad 5 (bowed)	-
GM	patch	0	0	93	Pad 6 (metallic)	-
GM	patch	0	0	94	Pad 7 (halo)	-
GM	patch	0	0	95	Pad 8 (sweep)	-
GM	patch	0	0	96	FX 1 (rain)	-
GM	patch	0	0	97	FX 2 (soundtrack)	-
GM	patch	0	0	98	FX 3 (crystal)	-
GM	patch	0	0	99	FX 4 (atmosphere)	-
GM	patch	0	0	100	FX 5 (brightness)	-
GM	patch	0	0	101	FX 6 (goblins)	-
GM	patch	0	0	102	FX 7 (echoes)	-
GM	patch	0	0	103	FX 8 (sci-fi)	-
GM	patch	0	0	104	Sitar	-
GM	patch	0	0	105	Banjo	-
GM	patch	0	0	106	Shamisen	-
GM	patch	0	0	107	Koto	-
GM	patch	0	0	108	Kalimba	-
GM	patch	0	0	109	Bagpipe	-
GM	patch	0	0	110	Fiddle	-
GM	patch	0	0	111	Shanai	-
GM	patch	0	0	112	Tinkle Bell	-
GM	patch	0	0	113	Agogo	-
GM	patch	0	0	114	Steel Drums	-
GM	patch	0	0	115	Woodblock	-
GM	patch	0	0	116	Taiko Drum	-
GM	patch	0	0	117	Melodic Tom	-
GM	patch	0	0	118	Synth Drum	-
GM	patch	0	0	119	Reverse Cymbal	-
GM	patch	0	0	120	Guitar Fret Noise	-
GM	patch	0	0	121	Breath Noise	-
GM	patch	0	0	122	Seashore	-
GM	patch	0	0	123	Bird Tweet	-
GM	patch	0	0	124	Telephone Ring	-
GM	patch	0	0	125	Helicopter	-
GM	patch	0	0	126	Applause	-
GM	patch	0	0	127	Gunshot	-
GM2	patch	121	0	0	Acoustic Grand Piano	-
GM2	patch	121	1	0	Wide Acoustic Grand Piano	-
GM2	patch	121	2	0	Dark Acoustic Grand Piano	-
GM2	patch	121	0	1	Bright Acoustic Piano	-
GM2	patch	121	1	1	Wide Bright Acoustic Piano	-
GM2	patch	121	0	2	Electric Grand Piano	-
GM2	patch	121	1	2	Wide Electric Grand Piano	-
GM2	patch	121	0	3	Honky-tonk Piano	-
GM2	patch	121	1	3	Wide Honky-Tonk Piano	-
GM2	patch	121	0	4	Electric Piano 1	-
GM2	patch	121	1	4	Detuned Electric Piano 1	-
GM2	patch	121	2	4	Variation Electric Piano 1	-
GM2	patch	121	3	4	60's Electric Piano	-
GM2	patch	121	0	5	Electric Piano 2	-
GM2	patch	121	1	5	Detuned Electric Piano 2	-
GM2	patch	121	2	5	Variation Electric Piano 2	-
GM2	patch	121	3	5	Electric Piano Legend	-
GM2	patch	121	4	5	Phaser Electric Piano	-
GM2	patch	121	0	6	Harpsichord	-
GM2	patch	121	1	6	Coupled Harpsichord	-
GM2	patch	121	2	6	Wide Harpsichord	-
GM2	patch	121	3	6	Open Harpsichord	-
GM2	patch	121	0	7	Clavinet	-
GM2	patch	121	1	7	Pulsed Clavinet	-
GM2	patch	121	0	8	Celesta	-
GM2	patch	121	0	9	Glockenspiel	-
GM2	patch	121	0	10	Music Box	-
GM2	patch	121	0	11	Vibraphone	-
GM2	patch	121	1	11	Wet Vibraphone	-
GM2	patch	121	0	12	Marimba	-
GM2	patch	121	1	12	Wide Marimba	-
GM2	patch	121	0	13	Xylophone	-
GM2	patch	121	0	14	Tubular Bells	-
GM2	patch	121	1	14	Church Bells	-
GM2	patch	121	2	14	Carillon Bells	-
GM2	patch	121	0	15	Dulcimer	-
GM2	patch	121	0	16	Drawbar Organ	-
GM2	patch	121	1	16	Detuned Drawbar Organ	-
GM2	patch	121	2	16	60's Drawbar Organ	-
GM2	patch	121	3	16	Drawbar Organ 2	-
GM2	patch	121	0	17	Percussive Organ	-
GM2	patch	121	1	17	Detuned Percussive B3 Organ	-
GM2	patch	121	2	17	Percussive B3 Organ 2	-
GM2	patch	121	0	18	Rock Organ	-
GM2	patch	121	0	19	Church Organ	-
GM2	patch	121	1	19	Church Organ 2	-
GM2	patch	121	2	19	Church Organ 3	-
GM2	patch	121	0	20	Reed Organ	-
GM2	patch	121	1	20	Puffs Organ	-
GM2	patch	121	0	21	Accordion	-
GM2	patch	121	1	21	Italian Accordion	-
GM2	patch	121	0	22	Harmonica	-
GM2	patch	121	0	23	Tango Accordion	-
GM2	patch	121	0	24	Acoustic Guitar (nylon)	-
GM2	patch	121	1	24	Ukulele	-
GM2	patch	121	2	24	Opened Nylon-Strings Guitar	-
GM2	patch	121	3	24	Nylon-Strings Guitar 2	-
GM2	patch	121	0	25	Acoustic Guitar (steel)	-
GM2	patch	121	1	25	12-Strings Steel Guitar	-
GM2	patch	121	2	25	Mandolin	-
GM2	patch	121	3	25	Steel-Strings Guitar + Body Tapped Sounds	-
GM2	patch	121	0	26	Electric Guitar (jazz)	-
GM2	patch	121	1	26	Hawaiian Guitar	-
GM2	patch	121	0	27	Electric Guitar (clean)	-
GM2	patch	121	1	27	Chorus Guitar	-
GM2	patch	121	2	27	Mid Tone Guitar	-
GM2	patch	121	0	28	Electric Guitar (muted)	-
GM2	patch	121	1	28	Funky Guitar 1	-
GM2	patch	121	2	28	Funky Guitar 2	-
GM2	patch	121	3	28	Jazz Man	-
GM2	patch	121	0	29	Overdriven Guitar	-
GM2	patch	121	1	29	Guitar Pinch	-
GM2	patch	121	0	30	Distortion Guitar	-
GM2	patch	121	1	30	Feedback Guitar	-
GM2	patch	121	2	30	Distortion Rhythm Guitar	-
GM2	patch	121	0	31	Guitar Harmonics	-
GM2	patch	121	1	31	Guitar Feedback	-
GM2	patch	121	0	32	Acoustic Bass	-
GM2	patch	121	0	33	Electric Bass (finger)	-
GM2	patch	121	1	33	Fingered Slap Bass	-
GM2	patch	121	0	34	Electric Bass (pick)	-
GM2	patch	121	0	35	Fretless Bass	-
GM2	patch	121	0	36	Slap Bass 1	-
GM2	patch	121	0	37	Slap Bass 2	-
GM2	patch	121	0	38	Synth Bass 1	-
GM2	patch	121	1	38	Synth Bass 101	-
GM2	patch	121	2	38	Synth Bass 3	-
GM2	patch	121	3	38	Clavi Bass	-
GM2	patch	121	4	38	Hammered Bass	-
GM2	patch	121	0	39	Synth Bass 2	-
GM2	patch	121	1	39	Synth Bass 4	-
GM2	patch	121	2	39	Rubber Bass	-
GM2	patch	121	3	39	Attack Pulse	-
GM2	patch	121	0	40	Violin	-
GM2	patch	121	1	40	Slow Violin	-
GM2	patch	121	0	41	Viola	-
GM2	patch	121	0	42	Cello	-
GM2	patch	121	0	43	Contrabass	-
GM2	patch	121	0	44	Tremolo Strings	-
GM2	patch	121	0	45	Pizzicato Strings	-
GM2	patch	121	0	46	Orchestral Harp	-
GM2	patch	121	1	46	Yangqin	-
GM2	patch	121	0	47	Timpani	-
GM2	patch	121	0	48	String Ensemble 1	-
GM2	patch	121	1	48	Orchestral Strings	-
GM2	patch	121	2	48	60's Strings	-
GM2	patch	121	0	49	String Ensemble 2	-
GM2	patch	121	0	50	Synth Strings 1	-
GM2	patch	121	1	50	Synth Strings 3	-
GM2	patch	121	0	51	Synth Strings 2	-
GM2	patch	121	0	52	Choir Aahs	-
GM2	patch	121	1	52	Choir Aahs 2	-
GM2	patch	121	0	53	Voice Oohs	-
GM2	patch	121	1	53	Humming	-
GM2	patch	121	0	54	Synth Voice	-
GM2	patch	121	1	54	Analog Voice	-
GM2	patch	121	0	55	Orchestra Hit	-
GM2	patch	121	1	55	Bass Hit	-
GM2	patch	121	2	55	6th Hit	-
GM2	patch	121	3	55	Euro Hit	-
GM2	patch	121	0	56	Trumpet	-
GM2	patch	121	1	56	Dark Trumpet Soft	-
GM2	patch	121	0	57	Trombone	-
GM2	patch	121	1	57	Trombone 2	-
GM2	patch	121	2	57	Bright Trombone	-
GM2	patch	121	0	58	Tuba	-
GM2	patch	121	0	59	Muted Trumpet	-
GM2	patch	121	1	59	Muted Trumpet 2	-
GM2	patch	121	0	60	French Horn	-
GM2	patch	121	1	60	French Horns 2	-
GM2	patch	121	0	61	Brass Section	-
GM2	patch	121	1	61	Brass Section 2	-
GM2	patch	121	0	62	Synth Brass 1	-
GM2	patch	121	1	62	Synth Brass 3	-
GM2	patch	121	2	62	Analog Brass 1	-
GM2	patch	121	3	62	Jump Brass	-
GM2	patch	121	0	63	Synth Brass 2	-
GM2	patch	121	1	63	Synth Brass 4	-
GM2	patch	121	2	63	Analog Brass 2	-
GM2	patch	121	0	64	Soprano Sax	-
GM2	patch	121	0	65	Alto Sax	-
GM2	patch	121	0	66	Tenor Sax	-
GM2	patch	121	0	67	Baritone Sax	-
GM2	patch	121	0	68	Oboe	-
GM2	patch	121	0	69	English Horn	-
GM2	patch	121	0	70	Bassoon	-
GM2	patch	121	0	71	Clarinet	-
GM2	patch	121	0	72	Piccolo	-
GM2	patch	121	0	73	Flute	-
GM2	patch	121	0	74	Recorder	-
GM2	patch	121	0	75	Pan Flute	-
GM2	patch	121	0	76	Blown Bottle	-
GM2	patch	121	0	77	Shakuhachi	-
GM2	patch	121	0	78	Whistle	-
GM2	patch	121	0	79	Ocarina	-
GM2	patch	121	0	80	Lead 1 (square)	-
GM2	patch	121	1	80	Square Wave	-
GM2	patch	121	2	80	Sine Wave	-
GM2	patch	121	0	81	Lead 2 (sawtooth)	-
GM2	patch	121	1	81	Saw Wave	-
GM2	patch	121	2	81	Doctor Solo	-
GM2	patch	121	3	81	Natural Lead	-
GM2	patch	121	4	81	Sequenced Saw	-
GM2	patch	121	0	82	Lead 3 (calliope)	-
GM2	patch	121	0	83	Lead 4 (chiff)	-
GM2	patch	121	0	84	Lead 5 (charang)	-
GM2	patch	121	1	84	Wire Lead	-
GM2	patch	121	0	85	Lead 6 (voice)	-
GM2	patch	121	0	86	Lead 7 (fifths)	-
GM2	patch	121	0	87	Lead 8 (bass + lead)	-
GM2	patch	121	1	87	Delayed Lead	-
GM2	patch	121	0	88	Pad 1 (new age)	-
GM2	patch	121	0	89	Pad 2 (warm)	-
GM2	patch	121	1	89	Sine Pad	-
GM2	patch	121	0	90	Pad 3 (polysynth)	-
GM2	patch	121	0	91	Pad 4 (choir)	-
GM2	patch	121	1	91	Itopia	-
GM2	patch	121	0	92	Pad 5 (bowed)	-
GM2	patch	121	0	93	Pad 6 (metallic)	-
GM2	patch	121	0	94	Pad 7 (halo)	-
GM2	patch	121	0	95	Pad 8 (sweep)	-
GM2	patch	121	0	96	FX 1 (rain)	-
GM2	patch	121	0	97	FX 2 (soundtrack)	-
GM2	patch	121	0	98	FX 3 (crystal)	-
GM2	patch	121	1	98	Synth Mallet	-
GM2	patch	121	0	99	FX 4 (atmosphere)	-
GM2	patch	121	0	100	FX 5 (brightness)	-
GM2	patch	121	0	101	FX 6 (goblins)	-
GM2	patch	121	0	102	FX 7 (echoes)	-
GM2	patch	121	1	102	Echo Bell	-
GM2	patch	121	2	102	Echo Pan	-
GM2	patch	121	0	103	FX 8 (sci-fi)	-
GM2	patch	121	0	104	Sitar	-
GM2	patch	121	1	104	Sitar 2	-
GM2	patch	121	0	105	Banjo	-
GM2	patch	121	0	106	Shamisen	-
GM2	patch	121	0	107	Koto	-
GM2	patch	121	1	107	Taisho Koto	-
GM2	patch	121	0	108	Kalimba	-
GM2	patch	121	0	109	Bagpipe	-
GM2	patch	121	0	110	Fiddle	-
GM2	patch	121	0	111	Shanai	-
GM2	patch	121	0	112	Tinkle Bell	-
GM2	patch	121	0	113	Agogo	-
GM2	patch	121	0	114	Steel Drums	-
GM2	patch	121	0	115	Woodblock	-
GM2	patch	121	1	115	Castanets	-
GM2	patch	121	0	116	Taiko Drum	-
GM2	patch	121	1	116	Concert Bass Drums	-
GM2	patch	121	0	117	Melodic Tom	-
GM2	patch	121	1	117	Melodic Tom 2	-
GM2	patch	121	0	118	Synth Drum	-
GM2	patch	121	1	118	808 Toms	-
GM2	patch	121	2	118	Electric Percussion	-
GM2	patch	121	0	119	Reverse Cymbal	-
GM2	patch	121	0	120	Guitar Fret Noise	-
GM2	patch	121	1	120	Guitar Cut Noise	-
GM2	patch	121	2	120	String Slap	-
GM2	patch	121	0	121	Breath Noise	-
GM2	patch	121	1	121	Flute Key Click	-
GM2	patch	121	0	122	Seashore	-
GM2	patch	121	1	122	Rain	-
GM2	patch	121	2	122	Thunder	-
GM2	patch	121	3	122	Wind	-
GM2	patch	121	4	122	Stream	-
GM2	patch	121	5	122	Bubble	-
GM2	patch	121	0	123	Bird Tweet	-
GM2	patch	121	1	123	Dog	-
GM2	patch	121	2	123	Horse Gallop	-
GM2	patch	121	3	123	Bird 2	-
GM2	patch	121	0	124	Telephone Ring	-
GM2	patch	121	1	124	Telephone 2	-
GM2	patch	121	2	124	Door Creaking	-
GM2	patch	121	3	124	Door Closing	-
GM2	patch	121	4	124	Scratch	-
GM2	patch	121	5	124	Wind Chimes	-
GM2	patch	121	0	125	Helicopter	-
GM2	patch	121	1	125	Car Engine	-
GM2	patch	121	2	125	Car Stop	-
GM2	patch	121	3	125	Car Pass	-
GM2	patch	121	4	125	Car Crash	-
GM2	patch	121	5	125	Siren	-
GM2	patch	121	6	125	Train	-
GM2	patch	121	7	125	Jet Plane	-
GM2	patch	121	8	125	Starship	-
GM2	patch	121	9	125	Burst Noise	-
GM2	patch	121	0	126	Applause	-
GM2	patch	121	1	126	Laughter	-
GM2	patch	121	2	126	Screaming	-
GM2	patch	121	3	126	Punch	-
GM2	patch	121	4	126	Heartbeat	-
GM2	patch	121	5	126	Footsteps	-
GM2	patch	121	0	127	Gunshot	-
GM2	patch	121	1	127	Machine Gun	-
GM2	patch	121	2	127	Laser Gun	-
GM2	patch	121	3	127	Explosion	-
GM	kit	0	0	0	Standard Kit	-
GM2	kit	120	0	0	Standard Kit	-
GM2	kit	120	0	8	Room Kit	-
GM2	kit	120	0	16	Power Kit	-
GM2	kit	120	0	24	Electronic Kit	-
GM2	kit	120	0	25	Analog Kit	-
GM2	kit	120	0	32	Jazz Kit	-
GM2	kit	120	0	40	Brush Kit	-
GM2	kit	120	0	48	Orchestra Kit	-
GM2	kit	120	0	56	SFX Kit	-
GS	patch	0	1	0	Piano 1	-
GS	patch	0	1	1	Piano 2	-
GS	patch	0	1	2	Piano 3	-
GS	patch	0	1	3	Honky-tonk	-
GS	patch	0	1	4	E.Piano 1	-
GS	patch	0	1	5	E.Piano 2	-
GS	patch	0	1	6	Harpsichord	-
GS	patch	0	1	7	Clav.	-
GS	patch	0	1	8	Celesta	-
GS	patch	0	1	9	Glockenspl	-
GS	patch	0	1	10	Music Box	-
GS	patch	0	1	11	Vibraphone	-
GS	patch	0	1	12	Marimba	-
GS	patch	0	1	13	Xylophone	-
GS	patch	0	1	14	Tubularbell	-
GS	patch	0	1	15	Santur	-
GS	patch	0	1	16	Organ 1	-
GS	patch	0	1	17	Organ 2	-
GS	patch	0	1	18	Organ 3	-
GS	patch	0	1	19	Church Org1	-
GS	patch	0	1	20	Reed Organ	-
GS	patch	0	1	21	Accordion F	-
GS	patch	0	1	22	Harmonica	-
GS	patch	0	1	23	Bandoneon	-
GS	patch	0	1	24	Nylon Gt.	-
GS	patch	0	1	25	Steel Gt.	-
GS	patch	0	1	26	Jazz Gt.	-
GS	patch	0	1	27	Clean Gt.	-
GS	patch	0	1	28	Muted Gt.	-
GS	patch	0	1	29	OverdriveGt	-
GS	patch	0	1	30	Dist.Gt.	-
GS	patch	0	1	31	Gt.Harmonix	-
GS	patch	0	1	32	Acoustic Bs	-
GS	patch	0	1	33	Fingered Bs	-
GS	patch	0	1	34	Picked Bass	-
GS	patch	0	1	35	Fretless Bs	-
GS	patch	0	1	36	Slap Bass 1	-
GS	patch	0	1	37	Slap Bass 2	-
GS	patch	0	1	38	Syn.Bass 1	-
GS	patch	0	1	39	Syn.Bass 2	-
GS	patch	0	1	40	Violin	-
GS	patch	0	1	41	Viola	-
GS	patch	0	1	42	Cello	-
GS	patch	0	1	43	Contrabass	-
GS	patch	0	1	44	Tremolo Str	-
GS	patch	0	1	45	Pizzicato	-
GS	patch	0	1	46	Harp	-
GS	patch	0	1	47	Timpani	-
GS	patch	0	1	48	Strings	-
GS	patch	0	1	49	SlowStrings	-
GS	patch	0	1	50	SynStrings1	-
GS	patch	0	1	51	SynStrings2	-
GS	patch	0	1	52	Choir Aahs	-
GS	patch	0	1	53	Voice Oohs	-
GS	patch	0	1	54	SynVox	-
GS	patch	0	1	55	Orchest.Hit	-
GS	patch	0	1	56	Trumpet	-
GS	patch	0	1	57	Trombone	-
GS	patch	0	1	58	Tuba	-
GS	patch	0	1	59	MuteTrumpet	-
GS	patch	0	1	60	French Horn	-
GS	patch	0	1	61	Brass 1	-
GS	patch	0	1	62	Syn.Brass 1	-
GS	patch	0	1	63	Syn.Brass 2	-
GS	patch	0	1	64	Soprano Sax	-
GS	patch	0	1	65	Alto Sax	-
GS	patch	0	1	66	Tenor Sax	-
GS	patch	0	1	67	BaritoneSax	-
GS	patch	0	1	68	Oboe	-
GS	patch	0	1	69	EnglishHorn	-
GS	patch	0	1	70	Bassoon	-
GS	patch	0	1	71	Clarinet	-
GS	patch	0	1	72	Piccolo	-
GS	patch	0	1	73	Flute	-
GS	patch	0	1	74	Recorder	-
GS	patch	0	1	75	Pan Flute	-
GS	patch	0	1	76	Bottle Blow	-
GS	patch	0	1	77	Shakuhachi	-
GS	patch	0	1	78	Whistle	-
GS	patch	0	1	79	Ocarina	-
GS	patch	0	1	80	Square Wave	-
GS	patch	0	1	81	Saw Wave	-
GS	patch	0	1	82	SynCalliope	-
GS	patch	0	1	83	ChifferLead	-
GS	patch	0	1	84	Charang	-
GS	patch	0	1	85	Solo Vox	-
GS	patch	0	1	86	5th Saw	-
GS	patch	0	1	87	Bass & Lead	-
GS	patch	0	1	88	Fantasia	-
GS	patch	0	1	89	Warm Pad	-
GS	patch	0	1	90	Polysynth	-
GS	patch	0	1	91	Space Voice	-
GS	patch	0	1	92	Bowed Glass	-
GS	patch	0	1	93	Metal Pad	-
GS	patch	0	1	94	Halo Pad	-
GS	patch	0	1	95	Sweep Pad	-
GS	patch	0	1	96	Ice Rain	-
GS	patch	0	1	97	Soundtrack	-
GS	patch	0	1	98	Crystal	-
GS	patch	0	1	99	Atmosphere	-
GS	patch	0	1	100	Brightness	-
GS	patch	0	1	101	Goblin	-
GS	patch	0	1	102	Echo Drops	-
GS	patch	0	1	103	Star Theme	-
GS	patch	0	1	104	Sitar	-
GS	patch	0	1	105	Banjo	-
GS	patch	0	1	106	Shamisen	-
GS	patch	0	1	107	Koto	-
GS	patch	0	1	108	Kalimba	-
GS	patch	0	1	109	Bagpipe	-
GS	patch	0	1	110	Fiddle	-
GS	patch	0	1	111	Shanai	-
GS	patch	0	1	112	Tinkle Bell	-
GS	patch	0	1	113	Agogo	-
GS	patch	0	1	114	Steel Drums	-
GS	patch	0	1	115	Woodblock	-
GS	patch	0	1	116	Taiko	-
GS	patch	0	1	117	Melo. Tom 1	-
GS	patch	0	1	118	Synth Drum	-
GS	patch	0	1	119	Reverse Cym	-
GS	patch	0	1	120	Gt.FretNoiz	-
GS	patch	0	1	121	BreathNoise	-
GS	patch	0	1	122	Seashore	-
GS	patch	0	1	123	Bird	-
GS	patch	0	1	124	Telephone 1	-
GS	patch	0	1	125	Helicopter	-
GS	patch	0	1	126	Applause	-
GS	patch	0	1	127	Gun Shot	-
GS	patch	1	1	38	Syn.Bass101	-
GS	patch	1	1	57	Trombone 2	-
GS	patch	1	1	60	Fr.Horn 2	-
GS	patch	1	1	80	Square	-
GS	patch	1	1	81	Saw	-
GS	patch	1	1	98	Syn Mallet	-
GS	patch	1	1	102	Echo Bell	-
GS	patch	1	1	104	Sitar 2	-
GS	patch	1	1	120	Gt.CutNoise	-
GS	patch	1	1	121	Fl.KeyClick	-
GS	patch	1	1	122	Rain	-
GS	patch	1	1	123	Dog	-
GS	patch	1	1	124	Telephone 2	-
GS	patch	1	1	125	Car-Engine	-
GS	patch	1	1	126	Laughing	-
GS	patch	1	1	127	Machine Gun	-
GS	patch	2	1	102	Echo Pan	-
GS	patch	2	1	120	String Slap	-
GS	patch	2	1	122	Thunder	-
GS	patch	2	1	123	HorseGallop	-
GS	patch	2	1	124	Creaking	-
GS	patch	2	1	125	Car-Stop	-
GS	patch	2	1	126	Screaming	-
GS	patch	2	1	127	Lasergun	-
GS	patch	3	1	122	Wind	-
GS	patch	3	1	123	Bird 2	-
GS	patch	3	1	124	Door	-
GS	patch	3	1	125	Car-Pass	-
GS	patch	3	1	126	Punch	-
GS	patch	3	1	127	Explosion	-
GS	patch	4	1	122	Stream	-
GS	patch	4	1	124	Scratch	-
GS	patch	4	1	125	Car-Crash	-
GS	patch	4	1	126	Heart Beat	-
GS	patch	5	1	122	Bubble	-
GS	patch	5	1	124	Wind Chimes	-
GS	patch	5	1	125	Siren	-
GS	patch	5	1	126	Footsteps	-
GS	patch	6	1	125	Train	-
GS	patch	7	1	125	Jetplane	-
GS	patch	8	1	0	Piano 1w	-
GS	patch	8	1	1	Piano 2w	-
GS	patch	8	1	2	Piano 3w	-
GS	patch	8	1	3	HonkyTonk w	-
GS	patch	8	1	4	Detuned EP1	-
GS	patch	8	1	5	Detuned EP2	-
GS	patch	8	1	6	Coupled Hps	-
GS	patch	8	1	11	Vib.w	-
GS	patch	8	1	12	Marimba w	-
GS	patch	8	1	14	Church Bell	-
GS	patch	8	1	16	Detuned Or1	-
GS	patch	8	1	17	Detuned Or2	-
GS	patch	8	1	19	Church Org2	-
GS	patch	8	1	21	Accordion I	-
GS	patch	8	1	24	Ukulele	-
GS	patch	8	1	25	12-str.Gt	-
GS	patch	8	1	26	Hawaiian Gt	-
GS	patch	8	1	27	Chorus Gt.	-
GS	patch	8	1	28	Funk Gt.	-
GS	patch	8	1	30	Feedback Gt	-
GS	patch	8	1	31	Gt.Feedback	-
GS	patch	8	1	38	Syn.Bass 3	-
GS	patch	8	1	39	Syn.Bass 4	-
GS	patch	8	1	40	Slow Violin	-
GS	patch	8	1	48	Orchestra	-
GS	patch	8	1	50	SynStrings3	-
GS	patch	8	1	61	Brass 2	-
GS	patch	8	1	62	Syn.Brass 3	-
GS	patch	8	1	63	Syn.Brass 4	-
GS	patch	8	1	80	Sine Wave	-
GS	patch	8	1	81	Doctor Solo	-
GS	patch	8	1	107	Taisho Koto	-
GS	patch	8	1	115	Castanets	-
GS	patch	8	1	116	Concert BD	-
GS	patch	8	1	117	Melo. Tom 2	-
GS	patch	8	1	118	808 Tom	-
GS	patch	8	1	125	Starship	-
GS	patch	9	1	14	Carillon	-
GS	patch	9	1	118	Elec Perc	-
GS	patch	9	1	125	Burst Noise	-
GS	patch	16	1	0	Piano 1d	-
GS	patch	16	1	4	E.Piano 1v	-
GS	patch	16	1	5	E.Piano 2v	-
GS	patch	16	1	6	Harpsi.w	-
GS	patch	16	1	16	60's Organ1	-
GS	patch	16	1	19	Church Org3	-
GS	patch	16	1	24	Nylon Gt.o	-
GS	patch	16	1	25	Mandolin	-
GS	patch	16	1	28	Funk Gt.2	-
GS	patch	16	1	39	Rubber Bass	-
GS	patch	16	1	62	Analog Brs1	-
GS	patch	16	1	63	Analog Brs2	-
GS	patch	24	1	4	60s E.Piano	-
GS	patch	24	1	6	Harpsi.o	-
GS	patch	32	1	16	Organ 4	-
GS	patch	32	1	17	Organ 5	-
GS	patch	32	1	24	Nylon Gt.2	-
GS	patch	32	1	52	Choir Aahs2	-
GS	patch	0	2	0	Piano 1	-
GS	patch	0	2	1	Piano 2	-
GS	patch	0	2	2	Piano 3	-
GS	patch	0	2	3	Honky-tonk	-
GS	patch	0	2	4	E.Piano 1	-
GS	patch	0	2	5	E.Piano 2	-
GS	patch	0	2	6	Harpsichord	-
GS	patch	0	2	7	Clav.	-
GS	patch	0	2	8	Celesta	-
GS	patch	0	2	9	Glocknspiel	-
GS	patch	0	2	10	Music Box	-
GS	patch	0	2	11	Vibraphone	-
GS	patch	0	2	12	Marimba	-
GS	patch	0	2	13	Xylophone	-
GS	patch	0	2	14	Tubularbell	-
GS	patch	0	2	15	Santur	-
GS	patch	0	2	16	Organ 1	-
GS	patch	0	2	17	Organ 2	-
GS	patch	0	2	18	Organ 3	-
GS	patch	0	2	19	ChurchOrg.1	-
GS	patch	0	2	20	Reed Organ	-
GS	patch	0	2	21	AccordionFr	-
GS	patch	0	2	22	Harmonica	-
GS	patch	0	2	23	Bandoneon	-
GS	patch	0	2	24	Nylonstr.Gt	-
GS	patch	0	2	25	Steelstr.Gt	-
GS	patch	0	2	26	Jazz Gt.	-
GS	patch	0	2	27	Clean Gt.	-
GS	patch	0	2	28	Muted Gt.	-
GS	patch	0	2	29	OverdriveGt	-
GS	patch	0	2	30	DistortionGt	-
GS	patch	0	2	31	Gt.Harmonix	-
GS	patch	0	2	32	AcousticBs.	-
GS	patch	0	2	33	FingeredBs.	-
GS	patch	0	2	34	Picked Bass	-
GS	patch	0	2	35	FretlessBs.	-
GS	patch	0	2	36	Slap Bass 1	-
GS	patch	0	2	37	Slap Bass 2	-
GS	patch	0	2	38	SynthBass 1	-
GS	patch	0	2	39	SynthBass 2	-
GS	patch	0	2	40	Violin	-
GS	patch	0	2	41	Viola	-
GS	patch	0	2	42	Cello	-
GS	patch	0	2	43	Contrabass	-
GS	patch	0	2	44	Tremolo Str	-
GS	patch	0	2	45	Pizz. Str.	-
GS	patch	0	2	46	Harp	-
GS	patch	0	2	47	Timpani	-
GS	patch	0	2	48	Strings	-
GS	patch	0	2	49	SlowStrings	-
GS	patch	0	2	50	SynStrings1	-
GS	patch	0	2	51	SynStrings2	-
GS	patch	0	2	52	Choir Aahs	-
GS	patch	0	2	53	Voice Oohs	-
GS	patch	0	2	54	SynVox	-
GS	patch	0	2	55	Orch. Hit	-
GS	patch	0	2	56	Trumpet	-
GS	patch	0	2	57	Trombone	-
GS	patch	0	2	58	Tuba	-
GS	patch	0	2	59	Muted Tp.	-
GS	patch	0	2	60	FrenchHorns	-
GS	patch	0	2	61	Brass 1	-
GS	patch	0	2	62	SynthBrass1	-
GS	patch	0	2	63	Syn.Brass 2	-
GS	patch	0	2	64	Soprano Sax	-
GS	patch	0	2	65	Alto Sax	-
GS	patch	0	2	66	Tenor Sax	-
GS	patch	0	2	67	BaritoneSax	-
GS	patch	0	2	68	Oboe	-
GS	patch	0	2	69	EnglishHorn	-
GS	patch	0	2	70	Bassoon	-
GS	patch	0	2	71	Clarinet	-
GS	patch	0	2	72	Piccolo	-
GS	patch	0	2	73	Flute	-
GS	patch	0	2	74	Recorder	-
GS	patch	0	2	75	Pan Flute	-
GS	patch	0	2	76	Bottle Blow	-
GS	patch	0	2	77	Shakuhachi	-
GS	patch	0	2	78	Whistle	-
GS	patch	0	2	79	Ocarina	-
GS	patch	0	2	80	Square Wave	-
GS	patch	0	2	81	Saw Wave	-
GS	patch	0	2	82	SynCalliope	-
GS	patch	0	2	83	ChifferLead	-
GS	patch	0	2	84	Charang	-
GS	patch	0	2	85	Solo Vox	-
GS	patch	0	2	86	5th Saw	-
GS	patch	0	2	87	Bass & Lead	-
GS	patch	0	2	88	Fantasia	-
GS	patch	0	2	89	Warm Pad	-
GS	patch	0	2	90	Polysynth	-
GS	patch	0	2	91	Space Voice	-
GS	patch	0	2	92	Bowed Glass	-
GS	patch	0	2	93	Metal Pad	-
GS	patch	0	2	94	Halo Pad	-
GS	patch	0	2	95	Sweep Pad	-
GS	patch	0	2	96	Ice Rain	-
GS	patch	0	2	97	Soundtrack	-
GS	patch	0	2	98	Crystal	-
GS	patch	0	2	99	Atmosphere	-
GS	patch	0	2	100	Brightness	-
GS	patch	0	2	101	Goblin	-
GS	patch	0	2	102	Echo Drops	-
GS	patch	0	2	103	Star Theme	-
GS	patch	0	2	104	Sitar	-
GS	patch	0	2	105	Banjo	-
GS	patch	0	2	106	Shamisen	-
GS	patch	0	2	107	Koto	-
GS	patch	0	2	108	Kalimba	-
GS	patch	0	2	109	Bagpipe	-
GS	patch	0	2	110	Fiddle	-
GS	patch	0	2	111	Shanai	-
GS	patch	0	2	112	Tinkle Bell	-
GS	patch	0	2	113	Agogo	-
GS	patch	0	2	114	Steel Drums	-
GS	patch	0	2	115	Woodblock	-
GS	patch	0	2	116	Taiko	-
GS	patch	0	2	117	Melo. Tom 1	-
GS	patch	0	2	118	Synth Drum	-
GS	patch	0	2	119	Reverse Cym	-
GS	patch	0	2	120	Gt.FretNoiz	-
GS	patch	0	2	121	BreathNoise	-
GS	patch	0	2	122	Seashore	-
GS	patch	0	2	123	Bird	-
GS	patch	0	2	124	Telephone 1	-
GS	patch	0	2	125	Helicopter	-
GS	patch	0	2	126	Applause	-
GS	patch	0	2	127	Gun Shot	-
GS	patch	1	2	2	EG+Rhodes 1	-
GS	patch	1	2	11	Hard Vibe	-
GS	patch	1	2	15	Santur 2	-
GS	patch	1	2	16	Organ 101	-
GS	patch	1	2	17	Organ 201	-
GS	patch	1	2	22	Harmonica 2	-
GS	patch	1	2	26	Mellow Gt.	-
GS	patch	1	2	28	MutedDis.Gt	-
GS	patch	1	2	30	Dist. Gt2	-
GS	patch	1	2	33	FingeredBs2	-
GS	patch	1	2	35	FretlessBs2	-
GS	patch	1	2	38	Syn.Bass101	-
GS	patch	1	2	39	Syn.Bass201	-
GS	patch	1	2	48	Strings 2	-
GS	patch	1	2	49	Slow Str. 2	-
GS	patch	1	2	50	OB Strings	-
GS	patch	1	2	56	Trumpet 2	-
GS	patch	1	2	57	Trombone 2	-
GS	patch	1	2	58	Tuba 2	-
GS	patch	1	2	60	Fr.Horn 2	-
GS	patch	1	2	62	Poly Brass	-
GS	patch	1	2	63	Soft Brass	-
GS	patch	1	2	80	Square	-
GS	patch	1	2	81	Saw	-
GS	patch	1	2	82	Vent Synth	-
GS	patch	1	2	86	Big Fives	-
GS	patch	1	2	87	Big & Raw	-
GS	patch	1	2	88	Fantasia 2	-
GS	patch	1	2	89	Thick Pad	-
GS	patch	1	2	90	80'sPolySyn	-
GS	patch	1	2	91	Heaven II	-
GS	patch	1	2	93	Tine Pad	-
GS	patch	1	2	95	Polar Pad	-
GS	patch	1	2	96	Harmo Rain	-
GS	patch	1	2	97	Ancestral	-
GS	patch	1	2	98	Syn Mallet	-
GS	patch	1	2	99	Warm Atmos	-
GS	patch	1	2	101	Goblinson	-
GS	patch	1	2	102	Echo Bell	-
GS	patch	1	2	103	StarTheme 2	-
GS	patch	1	2	104	Sitar 2	-
GS	patch	1	2	105	Muted Banjo	-
GS	patch	1	2	106	Tsugaru	-
GS	patch	1	2	111	Shanai 2	-
GS	patch	1	2	117	Real Tom	-
GS	patch	1	2	119	ReverseCym2	-
GS	patch	1	2	120	Gt.CutNoise	-
GS	patch	1	2	121	Fl.KeyClick	-
GS	patch	1	2	122	Rain	-
GS	patch	1	2	123	Dog	-
GS	patch	1	2	124	Telephone 2	-
GS	patch	1	2	125	Car-Engine	-
GS	patch	1	2	126	Laughing	-
GS	patch	1	2	127	Machine Gun	-
GS	patch	2	2	2	EG+Rhodes 2	-
GS	patch	2	2	30	DazedGuitar	-
GS	patch	2	2	33	Jazz Bass	-
GS	patch	2	2	35	FretlessBs3	-
GS	patch	2	2	39	ModularBass	-
GS	patch	2	2	80	Hollow Mini	-
GS	patch	2	2	81	Pulse Saw	-
GS	patch	2	2	82	PurePanLead	-
GS	patch	2	2	87	Fat & Perky	-
GS	patch	2	2	89	Horn Pad	-
GS	patch	2	2	93	Panner Pad	-
GS	patch	2	2	96	AfricanWood	-
GS	patch	2	2	97	Prologue	-
GS	patch	2	2	98	SoftCrystal	-
GS	patch	2	2	99	Nylon Harp	-
GS	patch	2	2	101	50's Sci-Fi	-
GS	patch	2	2	102	Echo Pan	-
GS	patch	2	2	104	DetuneSitar	-
GS	patch	2	2	120	String Slap	-
GS	patch	2	2	122	Thunder	-
GS	patch	2	2	123	HorseGallop	-
GS	patch	2	2	124	Creaking	-
GS	patch	2	2	125	Car-Stop	-
GS	patch	2	2	126	Screaming	-
GS	patch	2	2	127	Lasergun	-
GS	patch	3	2	35	FretlessBs4	-
GS	patch	3	2	39	Seq Bass	-
GS	patch	3	2	80	Mellow FM	-
GS	patch	3	2	81	Feline GR	-
GS	patch	3	2	89	RotaryStrng	-
GS	patch	3	2	98	Round Glock	-
GS	patch	3	2	99	Harpvox	-
GS	patch	3	2	102	Echo Pan 2	-
GS	patch	3	2	120	Gt.CutNz. 2	-
GS	patch	3	2	122	Wind	-
GS	patch	3	2	123	Bird 2	-
GS	patch	3	2	124	Door	-
GS	patch	3	2	125	Car-Pass	-
GS	patch	3	2	126	Punch	-
GS	patch	3	2	127	Explosion	-
GS	patch	4	2	35	SynFretless	-
GS	patch	4	2	80	CC Solo	-
GS	patch	4	2	81	Big Lead	-
GS	patch	4	2	89	Soft Pad	-
GS	patch	4	2	98	Loud Glock	-
GS	patch	4	2	99	HollowRels.	-
GS	patch	4	2	102	Big Panner	-
GS	patch	4	2	120	Dist.CutNz.	-
GS	patch	4	2	122	Stream	-
GS	patch	4	2	123	Kitty	-
GS	patch	4	2	124	Scratch	-
GS	patch	4	2	125	Car-Crash	-
GS	patch	4	2	126	Heart Beat	-
GS	patch	5	2	35	Mr.Smooth	-
GS	patch	5	2	80	Shmoog	-
GS	patch	5	2	81	Velo Lead	-
GS	patch	5	2	98	GlocknChime	-
GS	patch	5	2	99	NylonRhodes	-
GS	patch	5	2	102	Reso Panner	-
GS	patch	5	2	120	Bass Slide	-
GS	patch	5	2	122	Bubble	-
GS	patch	5	2	123	Growl	-
GS	patch	5	2	124	Wind Chimes	-
GS	patch	5	2	125	Siren	-
GS	patch	5	2	126	Footsteps	-
GS	patch	6	2	80	LM Square	-
GS	patch	6	2	81	GR-300	-
GS	patch	6	2	98	Clear Bells	-
GS	patch	6	2	99	Ambient Pad	-
GS	patch	6	2	102	Water Piano	-
GS	patch	6	2	120	Pick Scrape	-
GS	patch	6	2	125	Train	-
GS	patch	6	2	126	Applause 2	-
GS	patch	7	2	81	LA Saw	-
GS	patch	7	2	98	X'mas Bell	-
GS	patch	7	2	124	Scratch 2	-
GS	patch	7	2	125	Jetplane	-
GS	patch	8	2	0	Piano 1w	-
GS	patch	8	2	1	Piano 2w	-
GS	patch	8	2	2	Piano 3w	-
GS	patch	8	2	3	Old Upright	-
GS	patch	8	2	4	St.Soft EP	-
GS	patch	8	2	5	Detuned EP2	-
GS	patch	8	2	6	Coupled Hps	-
GS	patch	8	2	11	Vib.w	-
GS	patch	8	2	12	Marimba w	-
GS	patch	8	2	14	Church Bell	-
GS	patch	8	2	15	Cimbalom	-
GS	patch	8	2	16	DetunedOr.1	-
GS	patch	8	2	17	DetunedOr.2	-
GS	patch	8	2	18	Rotary Org.	-
GS	patch	8	2	19	ChurchOrg.2	-
GS	patch	8	2	21	AccordionIt	-
GS	patch	8	2	24	Ukulele	-
GS	patch	8	2	25	12-str.Gt	-
GS	patch	8	2	26	Pedal Steel	-
GS	patch	8	2	27	Chorus Gt.	-
GS	patch	8	2	28	Funk Pop	-
GS	patch	8	2	30	FeedbackGt.	-
GS	patch	8	2	31	Gt.Feedback	-
GS	patch	8	2	34	MutePickBs.	-
GS	patch	8	2	36	Reso Slap	-
GS	patch	8	2	38	Acid Bass	-
GS	patch	8	2	39	Beef FMBass	-
GS	patch	8	2	40	Slow Violin	-
GS	patch	8	2	44	SlowTremolo	-
GS	patch	8	2	48	Orchestra	-
GS	patch	8	2	49	Legato Str.	-
GS	patch	8	2	50	SynStrings3	-
GS	patch	8	2	52	St.Choir	-
GS	patch	8	2	54	Syn.Voice	-
GS	patch	8	2	55	Impact Hit	-
GS	patch	8	2	56	Flugel Horn	-
GS	patch	8	2	60	Fr.HornSolo	-
GS	patch	8	2	61	Brass 2	-
GS	patch	8	2	62	Syn.Brass 3	-
GS	patch	8	2	63	Syn.Brass 4	-
GS	patch	8	2	65	Hyper Alto	-
GS	patch	8	2	66	BreathyTnr.	-
GS	patch	8	2	71	Bs Clarinet	-
GS	patch	8	2	75	Kawala	-
GS	patch	8	2	80	Sine Wave	-
GS	patch	8	2	81	Doctor Solo	-
GS	patch	8	2	84	Dist.Lead	-
GS	patch	8	2	95	Converge	-
GS	patch	8	2	96	Clavi Pad	-
GS	patch	8	2	97	Rave	-
GS	patch	8	2	98	Vibra Bells	-
GS	patch	8	2	104	Tambra	-
GS	patch	8	2	105	Rabab	-
GS	patch	8	2	107	Taisho Koto	-
GS	patch	8	2	111	Pungi	-
GS	patch	8	2	112	Bonang	-
GS	patch	8	2	113	Atarigane	-
GS	patch	8	2	115	Castanets	-
GS	patch	8	2	116	Concert BD	-
GS	patch	8	2	117	Melo. Tom 2	-
GS	patch	8	2	118	808 Tom	-
GS	patch	8	2	119	Rev.Snare 1	-
GS	patch	8	2	125	Starship	-
GS	patch	9	2	14	Carillon	-
GS	patch	9	2	16	Organ 109	-
GS	patch	9	2	25	Nylon+Steel	-
GS	patch	9	2	30	FeedbackGt2	-
GS	patch	9	2	38	TB303 Bass	-
GS	patch	9	2	39	X Wire Bass	-
GS	patch	9	2	44	SuspenseStr	-
GS	patch	9	2	48	Orchestra 2	-
GS	patch	9	2	49	WarmStrings	-
GS	patch	9	2	52	Mello Choir	-
GS	patch	9	2	55	Philly Hit	-
GS	patch	9	2	62	Quack Brass	-
GS	patch	9	2	95	Shwimmer	-
GS	patch	9	2	98	Digi Bells	-
GS	patch	9	2	112	Gender	-
GS	patch	9	2	117	Rock Tom	-
GS	patch	9	2	118	Elec Perc	-
GS	patch	9	2	119	Rev.Snare 2	-
GS	patch	9	2	125	Burst Noise	-
GS	patch	10	2	38	Tekno Bass	-
GS	patch	10	2	48	TremoloOrch	-
GS	patch	10	2	49	St.SlowStr.	-
GS	patch	10	2	55	Double Hit	-
GS	patch	10	2	95	CelestialPd	-
GS	patch	10	2	112	GamelanGong	-
GS	patch	11	2	48	Choir Str.	-
GS	patch	11	2	112	St.Gamelan	-
GS	patch	16	2	0	Piano 1d	-
GS	patch	16	2	4	FM+SA EP	-
GS	patch	16	2	5	St.FM EP	-
GS	patch	16	2	6	Harpsi.w	-
GS	patch	16	2	12	Barafon	-
GS	patch	16	2	16	60'sOrgan 1	-
GS	patch	16	2	18	RotaryOrg.S	-
GS	patch	16	2	19	ChurchOrg.3	-
GS	patch	16	2	24	Nylon Gt.o	-
GS	patch	16	2	25	Mandolin	-
GS	patch	16	2	28	Funk Gt.2	-
GS	patch	16	2	30	PowerGuitar	-
GS	patch	16	2	31	Ac.Gt.Harm.	-
GS	patch	16	2	38	Reso SHBass	-
GS	patch	16	2	39	Rubber Bass	-
GS	patch	16	2	48	St.Strings	-
GS	patch	16	2	55	Lo Fi Rave	-
GS	patch	16	2	60	Horn Orch	-
GS	patch	16	2	61	Brass Fall	-
GS	patch	16	2	62	OctaveBrass	-
GS	patch	16	2	63	VeloBrass 1	-
GS	patch	16	2	81	Waspy Synth	-
GS	patch	16	2	98	ChoralBells	-
GS	patch	16	2	104	Tamboura	-
GS	patch	16	2	105	Gopichant	-
GS	patch	16	2	107	Kanoon	-
GS	patch	16	2	111	Hichiriki	-
GS	patch	16	2	112	RAMA Cymbal	-
GS	patch	16	2	119	Rev.Kick 1	-
GS	patch	17	2	12	Barafon 2	-
GS	patch	17	2	16	60'sOrgan 2	-
GS	patch	17	2	30	Power Gt.2	-
GS	patch	17	2	39	SH101Bass 1	-
GS	patch	17	2	63	VeloBrass 2	-
GS	patch	17	2	98	Air Bells	-
GS	patch	17	2	119	Rev.ConBD	-
GS	patch	18	2	16	60'sOrgan 3	-
GS	patch	18	2	30	5th Dist.	-
GS	patch	18	2	39	SH101Bass 2	-
GS	patch	18	2	98	Bell Harp	-
GS	patch	19	2	39	Smooth Bass	-
GS	patch	19	2	98	Gamelimba	-
GS	patch	24	2	4	60'sE.Piano	-
GS	patch	24	2	5	Hard FM EP	-
GS	patch	24	2	6	Harpsi.o	-
GS	patch	24	2	12	Log drum	-
GS	patch	24	2	16	CheeseOrgan	-
GS	patch	24	2	18	RotaryOrg.F	-
GS	patch	24	2	19	Organ Flute	-
GS	patch	24	2	24	VeloHarmnix	-
GS	patch	24	2	30	Rock Rhythm	-
GS	patch	24	2	48	VeloStrings	-
GS	patch	24	2	56	Bright Tp.	-
GS	patch	24	2	105	Oud	-
GS	patch	24	2	119	Rev.Tom 1	-
GS	patch	25	2	4	Hard Rhodes	-
GS	patch	25	2	30	RockRhythm2	-
GS	patch	25	2	56	Warm Tp.	-
GS	patch	25	2	119	Rev.Tom 2	-
GS	patch	26	2	4	MellwRhodes	-
GS	patch	32	2	16	Organ 4	-
GS	patch	32	2	17	Organ 5	-
GS	patch	32	2	19	Trem.Flute	-
GS	patch	32	2	24	Nylon Gt.2	-
GS	patch	32	2	25	Steel Gt.2	-
GS	patch	32	2	52	ChoirAahs 2	-
GS	patch	33	2	16	Even Bar	-
GS	patch	40	2	16	Organ Bass	-
GS	patch	40	2	24	Lequint Gt.	-
GS	patch	0	3	0	Piano 1	-
GS	patch	0	3	1	Piano 2	-
GS	patch	0	3	2	Piano 3	-
GS	patch	0	3	3	Honky-tonk	-
GS	patch	0	3	4	E.Piano 1	-
GS	patch	0	3	5	E.Piano 2	-
GS	patch	0	3	6	Harpsichord	-
GS	patch	0	3	7	Clav.	-
GS	patch	0	3	8	Celesta	-
GS	patch	0	3	9	Glockenspiel	-
GS	patch	0	3	10	Music Box	-
GS	patch	0	3	11	Vibraphone	-
GS	patch	0	3	12	Marimba	-
GS	patch	0	3	13	Xylophone	-
GS	patch	0	3	14	Tubular-bell	-
GS	patch	0	3	15	Santur	-
GS	patch	0	3	16	Organ 1	-
GS	patch	0	3	17	Organ 2	-
GS	patch	0	3	18	Organ 3	-
GS	patch	0	3	19	Church Org.1	-
GS	patch	0	3	20	Reed Organ	-
GS	patch	0	3	21	Accordion Fr	-
GS	patch	0	3	22	Harmonica	-
GS	patch	0	3	23	Bandoneon	-
GS	patch	0	3	24	Nylon-str.Gt	-
GS	patch	0	3	25	Steel-str.Gt	-
GS	patch	0	3	26	Jazz Gt.	-
GS	patch	0	3	27	Clean Gt.	-
GS	patch	0	3	28	Muted Gt.	-
GS	patch	0	3	29	OverdriveGt	-
GS	patch	0	3	30	DistortionGt	-
GS	patch	0	3	31	Gt.Harmonics	-
GS	patch	0	3	32	Acoustic Bs.	-
GS	patch	0	3	33	Fingered Bs.	-
GS	patch	0	3	34	Picked Bass	-
GS	patch	0	3	35	Fretless Bs.	-
GS	patch	0	3	36	Slap Bass 1	-
GS	patch	0	3	37	Slap Bass 2	-
GS	patch	0	3	38	Synth Bass 1	-
GS	patch	0	3	39	Synth Bass 2	-
GS	patch	0	3	40	Violin	-
GS	patch	0	3	41	Viola	-
GS	patch	0	3	42	Cello	-
GS	patch	0	3	43	Contrabass	-
GS	patch	0	3	44	Tremolo Str	-
GS	patch	0	3	45	PizzicatoStr	-
GS	patch	0	3	46	Harp	-
GS	patch	0	3	47	Timpani	-
GS	patch	0	3	48	Strings	-
GS	patch	0	3	49	SlowStrings	-
GS	patch	0	3	50	Syn.Strings1	-
GS	patch	0	3	51	Syn.Strings2	-
GS	patch	0	3	52	Choir Aahs	-
GS	patch	0	3	53	Voice Oohs	-
GS	patch	0	3	54	SynVox	-
GS	patch	0	3	55	OrchestraHit	-
GS	patch	0	3	56	Trumpet	-
GS	patch	0	3	57	Trombone	-
GS	patch	0	3	58	Tuba	-
GS	patch	0	3	59	MutedTrumpet	-
GS	patch	0	3	60	French Horns	-
GS	patch	0	3	61	Brass 1	-
GS	patch	0	3	62	SynthBrass1	-
GS	patch	0	3	63	Synth Brass 2	-
GS	patch	0	3	64	Soprano Sax	-
GS	patch	0	3	65	Alto Sax	-
GS	patch	0	3	66	Tenor Sax	-
GS	patch	0	3	67	Baritone Sax	-
GS	patch	0	3	68	Oboe	-
GS	patch	0	3	69	English Horn	-
GS	patch	0	3	70	Bassoon	-
GS	patch	0	3	71	Clarinet	-
GS	patch	0	3	72	Piccolo	-
GS	patch	0	3	73	Flute	-
GS	patch	0	3	74	Recorder	-
GS	patch	0	3	75	Pan Flute	-
GS	patch	0	3	76	Bottle Blow	-
GS	patch	0	3	77	Shakuhachi	-
GS	patch	0	3	78	Whistle	-
GS	patch	0	3	79	Ocarina	-
GS	patch	0	3	80	Square Wave	-
GS	patch	0	3	81	Saw Wave	-
GS	patch	0	3	82	Syn.Calliope	-
GS	patch	0	3	83	Chiffer Lead	-
GS	patch	0	3	84	Charang	-
GS	patch	0	3	85	Solo Vox	-
GS	patch	0	3	86	5th Saw Wave	-
GS	patch	0	3	87	Bass & Lead	-
GS	patch	0	3	88	Fantasia	-
GS	patch	0	3	89	Warm Pad	-
GS	patch	0	3	90	Polysynth	-
GS	patch	0	3	91	Space Voice	-
GS	patch	0	3	92	Bowed Glass	-
GS	patch	0	3	93	Metal Pad	-
GS	patch	0	3	94	Halo Pad	-
GS	patch	0	3	95	Sweep Pad	-
GS	patch	0	3	96	Ice Rain	-
GS	patch	0	3	97	Soundtrack	-
GS	patch	0	3	98	Crystal	-
GS	patch	0	3	99	Atmosphere	-
GS	patch	0	3	100	Brightness	-
GS	patch	0	3	101	Goblin	-
GS	patch	0	3	102	Echo Drops	-
GS	patch	0	3	103	Star Theme	-
GS	patch	0	3	104	Sitar	-
GS	patch	0	3	105	Banjo	-
GS	patch	0	3	106	Shamisen	-
GS	patch	0	3	107	Koto	-
GS	patch	0	3	108	Kalimba	-
GS	patch	0	3	109	Bagpipe	-
GS	patch	0	3	110	Fiddle	-
GS	patch	0	3	111	Shanai	-
GS	patch	0	3	112	Tinkle Bell	-
GS	patch	0	3	113	Agogo	-
GS	patch	0	3	114	Steel Drums	-
GS	patch	0	3	115	Woodblock	-
GS	patch	0	3	116	Taiko	-
GS	patch	0	3	117	Melo. Tom 1	-
GS	patch	0	3	118	Synth Drum	-
GS	patch	0	3	119	Reverse Cym.	-
GS	patch	0	3	120	Gt.FretNoise	-
GS	patch	0	3	121	Breath Noise	-
GS	patch	0	3	122	Seashore	-
GS	patch	0	3	123	Bird	-
GS	patch	0	3	124	Telephone 1	-
GS	patch	0	3	125	Helicopter	-
GS	patch	0	3	126	Applause	-
GS	patch	0	3	127	Gun Shot	-
GS	patch	1	3	2	EG+Rhodes 1	-
GS	patch	1	3	6	Harpsichord2	-
GS	patch	1	3	8	Pop Celesta	-
GS	patch	1	3	11	Pop Vibe.	-
GS	patch	1	3	15	Santur 2	-
GS	patch	1	3	16	Organ 101	-
GS	patch	1	3	17	Jazz Organ	-
GS	patch	1	3	22	Harmonica 2	-
GS	patch	1	3	26	Mellow Gt.	-
GS	patch	1	3	27	Clean Half	-
GS	patch	1	3	28	Muted Dis.Gt	-
GS	patch	1	3	29	Overdrive 2	-
GS	patch	1	3	30	Dist. Gt2	-
GS	patch	1	3	32	Rockabilly	-
GS	patch	1	3	33	Fingered Bs2	-
GS	patch	1	3	34	Picked Bass2	-
GS	patch	1	3	35	Fretless Bs2	-
GS	patch	1	3	36	Slap Pop	-
GS	patch	1	3	38	SynthBass101	-
GS	patch	1	3	39	SynthBass201	-
GS	patch	1	3	40	Violin Atk	-
GS	patch	1	3	41	Viola Atk.	-
GS	patch	1	3	42	Cello Atk.	-
GS	patch	1	3	45	Vcs&Cbs Pizz	-
GS	patch	1	3	48	Bright Str	-
GS	patch	1	3	49	SlowStrings2	-
GS	patch	1	3	50	OB Strings	-
GS	patch	1	3	51	Syn.Strings5	-
GS	patch	1	3	56	Trumpet 2	-
GS	patch	1	3	57	Trombone 2	-
GS	patch	1	3	58	Tuba 2	-
GS	patch	1	3	60	Fr.Horn 2	-
GS	patch	1	3	61	Brass ff	-
GS	patch	1	3	62	JUNO Brass	-
GS	patch	1	3	63	Soft Brass	-
GS	patch	1	3	66	Tenor Sax	-
GS	patch	1	3	67	Bari. Sax	-
GS	patch	1	3	72	Piccolo	-
GS	patch	1	3	73	Flute 2	-
GS	patch	1	3	77	Shakuhachi	-
GS	patch	1	3	78	Whistle 2	-
GS	patch	1	3	80	MG Square	-
GS	patch	1	3	81	OB2 Saw	-
GS	patch	1	3	82	Vent Synth	-
GS	patch	1	3	83	TB Lead	-
GS	patch	1	3	86	Big Fives	-
GS	patch	1	3	87	Big & Raw	-
GS	patch	1	3	88	Fantasia 2	-
GS	patch	1	3	89	Thick Matrix	-
GS	patch	1	3	90	80's PolySyn	-
GS	patch	1	3	91	Heaven II	-
GS	patch	1	3	92	SoftBellPad	-
GS	patch	1	3	93	Tine Pad	-
GS	patch	1	3	94	Vox Pad	-
GS	patch	1	3	95	Polar Pad	-
GS	patch	1	3	96	Harmo Rain	-
GS	patch	1	3	97	Ancestral	-
GS	patch	1	3	98	Syn Mallet	-
GS	patch	1	3	99	Warm Atmos	-
GS	patch	1	3	100	Shining Star	-
GS	patch	1	3	101	Goblinson	-
GS	patch	1	3	102	Echo Bell	-
GS	patch	1	3	103	Star Theme 2	-
GS	patch	1	3	104	Sitar 2	-
GS	patch	1	3	105	Muted Banjo	-
GS	patch	1	3	106	Tsugaru	-
GS	patch	1	3	107	Gu Zheng	-
GS	patch	1	3	111	Shanai 2	-
GS	patch	1	3	114	Island Mlt	-
GS	patch	1	3	116	Small Taiko	-
GS	patch	1	3	117	Real Tom	-
GS	patch	1	3	119	Reverse Cym2	-
GS	patch	1	3	120	Gt.Cut Noise	-
GS	patch	1	3	121	Fl.Key Click	-
GS	patch	1	3	122	Rain	-
GS	patch	1	3	123	Dog	-
GS	patch	1	3	124	Telephone 2	-
GS	patch	1	3	125	Car-Engine	-
GS	patch	1	3	126	Laughing	-
GS	patch	1	3	127	Machine Gun	-
GS	patch	2	3	2	EG+Rhodes 2	-
GS	patch	2	3	17	E.Organ 16+2	-
GS	patch	2	3	27	Open Hard 1	-
GS	patch	2	3	28	TC Muted Gt.	-
GS	patch	2	3	29	Overdrive 3	-
GS	patch	2	3	30	Dazed Guitar	-
GS	patch	2	3	33	Jazz Bass	-
GS	patch	2	3	34	Picked Bass3	-
GS	patch	2	3	35	Fretless Bs3	-
GS	patch	2	3	38	CS Bass	-
GS	patch	2	3	39	Modular Bass	-
GS	patch	2	3	45	Chamber Pizz	-
GS	patch	2	3	48	ChamberStr	-
GS	patch	2	3	50	StackStrings	-
GS	patch	2	3	51	JUNO Strings	-
GS	patch	2	3	56	Trumpet	-
GS	patch	2	3	57	Twin bones	-
GS	patch	2	3	60	Horn + Orche	-
GS	patch	2	3	61	Bones Sect.	-
GS	patch	2	3	62	StackBrass	-
GS	patch	2	3	63	Warm Brass	-
GS	patch	2	3	73	Flute Exp.	-
GS	patch	2	3	80	Hollow Mini	-
GS	patch	2	3	81	Pulse Saw	-
GS	patch	2	3	82	Pure PanLead	-
GS	patch	2	3	86	5th Lead	-
GS	patch	2	3	87	Fat & Perky	-
GS	patch	2	3	88	New Age Pad	-
GS	patch	2	3	89	Horn Pad	-
GS	patch	2	3	90	Polysynth 2	-
GS	patch	2	3	91	SC Heaven	-
GS	patch	2	3	92	JP8 Sqr Pad	-
GS	patch	2	3	93	Panner Pad	-
GS	patch	2	3	94	Vox Sweep	-
GS	patch	2	3	96	African wood	-
GS	patch	2	3	97	Prologue	-
GS	patch	2	3	98	Soft Crystal	-
GS	patch	2	3	99	Nylon Harp	-
GS	patch	2	3	100	OB Stab	-
GS	patch	2	3	101	50's Sci-Fi	-
GS	patch	2	3	102	Echo Pan	-
GS	patch	2	3	104	Detune Sitar	-
GS	patch	2	3	119	Reverse Cym3	-
GS	patch	2	3	120	String Slap	-
GS	patch	2	3	122	Thunder	-
GS	patch	2	3	123	Horse-Gallop	-
GS	patch	2	3	124	DoorCreaking	-
GS	patch	2	3	125	Car-Stop	-
GS	patch	2	3	126	Screaming	-
GS	patch	2	3	127	Lasergun	-
GS	patch	3	3	27	Open Hard 2	-
GS	patch	3	3	29	More Drive	-
GS	patch	3	3	30	Distortion	-
GS	patch	3	3	33	Jazz Bass 2	-
GS	patch	3	3	34	Picked Bass4	-
GS	patch	3	3	35	Fretless Bs4	-
GS	patch	3	3	38	JP-4 Bass	-
GS	patch	3	3	39	Seq Bass	-
GS	patch	3	3	45	St. Pizzicato	-
GS	patch	3	3	48	Cello sect.	-
GS	patch	3	3	50	JP Strings	-
GS	patch	3	3	60	Wide FreHrns	-
GS	patch	3	3	62	SH-5 Brass	-
GS	patch	3	3	73	Flt Travelso	-
GS	patch	3	3	80	Mellow FM	-
GS	patch	3	3	81	Feline GR	-
GS	patch	3	3	86	5th Ana.Clav	-
GS	patch	3	3	87	JUNO Rave	-
GS	patch	3	3	88	Bell Heaven	-
GS	patch	3	3	89	Rotary Strng	-
GS	patch	3	3	90	Poly King	-
GS	patch	3	3	92	7thBelPad	-
GS	patch	3	3	96	Anklung Pad	-
GS	patch	3	3	97	Prologue 2	-
GS	patch	3	3	98	Round Glock	-
GS	patch	3	3	99	Harpvox	-
GS	patch	3	3	101	Abduction	-
GS	patch	3	3	102	Echo Pan 2	-
GS	patch	3	3	104	Sitar 3	-
GS	patch	3	3	120	Gt.CutNoise2	-
GS	patch	3	3	122	Wind	-
GS	patch	3	3	123	Bird 2	-
GS	patch	3	3	124	Door	-
GS	patch	3	3	125	Car-Pass	-
GS	patch	3	3	126	Punch	-
GS	patch	3	3	127	Explosion	-
GS	patch	4	3	27	JC Clean Gt.	-
GS	patch	4	3	30	Dist.Fast	-
GS	patch	4	3	33	Rock Bass	-
GS	patch	4	3	35	Syn Fretless	-
GS	patch	4	3	38	JP-8 Bass	-
GS	patch	4	3	39	MG Bass	-
GS	patch	4	3	62	MKS Brass	-
GS	patch	4	3	80	CC Solo	-
GS	patch	4	3	81	Big Lead	-
GS	patch	4	3	87	JP8 BsLead 1	-
GS	patch	4	3	89	OB Soft Pad	-
GS	patch	4	3	96	Rattle Pad	-
GS	patch	4	3	97	Hols Strings	-
GS	patch	4	3	98	Loud Glock	-
GS	patch	4	3	99	HollowReleas	-
GS	patch	4	3	101	Auhbient	-
GS	patch	4	3	102	Big Panner	-
GS	patch	4	3	120	Dist.CutNoiz	-
GS	patch	4	3	122	Stream	-
GS	patch	4	3	123	Kitty	-
GS	patch	4	3	124	Scratch	-
GS	patch	4	3	125	Car-Crash	-
GS	patch	4	3	126	Heart Beat	-
GS	patch	4	3	127	Eruption	-
GS	patch	5	3	35	Mr.Smooth	-
GS	patch	5	3	38	P5 Bass	-
GS	patch	5	3	39	Mg Oct Bass1	-
GS	patch	5	3	80	Shmoog	-
GS	patch	5	3	81	Velo Lead	-
GS	patch	5	3	87	JP8 BsLead 2	-
GS	patch	5	3	98	GlockenChime	-
GS	patch	5	3	99	Nylon+Rhodes	-
GS	patch	5	3	101	LFO Pad	-
GS	patch	5	3	102	Reso Panner	-
GS	patch	5	3	120	Bass Slide	-
GS	patch	5	3	122	Bubble	-
GS	patch	5	3	123	Growl	-
GS	patch	5	3	124	Wind Chimes	-
GS	patch	5	3	125	Siren	-
GS	patch	5	3	126	Footsteps	-
GS	patch	5	3	127	Big Shot	-
GS	patch	6	3	38	JPMG Bass	-
GS	patch	6	3	39	MG Oct Bass2	-
GS	patch	6	3	80	LM Square	-
GS	patch	6	3	81	GR-300	-
GS	patch	6	3	87	SH-5 Bs.Lead	-
GS	patch	6	3	98	Clear Bells	-
GS	patch	6	3	99	Ambient Pad	-
GS	patch	6	3	101	Random Str	-
GS	patch	6	3	102	Water Piano	-
GS	patch	6	3	120	Pick Scrape	-
GS	patch	6	3	122	Wind 2	-
GS	patch	6	3	125	Train	-
GS	patch	6	3	126	Applause 2	-
GS	patch	7	3	39	MG Blip Bs	-
GS	patch	7	3	81	LA Saw	-
GS	patch	7	3	98	ChristmasBel	-
GS	patch	7	3	99	Invisible	-
GS	patch	7	3	101	Random Pad	-
GS	patch	7	3	124	Scratch 2	-
GS	patch	7	3	125	Jetplane	-
GS	patch	7	3	126	Small Club	-
GS	patch	8	3	0	Piano 1w	-
GS	patch	8	3	1	Piano 2w	-
GS	patch	8	3	2	Piano 3w	-
GS	patch	8	3	3	Honky-tonk 2	-
GS	patch	8	3	4	St.Soft EP	-
GS	patch	8	3	5	Detuned EP 2	-
GS	patch	8	3	6	Coupled Hps.	-
GS	patch	8	3	7	Comp Clav.	-
GS	patch	8	3	11	Vibraphone w	-
GS	patch	8	3	12	Marimba w	-
GS	patch	8	3	14	Church Bell	-
GS	patch	8	3	15	Cimbalom	-
GS	patch	8	3	16	Trem. Organ	-
GS	patch	8	3	17	Chorus Or.2	-
GS	patch	8	3	18	Rotary Org.	-
GS	patch	8	3	19	Church Org.2	-
GS	patch	8	3	20	Wind Organ	-
GS	patch	8	3	21	Accordion It	-
GS	patch	8	3	23	Bandoneon 2	-
GS	patch	8	3	24	Ukulele	-
GS	patch	8	3	25	12-str.Gt	-
GS	patch	8	3	26	Pedal Steel	-
GS	patch	8	3	27	Chorus Gt.	-
GS	patch	8	3	28	Funk Pop	-
GS	patch	8	3	29	LP OverDrvGt	-
GS	patch	8	3	30	Feedback Gt.	-
GS	patch	8	3	31	Gt. Feedback	-
GS	patch	8	3	32	Wild A.Bass	-
GS	patch	8	3	33	ChorusJazzBs	-
GS	patch	8	3	34	Muted PickBs	-
GS	patch	8	3	35	Wood+FlessBs	-
GS	patch	8	3	36	Reso Slap	-
GS	patch	8	3	37	FM Slap	-
GS	patch	8	3	38	Acid Bass	-
GS	patch	8	3	39	Beef FM Bass	-
GS	patch	8	3	40	Slow Violin	-
GS	patch	8	3	44	Slow Tremolo	-
GS	patch	8	3	45	Solo Pizz.	-
GS	patch	8	3	48	Orchestra	-
GS	patch	8	3	49	Legato Str.	-
GS	patch	8	3	50	Syn.Strings3	-
GS	patch	8	3	51	Air Strings	-
GS	patch	8	3	52	St.ChoirAahs	-
GS	patch	8	3	53	Voice Dahs	-
GS	patch	8	3	54	Syn.Voice	-
GS	patch	8	3	55	Impact Hit	-
GS	patch	8	3	56	Flugel Horn	-
GS	patch	8	3	57	Bs. Trombone	-
GS	patch	8	3	59	Muted Horns	-
GS	patch	8	3	60	F.Hrn Slow	-
GS	patch	8	3	61	Brass 2	-
GS	patch	8	3	62	Pro Brass	-
GS	patch	8	3	63	SynBrass sfz	-
GS	patch	8	3	64	Soprano Exp.	-
GS	patch	8	3	65	AltoSax Exp.	-
GS	patch	8	3	66	BreathyTn.	-
GS	patch	8	3	68	Oboe Exp.	-
GS	patch	8	3	71	Bs Clarinet	-
GS	patch	8	3	72	Nay	-
GS	patch	8	3	73	Flute + Vln	-
GS	patch	8	3	75	Kawala	-
GS	patch	8	3	80	2600 Sine	-
GS	patch	8	3	81	Doctor Solo	-
GS	patch	8	3	83	Mad Lead	-
GS	patch	8	3	84	Dist.Lead	-
GS	patch	8	3	85	Vox Lead	-
GS	patch	8	3	86	4th Lead	-
GS	patch	8	3	89	Octave Pad	-
GS	patch	8	3	90	Power Stack	-
GS	patch	8	3	91	Cosmic Voice	-
GS	patch	8	3	94	Horror Pad	-
GS	patch	8	3	95	Converge	-
GS	patch	8	3	96	Clavi Pad	-
GS	patch	8	3	97	Rave	-
GS	patch	8	3	98	Vibra Bells	-
GS	patch	8	3	99	Pulsey Key	-
GS	patch	8	3	100	Org Bell	-
GS	patch	8	3	101	LowBirds Pad	-
GS	patch	8	3	102	Pan Sequence	-
GS	patch	8	3	103	Dream Pad	-
GS	patch	8	3	104	Tambra	-
GS	patch	8	3	105	Rabab	-
GS	patch	8	3	106	Syn Shamisen	-
GS	patch	8	3	107	Taisho Koto	-
GS	patch	8	3	108	Sanza	-
GS	patch	8	3	109	Didgeridoo	-
GS	patch	8	3	110	Er Hu	-
GS	patch	8	3	111	Pungi	-
GS	patch	8	3	112	Bonang	-
GS	patch	8	3	113	Atarigane	-
GS	patch	8	3	115	Castanets	-
GS	patch	8	3	116	Concert BD	-
GS	patch	8	3	117	Melo. Tom 2	-
GS	patch	8	3	118	808 Tom	-
GS	patch	8	3	119	Rev.Snare 1	-
GS	patch	8	3	120	Gt. FX Menu	-
GS	patch	8	3	124	ScratchKey	-
GS	patch	8	3	125	Starship	-
GS	patch	8	3	126	ApplauseWave	-
GS	patch	9	3	4	Cho. E.Piano	-
GS	patch	9	3	11	Vibraphones	-
GS	patch	9	3	14	Carillon	-
GS	patch	9	3	16	Organ. o	-
GS	patch	9	3	17	Octave Organ	-
GS	patch	9	3	21	Dist. Accord	-
GS	patch	9	3	25	Nylon+Steel	-
GS	patch	9	3	27	JC Chorus Gt	-
GS	patch	9	3	29	LP OverDrv	-
GS	patch	9	3	30	Feedback Gt2	-
GS	patch	9	3	31	Gt. Feedback2	-
GS	patch	9	3	36	Unison Slap	-
GS	patch	9	3	38	TB303 Bass	-
GS	patch	9	3	39	Dly Bass	-
GS	patch	9	3	44	Suspense Str	-
GS	patch	9	3	48	Orchestra 2	-
GS	patch	9	3	49	Warm Strings	-
GS	patch	9	3	50	Syn.Strings4	-
GS	patch	9	3	52	Melted Choir	-
GS	patch	9	3	54	Silent Night	-
GS	patch	9	3	55	Philly Hit	-
GS	patch	9	3	60	Dual Horns	-
GS	patch	9	3	61	Brass 3	-
GS	patch	9	3	62	P5 Brass	-
GS	patch	9	3	63	OB Brass	-
GS	patch	9	3	65	Grow Sax	-
GS	patch	9	3	66	St. Tenor Sax	-
GS	patch	9	3	72	Nay Tremolo	-
GS	patch	9	3	80	Sine Lead	-
GS	patch	9	3	81	Fat Saw Lead	-
GS	patch	9	3	84	Acid Guitar1	-
GS	patch	9	3	85	LFO Vox	-
GS	patch	9	3	89	Stack Pad	-
GS	patch	9	3	90	Octave Stack	-
GS	patch	9	3	91	Auh Vox	-
GS	patch	9	3	95	Shwimmer	-
GS	patch	9	3	98	Digi Bells	-
GS	patch	9	3	99	Noise Piano	-
GS	patch	9	3	101	Falling Down	-
GS	patch	9	3	102	Aqua	-
GS	patch	9	3	103	Silky Pad	-
GS	patch	9	3	105	San Xian	-
GS	patch	9	3	110	Gao Hu	-
GS	patch	9	3	112	Gender	-
GS	patch	9	3	117	Rock Tom	-
GS	patch	9	3	118	Elec Perc	-
GS	patch	9	3	119	Rev.Snare 2	-
GS	patch	9	3	120	Bartok Pizz.	-
GS	patch	9	3	124	TapeRewind	-
GS	patch	9	3	125	Burst Noise	-
GS	patch	10	3	4	SilentRhodes	-
GS	patch	10	3	38	Tekno Bass	-
GS	patch	10	3	39	X Wire Bass	-
GS	patch	10	3	48	Tremolo Orch	-
GS	patch	10	3	49	St.Slow Str.	-
GS	patch	10	3	52	Church Choir	-
GS	patch	10	3	55	Double Hit	-
GS	patch	10	3	61	Brass sfz	-
GS	patch	10	3	63	Reso Brass	-
GS	patch	10	3	80	KG Lead	-
GS	patch	10	3	84	Acid Guitar2	-
GS	patch	10	3	90	Reso Stack	-
GS	patch	10	3	91	AuhAuh	-
GS	patch	10	3	95	Celestial Pd	-
GS	patch	10	3	98	Music Bell	-
GS	patch	10	3	101	LFO RAVE	-
GS	patch	10	3	112	Gamelan Gong	-
GS	patch	10	3	118	Sine Perc.	-
GS	patch	10	3	120	Guitar Slap	-
GS	patch	10	3	124	Phono Noise	-
GS	patch	10	3	125	Calculating	-
GS	patch	11	3	38	TB303 Bass 2	-
GS	patch	11	3	39	WireStr Bass	-
GS	patch	11	3	48	Choir Str.	-
GS	patch	11	3	55	Perc. Hit	-
GS	patch	11	3	81	D-50 Fat Saw	-
GS	patch	11	3	90	Techno Stack	-
GS	patch	11	3	91	Vocorderman	-
GS	patch	11	3	95	Bag Sweep	-
GS	patch	11	3	98	Analog Bell	-
GS	patch	11	3	101	LFO Horror	-
GS	patch	11	3	112	St.Gamelan	-
GS	patch	11	3	118	606 Tom	-
GS	patch	11	3	120	Chord Stroke	-
GS	patch	11	3	124	MC-500 Beep	-
GS	patch	11	3	125	Perc. Bang	-
GS	patch	12	3	38	Kicked TB303	-
GS	patch	12	3	39	Blip Bass	-
GS	patch	12	3	48	Strings+Horn	-
GS	patch	12	3	55	Shock Wave	-
GS	patch	12	3	101	LFO Techno	-
GS	patch	12	3	112	Jang-Gu	-
GS	patch	12	3	118	909 Tom	-
GS	patch	12	3	120	Biwa Stroke	-
GS	patch	13	3	38	TB303 Saw Bs	-
GS	patch	13	3	39	RubberBass 1	-
GS	patch	13	3	101	Alternative	-
GS	patch	13	3	120	Biwa Tremolo	-
GS	patch	14	3	38	Rubber303 Bs	-
GS	patch	14	3	101	UFO FX	-
GS	patch	15	3	38	Reso 303 Bs	-
GS	patch	15	3	101	Gargle Man	-
GS	patch	16	3	0	European Pf	-
GS	patch	16	3	1	Dance Piano	-
GS	patch	16	3	4	FM+SA EP	-
GS	patch	16	3	5	St.FM EP	-
GS	patch	16	3	6	Harpsi.w	-
GS	patch	16	3	7	Reso Clav.	-
GS	patch	16	3	12	Barafon	-
GS	patch	16	3	15	Zither 1	-
GS	patch	16	3	16	60's Organ 1	-
GS	patch	16	3	18	Rotary Org.S	-
GS	patch	16	3	19	Church Org.3	-
GS	patch	16	3	21	Cho. Accord	-
GS	patch	16	3	23	Bandoneon 3	-
GS	patch	16	3	24	Nylon Gt.o	-
GS	patch	16	3	25	Mandolin	-
GS	patch	16	3	27	TC FrontPick	-
GS	patch	16	3	28	Funk Gt.2	-
GS	patch	16	3	30	Power Guitar	-
GS	patch	16	3	31	Ac.Gt.Harmnx	-
GS	patch	16	3	32	Bass + OHH	-
GS	patch	16	3	33	F.Bass/Harm.	-
GS	patch	16	3	34	P.Bass/Harm.	-
GS	patch	16	3	38	Reso SH Bass	-
GS	patch	16	3	39	RubberBass 2	-
GS	patch	16	3	45	Solo Spic.	-
GS	patch	16	3	46	Synth Harp	-
GS	patch	16	3	48	St. Strings	-
GS	patch	16	3	50	High Strings	-
GS	patch	16	3	52	Choir Hahs	-
GS	patch	16	3	54	VP330 Choir	-
GS	patch	16	3	55	Lo Fi Rave	-
GS	patch	16	3	56	4th Trumpets	-
GS	patch	16	3	60	Synth Horn	-
GS	patch	16	3	61	Brass Fall	-
GS	patch	16	3	62	Oct SynBrass	-
GS	patch	16	3	63	Velo Brass 1	-
GS	patch	16	3	65	AltoSax + Tp	-
GS	patch	16	3	68	Multi Reed	-
GS	patch	16	3	71	Multi Wind	-
GS	patch	16	3	72	Di	-
GS	patch	16	3	73	Tron Flute	-
GS	patch	16	3	75	Zampona	-
GS	patch	16	3	80	P5 Square	-
GS	patch	16	3	81	Waspy Synth	-
GS	patch	16	3	84	P5 Sync Lead	-
GS	patch	16	3	98	Choral Bells	-
GS	patch	16	3	101	Sweep FX	-
GS	patch	16	3	103	New Century	-
GS	patch	16	3	104	Tamboura	-
GS	patch	16	3	105	Gopichant	-
GS	patch	16	3	107	Kanoon	-
GS	patch	16	3	111	Hichiriki	-
GS	patch	16	3	112	RAMA Cymbal	-
GS	patch	16	3	113	Tambourine	-
GS	patch	16	3	115	Angklung	-
GS	patch	16	3	116	Jungle BD	-
GS	patch	16	3	117	Rash SD	-
GS	patch	16	3	119	Rev.Kick 1	-
GS	patch	16	3	122	Pink Noise	-
GS	patch	16	3	126	Voice One	-
GS	patch	17	3	4	Dist E.Piano	-
GS	patch	17	3	12	Barafon 2	-
GS	patch	17	3	15	Zither 2	-
GS	patch	17	3	16	60's Organ 2	-
GS	patch	17	3	18	Rock Organ 1	-
GS	patch	17	3	25	Mandolin 2	-
GS	patch	17	3	27	TC Rear Pick	-
GS	patch	17	3	30	Power Gt.2	-
GS	patch	17	3	38	303 Sqr Bs	-
GS	patch	17	3	39	SH101 Bass 1	-
GS	patch	17	3	50	Hybrid Str.	-
GS	patch	17	3	54	Vinyl Choir	-
GS	patch	17	3	55	Techno Hit	-
GS	patch	17	3	61	Trumpet Fall	-
GS	patch	17	3	62	Hybrid Brass	-
GS	patch	17	3	63	Transbrass	-
GS	patch	17	3	75	Zampona Atk	-
GS	patch	17	3	80	OB Square	-
GS	patch	17	3	81	PM Lead	-
GS	patch	17	3	84	Fat Sync Lead	-
GS	patch	17	3	98	Air Bells	-
GS	patch	17	3	103	7th Atmos.	-
GS	patch	17	3	115	Angkl Rhythm	-
GS	patch	17	3	116	Techno BD	-
GS	patch	17	3	117	House SD	-
GS	patch	17	3	119	Rev.ConBD	-
GS	patch	17	3	122	White Noise	-
GS	patch	17	3	126	Voice Two	-
GS	patch	18	3	16	60's Organ 3	-
GS	patch	18	3	18	Rock Organ 2	-
GS	patch	18	3	25	MandolinTrem	-
GS	patch	18	3	27	TC Clean ff	-
GS	patch	18	3	30	5th Dist.	-
GS	patch	18	3	38	TB303 DistBs	-
GS	patch	18	3	39	SH101 Bass 2	-
GS	patch	18	3	55	Dist. Hit	-
GS	patch	18	3	80	JP-8 Square	-
GS	patch	18	3	81	CS Saw Lead	-
GS	patch	18	3	84	Rock Lead	-
GS	patch	18	3	98	Bell Harp	-
GS	patch	18	3	103	Galaxy Way	-
GS	patch	18	3	116	Bounce	-
GS	patch	18	3	117	Jungle SD	-
GS	patch	18	3	126	Voice Three	-
GS	patch	19	3	16	Farf Organ	-
GS	patch	19	3	27	TC Clean 2	-
GS	patch	19	3	39	Smooth Bass	-
GS	patch	19	3	55	Bam Hit	-
GS	patch	19	3	84	5th DecaSync	-
GS	patch	19	3	98	Gamelimba	-
GS	patch	19	3	107	Kanoon+Choir	-
GS	patch	19	3	117	909 SD	-
GS	patch	19	3	126	Voice Tah	-
GS	patch	20	3	39	SH101 Bass 3	-
GS	patch	20	3	55	Bit Hit	-
GS	patch	20	3	84	Dirty Sync	-
GS	patch	20	3	98	JUNO Bell	-
GS	patch	20	3	126	Voice Whey	-
GS	patch	21	3	39	Spike Bass	-
GS	patch	21	3	55	Bim Hit	-
GS	patch	22	3	39	House Bass	-
GS	patch	22	3	55	Technorg Hit	-
GS	patch	23	3	39	KG Bass	-
GS	patch	23	3	55	Rave Hit	-
GS	patch	24	3	0	Piano + Str.	-
GS	patch	24	3	4	Wurly	-
GS	patch	24	3	5	Hard FM EP	-
GS	patch	24	3	6	Harpsi.o	-
GS	patch	24	3	7	Clav.o	-
GS	patch	24	3	12	Log drum	-
GS	patch	24	3	15	Dulcimer	-
GS	patch	24	3	16	Cheese Organ	-
GS	patch	24	3	18	Rotary Org.F	-
GS	patch	24	3	19	Organ Flute	-
GS	patch	24	3	21	Hard Accord	-
GS	patch	24	3	24	Velo Harmnix	-
GS	patch	24	3	30	Rock Rhythm	-
GS	patch	24	3	31	E.Bass Harm.	-
GS	patch	24	3	38	Arpeggio Bs	-
GS	patch	24	3	39	Sync Bass	-
GS	patch	24	3	48	Velo Strings	-
GS	patch	24	3	50	Tron Strings	-
GS	patch	24	3	52	Chorus Lahs	-
GS	patch	24	3	55	Strings Hit	-
GS	patch	24	3	56	Bright Tp.	-
GS	patch	24	3	60	F.Horn Rip	-
GS	patch	24	3	61	Octave Brass	-
GS	patch	24	3	80	Pulse Lead	-
GS	patch	24	3	81	MG Saw 1	-
GS	patch	24	3	84	JUNO Sub Osc	-
GS	patch	24	3	105	Oud	-
GS	patch	24	3	107	Oct Harp	-
GS	patch	24	3	111	Mizmar	-
GS	patch	24	3	115	Finger Snaps	-
GS	patch	24	3	119	Rev.Tom 1	-
GS	patch	25	3	4	Hard Rhodes	-
GS	patch	25	3	16	D-50 Organ	-
GS	patch	25	3	21	Soft Accord	-
GS	patch	25	3	30	Rock Rhythm2	-
GS	patch	25	3	39	MG 5th Bass	-
GS	patch	25	3	50	Noiz Strings	-
GS	patch	25	3	55	Stack Hit	-
GS	patch	25	3	56	Warm Tp.	-
GS	patch	25	3	61	Brass + Reed	-
GS	patch	25	3	80	JP8 PulseLd1	-
GS	patch	25	3	81	MG Saw 2	-
GS	patch	25	3	119	Rev.Tom 2	-
GS	patch	26	3	4	MellowRhodes	-
GS	patch	26	3	16	JUNO Organ	-
GS	patch	26	3	39	RND Bass	-
GS	patch	26	3	80	JP8 PulseLd2	-
GS	patch	26	3	81	OB Saw 1	-
GS	patch	27	3	16	Hybrid Organ	-
GS	patch	27	3	39	WowMG Bass	-
GS	patch	27	3	80	MG Reso. Pls	-
GS	patch	27	3	81	OB Saw 2	-
GS	patch	28	3	16	VS Organ	-
GS	patch	28	3	39	Bubble Bass	-
GS	patch	28	3	81	D-50 Saw	-
GS	patch	28	3	105	Oud+Strings	-
GS	patch	29	3	16	Digi Church	-
GS	patch	29	3	81	SH-101 Saw	-
GS	patch	30	3	81	CS Saw	-
GS	patch	31	3	81	MG Saw Lead	-
GS	patch	32	3	6	Synth Harpsi	-
GS	patch	32	3	7	Analog Clav.	-
GS	patch	32	3	16	70's E.Organ	-
GS	patch	32	3	17	Perc. Organ	-
GS	patch	32	3	19	Trem.Flute	-
GS	patch	32	3	24	Nylon Gt 2	-
GS	patch	32	3	25	Steel Gt.2	-
GS	patch	32	3	48	Oct Strings1	-
GS	patch	32	3	52	Chorus Aahs	-
GS	patch	32	3	56	Syn. Trumpet	-
GS	patch	32	3	81	OB Saw Lead	-
GS	patch	32	3	105	Pi Pa	-
GS	patch	32	3	111	Suona 1	-
GS	patch	32	3	115	909 HandClap	-
GS	patch	33	3	7	JP8 Clav. 1	-
GS	patch	33	3	16	Even Bar	-
GS	patch	33	3	19	Theater Org.	-
GS	patch	33	3	48	Oct Strings2	-
GS	patch	33	3	52	Male Aah+Str	-
GS	patch	33	3	81	P5 Saw Lead	-
GS	patch	33	3	111	Suona 2	-
GS	patch	34	3	81	MG unison	-
GS	patch	35	3	7	JP8 Clav. 2	-
GS	patch	35	3	81	Oct Saw Lead	-
GS	patch	40	3	16	Organ Bass	-
GS	patch	40	3	24	Lequint Gt.	-
GS	patch	40	3	81	SequenceSaw1	-
GS	patch	41	3	81	SequenceSaw2	-
GS	patch	42	3	81	Reso Saw	-
GS	patch	43	3	81	Cheese Saw 1	-
GS	patch	44	3	81	Cheese Saw 2	-
GS	patch	45	3	81	Rhythmic Saw	-
GS	patch	48	3	16	5th Organ	-
GS	patch	0	4	0	Piano 1	-
GS	patch	0	4	1	Piano 2	-
GS	patch	0	4	2	Piano 3	-
GS	patch	0	4	3	Honky-tonk	-
GS	patch	0	4	4	E.Piano 1	-
GS	patch	0	4	5	E.Piano 2	-
GS	patch	0	4	6	Harpsichord	-
GS	patch	0	4	7	Clav.	-
GS	patch	0	4	8	Celesta	-
GS	patch	0	4	9	Glockenspiel	-
GS	patch	0	4	10	Music Box	-
GS	patch	0	4	11	Vibraphone	-
GS	patch	0	4	12	Marimba	-
GS	patch	0	4	13	Xylophone	-
GS	patch	0	4	14	Tubular-bell	-
GS	patch	0	4	15	Santur	-
GS	patch	0	4	16	Organ 1	-
GS	patch	0	4	17	Organ 2	-
GS	patch	0	4	18	Organ 3	-
GS	patch	0	4	19	Church Org.1	-
GS	patch	0	4	20	Reed Organ	-
GS	patch	0	4	21	Accordion Fr	-
GS	patch	0	4	22	Harmonica	-
GS	patch	0	4	23	Bandoneon	-
GS	patch	0	4	24	Nylon-str.Gt	-
GS	patch	0	4	25	Steel-str.Gt	-
GS	patch	0	4	26	Jazz Gt.	-
GS	patch	0	4	27	Clean Gt.	-
GS	patch	0	4	28	Muted Gt.	-
GS	patch	0	4	29	Overdrive Gt	-
GS	patch	0	4	30	DistortionGt	-
GS	patch	0	4	31	Gt.Harmonics	-
GS	patch	0	4	32	Acoustic Bs.	-
GS	patch	0	4	33	Fingered Bs.	-
GS	patch	0	4	34	Picked Bass	-
GS	patch	0	4	35	Fretless Bs.	-
GS	patch	0	4	36	Slap Bass 1	-
GS	patch	0	4	37	Slap Bass 2	-
GS	patch	0	4	38	Synth Bass 1	-
GS	patch	0	4	39	Synth Bass 2	-
GS	patch	0	4	40	Violin	-
GS	patch	0	4	41	Viola	-
GS	patch	0	4	42	Cello	-
GS	patch	0	4	43	Contrabass	-
GS	patch	0	4	44	Tremolo Str	-
GS	patch	0	4	45	PizzicatoStr	-
GS	patch	0	4	46	Harp	-
GS	patch	0	4	47	Timpani	-
GS	patch	0	4	48	Strings	-
GS	patch	0	4	49	Slow Strings	-
GS	patch	0	4	50	Syn.Strings1	-
GS	patch	0	4	51	Syn.Strings2	-
GS	patch	0	4	52	Choir Aahs	-
GS	patch	0	4	53	Voice Oohs	-
GS	patch	0	4	54	SynVox	-
GS	patch	0	4	55	OrchestraHit	-
GS	patch	0	4	56	Trumpet	-
GS	patch	0	4	57	Trombone	-
GS	patch	0	4	58	Tuba	-
GS	patch	0	4	59	MutedTrumpet	-
GS	patch	0	4	60	French Horns	-
GS	patch	0	4	61	Brass 1	-
GS	patch	0	4	62	Synth Brass1	-
GS	patch	0	4	63	Synth Brass2	-
GS	patch	0	4	64	Soprano Sax	-
GS	patch	0	4	65	Alto Sax	-
GS	patch	0	4	66	Tenor Sax	-
GS	patch	0	4	67	Baritone Sax	-
GS	patch	0	4	68	Oboe	-
GS	patch	0	4	69	English Horn	-
GS	patch	0	4	70	Bassoon	-
GS	patch	0	4	71	Clarinet	-
GS	patch	0	4	72	Piccolo	-
GS	patch	0	4	73	Flute	-
GS	patch	0	4	74	Recorder	-
GS	patch	0	4	75	Pan Flute	-
GS	patch	0	4	76	Bottle Blow	-
GS	patch	0	4	77	Shakuhachi	-
GS	patch	0	4	78	Whistle	-
GS	patch	0	4	79	Ocarina	-
GS	patch	0	4	80	Square Wave	-
GS	patch	0	4	81	Saw Wave	-
GS	patch	0	4	82	Syn.Calliope	-
GS	patch	0	4	83	Chiffer Lead	-
GS	patch	0	4	84	Charang	-
GS	patch	0	4	85	Solo Vox	-
GS	patch	0	4	86	5th Saw Wave	-
GS	patch	0	4	87	Bass & Lead	-
GS	patch	0	4	88	Fantasia	-
GS	patch	0	4	89	Warm Pad	-
GS	patch	0	4	90	Polysynth	-
GS	patch	0	4	91	Space Voice	-
GS	patch	0	4	92	Bowed Glass	-
GS	patch	0	4	93	Metal Pad	-
GS	patch	0	4	94	Halo Pad	-
GS	patch	0	4	95	Sweep Pad	-
GS	patch	0	4	96	Ice Rain	-
GS	patch	0	4	97	Soundtrack	-
GS	patch	0	4	98	Crystal	-
GS	patch	0	4	99	Atmosphere	-
GS	patch	0	4	100	Brightness	-
GS	patch	0	4	101	Goblin	-
GS	patch	0	4	102	Echo Drops	-
GS	patch	0	4	103	Star Theme	-
GS	patch	0	4	104	Sitar	-
GS	patch	0	4	105	Banjo	-
GS	patch	0	4	106	Shamisen	-
GS	patch	0	4	107	Koto	-
GS	patch	0	4	108	Kalimba	-
GS	patch	0	4	109	Bagpipe	-
GS	patch	0	4	110	Fiddle	-
GS	patch	0	4	111	Shanai	-
GS	patch	0	4	112	Tinkle Bell	-
GS	patch	0	4	113	Agogo	-
GS	patch	0	4	114	Steel Drums	-
GS	patch	0	4	115	Woodblock	-
GS	patch	0	4	116	Taiko	-
GS	patch	0	4	117	Melo. Tom 1	-
GS	patch	0	4	118	Synth Drum	-
GS	patch	0	4	119	Reverse Cym.	-
GS	patch	0	4	120	Gt.FretNoise	-
GS	patch	0	4	121	Breath Noise	-
GS	patch	0	4	122	Seashore	-
GS	patch	0	4	123	Bird	-
GS	patch	0	4	124	Telephone 1	-
GS	patch	0	4	125	Helicopter	-
GS	patch	0	4	126	Applause	-
GS	patch	0	4	127	Gun Shot	-
GS	patch	1	4	0	UprightPiano	-
GS	patch	1	4	1	Pop Piano	-
GS	patch	1	4	2	EG+Rhodes 1	-
GS	patch	1	4	5	E.Piano 3	-
GS	patch	1	4	6	Harpsichord2	-
GS	patch	1	4	7	Clav. 2	-
GS	patch	1	4	8	Pop Celesta	-
GS	patch	1	4	10	Music Box 2	-
GS	patch	1	4	11	Pop Vibe.	-
GS	patch	1	4	15	Santur 2	-
GS	patch	1	4	16	Organ 101	-
GS	patch	1	4	17	Jazz Organ	-
GS	patch	1	4	22	Harmonica 2	-
GS	patch	1	4	26	Mellow Gt.	-
GS	patch	1	4	27	Clean Half	-
GS	patch	1	4	28	Muted Dis.Gt	-
GS	patch	1	4	29	Overdrive 2	-
GS	patch	1	4	30	Dist. Gt2	-
GS	patch	1	4	32	Rockabilly	-
GS	patch	1	4	33	Fingered Bs2	-
GS	patch	1	4	34	Picked Bass2	-
GS	patch	1	4	35	Fretless Bs2	-
GS	patch	1	4	36	Slap Pop	-
GS	patch	1	4	37	Slap Bass 3	-
GS	patch	1	4	38	SynthBass101	-
GS	patch	1	4	39	SynthBass201	-
GS	patch	1	4	40	Violin Atk	-
GS	patch	1	4	41	Viola Atk.	-
GS	patch	1	4	42	Cello Atk.	-
GS	patch	1	4	45	Vcs&Cbs Pizz	-
GS	patch	1	4	46	Harp&Strings	-
GS	patch	1	4	48	Bright Str	-
GS	patch	1	4	49	SlowStrings2	-
GS	patch	1	4	50	OB Strings	-
GS	patch	1	4	51	Syn.Strings5	-
GS	patch	1	4	53	Chorus Oohs	-
GS	patch	1	4	54	SynVox 2	-
GS	patch	1	4	55	Bass Hit	-
GS	patch	1	4	56	Trumpet 2	-
GS	patch	1	4	57	Trombone 2	-
GS	patch	1	4	58	Tuba 2	-
GS	patch	1	4	59	Cup Mute Tp	-
GS	patch	1	4	60	Fr.Horn 2	-
GS	patch	1	4	61	Brass ff	-
GS	patch	1	4	62	JUNO Brass	-
GS	patch	1	4	63	Soft Brass	-
GS	patch	1	4	66	Tenor Sax	-
GS	patch	1	4	67	Bari. Sax	-
GS	patch	1	4	72	Piccolo	-
GS	patch	1	4	73	Flute 2	-
GS	patch	1	4	77	Shakuhachi	-
GS	patch	1	4	78	Whistle 2	-
GS	patch	1	4	80	MG Square	-
GS	patch	1	4	81	OB2 Saw	-
GS	patch	1	4	82	Vent Synth	-
GS	patch	1	4	83	TB Lead	-
GS	patch	1	4	84	Wire Lead	-
GS	patch	1	4	85	Solo Vox 2	-
GS	patch	1	4	86	Big Fives	-
GS	patch	1	4	87	Big & Raw	-
GS	patch	1	4	88	Fantasia 2	-
GS	patch	1	4	89	Thick Matrix	-
GS	patch	1	4	90	80's PolySyn	-
GS	patch	1	4	91	Heaven II	-
GS	patch	1	4	92	SoftBellPad	-
GS	patch	1	4	93	Tine Pad	-
GS	patch	1	4	94	Vox Pad	-
GS	patch	1	4	95	Polar Pad	-
GS	patch	1	4	96	Harmo Rain	-
GS	patch	1	4	97	Ancestral	-
GS	patch	1	4	98	Syn Mallet	-
GS	patch	1	4	99	Warm Atmos	-
GS	patch	1	4	100	Shining Star	-
GS	patch	1	4	101	Goblinson	-
GS	patch	1	4	102	Echo Bell	-
GS	patch	1	4	103	Star Theme 2	-
GS	patch	1	4	104	Sitar 2	-
GS	patch	1	4	105	Muted Banjo	-
GS	patch	1	4	106	Tsugaru	-
GS	patch	1	4	107	Gu Zheng	-
GS	patch	1	4	111	Shanai 2	-
GS	patch	1	4	114	Island Mlt	-
GS	patch	1	4	116	Small Taiko	-
GS	patch	1	4	117	Real Tom	-
GS	patch	1	4	119	Reverse Cym2	-
GS	patch	1	4	120	Gt.Cut Noise	-
GS	patch	1	4	121	Fl.Key Click	-
GS	patch	1	4	122	Rain	-
GS	patch	1	4	123	Dog	-
GS	patch	1	4	124	Telephone 2	-
GS	patch	1	4	125	Car-Engine	-
GS	patch	1	4	126	Laughing	-
GS	patch	1	4	127	Machine Gun	-
GS	patch	2	4	0	Mild Piano	-
GS	patch	2	4	1	Rock Piano	-
GS	patch	2	4	2	EG+Rhodes 2	-
GS	patch	2	4	6	Harpsichord3	-
GS	patch	2	4	7	Atk Clav.1	-
GS	patch	2	4	15	Santur 3	-
GS	patch	2	4	16	Ful Organ 1	-
GS	patch	2	4	17	E.Organ 16+2	-
GS	patch	2	4	27	Open Hard 1	-
GS	patch	2	4	28	TC Muted Gt.	-
GS	patch	2	4	29	Overdrive 3	-
GS	patch	2	4	30	Dazed Guitar	-
GS	patch	2	4	33	Jazz Bass	-
GS	patch	2	4	34	Picked Bass3	-
GS	patch	2	4	35	Fretless Bs3	-
GS	patch	2	4	38	CS Bass	-
GS	patch	2	4	39	Modular Bass	-
GS	patch	2	4	44	Trem Str.St.	-
GS	patch	2	4	45	Chamber Pizz	-
GS	patch	2	4	46	Harp St.	-
GS	patch	2	4	48	ChamberStr	-
GS	patch	2	4	49	SlowStrings3	-
GS	patch	2	4	50	StackStrings	-
GS	patch	2	4	51	JUNO Strings	-
GS	patch	2	4	53	Voice Oohs 2	-
GS	patch	2	4	54	SynVox 3	-
GS	patch	2	4	55	6th Hit	-
GS	patch	2	4	56	Trumpet	-
GS	patch	2	4	57	Twin bones	-
GS	patch	2	4	59	MuteTrumpet2	-
GS	patch	2	4	60	Horn + Orche	-
GS	patch	2	4	61	Bones Sect.	-
GS	patch	2	4	62	Stack Brass	-
GS	patch	2	4	63	Warm Brass	-
GS	patch	2	4	73	Flute Exp.	-
GS	patch	2	4	80	Hollow Mini	-
GS	patch	2	4	81	Pulse Saw	-
GS	patch	2	4	82	Pure PanLead	-
GS	patch	2	4	83	Hybrid Lead	-
GS	patch	2	4	84	FB.Charang	-
GS	patch	2	4	86	5th Lead	-
GS	patch	2	4	87	Fat & Perky	-
GS	patch	2	4	88	New Age Pad	-
GS	patch	2	4	89	Horn Pad	-
GS	patch	2	4	90	Polysynth 2	-
GS	patch	2	4	91	SC Heaven	-
GS	patch	2	4	92	JP8 Sqr Pad	-
GS	patch	2	4	93	Panner Pad	-
GS	patch	2	4	94	Vox Sweep	-
GS	patch	2	4	95	Ambient BPF	-
GS	patch	2	4	96	African wood	-
GS	patch	2	4	97	Prologue	-
GS	patch	2	4	98	Soft Crystal	-
GS	patch	2	4	99	Nylon Harp	-
GS	patch	2	4	100	OB Stab	-
GS	patch	2	4	101	50's Sci-Fi	-
GS	patch	2	4	102	Echo Pan	-
GS	patch	2	4	103	Star Mind	-
GS	patch	2	4	104	Detune Sitar	-
GS	patch	2	4	117	Real Tom 2	-
GS	patch	2	4	119	Reverse Cym3	-
GS	patch	2	4	120	String Slap	-
GS	patch	2	4	121	Brth Nz Menu	-
GS	patch	2	4	122	Thunder	-
GS	patch	2	4	123	Horse-Gallop	-
GS	patch	2	4	124	DoorCreaking	-
GS	patch	2	4	125	Car-Stop	-
GS	patch	2	4	126	Screaming	-
GS	patch	2	4	127	Lasergun	-
GS	patch	3	4	7	Atk Clav.2	-
GS	patch	3	4	16	Ful Organ 2	-
GS	patch	3	4	17	Jazz Organ 2	-
GS	patch	3	4	27	Open Hard 2	-
GS	patch	3	4	29	More Drive	-
GS	patch	3	4	30	Distortion	-
GS	patch	3	4	33	Jazz Bass 2	-
GS	patch	3	4	34	Picked Bass4	-
GS	patch	3	4	35	Fretless Bs4	-
GS	patch	3	4	38	JP-4 Bass	-
GS	patch	3	4	39	Seq Bass	-
GS	patch	3	4	45	St.Pizzicato	-
GS	patch	3	4	48	Cello sect.	-
GS	patch	3	4	50	JP Strings	-
GS	patch	3	4	51	FilteredOrch	-
GS	patch	3	4	53	Chorus Oohs2	-
GS	patch	3	4	55	Euro Hit	-
GS	patch	3	4	56	Dark Trumpet	-
GS	patch	3	4	57	Bones & Tuba	-
GS	patch	3	4	59	MuteTrumpet3	-
GS	patch	3	4	60	Wide FreHrns	-
GS	patch	3	4	61	St. Brass ff	-
GS	patch	3	4	62	SH-5 Brass	-
GS	patch	3	4	63	Synth Brass3	-
GS	patch	3	4	73	Flt Travelso	-
GS	patch	3	4	80	Mellow FM	-
GS	patch	3	4	81	Feline GR	-
GS	patch	3	4	83	Unison SqrLd	-
GS	patch	3	4	84	Fat GR Lead	-
GS	patch	3	4	86	5th Ana.Clav	-
GS	patch	3	4	87	JUNO Rave	-
GS	patch	3	4	88	Bell Heaven	-
GS	patch	3	4	89	Rotary Strng	-
GS	patch	3	4	90	Poly King	-
GS	patch	3	4	91	Itopia	-
GS	patch	3	4	92	7thBelPad	-
GS	patch	3	4	93	Steel Pad	-
GS	patch	3	4	95	Sync Pad	-
GS	patch	3	4	96	Anklung Pad	-
GS	patch	3	4	97	Prologue 2	-
GS	patch	3	4	98	Round Glock	-
GS	patch	3	4	99	Harpvox	-
GS	patch	3	4	100	Brass Star	-
GS	patch	3	4	101	Abduction	-
GS	patch	3	4	102	Echo Pan 2	-
GS	patch	3	4	103	Star Dust	-
GS	patch	3	4	104	Sitar 3	-
GS	patch	3	4	117	Jazz Tom	-
GS	patch	3	4	119	Reverse Cym4	-
GS	patch	3	4	120	Gt.CutNoise2	-
GS	patch	3	4	121	Fl.Breath 1	-
GS	patch	3	4	122	Wind	-
GS	patch	3	4	123	Bird 2	-
GS	patch	3	4	124	Door	-
GS	patch	3	4	125	Car-Pass	-
GS	patch	3	4	126	Punch	-
GS	patch	3	4	127	Explosion	-
GS	patch	4	4	16	Ful Organ 3	-
GS	patch	4	4	17	Jazz Organ 3	-
GS	patch	4	4	27	JC Clean Gt.	-
GS	patch	4	4	29	Guitar Pinch	-
GS	patch	4	4	30	Dist.Fast	-
GS	patch	4	4	33	Rock Bass	-
GS	patch	4	4	34	Double Pick	-
GS	patch	4	4	35	Syn Fretless	-
GS	patch	4	4	38	JP-8 Bass	-
GS	patch	4	4	39	MG Bass	-
GS	patch	4	4	48	Bright Str.2	-
GS	patch	4	4	50	Chorus Str.	-
GS	patch	4	4	51	JP Saw Str.	-
GS	patch	4	4	53	OohsCodeMaj7	-
GS	patch	4	4	56	Trumpet & Nz	-
GS	patch	4	4	57	Bright Tb	-
GS	patch	4	4	61	Quad Brass1	-
GS	patch	4	4	62	MKS Brass	-
GS	patch	4	4	63	Sync Brass	-
GS	patch	4	4	80	CC Solo	-
GS	patch	4	4	81	Big Lead	-
GS	patch	4	4	83	FatSolo Lead	-
GS	patch	4	4	84	Windy GR Ld	-
GS	patch	4	4	86	5th Pulse	-
GS	patch	4	4	87	JP8 BsLead 1	-
GS	patch	4	4	88	Fantasia 3	-
GS	patch	4	4	89	OB Soft Pad	-
GS	patch	4	4	90	Super Poly	-
GS	patch	4	4	91	Water Space	-
GS	patch	4	4	92	Steel Glass	-
GS	patch	4	4	93	Special Rave	-
GS	patch	4	4	95	Warriors	-
GS	patch	4	4	96	Rattle Pad	-
GS	patch	4	4	97	Hols Strings	-
GS	patch	4	4	98	Loud Glock	-
GS	patch	4	4	99	HollowReleas	-
GS	patch	4	4	100	Choir Stab	-
GS	patch	4	4	101	Auhbient	-
GS	patch	4	4	102	Big Panner	-
GS	patch	4	4	103	Rep.Trance	-
GS	patch	4	4	104	Sitar/Drone	-
GS	patch	4	4	117	Brush Tom	-
GS	patch	4	4	120	Dist.CutNoiz	-
GS	patch	4	4	121	Fl.Breath 2	-
GS	patch	4	4	122	Stream	-
GS	patch	4	4	123	Kitty	-
GS	patch	4	4	124	Scratch	-
GS	patch	4	4	125	Car-Crash	-
GS	patch	4	4	126	Heart Beat	-
GS	patch	4	4	127	Eruption	-
GS	patch	5	4	16	Ful Organ 4	-
GS	patch	5	4	17	Jazz Organ 4	-
GS	patch	5	4	27	Atk CleanGt.	-
GS	patch	5	4	29	Attack Drive	-
GS	patch	5	4	30	Attack Dist	-
GS	patch	5	4	33	Heart Bass	-
GS	patch	5	4	35	Mr.Smooth	-
GS	patch	5	4	38	P5 Bass	-
GS	patch	5	4	39	Mg Oct Bass1	-
GS	patch	5	4	48	Bright Str.3	-
GS	patch	5	4	51	Hybrid Str.2	-
GS	patch	5	4	53	OohsCodeSus4	-
GS	patch	5	4	61	Quad Brass2	-
GS	patch	5	4	62	Jump Brass	-
GS	patch	5	4	63	Fat SynBrass	-
GS	patch	5	4	80	Shmoog	-
GS	patch	5	4	81	Velo Lead	-
GS	patch	5	4	83	ForcefulLead	-
GS	patch	5	4	84	Mellow GR Ld	-
GS	patch	5	4	86	JP 5th Saw	-
GS	patch	5	4	87	JP8 BsLead 2	-
GS	patch	5	4	88	Fantasia 4	-
GS	patch	5	4	89	Sine Pad	-
GS	patch	5	4	91	Cold Space	-
GS	patch	5	4	92	Bottle Stack	-
GS	patch	5	4	93	Metal Pad 2	-
GS	patch	5	4	96	Saw Impulse	-
GS	patch	5	4	97	HistoryWave	-
GS	patch	5	4	98	GlockenChime	-
GS	patch	5	4	99	Nylon+Rhodes	-
GS	patch	5	4	100	D-50 Retour	-
GS	patch	5	4	101	LFO Pad	-
GS	patch	5	4	102	Reso Panner	-
GS	patch	5	4	103	Etherality	-
GS	patch	5	4	104	Sitar 4	-
GS	patch	5	4	120	Bass Slide	-
GS	patch	5	4	121	Fl.Breath 3	-
GS	patch	5	4	122	Bubble	-
GS	patch	5	4	123	Growl	-
GS	patch	5	4	124	Wind Chimes	-
GS	patch	5	4	125	Siren	-
GS	patch	5	4	126	Footsteps	-
GS	patch	5	4	127	Big Shot	-
GS	patch	6	4	16	Ful Organ 5	-
GS	patch	6	4	17	Jazz Organ 5	-
GS	patch	6	4	33	AttackFinger	-
GS	patch	6	4	38	JPMG Bass	-
GS	patch	6	4	39	MG Oct Bass2	-
GS	patch	6	4	48	Quad Strings	-
GS	patch	6	4	51	DistStrings	-
GS	patch	6	4	53	Jazz Scat	-
GS	patch	6	4	63	DeepSynBrass	-
GS	patch	6	4	80	LM Square	-
GS	patch	6	4	81	GR-300	-
GS	patch	6	4	83	Oct.UnisonLd	-
GS	patch	6	4	84	GR & Pulse	-
GS	patch	6	4	86	JP8000 5thFB	-
GS	patch	6	4	87	SH-5 Bs.Lead	-
GS	patch	6	4	88	After D !	-
GS	patch	6	4	89	OB Soft Pad2	-
GS	patch	6	4	91	Noise Peaker	-
GS	patch	6	4	96	Strange Str.	-
GS	patch	6	4	98	Clear Bells	-
GS	patch	6	4	99	Ambient Pad	-
GS	patch	6	4	100	SouthernWind	-
GS	patch	6	4	101	Random Str	-
GS	patch	6	4	102	Water Piano	-
GS	patch	6	4	103	Mystic Pad	-
GS	patch	6	4	120	Pick Scrape	-
GS	patch	6	4	121	Vox Breath 1	-
GS	patch	6	4	122	Wind 2	-
GS	patch	6	4	123	Growl 2	-
GS	patch	6	4	125	Train	-
GS	patch	6	4	126	Applause 2	-
GS	patch	6	4	127	Explosion 2	-
GS	patch	7	4	16	Ful Organ 6	-
GS	patch	7	4	17	Jazz Organ 6	-
GS	patch	7	4	33	Finger Slap	-
GS	patch	7	4	39	MG Blip Bs	-
GS	patch	7	4	48	Mild Strings	-
GS	patch	7	4	51	JUNOFullStr.	-
GS	patch	7	4	80	JP8000 TWM	-
GS	patch	7	4	81	LA Saw	-
GS	patch	7	4	83	Unison SawLd	-
GS	patch	7	4	87	Delayed Lead	-
GS	patch	7	4	88	260HarmPad	-
GS	patch	7	4	91	Bamboo Hit	-
GS	patch	7	4	96	FastFWD Pad	-
GS	patch	7	4	98	ChristmasBel	-
GS	patch	7	4	99	Invisible	-
GS	patch	7	4	100	SymbolicBell	-
GS	patch	7	4	101	Random Pad	-
GS	patch	7	4	102	Echo SynBass	-
GS	patch	7	4	121	Vox Breath 2	-
GS	patch	7	4	122	Cricket	-
GS	patch	7	4	123	Fancy Animal	-
GS	patch	7	4	124	Scratch 2	-
GS	patch	7	4	125	Jetplane	-
GS	patch	7	4	126	Small Club	-
GS	patch	8	4	0	Upright P w	-
GS	patch	8	4	1	Pop Piano w	-
GS	patch	8	4	2	Piano 3w	-
GS	patch	8	4	3	Honky-tonk 2	-
GS	patch	8	4	4	St.Soft EP	-
GS	patch	8	4	5	Detuned EP 2	-
GS	patch	8	4	6	Coupled Hps.	-
GS	patch	8	4	7	Comp Clav.	-
GS	patch	8	4	10	St.Music Box	-
GS	patch	8	4	11	Vibraphone w	-
GS	patch	8	4	12	Marimba w	-
GS	patch	8	4	13	Xylophone w	-
GS	patch	8	4	14	Church Bell	-
GS	patch	8	4	15	Cimbalom	-
GS	patch	8	4	16	Trem. Organ	-
GS	patch	8	4	17	Chorus Or.2	-
GS	patch	8	4	18	Rotary Org.	-
GS	patch	8	4	19	Church Org.2	-
GS	patch	8	4	20	Wind Organ	-
GS	patch	8	4	21	Accordion It	-
GS	patch	8	4	22	B.Harp Basic	-
GS	patch	8	4	23	Bandoneon 2	-
GS	patch	8	4	24	Ukulele	-
GS	patch	8	4	25	12-str.Gt	-
GS	patch	8	4	26	Pedal Steel	-
GS	patch	8	4	27	Chorus Gt.	-
GS	patch	8	4	28	Funk Pop	-
GS	patch	8	4	29	LP OverDrvGt	-
GS	patch	8	4	30	Feedback Gt.	-
GS	patch	8	4	31	Gt. Feedback	-
GS	patch	8	4	32	Wild A.Bass	-
GS	patch	8	4	33	ChorusJazzBs	-
GS	patch	8	4	34	Muted PickBs	-
GS	patch	8	4	35	Wood+FlessBs	-
GS	patch	8	4	36	Reso Slap	-
GS	patch	8	4	37	FM Slap	-
GS	patch	8	4	38	Acid Bass	-
GS	patch	8	4	39	Beef FM Bass	-
GS	patch	8	4	40	Slow Violin	-
GS	patch	8	4	44	Slow Tremolo	-
GS	patch	8	4	45	Solo Pizz.	-
GS	patch	8	4	46	Uillean Harp	-
GS	patch	8	4	48	Orchestra	-
GS	patch	8	4	49	Legato Str.	-
GS	patch	8	4	50	Syn.Strings3	-
GS	patch	8	4	51	Air Strings	-
GS	patch	8	4	52	St.ChoirAahs	-
GS	patch	8	4	53	Voice Dahs	-
GS	patch	8	4	54	Syn.Voice	-
GS	patch	8	4	55	Impact Hit	-
GS	patch	8	4	56	Flugel Horn	-
GS	patch	8	4	57	Bs. Trombone	-
GS	patch	8	4	58	Tuba + Horn	-
GS	patch	8	4	59	Muted Horns	-
GS	patch	8	4	60	F.Hrn Slow	-
GS	patch	8	4	61	Brass 2	-
GS	patch	8	4	62	Pro Brass	-
GS	patch	8	4	63	SynBrass sfz	-
GS	patch	8	4	64	Soprano Exp.	-
GS	patch	8	4	65	AltoSax Exp.	-
GS	patch	8	4	66	BreathyTn.	-
GS	patch	8	4	67	Bari & Tenor	-
GS	patch	8	4	68	Oboe Exp.	-
GS	patch	8	4	71	Bs Clarinet	-
GS	patch	8	4	72	Nay	-
GS	patch	8	4	73	Flute + Vln	-
GS	patch	8	4	75	Kawala	-
GS	patch	8	4	80	2600 Sine	-
GS	patch	8	4	81	Doctor Solo	-
GS	patch	8	4	82	LM Pure Lead	-
GS	patch	8	4	83	Mad Lead	-
GS	patch	8	4	84	Dist.Lead	-
GS	patch	8	4	85	Vox Lead	-
GS	patch	8	4	86	4th Lead	-
GS	patch	8	4	89	Octave Pad	-
GS	patch	8	4	90	Power Stack	-
GS	patch	8	4	91	Cosmic Voice	-
GS	patch	8	4	94	Horror Pad	-
GS	patch	8	4	95	Converge	-
GS	patch	8	4	96	Clavi Pad	-
GS	patch	8	4	97	Rave	-
GS	patch	8	4	98	Vibra Bells	-
GS	patch	8	4	99	Pulsey Key	-
GS	patch	8	4	100	Org Bell	-
GS	patch	8	4	101	LowBirds Pad	-
GS	patch	8	4	102	Pan Sequence	-
GS	patch	8	4	103	Dream Pad	-
GS	patch	8	4	104	Tambra	-
GS	patch	8	4	105	Rabab	-
GS	patch	8	4	106	Syn Shamisen	-
GS	patch	8	4	107	Taisho Koto	-
GS	patch	8	4	108	Sanza	-
GS	patch	8	4	109	Didgeridoo	-
GS	patch	8	4	110	Er Hu	-
GS	patch	8	4	111	Pungi	-
GS	patch	8	4	112	Bonang	-
GS	patch	8	4	113	Atarigane	-
GS	patch	8	4	115	Castanets	-
GS	patch	8	4	116	Concert BD	-
GS	patch	8	4	117	Melo. Tom 2	-
GS	patch	8	4	118	808 Tom	-
GS	patch	8	4	119	Rev.Snare 1	-
GS	patch	8	4	120	Gt. FX Menu	-
GS	patch	8	4	121	Trombone Nz	-
GS	patch	8	4	123	Seal	-
GS	patch	8	4	124	ScratchKey	-
GS	patch	8	4	125	Starship	-
GS	patch	8	4	126	ApplauseWave	-
GS	patch	9	4	0	Mild Piano w	-
GS	patch	9	4	1	Rock Piano w	-
GS	patch	9	4	4	Cho. E.Piano	-
GS	patch	9	4	5	Detuned EP 3	-
GS	patch	9	4	11	Vibraphones	-
GS	patch	9	4	14	Carillon	-
GS	patch	9	4	16	Organ o	-
GS	patch	9	4	17	Octave Organ	-
GS	patch	9	4	21	Dist. Accord	-
GS	patch	9	4	22	B.Harp Suppl	-
GS	patch	9	4	25	Nylon+Steel	-
GS	patch	9	4	27	JC Chorus Gt	-
GS	patch	9	4	29	LP OverDrv	-
GS	patch	9	4	30	Feedback Gt2	-
GS	patch	9	4	31	Gt.Feedback2	-
GS	patch	9	4	32	Atk A.Bass	-
GS	patch	9	4	36	Unison Slap	-
GS	patch	9	4	38	TB303 Bass	-
GS	patch	9	4	39	Dly Bass	-
GS	patch	9	4	44	Suspense Str	-
GS	patch	9	4	48	Orchestra 2	-
GS	patch	9	4	49	Warm Strings	-
GS	patch	9	4	50	Syn.Strings4	-
GS	patch	9	4	51	Atk Syn Str.	-
GS	patch	9	4	52	Melted Choir	-
GS	patch	9	4	53	JzVoice Dat	-
GS	patch	9	4	54	Silent Night	-
GS	patch	9	4	55	Philly Hit	-
GS	patch	9	4	60	Dual Horns	-
GS	patch	9	4	61	Brass 3	-
GS	patch	9	4	62	P5 Brass	-
GS	patch	9	4	63	OB Brass	-
GS	patch	9	4	65	Grow Sax	-
GS	patch	9	4	66	St.Tenor Sax	-
GS	patch	9	4	72	Nay Tremolo	-
GS	patch	9	4	73	Pipe & Reed	-
GS	patch	9	4	80	Sine Lead	-
GS	patch	9	4	81	Fat Saw Lead	-
GS	patch	9	4	82	LM Blow Lead	-
GS	patch	9	4	83	CrowdingLead	-
GS	patch	9	4	84	Acid Guitar1	-
GS	patch	9	4	85	LFO Vox	-
GS	patch	9	4	89	Stack Pad	-
GS	patch	9	4	90	Octave Stack	-
GS	patch	9	4	91	Auh Vox	-
GS	patch	9	4	94	SynVox Pad	-
GS	patch	9	4	95	Shwimmer	-
GS	patch	9	4	96	EP Pad	-
GS	patch	9	4	98	Digi Bells	-
GS	patch	9	4	99	Noise Piano	-
GS	patch	9	4	101	Falling Down	-
GS	patch	9	4	102	Aqua	-
GS	patch	9	4	103	Silky Pad	-
GS	patch	9	4	105	San Xian	-
GS	patch	9	4	108	Bodhran	-
GS	patch	9	4	109	Uillean Pipe	-
GS	patch	9	4	110	Gao Hu	-
GS	patch	9	4	112	Gender	-
GS	patch	9	4	116	ConcertBD Mt	-
GS	patch	9	4	117	Rock Tom	-
GS	patch	9	4	118	Elec Perc	-
GS	patch	9	4	119	Rev.Snare 2	-
GS	patch	9	4	120	Bartok Pizz.	-
GS	patch	9	4	121	Trumpet Nz	-
GS	patch	9	4	124	TapeRewind	-
GS	patch	9	4	125	Burst Noise	-
GS	patch	9	4	126	BabyLaughing	-
GS	patch	10	4	4	SilentRhodes	-
GS	patch	10	4	5	EP Legend	-
GS	patch	10	4	14	Church Bell2	-
GS	patch	10	4	16	Ful Organ 7	-
GS	patch	10	4	25	Atk Steel Gt	-
GS	patch	10	4	29	LP Half Drv	-
GS	patch	10	4	38	Tekno Bass	-
GS	patch	10	4	39	X Wire Bass	-
GS	patch	10	4	44	SuspenseStr2	-
GS	patch	10	4	48	Tremolo Orch	-
GS	patch	10	4	49	St.Slow Str.	-
GS	patch	10	4	50	Syn.Strings6	-
GS	patch	10	4	51	StraightStr.	-
GS	patch	10	4	52	Church Choir	-
GS	patch	10	4	53	JzVoice Bap	-
GS	patch	10	4	54	Syn.Voice 2	-
GS	patch	10	4	55	Double Hit	-
GS	patch	10	4	61	Brass sfz	-
GS	patch	10	4	62	OrchSynBrass	-
GS	patch	10	4	63	Reso Brass	-
GS	patch	10	4	80	KG Lead	-
GS	patch	10	4	81	JP8000 Saw	-
GS	patch	10	4	83	Double Sqr.	-
GS	patch	10	4	84	Acid Guitar2	-
GS	patch	10	4	85	Vox Lead 2	-
GS	patch	10	4	89	Human Pad	-
GS	patch	10	4	90	Reso Stack	-
GS	patch	10	4	91	AuhAuh	-
GS	patch	10	4	94	SynVox Pad 2	-
GS	patch	10	4	95	Celestial Pd	-
GS	patch	10	4	96	Tambra Pad	-
GS	patch	10	4	98	Music Bell	-
GS	patch	10	4	99	Heaven Atmos	-
GS	patch	10	4	101	LFO RAVE	-
GS	patch	10	4	102	Panning Lead	-
GS	patch	10	4	103	Dream Pad 2	-
GS	patch	10	4	108	Bodhran Mute	-
GS	patch	10	4	109	UillnPipe Nm	-
GS	patch	10	4	112	Gamelan Gong	-
GS	patch	10	4	118	Sine Perc.	-
GS	patch	10	4	120	Guitar Slap	-
GS	patch	10	4	124	Phono Noise	-
GS	patch	10	4	125	Calculating	-
GS	patch	11	4	16	Ful Organ 8	-
GS	patch	11	4	29	LP Half Drv2	-
GS	patch	11	4	38	TB303 Bass 2	-
GS	patch	11	4	39	WireStr Bass	-
GS	patch	11	4	48	Choir Str.	-
GS	patch	11	4	49	St.Slow Str2	-
GS	patch	11	4	50	Syn.Strings7	-
GS	patch	11	4	52	Boys Choir 1	-
GS	patch	11	4	53	JzVoice Dow	-
GS	patch	11	4	55	Perc. Hit	-
GS	patch	11	4	63	DistSqrBrass	-
GS	patch	11	4	80	Twin Sine	-
GS	patch	11	4	81	D-50 Fat Saw	-
GS	patch	11	4	84	Dance Dst.Gt	-
GS	patch	11	4	89	Sync Brs.Pad	-
GS	patch	11	4	90	Techno Stack	-
GS	patch	11	4	91	Vocorderman	-
GS	patch	11	4	94	Breath&Rise	-
GS	patch	11	4	95	Bag Sweep	-
GS	patch	11	4	96	CP Pad	-
GS	patch	11	4	98	Analog Bell	-
GS	patch	11	4	99	Tambra Atmos	-
GS	patch	11	4	101	LFO Horror	-
GS	patch	11	4	102	PanningBrass	-
GS	patch	11	4	103	Silky Pad 2	-
GS	patch	11	4	109	UillnPipe Or	-
GS	patch	11	4	112	St.Gamelan	-
GS	patch	11	4	118	606 Tom	-
GS	patch	11	4	120	Chord Stroke	-
GS	patch	11	4	124	MC-500 Beep	-
GS	patch	11	4	125	Perc. Bang	-
GS	patch	12	4	16	Ful Organ 9	-
GS	patch	12	4	29	LP Chorus	-
GS	patch	12	4	38	Kicked TB303	-
GS	patch	12	4	39	Blip Bass	-
GS	patch	12	4	48	Strings+Horn	-
GS	patch	12	4	49	S.Str+Choir	-
GS	patch	12	4	50	LoFi Strings	-
GS	patch	12	4	52	Boys Choir 2	-
GS	patch	12	4	53	JzVoice Thum	-
GS	patch	12	4	55	Shock Wave	-
GS	patch	12	4	61	Brass sfz 2	-
GS	patch	12	4	63	JP8000SawBrs	-
GS	patch	12	4	81	OB DoubleSaw	-
GS	patch	12	4	84	DanceDst.Gt2	-
GS	patch	12	4	89	Oct.PWM Pad	-
GS	patch	12	4	90	Pulse Stack	-
GS	patch	12	4	91	Holy Voices	-
GS	patch	12	4	94	Tears Voices	-
GS	patch	12	4	95	Sweep Pipe	-
GS	patch	12	4	98	Blow Bell	-
GS	patch	12	4	101	LFO Techno	-
GS	patch	12	4	112	Jang Gu	-
GS	patch	12	4	118	909 Tom	-
GS	patch	12	4	120	Biwa Stroke	-
GS	patch	12	4	124	Scratch 3	-
GS	patch	12	4	125	Burner	-
GS	patch	13	4	38	TB303 Saw Bs	-
GS	patch	13	4	39	RubberBass 1	-
GS	patch	13	4	48	Str.+Flute	-
GS	patch	13	4	49	S.Str+Choir2	-
GS	patch	13	4	52	St.BoysChoir	-
GS	patch	13	4	55	Bounce Hit	-
GS	patch	13	4	81	JP DoubleSaw	-
GS	patch	13	4	89	JP Soft Pad	-
GS	patch	13	4	90	TwinOct.Rave	-
GS	patch	13	4	95	Sweep Stack	-
GS	patch	13	4	98	Hyper Bell	-
GS	patch	13	4	101	Alternative	-
GS	patch	13	4	112	Jegogan	-
GS	patch	13	4	118	606 Dist.Tom	-
GS	patch	13	4	120	Biwa Tremolo	-
GS	patch	13	4	124	Scratch 4	-
GS	patch	13	4	125	Glass & Glam	-
GS	patch	14	4	38	Rubber303 Bs	-
GS	patch	14	4	39	Syn Bell Bs	-
GS	patch	14	4	48	Choir Str.2	-
GS	patch	14	4	52	Rich Choir	-
GS	patch	14	4	55	Drill Hit	-
GS	patch	14	4	61	FatPop Brass	-
GS	patch	14	4	81	FatSawLead 2	-
GS	patch	14	4	90	Oct.Rave	-
GS	patch	14	4	95	Deep Sweep	-
GS	patch	14	4	101	UFO FX	-
GS	patch	14	4	112	Jublag	-
GS	patch	14	4	124	Scratch 5	-
GS	patch	14	4	125	Ice Ring	-
GS	patch	15	4	38	Reso 303 Bs	-
GS	patch	15	4	39	Odd Bass	-
GS	patch	15	4	48	Choir Str.3	-
GS	patch	15	4	55	Thrill Hit	-
GS	patch	15	4	81	JP SuperSaw	-
GS	patch	15	4	90	Happy Synth	-
GS	patch	15	4	95	Stray Pad	-
GS	patch	15	4	101	Gargle Man	-
GS	patch	15	4	112	Pemade	-
GS	patch	15	4	124	Scratch 6	-
GS	patch	15	4	125	Over Blow	-
GS	patch	16	4	0	European Pf	-
GS	patch	16	4	1	Dance Piano	-
GS	patch	16	4	4	FM+SA EP	-
GS	patch	16	4	5	St.FM EP	-
GS	patch	16	4	6	Harpsi.w	-
GS	patch	16	4	7	Reso Clav.	-
GS	patch	16	4	12	Barafon	-
GS	patch	16	4	14	Tubularbellw	-
GS	patch	16	4	15	Zither 1	-
GS	patch	16	4	16	60's Organ 1	-
GS	patch	16	4	18	Rotary Org.S	-
GS	patch	16	4	19	Church Org.3	-
GS	patch	16	4	20	Puff Organ	-
GS	patch	16	4	21	Cho. Accord	-
GS	patch	16	4	23	Bandoneon 3	-
GS	patch	16	4	24	Nylon Gt.o	-
GS	patch	16	4	25	Mandolin	-
GS	patch	16	4	27	TC FrontPick	-
GS	patch	16	4	28	Funk Gt.2	-
GS	patch	16	4	30	Power Guitar	-
GS	patch	16	4	31	Ac.Gt.Harmnx	-
GS	patch	16	4	32	Bass + OHH	-
GS	patch	16	4	33	F.Bass/Harm.	-
GS	patch	16	4	34	P.Bass/Harm.	-
GS	patch	16	4	38	Reso SH Bass	-
GS	patch	16	4	39	RubberBass 2	-
GS	patch	16	4	45	Solo Spic.	-
GS	patch	16	4	46	Synth Harp	-
GS	patch	16	4	48	St. Strings	-
GS	patch	16	4	50	High Strings	-
GS	patch	16	4	52	Choir Hahs	-
GS	patch	16	4	53	VoiceLah Fem	-
GS	patch	16	4	54	VP330 Choir	-
GS	patch	16	4	55	Lo Fi Rave	-
GS	patch	16	4	56	4th Trumpets	-
GS	patch	16	4	57	Euphonium	-
GS	patch	16	4	60	Synth Horn	-
GS	patch	16	4	61	Brass Fall	-
GS	patch	16	4	62	Oct SynBrass	-
GS	patch	16	4	63	Velo Brass 1	-
GS	patch	16	4	65	AltoSax + Tp	-
GS	patch	16	4	68	Multi Reed	-
GS	patch	16	4	71	Multi Wind	-
GS	patch	16	4	72	Di	-
GS	patch	16	4	73	Tron Flute	-
GS	patch	16	4	75	Zampona	-
GS	patch	16	4	80	P5 Square	-
GS	patch	16	4	81	Waspy Synth	-
GS	patch	16	4	84	P5 Sync Lead	-
GS	patch	16	4	90	ForwardSweep	-
GS	patch	16	4	98	Choral Bells	-
GS	patch	16	4	101	Sweep FX	-
GS	patch	16	4	103	New Century	-
GS	patch	16	4	104	Tamboura	-
GS	patch	16	4	105	Gopichant	-
GS	patch	16	4	107	Kanoon	-
GS	patch	16	4	111	Hichiriki	-
GS	patch	16	4	112	RAMA Cymbal	-
GS	patch	16	4	113	Tambourine	-
GS	patch	16	4	115	Angklung	-
GS	patch	16	4	116	Jungle BD	-
GS	patch	16	4	117	Rash SD	-
GS	patch	16	4	119	Rev.Kick 1	-
GS	patch	16	4	120	A.Bs.Nz Menu	-
GS	patch	16	4	122	Pink Noise	-
GS	patch	16	4	124	Scratch 7	-
GS	patch	16	4	125	Crack Bottle	-
GS	patch	16	4	126	Voice One	-
GS	patch	17	4	4	Dist E.Piano	-
GS	patch	17	4	7	Phase Clav	-
GS	patch	17	4	12	Barafon 2	-
GS	patch	17	4	15	Zither 2	-
GS	patch	17	4	16	60's Organ 2	-
GS	patch	17	4	18	Rock Organ 1	-
GS	patch	17	4	25	Mandolin 2	-
GS	patch	17	4	27	TC Rear Pick	-
GS	patch	17	4	30	Power Gt.2	-
GS	patch	17	4	38	TB303 Sqr Bs	-
GS	patch	17	4	39	SH101 Bass 1	-
GS	patch	17	4	45	StringsSpic.	-
GS	patch	17	4	48	St.Strings 2	-
GS	patch	17	4	50	Hybrid Str.	-
GS	patch	17	4	53	ChorusLahFem	-
GS	patch	17	4	54	Vinyl Choir	-
GS	patch	17	4	55	Techno Hit	-
GS	patch	17	4	61	Trumpet Fall	-
GS	patch	17	4	62	Hybrid Brass	-
GS	patch	17	4	63	Transbrass	-
GS	patch	17	4	65	Sax Section	-
GS	patch	17	4	71	Quad Wind	-
GS	patch	17	4	73	Indian Flute	-
GS	patch	17	4	75	Zampona Atk	-
GS	patch	17	4	80	OB Square	-
GS	patch	17	4	81	PM Lead	-
GS	patch	17	4	84	Fat SyncLead	-
GS	patch	17	4	90	ReverseSweep	-
GS	patch	17	4	98	Air Bells	-
GS	patch	17	4	101	LM Has Come	-
GS	patch	17	4	103	7th Atmos.	-
GS	patch	17	4	112	Kajar	-
GS	patch	17	4	115	Angkl Rhythm	-
GS	patch	17	4	116	Techno BD	-
GS	patch	17	4	117	House SD	-
GS	patch	17	4	119	Rev.ConBD	-
GS	patch	17	4	120	D.Gt.Nz Menu	-
GS	patch	17	4	122	White Noise	-
GS	patch	17	4	125	Pour Bottle	-
GS	patch	17	4	126	Voice Two	-
GS	patch	18	4	16	60's Organ 3	-
GS	patch	18	4	18	Rock Organ 2	-
GS	patch	18	4	25	MandolinTrem	-
GS	patch	18	4	27	TC Clean ff	-
GS	patch	18	4	30	5th Dist.	-
GS	patch	18	4	38	TB303 DistBs	-
GS	patch	18	4	39	SH101 Bass 2	-
GS	patch	18	4	48	St.Strings 3	-
GS	patch	18	4	53	VoiceLuh Fem	-
GS	patch	18	4	54	JX8P Vox	-
GS	patch	18	4	55	Dist. Hit	-
GS	patch	18	4	62	OctSynBrass2	-
GS	patch	18	4	80	JP-8 Square	-
GS	patch	18	4	81	CS Saw Lead	-
GS	patch	18	4	84	Rock Lead	-
GS	patch	18	4	98	Bell Harp	-
GS	patch	18	4	101	FallinInsect	-
GS	patch	18	4	103	Galaxy Way	-
GS	patch	18	4	112	Kelontuk	-
GS	patch	18	4	116	Bounce	-
GS	patch	18	4	117	Jungle SD	-
GS	patch	18	4	120	E.Gt.NzMenu1	-
GS	patch	18	4	125	Soda	-
GS	patch	18	4	126	Voice Three	-
GS	patch	19	4	16	Farf Organ	-
GS	patch	19	4	27	TC Clean 2	-
GS	patch	19	4	38	Clavi Bass	-
GS	patch	19	4	39	Smooth Bass	-
GS	patch	19	4	48	Orchestra 3	-
GS	patch	19	4	53	ChorusLuhFem	-
GS	patch	19	4	54	Analog Voice	-
GS	patch	19	4	55	Bam Hit	-
GS	patch	19	4	62	BPF Brass	-
GS	patch	19	4	80	Dist Square	-
GS	patch	19	4	84	5th DecaSync	-
GS	patch	19	4	98	Gamelimba	-
GS	patch	19	4	101	LFO Oct.Rave	-
GS	patch	19	4	103	Rising OSC.	-
GS	patch	19	4	107	Kanoon+Choir	-
GS	patch	19	4	112	Kelontuk Mt	-
GS	patch	19	4	117	909 SD	-
GS	patch	19	4	120	E.Gt.NzMenu2	-
GS	patch	19	4	125	Open CD Tray	-
GS	patch	19	4	126	Voice Tah	-
GS	patch	20	4	27	LP Rear Pick	-
GS	patch	20	4	38	Hammer	-
GS	patch	20	4	39	SH101 Bass 3	-
GS	patch	20	4	48	Orchestra 4	-
GS	patch	20	4	53	VoiceLan Fem	-
GS	patch	20	4	55	Bit Hit	-
GS	patch	20	4	80	303SquarDst1	-
GS	patch	20	4	84	Dirty Sync	-
GS	patch	20	4	98	JUNO Bell	-
GS	patch	20	4	101	Just Before	-
GS	patch	20	4	112	Kelontuk Sid	-
GS	patch	20	4	120	G.StrokeMenu	-
GS	patch	20	4	125	Audio Switch	-
GS	patch	20	4	126	Voice Whey	-
GS	patch	21	4	27	LP Rear 2	-
GS	patch	21	4	38	Jungle Bass	-
GS	patch	21	4	39	Spike Bass	-
GS	patch	21	4	53	ChorusLanFem	-
GS	patch	21	4	55	Bim Hit	-
GS	patch	21	4	80	303SquarDst2	-
GS	patch	21	4	84	DualSyncLead	-
GS	patch	21	4	98	JP Bell	-
GS	patch	21	4	101	RND Fl.Chord	-
GS	patch	21	4	112	Kopyak Op	-
GS	patch	21	4	120	Gt.SlideMenu	-
GS	patch	21	4	125	Key Typing	-
GS	patch	22	4	27	LP RearAtack	-
GS	patch	22	4	38	Square Bass	-
GS	patch	22	4	39	House Bass	-
GS	patch	22	4	53	VoiceAah Fem	-
GS	patch	22	4	55	Technorg Hit	-
GS	patch	22	4	80	303 Mix Sqr	-
GS	patch	22	4	84	LA Brass Ld	-
GS	patch	22	4	98	Pizz Bell	-
GS	patch	22	4	101	RandomEnding	-
GS	patch	22	4	112	Kopyak Mt	-
GS	patch	22	4	120	A.Bs.Mute Nz	-
GS	patch	22	4	125	SL 1	-
GS	patch	22	4	126	Voice Kikit	-
GS	patch	23	4	27	Mid Tone GTR	-
GS	patch	23	4	38	Square Bass2	-
GS	patch	23	4	39	KG Bass	-
GS	patch	23	4	53	VoiceUuh Fem	-
GS	patch	23	4	55	Rave Hit	-
GS	patch	23	4	80	Dual Sqr&Saw	-
GS	patch	23	4	98	Bottom Bell	-
GS	patch	23	4	101	Random Sine	-
GS	patch	23	4	112	Ceng Ceng	-
GS	patch	23	4	120	A.Bs.TouchNz	-
GS	patch	23	4	125	SL 2	-
GS	patch	23	4	126	Voice ComeOn	-
GS	patch	24	4	0	Piano + Str.	-
GS	patch	24	4	4	Wurly	-
GS	patch	24	4	5	Hard FM EP	-
GS	patch	24	4	6	Harpsi.o	-
GS	patch	24	4	7	Clav.o	-
GS	patch	24	4	12	Log drum	-
GS	patch	24	4	15	Dulcimer	-
GS	patch	24	4	16	Cheese Organ	-
GS	patch	24	4	18	Rotary Org.F	-
GS	patch	24	4	19	Organ Flute	-
GS	patch	24	4	21	Hard Accord	-
GS	patch	24	4	24	Velo Harmnix	-
GS	patch	24	4	27	Chung Ruan	-
GS	patch	24	4	28	Jazz Man	-
GS	patch	24	4	30	Rock Rhythm	-
GS	patch	24	4	31	E.Bass Harm.	-
GS	patch	24	4	38	Arpeggio Bs	-
GS	patch	24	4	39	Sync Bass	-
GS	patch	24	4	46	Yang Qin	-
GS	patch	24	4	48	Velo Strings	-
GS	patch	24	4	50	Tron Strings	-
GS	patch	24	4	52	Chorus Lahs	-
GS	patch	24	4	53	Fem Lah&Lan	-
GS	patch	24	4	55	Strings Hit	-
GS	patch	24	4	56	Bright Tp.	-
GS	patch	24	4	60	F.Horn Rip	-
GS	patch	24	4	61	Octave Brass	-
GS	patch	24	4	75	Tin Whistle	-
GS	patch	24	4	80	Pulse Lead	-
GS	patch	24	4	81	MG Saw 1	-
GS	patch	24	4	84	JUNO Sub Osc	-
GS	patch	24	4	90	Minor Rave	-
GS	patch	24	4	101	EatingFilter	-
GS	patch	24	4	105	Oud	-
GS	patch	24	4	107	Oct Harp	-
GS	patch	24	4	111	Mizmar	-
GS	patch	24	4	112	Reyoung	-
GS	patch	24	4	115	Finger Snaps	-
GS	patch	24	4	116	KendangWadon	-
GS	patch	24	4	117	Jngl SD Roll	-
GS	patch	24	4	119	Rev.Tom 1	-
GS	patch	24	4	120	A.Bs.AtackNz	-
GS	patch	24	4	125	Car Engine 2	-
GS	patch	24	4	126	Voice Aou	-
GS	patch	25	4	0	Piano + Str2	-
GS	patch	25	4	4	Hard Rhodes	-
GS	patch	25	4	16	D-50 Organ	-
GS	patch	25	4	21	Soft Accord	-
GS	patch	25	4	27	Chung Ruan 2	-
GS	patch	25	4	30	Rock Rhythm2	-
GS	patch	25	4	39	MG 5th Bass	-
GS	patch	25	4	46	Yang Qin 2	-
GS	patch	25	4	50	Noiz Strings	-
GS	patch	25	4	55	Stack Hit	-
GS	patch	25	4	56	Warm Tp.	-
GS	patch	25	4	61	Brass + Reed	-
GS	patch	25	4	75	TinWhtsle Nm	-
GS	patch	25	4	80	JP8 PulseLd1	-
GS	patch	25	4	81	MG Saw 2	-
GS	patch	25	4	84	2600 Sub Osc	-
GS	patch	25	4	101	Noise&SawHit	-
GS	patch	25	4	112	Kempur	-
GS	patch	25	4	116	Bebarongan	-
GS	patch	25	4	119	Rev.Tom 2	-
GS	patch	25	4	120	TC Up Nz	-
GS	patch	25	4	125	Car Horn	-
GS	patch	25	4	126	Voice Oou	-
GS	patch	26	4	0	Piano+Choir1	-
GS	patch	26	4	4	MellowRhodes	-
GS	patch	26	4	16	JUNO Organ	-
GS	patch	26	4	30	Dist Rtm GTR	-
GS	patch	26	4	39	RND Bass	-
GS	patch	26	4	46	SynthYangQin	-
GS	patch	26	4	55	Industry Hit	-
GS	patch	26	4	56	Warm Tp.2	-
GS	patch	26	4	61	Fat + Reed	-
GS	patch	26	4	75	TinWhtsle Or	-
GS	patch	26	4	80	JP8 PulseLd2	-
GS	patch	26	4	81	OB Saw 1	-
GS	patch	26	4	84	JP8000Fd Osc	-
GS	patch	26	4	101	Pour Magic	-
GS	patch	26	4	116	Pelegongan	-
GS	patch	26	4	119	Rev.Tom 3	-
GS	patch	26	4	120	TC DownMt.Nz	-
GS	patch	26	4	125	Boeeeen	-
GS	patch	26	4	126	Voice Hie	-
GS	patch	27	4	0	Piano+Choir2	-
GS	patch	27	4	16	Hybrid Organ	-
GS	patch	27	4	39	WowMG Bass	-
GS	patch	27	4	55	Clap Hit	-
GS	patch	27	4	56	Twin Tp.	-
GS	patch	27	4	80	MG Reso. Pls	-
GS	patch	27	4	81	OB Saw 2	-
GS	patch	27	4	101	DancingDrill	-
GS	patch	27	4	116	Dholak 1	-
GS	patch	27	4	119	Rev.Tom 4	-
GS	patch	27	4	120	TC UpMt.Nz	-
GS	patch	27	4	125	R.Crossing	-
GS	patch	28	4	16	VS Organ	-
GS	patch	28	4	39	Bubble Bass	-
GS	patch	28	4	80	JP8 PulseLd3	-
GS	patch	28	4	81	D-50 Saw	-
GS	patch	28	4	101	Dirty Stack	-
GS	patch	28	4	105	Oud+Strings	-
GS	patch	28	4	116	Dholak 2	-
GS	patch	28	4	120	TC Down Nz	-
GS	patch	28	4	125	Compresser	-
GS	patch	29	4	16	Digi Church	-
GS	patch	29	4	39	Attack Pulse	-
GS	patch	29	4	80	260RingLead	-
GS	patch	29	4	81	SH-101 Saw	-
GS	patch	29	4	101	Big Blue	-
GS	patch	29	4	120	DstGT.Up Nz	-
GS	patch	29	4	125	Sword Boom!	-
GS	patch	30	4	16	JX-8P Organ	-
GS	patch	30	4	39	Sync Bass 2	-
GS	patch	30	4	80	303DistLead	-
GS	patch	30	4	81	CS Saw	-
GS	patch	30	4	101	Static Hit	-
GS	patch	30	4	120	DstGT.DwnNz1	-
GS	patch	30	4	125	Sword Cross	-
GS	patch	31	4	16	FM Organ	-
GS	patch	31	4	39	Pulse Mix Bs	-
GS	patch	31	4	80	JP8000DistLd	-
GS	patch	31	4	81	MG Saw Lead	-
GS	patch	31	4	101	Atl.Mod.FX	-
GS	patch	31	4	120	DstGT.DwnNz2	-
GS	patch	31	4	125	Stab! 1	-
GS	patch	32	4	5	EP Phase	-
GS	patch	32	4	6	Synth Harpsi	-
GS	patch	32	4	7	Analog Clav.	-
GS	patch	32	4	16	70's E.Organ	-
GS	patch	32	4	17	Perc. Organ	-
GS	patch	32	4	19	Trem.Flute	-
GS	patch	32	4	24	Nylon Gt.2	-
GS	patch	32	4	25	Steel Gt.2	-
GS	patch	32	4	38	Hit&Saw Bass	-
GS	patch	32	4	39	MG Dist Bass	-
GS	patch	32	4	48	Oct Strings1	-
GS	patch	32	4	52	Chorus Aahs	-
GS	patch	32	4	53	VoiceWah Mal	-
GS	patch	32	4	56	Syn. Trumpet	-
GS	patch	32	4	61	Orch Brass	-
GS	patch	32	4	80	HipHop SinLd	-
GS	patch	32	4	81	OB Saw Lead	-
GS	patch	32	4	101	Acid Copter	-
GS	patch	32	4	105	Pi Pa	-
GS	patch	32	4	111	Suona 1	-
GS	patch	32	4	112	Jngl Crash	-
GS	patch	32	4	115	909 HandClap	-
GS	patch	32	4	116	Jngl BD Roll	-
GS	patch	32	4	120	DstGT.MuteNz	-
GS	patch	32	4	125	Stab! 2	-
GS	patch	33	4	7	JP8 Clav. 1	-
GS	patch	33	4	16	Even Bar	-
GS	patch	33	4	17	Perc.Organ 2	-
GS	patch	33	4	19	Theater Org.	-
GS	patch	33	4	25	Steel + Body	-
GS	patch	33	4	38	Ring Bass	-
GS	patch	33	4	39	Seq Bass 2	-
GS	patch	33	4	48	Oct Strings2	-
GS	patch	33	4	52	Male Aah+Str	-
GS	patch	33	4	53	ChorusWahMal	-
GS	patch	33	4	61	Orch Brass 2	-
GS	patch	33	4	80	HipHop SqrLd	-
GS	patch	33	4	81	P5 Saw Lead	-
GS	patch	33	4	111	Suona 2	-
GS	patch	34	4	17	Perc.Organ 3	-
GS	patch	34	4	38	AtkSineBass	-
GS	patch	34	4	39	3rd Bass	-
GS	patch	34	4	48	ContraBsSect	-
GS	patch	34	4	53	VoiceWoh Mal	-
GS	patch	34	4	80	HipHop PlsLd	-
GS	patch	34	4	81	MG unison	-
GS	patch	34	4	120	Gt.StrokeNz5	-
GS	patch	35	4	7	JP8 Clav. 2	-
GS	patch	35	4	17	Perc.Organ 4	-
GS	patch	35	4	38	OB sine Bass	-
GS	patch	35	4	39	MG Oct Bass	-
GS	patch	35	4	53	ChorusWohMal	-
GS	patch	35	4	61	St.FatPopBrs	-
GS	patch	35	4	80	Flux Pulse	-
GS	patch	35	4	81	Oct Saw Lead	-
GS	patch	35	4	120	StlGt.SldNz1	-
GS	patch	36	4	7	SynRingClav.	-
GS	patch	36	4	38	Auxiliary Bs	-
GS	patch	36	4	39	SlowEnvBass	-
GS	patch	36	4	53	VoiceAah Mal	-
GS	patch	36	4	61	St.Orch Brs	-
GS	patch	36	4	81	Natural Lead	-
GS	patch	36	4	120	StlGt.SldNz2	-
GS	patch	37	4	7	SynDistClav.	-
GS	patch	37	4	39	Mild Bass	-
GS	patch	37	4	53	VoiceOoh Mal	-
GS	patch	37	4	61	St.Orch Brs2	-
GS	patch	37	4	120	StlGt.SldNz3	-
GS	patch	38	4	7	JP8000 Clav.	-
GS	patch	38	4	39	DistEnvBass	-
GS	patch	38	4	61	St.Orch Brs3	-
GS	patch	38	4	120	StlGt.SldNz4	-
GS	patch	39	4	7	Pulse Clav	-
GS	patch	39	4	39	MG LightBass	-
GS	patch	39	4	120	Gt.StrokeNz1	-
GS	patch	40	4	16	Organ Bass	-
GS	patch	40	4	24	Lequint Gt.	-
GS	patch	40	4	38	303SqDistBs	-
GS	patch	40	4	39	DistSynBass	-
GS	patch	40	4	48	60s Strings	-
GS	patch	40	4	53	Humming	-
GS	patch	40	4	81	SequenceSaw1	-
GS	patch	40	4	112	Crash Menu	-
GS	patch	40	4	115	HandClapMenu	-
GS	patch	40	4	116	Kick Menu 1	-
GS	patch	40	4	117	SD Menu 1	-
GS	patch	40	4	119	Rev.SD Menu1	-
GS	patch	40	4	120	Gt.StrokeNz2	-
GS	patch	41	4	38	303SqDistBs2	-
GS	patch	41	4	39	Rise Bass	-
GS	patch	41	4	81	SequenceSaw2	-
GS	patch	41	4	112	RideCym Menu	-
GS	patch	41	4	116	Kick Menu 2	-
GS	patch	41	4	117	SD Menu 2	-
GS	patch	41	4	119	Rev.SD Menu2	-
GS	patch	41	4	120	Gt.StrokeNz3	-
GS	patch	42	4	38	303SqDistBs3	-
GS	patch	42	4	39	Cyber Bass	-
GS	patch	42	4	81	Reso Saw	-
GS	patch	42	4	112	RideBellMenu	-
GS	patch	42	4	116	Kick Menu 3	-
GS	patch	42	4	117	SD Menu 3	-
GS	patch	42	4	119	Rev.SD Menu3	-
GS	patch	42	4	120	Gt.StrokeNz4	-
GS	patch	43	4	38	303Sqr.Rev	-
GS	patch	43	4	81	Cheese Saw 1	-
GS	patch	43	4	116	Kick Menu 4	-
GS	patch	43	4	117	SD Menu 4	-
GS	patch	43	4	119	Rev.BD Menu1	-
GS	patch	44	4	38	TeeBee	-
GS	patch	44	4	81	Cheese Saw 2	-
GS	patch	44	4	117	SD Menu 5	-
GS	patch	44	4	119	Rev.BD Menu2	-
GS	patch	45	4	81	Rhythmic Saw	-
GS	patch	45	4	119	Rev.BD Menu3	-
GS	patch	46	4	81	SequencedSaw	-
GS	patch	46	4	119	Rev.ClapMenu	-
GS	patch	47	4	81	Techno Saw	-
GS	patch	48	4	16	5th Organ	-
GS	patch	126	1	0	Piano 2	-
GS	patch	126	1	1	Piano 2	-
GS	patch	126	1	2	Piano 2	-
GS	patch	126	1	3	Honky-tonk	-
GS	patch	126	1	4	Piano 1	-
GS	patch	126	1	5	Piano 2	-
GS	patch	126	1	6	Piano 2	-
GS	patch	126	1	7	E.Piano 1	-
GS	patch	126	1	8	Detuned EP1	-
GS	patch	126	1	9	E.Piano 2	-
GS	patch	126	1	10	Steel Gt.	-
GS	patch	126	1	11	Steel Gt.	-
GS	patch	126	1	12	12-str.Gt	-
GS	patch	126	1	13	Funk Gt.	-
GS	patch	126	1	14	Muted Gt.	-
GS	patch	126	1	15	Slap Bass 1	-
GS	patch	126	1	16	Slap Bass 1	-
GS	patch	126	1	17	Slap Bass 1	-
GS	patch	126	1	18	Slap Bass 1	-
GS	patch	126	1	19	Slap Bass 2	-
GS	patch	126	1	20	Slap Bass 2	-
GS	patch	126	1	21	Slap Bass 2	-
GS	patch	126	1	22	Slap Bass 2	-
GS	patch	126	1	23	Fingered Bs	-
GS	patch	126	1	24	Fingered Bs	-
GS	patch	126	1	25	Picked Bass	-
GS	patch	126	1	26	Picked Bass	-
GS	patch	126	1	27	Fretless Bs	-
GS	patch	126	1	28	Acoustic Bs	-
GS	patch	126	1	29	Choir Aahs	-
GS	patch	126	1	30	Choir Aahs	-
GS	patch	126	1	31	Choir Aahs	-
GS	patch	126	1	32	Choir Aahs	-
GS	patch	126	1	33	SlowStrings	-
GS	patch	126	1	34	Strings	-
GS	patch	126	1	35	SynStrings3	-
GS	patch	126	1	36	SynStrings3	-
GS	patch	126	1	37	Organ 1	-
GS	patch	126	1	38	Organ 1	-
GS	patch	126	1	39	Organ 1	-
GS	patch	126	1	40	Organ 2	-
GS	patch	126	1	41	Organ 1	-
GS	patch	126	1	42	Organ 1	-
GS	patch	126	1	43	Organ 2	-
GS	patch	126	1	44	Organ 2	-
GS	patch	126	1	45	Organ 2	-
GS	patch	126	1	46	Trumpet	-
GS	patch	126	1	47	Trumpet	-
GS	patch	126	1	48	Trombone	-
GS	patch	126	1	49	Trombone	-
GS	patch	126	1	50	Trombone	-
GS	patch	126	1	51	Trombone	-
GS	patch	126	1	52	Trombone	-
GS	patch	126	1	53	Trombone	-
GS	patch	126	1	54	Alto Sax	-
GS	patch	126	1	55	Tenor Sax	-
GS	patch	126	1	56	BaritoneSax	-
GS	patch	126	1	57	Alto Sax	-
GS	patch	126	1	58	Brass 1	-
GS	patch	126	1	59	Brass 1	-
GS	patch	126	1	60	Brass 2	-
GS	patch	126	1	61	Brass 2	-
GS	patch	126	1	62	Brass 1	-
GS	patch	126	1	63	Orchest.Hit	-
GS	patch	127	1	0	Acou Piano1	-
GS	patch	127	1	1	Acou Piano2	-
GS	patch	127	1	2	Acou Piano3	-
GS	patch	127	1	3	Elec Piano1	-
GS	patch	127	1	4	Elec Piano2	-
GS	patch	127	1	5	Elec Piano3	-
GS	patch	127	1	6	Elec Piano4	-
GS	patch	127	1	7	Honkytonk	-
GS	patch	127	1	8	Elec Org 1	-
GS	patch	127	1	9	Elec Org 2	-
GS	patch	127	1	10	Elec Org 3	-
GS	patch	127	1	11	Elec Org 4	-
GS	patch	127	1	12	Pipe Org 1	-
GS	patch	127	1	13	Pipe Org 2	-
GS	patch	127	1	14	Pipe Org 3	-
GS	patch	127	1	15	Accordion	-
GS	patch	127	1	16	Harpsi 1	-
GS	patch	127	1	17	Harpsi 2	-
GS	patch	127	1	18	Harpsi 3	-
GS	patch	127	1	19	Clavi 1	-
GS	patch	127	1	20	Clavi 2	-
GS	patch	127	1	21	Clavi 3	-
GS	patch	127	1	22	Celesta 1	-
GS	patch	127	1	23	Celesta 2	-
GS	patch	127	1	24	Syn Brass 1	-
GS	patch	127	1	25	Syn Brass 2	-
GS	patch	127	1	26	Syn Brass 3	-
GS	patch	127	1	27	Syn Brass 4	-
GS	patch	127	1	28	Syn Bass 1	-
GS	patch	127	1	29	Syn Bass 2	-
GS	patch	127	1	30	Syn Bass 3	-
GS	patch	127	1	31	Syn Bass 4	-
GS	patch	127	1	32	Fantasy	-
GS	patch	127	1	33	Harmo Pan	-
GS	patch	127	1	34	Chorale	-
GS	patch	127	1	35	Glasses	-
GS	patch	127	1	36	Soundtrack	-
GS	patch	127	1	37	Atmosphere	-
GS	patch	127	1	38	Warm Bell	-
GS	patch	127	1	39	Funny Vox	-
GS	patch	127	1	40	Echo Bell	-
GS	patch	127	1	41	Ice Rain	-
GS	patch	127	1	42	Oboe 2001	-
GS	patch	127	1	43	Echo Pan	-
GS	patch	127	1	44	Doctor Solo	-
GS	patch	127	1	45	School Daze	-
GS	patch	127	1	46	Bellsinger	-
GS	patch	127	1	47	Square Wave	-
GS	patch	127	1	48	Str Sect 1	-
GS	patch	127	1	49	Str Sect 2	-
GS	patch	127	1	50	Str Sect 3	-
GS	patch	127	1	51	Pizzicato	-
GS	patch	127	1	52	Violin 1	-
GS	patch	127	1	53	Violin 2	-
GS	patch	127	1	54	Cello 1	-
GS	patch	127	1	55	Cello 2	-
GS	patch	127	1	56	Contrabass	-
GS	patch	127	1	57	Harp 1	-
GS	patch	127	1	58	Harp 2	-
GS	patch	127	1	59	Guitar 1	-
GS	patch	127	1	60	Guitar 2	-
GS	patch	127	1	61	Elec Gtr 1	-
GS	patch	127	1	62	Elec Gtr 2	-
GS	patch	127	1	63	Sitar	-
GS	patch	127	1	64	Acou Bass 1	-
GS	patch	127	1	65	Acou Bass 2	-
GS	patch	127	1	66	Elec Bass 1	-
GS	patch	127	1	67	Elec Bass 2	-
GS	patch	127	1	68	Slap Bass 1	-
GS	patch	127	1	69	Slap Bass 2	-
GS	patch	127	1	70	Fretless 1	-
GS	patch	127	1	71	Fretless 2	-
GS	patch	127	1	72	Flute 1	-
GS	patch	127	1	73	Flute 2	-
GS	patch	127	1	74	Piccolo 1	-
GS	patch	127	1	75	Piccolo 2	-
GS	patch	127	1	76	Recorder	-
GS	patch	127	1	77	Pan Pipes	-
GS	patch	127	1	78	Sax 1	-
GS	patch	127	1	79	Sax 2	-
GS	patch	127	1	80	Sax 3	-
GS	patch	127	1	81	Sax 4	-
GS	patch	127	1	82	Clarinet 1	-
GS	patch	127	1	83	Clarinet 2	-
GS	patch	127	1	84	Oboe	-
GS	patch	127	1	85	Engl Horn	-
GS	patch	127	1	86	Bassoon	-
GS	patch	127	1	87	Harmonica	-
GS	patch	127	1	88	Trumpet 1	-
GS	patch	127	1	89	Trumpet 2	-
GS	patch	127	1	90	Trombone 1	-
GS	patch	127	1	91	Trombone 2	-
GS	patch	127	1	92	Fr Horn 1	-
GS	patch	127	1	93	Fr Horn 2	-
GS	patch	127	1	94	Tuba	-
GS	patch	127	1	95	Brs Sect 1	-
GS	patch	127	1	96	Brs Sect 2	-
GS	patch	127	1	97	Vibe 1	-
GS	patch	127	1	98	Vibe 2	-
GS	patch	127	1	99	Syn Mallet	-
GS	patch	127	1	100	Windbell	-
GS	patch	127	1	101	Glock	-
GS	patch	127	1	102	Tube Bell	-
GS	patch	127	1	103	Xylophone	-
GS	patch	127	1	104	Marimba	-
GS	patch	127	1	105	Koto	-
GS	patch	127	1	106	Sho	-
GS	patch	127	1	107	Shakuhachi	-
GS	patch	127	1	108	Whistle 1	-
GS	patch	127	1	109	Whistle 2	-
GS	patch	127	1	110	Bottleblow	-
GS	patch	127	1	111	Breathpipe	-
GS	patch	127	1	112	Timpani	-
GS	patch	127	1	113	Melodic Tom	-
GS	patch	127	1	114	Deep Snare	-
GS	patch	127	1	115	Elec Perc 1	-
GS	patch	127	1	116	Elec Perc 2	-
GS	patch	127	1	117	Taiko	-
GS	patch	127	1	118	Taiko Rim	-
GS	patch	127	1	119	Cymbal	-
GS	patch	127	1	120	Castanets	-
GS	patch	127	1	121	Triangle	-
GS	patch	127	1	122	Orche Hit	-
GS	patch	127	1	123	Telephone	-
GS	patch	127	1	124	Bird Tweet	-
GS	patch	127	1	125	OneNote Jam	-
GS	patch	127	1	126	Water Bell	-
GS	patch	127	1	127	Jungle Tune	-
GS	kit	0	1	0	STANDARD	-
GS	kit	0	1	8	ROOM	-
GS	kit	0	1	16	POWER	-
GS	kit	0	1	24	ELECTRONIC	-
GS	kit	0	1	25	TR-808	-
GS	kit	0	1	32	JAZZ	-
GS	kit	0	1	40	BRUSH	-
GS	kit	0	1	48	ORCHESTRA	-
GS	kit	0	1	56	SFX	-
GS	kit	0	1	127	CM-64/32L	-
GS	kit	0	2	0	STANDARD 1	-
GS	kit	0	2	1	STANDARD 2	-
GS	kit	0	2	8	ROOM	-
GS	kit	0	2	16	POWER	-
GS	kit	0	2	24	ELECTRONIC	-
GS	kit	0	2	25	TR-808/909	-
GS	kit	0	2	26	DANCE	-
GS	kit	0	2	32	JAZZ	-
GS	kit	0	2	40	BRUSH	-
GS	kit	0	2	48	ORCHESTRA	-
GS	kit	0	2	49	ETHNIC	-
GS	kit	0	2	50	KICK & SNARE	-
GS	kit	0	2	56	SFX	-
GS	kit	0	2	57	RHYTHM FX	-
GS	kit	0	3	0	STANDARD 1	-
GS	kit	0	3	1	STANDARD 2	-
GS	kit	0	3	2	STANDARD 3	-
GS	kit	0	3	8	ROOM	-
GS	kit	0	3	9	HIP HOP	-
GS	kit	0	3	10	JUNGLE	-
GS	kit	0	3	11	TECHNO	-
GS	kit	0	3	16	POWER	-
GS	kit	0	3	24	ELECTRONIC	-
GS	kit	0	3	25	TR-808	-
GS	kit	0	3	26	DANCE	-
GS	kit	0	3	27	CR-78	-
GS	kit	0	3	28	TR-606	-
GS	kit	0	3	29	TR-707	-
GS	kit	0	3	30	TR-909	-
GS	kit	0	3	32	JAZZ	-
GS	kit	0	3	40	BRUSH	-
GS	kit	0	3	48	ORCHESTRA	-
GS	kit	0	3	49	ETHNIC	-
GS	kit	0	3	50	KICK & SNARE	-
GS	kit	0	3	52	ASIA	-
GS	kit	0	3	53	CYMBAL&CLAPS	-
GS	kit	0	3	56	SFX	-
GS	kit	0	3	57	RHYTHM FX	-
GS	kit	0	3	58	RHYTHM FX 2	-
GS	kit	0	4	0	STANDARD 1	-
GS	kit	0	4	1	STANDARD 2	-
GS	kit	0	4	2	STANDARD L/R	-
GS	kit	0	4	8	ROOM	-
GS	kit	0	4	9	HIP HOP	-
GS	kit	0	4	10	JUNGLE	-
GS	kit	0	4	11	TECHNO	-
GS	kit	0	4	12	ROOM L/R	-
GS	kit	0	4	13	HOUSE	-
GS	kit	0	4	16	POWER	-
GS	kit	0	4	24	ELECTRONIC	-
GS	kit	0	4	25	TR-808	-
GS	kit	0	4	26	DANCE	-
GS	kit	0	4	27	CR-78	-
GS	kit	0	4	28	TR-606	-
GS	kit	0	4	29	TR-707	-
GS	kit	0	4	30	TR-909	-
GS	kit	0	4	32	JAZZ	-
GS	kit	0	4	33	JAZZ L/R	-
GS	kit	0	4	40	BRUSH	-
GS	kit	0	4	41	BRUSH 2	-
GS	kit	0	4	42	BRUSH 2 L/R	-
GS	kit	0	4	48	ORCHESTRA	-
GS	kit	0	4	49	ETHNIC	-
GS	kit	0	4	50	KICK & SNARE	-
GS	kit	0	4	51	KICK & SNARE 2	-
GS	kit	0	4	52	ASIA	-
GS	kit	0	4	53	CYMBAL&CLAPS	-
GS	kit	0	4	54	GAMELAN 1	-
GS	kit	0	4	55	GAMELAN 2	-
GS	kit	0	4	56	SFX	-
GS	kit	0	4	57	RHYTHM FX	-
GS	kit	0	4	58	RHYTHM FX 2	-
GS	kit	0	4	59	RHYTHM FX 3	-
GS	kit	0	4	60	SFX 2	-
GS	kit	0	4	61	VOICE	-
GS	kit	0	4	62	CYM&CLAPS 2	-
XG	patch	0	0	0	GrandPno	MU50
XG	patch	0	0	1	BritePno	MU50
XG	patch	0	0	2	El.Grand	MU50
XG	patch	0	0	3	HnkyTonk	MU50
XG	patch	0	0	4	E.Piano1	MU50
XG	patch	0	0	5	E.Piano2	MU50
XG	patch	0	0	6	Harpsi.	MU50
XG	patch	0	0	7	Clavi	MU50
XG	patch	0	0	8	Celesta	MU50
XG	patch	0	0	9	Glocken	MU50
XG	patch	0	0	10	MusicBox	MU50
XG	patch	0	0	11	Vibes	MU50
XG	patch	0	0	12	Marimba	MU50
XG	patch	0	0	13	Xylophon	MU50
XG	patch	0	0	14	TubulBel	MU50
XG	patch	0	0	15	Dulcimer	MU50
XG	patch	0	0	16	DrawOrgn	MU50
XG	patch	0	0	17	PercOrgn	MU50
XG	patch	0	0	18	RockOrgn	MU50
XG	patch	0	0	19	ChrchOrg	MU50
XG	patch	0	0	20	ReedOrgn	MU50
XG	patch	0	0	21	Acordion	MU50
XG	patch	0	0	22	Harmnica	MU50
XG	patch	0	0	23	TangoAcd	MU50
XG	patch	0	0	24	NylonGtr	MU50
XG	patch	0	0	25	SteelGtr	MU50
XG	patch	0	0	26	Jazz Gtr	MU50
XG	patch	0	0	27	CleanGtr	MU50
XG	patch	0	0	28	Mute Gtr	MU50
XG	patch	0	0	29	Ovrdrive	MU50
XG	patch	0	0	30	Dist.Gtr	MU50
XG	patch	0	0	31	GtrHarmo	MU50
XG	patch	0	0	32	Aco.Bass	MU50
XG	patch	0	0	33	FngrBass	MU50
XG	patch	0	0	34	PickBass	MU50
XG	patch	0	0	35	Fretless	MU50
XG	patch	0	0	36	SlapBas1	MU50
XG	patch	0	0	37	SlapBas2	MU50
XG	patch	0	0	38	SynBass1	MU50
XG	patch	0	0	39	SynBass2	MU50
XG	patch	0	0	40	Violin	MU50
XG	patch	0	0	41	Viola	MU50
XG	patch	0	0	42	Cello	MU50
XG	patch	0	0	43	Contrabs	MU50
XG	patch	0	0	44	Trem.Str	MU50
XG	patch	0	0	45	Pizz.Str	MU50
XG	patch	0	0	46	Harp	MU50
XG	patch	0	0	47	Timpani	MU50
XG	patch	0	0	48	Strings1	MU50
XG	patch	0	0	49	Strings2	MU50
XG	patch	0	0	50	Syn Str1	MU50
XG	patch	0	0	51	Syn Str2	MU50
XG	patch	0	0	52	ChoirAah	MU50
XG	patch	0	0	53	VoiceOoh	MU50
XG	patch	0	0	54	SynVoice	MU50
XG	patch	0	0	55	Orch.Hit	MU50
XG	patch	0	0	56	Trumpet	MU50
XG	patch	0	0	57	Trombone	MU50
XG	patch	0	0	58	Tuba	MU50
XG	patch	0	0	59	Mute Trp	MU50
XG	patch	0	0	60	Fr. Horn	MU50
XG	patch	0	0	61	BrssSect	MU50
XG	patch	0	0	62	SynBrss1	MU50
XG	patch	0	0	63	SynBrss2	MU50
XG	patch	0	0	64	SprnoSax	MU50
XG	patch	0	0	65	Alto Sax	MU50
XG	patch	0	0	66	TenorSax	MU50
XG	patch	0	0	67	Bari.Sax	MU50
XG	patch	0	0	68	Oboe	MU50
XG	patch	0	0	69	Eng.Horn	MU50
XG	patch	0	0	70	Bassoon	MU50
XG	patch	0	0	71	Clarinet	MU50
XG	patch	0	0	72	Piccolo	MU50
XG	patch	0	0	73	Flute	MU50
XG	patch	0	0	74	Recorder	MU50
XG	patch	0	0	75	PanFlute	MU50
XG	patch	0	0	76	Bottle	MU50
XG	patch	0	0	77	Shakhchi	MU50
XG	patch	0	0	78	Whistle	MU50
XG	patch	0	0	79	Ocarina	MU50
XG	patch	0	0	80	SquareLd	MU50
XG	patch	0	0	81	Saw Ld	MU50
XG	patch	0	0	82	CaliopLd	MU50
XG	patch	0	0	83	Chiff Ld	MU50
XG	patch	0	0	84	CharanLd	MU50
XG	patch	0	0	85	Voice Ld	MU50
XG	patch	0	0	86	Fifth Ld	MU50
XG	patch	0	0	87	Bass&Ld	MU50
XG	patch	0	0	88	NewAgePd	MU50
XG	patch	0	0	89	Warm Pad	MU50
XG	patch	0	0	90	PolySyPd	MU50
XG	patch	0	0	91	ChoirPad	MU50
XG	patch	0	0	92	BowedPad	MU50
XG	patch	0	0	93	MetalPad	MU50
XG	patch	0	0	94	Halo Pad	MU50
XG	patch	0	0	95	SweepPad	MU50
XG	patch	0	0	96	Rain	MU50
XG	patch	0	0	97	SoundTrk	MU50
XG	patch	0	0	98	Crystal	MU50
XG	patch	0	0	99	Atmosphr	MU50
XG	patch	0	0	100	Bright	MU50
XG	patch	0	0	101	Goblins	MU50
XG	patch	0	0	102	Echoes	MU50
XG	patch	0	0	103	Sci-Fi	MU50
XG	patch	0	0	104	Sitar	MU50
XG	patch	0	0	105	Banjo	MU50
XG	patch	0	0	106	Shamisen	MU50
XG	patch	0	0	107	Koto	MU50
XG	patch	0	0	108	Kalimba	MU50
XG	patch	0	0	109	Bagpipe	MU50
XG	patch	0	0	110	Fiddle	MU50
XG	patch	0	0	111	Shanai	MU50
XG	patch	0	0	112	TnklBell	MU50
XG	patch	0	0	113	Agogo	MU50
XG	patch	0	0	114	SteelDrm	MU50
XG	patch	0	0	115	Woodblok	MU50
XG	patch	0	0	116	TaikoDrm	MU50
XG	patch	0	0	117	MelodTom	MU50
XG	patch	0	0	118	Syn Drum	MU50
XG	patch	0	0	119	RevCymbl	MU50
XG	patch	0	0	120	FretNoiz	MU50
XG	patch	0	0	121	BrthNoiz	MU50
XG	patch	0	0	122	Seashore	MU50
XG	patch	0	0	123	Tweet	MU50
XG	patch	0	0	124	Telphone	MU50
XG	patch	0	0	125	Helicptr	MU50
XG	patch	0	0	126	Applause	MU50
XG	patch	0	0	127	Gunshot	MU50
XG	patch	0	1	0	GrndPnoK	MU50
XG	patch	0	1	1	BritPnoK	MU50
XG	patch	0	1	2	ElGrPnoK	MU50
XG	patch	0	1	3	HnkyTnkK	MU50
XG	patch	0	1	4	El.Pno1K	MU50
XG	patch	0	1	5	El.Pno2K	MU50
XG	patch	0	1	6	Harpsi.K	MU50
XG	patch	0	1	7	Clavi K	MU50
XG	patch	0	1	11	Vibes K	MU50
XG	patch	0	1	12	MarimbaK	MU50
XG	patch	0	3	1	StBrtPno	MU100
XG	patch	0	3	16	StDrawOr	MU100
XG	patch	0	3	48	S.Strngs	MU50
XG	patch	0	3	49	S.SlwStr	MU50
XG	patch	0	3	52	S.Choir	MU50
XG	patch	0	3	61	StBrsSec	MU90
XG	patch	0	6	34	PickBa 2	MU128
XG	patch	0	6	39	MelloSBa	MU50
XG	patch	0	6	60	FrHrSolo	MU50
XG	patch	0	6	80	SquarLd2	MU50
XG	patch	0	6	81	Saw Ld 2	MU50
XG	patch	0	8	40	Slow Vln	MU50
XG	patch	0	8	44	SlwTrStr	MU50
XG	patch	0	8	48	Slow Str	MU50
XG	patch	0	8	49	LegatoSt	MU50
XG	patch	0	8	50	Memory	MU100
XG	patch	0	8	64	VgSprnSx	MU100
XG	patch	0	8	80	LMSquare	MU50
XG	patch	0	8	81	ThickSaw	MU50
XG	patch	0	8	86	FifthLdS	MU100
XG	patch	0	8	102	Echoes 2	MU50
XG	patch	0	12	5	ChoEPDcy	MU100
XG	patch	0	12	30	DstRthmG	MU80
XG	patch	0	12	39	Seq Bass	MU50
XG	patch	0	12	55	LoFi Hit	MU90
XG	patch	0	12	62	Quack Br	MU50
XG	patch	0	12	98	SynDrCmp	MU50
XG	patch	0	14	48	SfzStrgs	MU100
XG	patch	0	14	61	SfrzndBr	MU80
XG	patch	0	14	98	Popcorn	MU50
XG	patch	0	14	102	Echo Pan	MU50
XG	patch	0	16	24	NylonGt2	MU50
XG	patch	0	16	25	SteelGt2	MU50
XG	patch	0	16	37	BrtSlpSp	MU100
XG	patch	0	16	52	Ch.Aahs2	MU50
XG	patch	0	16	56	Trumpet2	MU50
XG	patch	0	16	58	Tuba 2	MU50
XG	patch	0	16	87	Big&Low	MU50
XG	patch	0	16	89	ThickPad	MU50
XG	patch	0	17	56	BriteTrp	MU50
XG	patch	0	17	89	Soft Pad	MU50
XG	patch	0	18	0	MelloGrP	MU50
XG	patch	0	18	4	MelloEP1	MU50
XG	patch	0	18	26	MelloGtr	MU50
XG	patch	0	18	33	FingrDrk	MU50
XG	patch	0	18	38	SynBa1Dk	MU50
XG	patch	0	18	39	ClkSynBa	MU50
XG	patch	0	18	50	Zephyr	MU100
XG	patch	0	18	57	Trmbone2	MU50
XG	patch	0	18	61	MildBrss	MU90
XG	patch	0	18	63	Soft Brs	MU50
XG	patch	0	18	65	ASax Lgt	MU100
XG	patch	0	18	80	Hollow	MU50
XG	patch	0	18	81	Dyna Saw	MU50
XG	patch	0	18	89	Sine Pad	MU50
XG	patch	0	18	98	TinyBell	MU50
XG	patch	0	18	99	WarmAtms	MU50
XG	patch	0	19	39	SynBa2Dk	MU50
XG	patch	0	19	80	Shroud	MU50
XG	patch	0	19	81	Digi Saw	MU50
XG	patch	0	19	99	HollwRls	MU50
XG	patch	0	20	1	ResoBrtP	MU100
XG	patch	0	20	38	FastResB	MU50
XG	patch	0	20	62	RezSynBr	MU50
XG	patch	0	20	81	Big Lead	MU50
XG	patch	0	20	95	Shwimmer	MU50
XG	patch	0	21	36	CsmicSlp	MU100
XG	patch	0	21	38	TL66	MU100
XG	patch	0	21	51	TradeWnd	MU100
XG	patch	0	22	37	Wah Slap	MU100
XG	patch	0	22	39	Zealot	MU100
XG	patch	0	24	17	70sPcOr1	MU50
XG	patch	0	24	30	DistGtr2	MU80
XG	patch	0	24	38	AcidBass	MU50
XG	patch	0	24	48	Arco Str	MU50
XG	patch	0	24	62	PolyBrss	MU50
XG	patch	0	24	81	HeavySyn	MU50
XG	patch	0	24	85	SynthAah	MU50
XG	patch	0	25	6	Harpsi.2	MU50
XG	patch	0	25	24	NylonGt3	MU50
XG	patch	0	25	81	WaspySyn	MU50
XG	patch	0	26	81	Mondo	MU90
XG	patch	0	27	7	ClaviWah	MU50
XG	patch	0	27	33	FlangeBa	MU50
XG	patch	0	27	36	ResoSlap	MU50
XG	patch	0	27	38	ResoBass	MU90
XG	patch	0	27	50	Reso Str	MU50
XG	patch	0	27	62	SynBrss3	MU50
XG	patch	0	27	81	RezzySaw	MU90
XG	patch	0	27	95	Converge	MU50
XG	patch	0	27	97	Prologue	MU50
XG	patch	0	28	34	MutePkBa	MU50
XG	patch	0	28	38	MtdPulsB	MU100
XG	patch	0	28	105	MuteBnjo	MU50
XG	patch	0	29	38	SlwAttck	MU100
XG	patch	0	29	62	AnalgSfz	MU100
XG	patch	0	32	1	DtndBrtP	MU100
XG	patch	0	32	2	Det.CP80	MU50
XG	patch	0	32	4	Chor.EP1	MU50
XG	patch	0	32	5	Chor.EP2	MU50
XG	patch	0	32	6	HarpsiDt	MU128
XG	patch	0	32	16	DetDrwOr	MU50
XG	patch	0	32	17	DetPrcOr	MU50
XG	patch	0	32	19	ChurOrg3	MU50
XG	patch	0	32	20	ReedOrDt	MU100
XG	patch	0	32	21	AccordIt	MU50
XG	patch	0	32	22	Harmo. 2	MU50
XG	patch	0	32	24	NylnGtDt	MU100
XG	patch	0	32	25	StlGtrDt	MU100
XG	patch	0	32	26	Jazz Amp	MU50
XG	patch	0	32	27	ChorusGt	MU50
XG	patch	0	32	29	OdrvGtDt	MU100
XG	patch	0	32	33	FngrBaDt	MU100
XG	patch	0	32	35	Fretles2	MU50
XG	patch	0	32	36	PunchThm	MU50
XG	patch	0	32	39	SmthSynB	MU50
XG	patch	0	32	52	MelChoir	MU50
XG	patch	0	32	56	Warm Trp	MU50
XG	patch	0	32	60	FrHorn 2	MU50
XG	patch	0	32	62	JumpBrss	MU50
XG	patch	0	32	81	DoublSaw	MU90
XG	patch	0	32	104	DetSitar	MU50
XG	patch	0	33	5	DX Hard	MU50
XG	patch	0	33	16	60sDrOr1	MU50
XG	patch	0	33	17	Lite Org	MU50
XG	patch	0	33	27	ChoGtrLt	MU100
XG	patch	0	33	35	Fretles3	MU50
XG	patch	0	34	5	DXLegend	MU50
XG	patch	0	34	16	60sDrOr2	MU50
XG	patch	0	34	35	Fretles4	MU50
XG	patch	0	35	2	Synth CP	MU100
XG	patch	0	35	6	Harpsi.3	MU50
XG	patch	0	35	15	Dulcimr2	MU50
XG	patch	0	35	16	70sDrOr1	MU50
XG	patch	0	35	19	ChurOrg2	MU50
XG	patch	0	35	25	12StrGtr	MU50
XG	patch	0	35	30	DistGtr3	MU80
XG	patch	0	35	38	Clv Bass	MU50
XG	patch	0	35	45	Pizz Oct	MU100
XG	patch	0	35	48	60sStrng	MU50
XG	patch	0	35	50	Syn Str3	MU80
XG	patch	0	35	55	OrchHit2	MU50
XG	patch	0	35	61	Tp&TbSec	MU50
XG	patch	0	35	80	2 Osc	MU90
XG	patch	0	35	81	Toy Lead	MU90
XG	patch	0	35	86	Big Five	MU50
XG	patch	0	35	98	RndGlock	MU50
XG	patch	0	35	104	Sitar 2	MU50
XG	patch	0	36	16	DrawOrg2	MU50
XG	patch	0	36	30	PowerGt2	MU80
XG	patch	0	36	61	Tp&TbSc2	MU90
XG	patch	0	36	81	Dim Saw	MU90
XG	patch	0	37	16	60sDrOr3	MU50
XG	patch	0	37	17	PercOrg2	MU50
XG	patch	0	37	30	PowerGt1	MU80
XG	patch	0	37	60	HornOrch	MU50
XG	patch	0	38	16	Even Bar	MU50
XG	patch	0	38	30	Dst.5ths	MU80
XG	patch	0	39	50	Monarchy	MU100
XG	patch	0	39	51	WormHole	MU100
XG	patch	0	39	52	Gasp	MU100
XG	patch	0	39	61	BrssFall	MU80
XG	patch	0	40	0	PianoStr	MU50
XG	patch	0	40	1	SyPadPno	MU100
XG	patch	0	40	2	LayerCP1	MU50
XG	patch	0	40	4	HardEl.P	MU50
XG	patch	0	40	5	DX Phase	MU50
XG	patch	0	40	6	ElHarpsi	MU100
XG	patch	0	40	7	CsmcClav	MU100
XG	patch	0	40	16	16+2"2/3	MU50
XG	patch	0	40	19	NotreDam	MU50
XG	patch	0	40	20	Puff Org	MU50
XG	patch	0	40	24	Wayside	MU100
XG	patch	0	40	25	Nyln&Stl	MU50
XG	patch	0	40	26	OrganGtr	MU100
XG	patch	0	40	28	FunkGtr1	MU50
XG	patch	0	40	29	Parallel	MU100
XG	patch	0	40	30	FeedbkGt	MU50
XG	patch	0	40	32	JazzRthm	MU50
XG	patch	0	40	33	Ba&DstEG	MU50
XG	patch	0	40	34	PkB&MtGt	MU100
XG	patch	0	40	38	TechnoBa	MU50
XG	patch	0	40	39	ModulrBa	MU50
XG	patch	0	40	40	Unison	MU100
XG	patch	0	40	41	VlaDoubl	MU100
XG	patch	0	40	44	Susp.Str	MU50
XG	patch	0	40	45	Sleep	MU100
XG	patch	0	40	46	YangChin	MU50
XG	patch	0	40	48	Orchestr	MU50
XG	patch	0	40	49	Warm Str	MU50
XG	patch	0	40	50	GrandPad	MU90
XG	patch	0	40	52	ChoirStr	MU50
XG	patch	0	40	54	SyVoice2	MU50
XG	patch	0	40	55	Throne	MU100
XG	patch	0	40	59	Backyard	MU100
XG	patch	0	40	61	BrssSec2	MU50
XG	patch	0	40	62	SyBrsSub	MU90
XG	patch	0	40	63	SynBrss4	MU50
XG	patch	0	40	65	Sax Sect	MU50
XG	patch	0	40	66	BrthTnSx	MU50
XG	patch	0	40	71	Syn&Clr	MU100
XG	patch	0	40	73	Brthy Fl	MU100
XG	patch	0	40	81	PulseSaw	MU50
XG	patch	0	40	82	Novice	MU100
XG	patch	0	40	83	SaltLead	MU100
XG	patch	0	40	89	Vishnu	MU100
XG	patch	0	40	94	Tiu	MU100
XG	patch	0	40	98	GlockChi	MU50
XG	patch	0	40	99	Nylon EP	MU50
XG	patch	0	40	104	Bhuj	MU100
XG	patch	0	41	0	Dream	MU50
XG	patch	0	41	2	LayerCP2	MU50
XG	patch	0	41	5	DX+Analg	MU50
XG	patch	0	41	25	Stl&Body	MU50
XG	patch	0	41	26	OctPlate	MU100
XG	patch	0	41	28	MuteStlG	MU50
XG	patch	0	41	30	FeedbkG2	MU50
XG	patch	0	41	32	PckAcoBa	MU100
XG	patch	0	41	38	Kik'n'Ba	MU100
XG	patch	0	41	39	DX Bass	MU50
XG	patch	0	41	48	Orchstr2	MU50
XG	patch	0	41	49	Kingdom	MU50
XG	patch	0	41	50	SweepStr	MU100
XG	patch	0	41	52	Dead Sea	MU100
XG	patch	0	41	54	Choral	MU50
XG	patch	0	41	61	Hi Brass	MU50
XG	patch	0	41	63	ChoirBrs	MU50
XG	patch	0	41	66	SoftTenr	MU50
XG	patch	0	41	81	Dr.Lead	MU50
XG	patch	0	41	98	ClearBel	MU50
XG	patch	0	42	5	DXKotoEP	MU50
XG	patch	0	42	30	TwinDist	MU100
XG	patch	0	42	38	NEP	MU100
XG	patch	0	42	39	DXBa Brt	MU100
XG	patch	0	42	48	TremOrch	MU50
XG	patch	0	42	50	SwpStOct	MU100
XG	patch	0	42	61	MelloBrs	MU50
XG	patch	0	42	63	AnHrnRch	MU100
XG	patch	0	42	98	ChorBell	MU50
XG	patch	0	43	24	VelGtHrm	MU50
XG	patch	0	43	28	FunkGtr2	MU50
XG	patch	0	43	29	Gt.Pinch	MU50
XG	patch	0	43	30	RckRthm2	MU80
XG	patch	0	43	32	Blink Ba	MU100
XG	patch	0	43	33	FngrSlap	MU50
XG	patch	0	43	37	VeloSlap	MU50
XG	patch	0	43	47	Roll&Hit	MU100
XG	patch	0	43	65	HyprAlto	MU50
XG	patch	0	45	4	VX El.P1	MU50
XG	patch	0	45	5	VX El.P2	MU50
XG	patch	0	45	11	HardVibe	MU50
XG	patch	0	45	28	Jazz Man	MU50
XG	patch	0	45	30	RckRthm1	MU80
XG	patch	0	45	32	VXUprght	MU50
XG	patch	0	45	33	FngBass2	MU50
XG	patch	0	45	48	Velo.Str	MU50
XG	patch	0	45	62	AnVelBr1	MU50
XG	patch	0	45	63	AnVelBr2	MU50
XG	patch	0	45	81	VeloLead	MU50
XG	patch	0	45	96	ClaviPad	MU50
XG	patch	0	48	5	ChoEP K	MU100
XG	patch	0	52	5	DXMallet	MU100
XG	patch	0	52	48	Lento	MU100
XG	patch	0	52	61	Bund	MU100
XG	patch	0	53	61	FakeHorn	MU100
XG	patch	0	54	61	FkHrnOct	MU100
XG	patch	0	64	0	ConGrnd	MU100
XG	patch	0	64	1	BrConGrd	MU100
XG	patch	0	64	4	60sEl.P1	MU50
XG	patch	0	64	5	Shrakawa	MU100
XG	patch	0	64	6	SynHrpsi	MU100
XG	patch	0	64	7	PulseClv	MU50
XG	patch	0	64	8	FMCelsta	MU100
XG	patch	0	64	10	Orgel	MU50
XG	patch	0	64	12	SineMrmb	MU50
XG	patch	0	64	16	Organ Ba	MU50
XG	patch	0	64	17	JazOrgan	MU90
XG	patch	0	64	18	RotaryOr	MU50
XG	patch	0	64	19	OrgFlute	MU50
XG	patch	0	64	20	SyReedDk	MU100
XG	patch	0	64	23	TngoAcd2	MU50
XG	patch	0	64	24	EsGuitar	MU100
XG	patch	0	64	25	Nashvlle	MU100
XG	patch	0	64	26	SuperJzM	MU100
XG	patch	0	64	27	CleanGt2	MU80
XG	patch	0	64	28	Wrench	MU100
XG	patch	0	64	29	ManhttnM	MU100
XG	patch	0	64	30	Bite	MU100
XG	patch	0	64	31	AcoHarmo	MU80
XG	patch	0	64	32	Boston	MU100
XG	patch	0	64	33	Jazzy Ba	MU80
XG	patch	0	64	34	HardPick	MU100
XG	patch	0	64	35	PwrFrtls	MU100
XG	patch	0	64	36	Slapper	MU90
XG	patch	0	64	38	Orbiter	MU50
XG	patch	0	64	39	X WireBa	MU50
XG	patch	0	64	40	Cadenza	MU100
XG	patch	0	64	41	Sonata	MU100
XG	patch	0	64	42	CelloSec	MU128
XG	patch	0	64	43	CB Sec	MU128
XG	patch	0	64	44	Fear	MU100
XG	patch	0	64	45	Collegno	MU128
XG	patch	0	64	46	El.Harp	MU128
XG	patch	0	64	48	SprStrng	MU100
XG	patch	0	64	49	70s Str	MU50
XG	patch	0	64	50	Syn Str4	MU50
XG	patch	0	64	51	Hope	MU100
XG	patch	0	64	52	StrngAah	MU80
XG	patch	0	64	53	VoiceDoo	MU80
XG	patch	0	64	54	AnaVoice	MU50
XG	patch	0	64	55	Impact	MU50
XG	patch	0	64	56	Dark Trp	MU90
XG	patch	0	64	57	BrghtTrb	MU90
XG	patch	0	64	58	Hrd Tuba	MU1000
XG	patch	0	64	59	MuteTrp2	MU80
XG	patch	0	64	60	Syn Horn	MU100
XG	patch	0	64	61	SprBrass	MU100
XG	patch	0	64	62	AnaBrss1	MU50
XG	patch	0	64	63	AnaBrss2	MU50
XG	patch	0	64	64	Mdtation	MU100
XG	patch	0	64	65	ASaxPwrd	MU100
XG	patch	0	64	66	TnrSax 2	MU50
XG	patch	0	64	68	Heinz	MU100
XG	patch	0	64	73	Boehm	MU100
XG	patch	0	64	74	Piplith	MU100
XG	patch	0	64	75	PanFlut2	MU80
XG	patch	0	64	76	BottlLgt	MU100
XG	patch	0	64	78	Reverie	MU100
XG	patch	0	64	79	Opalina	MU100
XG	patch	0	64	80	Mellow	MU50
XG	patch	0	64	81	Digger	MU90
XG	patch	0	64	82	Vent Syn	MU80
XG	patch	0	64	83	Rubby	MU50
XG	patch	0	64	84	DistLead	MU50
XG	patch	0	64	85	Vox Lead	MU50
XG	patch	0	64	87	Fat&Prky	MU50
XG	patch	0	64	88	Fantasy	MU50
XG	patch	0	64	89	Horn Pad	MU50
XG	patch	0	64	90	PolyPd80	MU50
XG	patch	0	64	91	Heaven	MU50
XG	patch	0	64	92	Glacier	MU50
XG	patch	0	64	93	Tine Pad	MU50
XG	patch	0	64	94	Aries	MU100
XG	patch	0	64	95	PolarPad	MU50
XG	patch	0	64	96	HrmoRain	MU50
XG	patch	0	64	97	Ancestrl	MU50
XG	patch	0	64	98	SynMalet	MU50
XG	patch	0	64	99	NylnHarp	MU50
XG	patch	0	64	100	FantaBel	MU50
XG	patch	0	64	101	GobSynth	MU50
XG	patch	0	64	102	EchoBell	MU50
XG	patch	0	64	103	Starz	MU50
XG	patch	0	64	104	Raga Syn	MU100
XG	patch	0	64	105	El Banjo	MU100
XG	patch	0	64	107	FM Koto	MU100
XG	patch	0	64	108	BigKalim	MU80
XG	patch	0	64	109	Thistle	MU100
XG	patch	0	64	111	Shanai 2	MU50
XG	patch	0	64	112	TcklBell	MU100
XG	patch	0	64	117	Mel Tom2	MU50
XG	patch	0	64	118	Ana Tom	MU50
XG	patch	0	64	119	Rev Cym2	MU80
XG	patch	0	65	0	ConGrndK	MU100
XG	patch	0	65	1	BrConGrK	MU100
XG	patch	0	65	4	Old EP	MU100
XG	patch	0	65	5	OldEP Tn	MU100
XG	patch	0	65	7	PierceCl	MU50
XG	patch	0	65	10	SmalOrgl	MU100
XG	patch	0	65	16	70sDrOr2	MU50
XG	patch	0	65	17	WarmJzOr	MU90
XG	patch	0	65	18	SloRotar	MU50
XG	patch	0	65	19	TrmOrgFl	MU50
XG	patch	0	65	23	TightAcd	MU100
XG	patch	0	65	24	EsGtrHrd	MU100
XG	patch	0	65	25	NashvllR	MU100
XG	patch	0	65	26	SuperJzB	MU100
XG	patch	0	65	27	MidT.Gtr	MU90
XG	patch	0	65	28	WrenchHv	MU100
XG	patch	0	65	29	ManhttnB	MU100
XG	patch	0	65	30	Bite Res	MU100
XG	patch	0	65	31	GtFeedbk	MU50
XG	patch	0	65	32	BostnBrt	MU100
XG	patch	0	65	33	Mod.Bass	MU50
XG	patch	0	65	34	HrdPikRs	MU100
XG	patch	0	65	35	PwrFrtlR	MU100
XG	patch	0	65	36	Thum&Slp	MU90
XG	patch	0	65	38	Sqr.Bass	MU50
XG	patch	0	65	39	AtkPulse	MU90
XG	patch	0	65	40	CadenzDk	MU100
XG	patch	0	65	41	Vla Sec	MU128
XG	patch	0	65	42	Hrd Vcs	MU128
XG	patch	0	65	43	Hrd CBs	MU128
XG	patch	0	65	44	Fear Dtd	MU100
XG	patch	0	65	48	SprStrSt	MU100
XG	patch	0	65	49	Strings3	MU50
XG	patch	0	65	50	Syn Str5	MU50
XG	patch	0	65	51	Virgo	MU100
XG	patch	0	65	52	Male Aah	MU80
XG	patch	0	65	53	Hmn	MU100
XG	patch	0	65	54	Aspirate	MU100
XG	patch	0	65	55	BrssStab	MU80
XG	patch	0	65	56	DrkTpSft	MU90
XG	patch	0	65	57	MellowTb	MU90
XG	patch	0	65	58	Slw Tuba	MU1000
XG	patch	0	65	59	Bkstairs	MU100
XG	patch	0	65	60	HornOrc2	MU128
XG	patch	0	65	61	SprBrCut	MU100
XG	patch	0	65	62	SynthThn	MU100
XG	patch	0	65	63	Soft Cut	MU100
XG	patch	0	65	64	MdtatnRs	MU100
XG	patch	0	65	65	FakeAlto	MU100
XG	patch	0	65	66	SprTenor	MU100
XG	patch	0	65	68	HeinzUni	MU100
XG	patch	0	65	73	Boehm Br	MU100
XG	patch	0	65	74	Home	MU100
XG	patch	0	65	75	Meadow	MU100
XG	patch	0	65	80	SoloSine	MU50
XG	patch	0	65	81	Dunce	MU100
XG	patch	0	65	82	PureLead	MU50
XG	patch	0	65	83	HardSync	MU90
XG	patch	0	65	84	WireLead	MU50
XG	patch	0	65	85	Br.Layer	MU90
XG	patch	0	65	87	Soft Wrl	MU50
XG	patch	0	65	88	Libra	MU100
XG	patch	0	65	89	RotarStr	MU50
XG	patch	0	65	90	ClickPad	MU50
XG	patch	0	65	91	Lite Pad	MU80
XG	patch	0	65	92	GlassPad	MU50
XG	patch	0	65	93	Pan Pad	MU50
XG	patch	0	65	94	ChorusPd	MU128
XG	patch	0	65	95	Sweepy	MU80
XG	patch	0	65	96	AfrcnWnd	MU50
XG	patch	0	65	97	Rave	MU80
XG	patch	0	65	98	SftCryst	MU50
XG	patch	0	65	99	Harp Vox	MU50
XG	patch	0	65	100	ShinStar	MU128
XG	patch	0	65	101	Creeper	MU50
XG	patch	0	65	102	Big Pan	MU50
XG	patch	0	65	103	Odin	MU80
XG	patch	0	65	117	Real Tom	MU50
XG	patch	0	65	118	ElecPerc	MU50
XG	patch	0	65	119	Rev Cym3	MU128
XG	patch	0	66	0	DblConGr	MU100
XG	patch	0	66	1	MIDIGrd3	MU100
XG	patch	0	66	4	Tribecca	MU100
XG	patch	0	66	5	Flips	MU100
XG	patch	0	66	7	ClrClavi	MU100
XG	patch	0	66	16	CheezOrg	MU50
XG	patch	0	66	17	ClikOrgn	MU90
XG	patch	0	66	18	FstRotar	MU50
XG	patch	0	66	23	TghtAcdD	MU100
XG	patch	0	66	24	EsGtMllo	MU100
XG	patch	0	66	25	Nashvl12	MU100
XG	patch	0	66	26	SuperJzD	MU100
XG	patch	0	66	27	MidTGtSt	MU90
XG	patch	0	66	28	WrnchDbl	MU100
XG	patch	0	66	29	ManhttnD	MU100
XG	patch	0	66	30	Bite Dtd	MU100
XG	patch	0	66	31	GtrHrmo2	MU50
XG	patch	0	66	32	Coolth	MU100
XG	patch	0	66	33	Chase	MU100
XG	patch	0	66	34	PkBass +	MU100
XG	patch	0	66	35	TalkinBa	MU100
XG	patch	0	66	36	GltzySlp	MU100
XG	patch	0	66	38	RubberBa	MU50
XG	patch	0	66	39	CS Light	MU90
XG	patch	0	66	40	Vln Sec	MU128
XG	patch	0	66	41	Hrd Vlas	MU128
XG	patch	0	66	42	Slw Vcs	MU128
XG	patch	0	66	43	Slw CBs	MU128
XG	patch	0	66	44	Apoclyps	MU100
XG	patch	0	66	48	Triste	MU100
XG	patch	0	66	50	Solitude	MU100
XG	patch	0	66	51	Platinum	MU100
XG	patch	0	66	52	Scroll	MU100
XG	patch	0	66	53	WrlChoir	MU100
XG	patch	0	66	54	AsprateD	MU100
XG	patch	0	66	55	DoublHit	MU80
XG	patch	0	66	56	Soft Trp	MU100
XG	patch	0	66	57	JJJ	MU100
XG	patch	0	66	58	Euphon	MU1000
XG	patch	0	66	60	Brt Horn	MU1000
XG	patch	0	66	61	SprBrBlw	MU100
XG	patch	0	66	62	SyncBrss	MU100
XG	patch	0	66	63	AnaHornS	MU100
XG	patch	0	66	65	FakeAlt+	MU100
XG	patch	0	66	66	SprTnr +	MU100
XG	patch	0	66	68	Oboe Exp	MU128
XG	patch	0	66	73	Pastoral	MU100
XG	patch	0	66	80	SineLead	MU50
XG	patch	0	66	81	BrassSaw	MU100
XG	patch	0	66	82	ElPrimtv	MU100
XG	patch	0	66	84	SynPluck	MU90
XG	patch	0	66	85	Cypher 1	MU100
XG	patch	0	66	87	Cant	MU100
XG	patch	0	66	88	Bell Pad	MU128
XG	patch	0	66	89	LightPad	MU1000
XG	patch	0	66	90	Ana. Pad	MU50
XG	patch	0	66	91	Itopia	MU50
XG	patch	0	66	92	SqrTwang	MU100
XG	patch	0	66	93	Queever	MU100
XG	patch	0	66	95	Celstial	MU50
XG	patch	0	66	96	Carib	MU50
XG	patch	0	66	97	Fairy	MU90
XG	patch	0	66	98	LoudGlok	MU50
XG	patch	0	66	99	AtmosPad	MU50
XG	patch	0	66	100	BritStab	MU128
XG	patch	0	66	101	Ring Pad	MU50
XG	patch	0	66	102	SynPiano	MU50
XG	patch	0	66	117	Rock Tom	MU50
XG	patch	0	66	118	Syn Perc	MU128
XG	patch	0	67	0	MIDIGrd1	MU100
XG	patch	0	67	1	MIDIGrd4	MU100
XG	patch	0	67	4	Diploid1	MU100
XG	patch	0	67	5	FlipsDtd	MU100
XG	patch	0	67	7	SwpClavi	MU100
XG	patch	0	67	16	DrawOrg3	MU50
XG	patch	0	67	17	Grace	MU100
XG	patch	0	67	18	GlaclRtr	MU100
XG	patch	0	67	24	EsGtrDcy	MU100
XG	patch	0	67	25	OldSmple	MU1000
XG	patch	0	67	26	SuperJzR	MU100
XG	patch	0	67	27	NasalGtr	MU90
XG	patch	0	67	28	Tin	MU100
XG	patch	0	67	29	ManhttnP	MU100
XG	patch	0	67	30	Bite +	MU100
XG	patch	0	67	31	Shimla	MU100
XG	patch	0	67	32	Coolth B	MU100
XG	patch	0	67	33	ChaseRes	MU100
XG	patch	0	67	34	PickBa 4	MU128
XG	patch	0	67	35	NoizFrtl	MU100
XG	patch	0	67	36	FM Slap	MU100
XG	patch	0	67	38	Fish	MU90
XG	patch	0	67	39	MetlBass	MU90
XG	patch	0	67	40	Hrd Vlns	MU128
XG	patch	0	67	41	Slw Vlas	MU128
XG	patch	0	67	44	Brt Trem	MU1000
XG	patch	0	67	48	Basso	MU100
XG	patch	0	67	50	Fate	MU100
XG	patch	0	67	51	OctavPWM	MU100
XG	patch	0	67	52	Scroll +	MU100
XG	patch	0	67	53	Ooh St	MU1000
XG	patch	0	67	54	Facula	MU100
XG	patch	0	67	55	BrStab80	MU80
XG	patch	0	67	56	Blow	MU100
XG	patch	0	67	57	BrllntTb	MU1000
XG	patch	0	67	60	Hrd Horn	MU1000
XG	patch	0	67	61	Pwrd Sfz	MU100
XG	patch	0	67	62	SyncBrSt	MU100
XG	patch	0	67	65	FakeAltD	MU100
XG	patch	0	67	66	SprTnrSt	MU100
XG	patch	0	67	73	Shepherd	MU100
XG	patch	0	67	80	Pulse Ld	MU90
XG	patch	0	67	81	SawRiver	MU100
XG	patch	0	67	84	The Sync	MU1000
XG	patch	0	67	85	Cypher 2	MU100
XG	patch	0	67	87	Mogul	MU100
XG	patch	0	67	90	SquarPad	MU50
XG	patch	0	67	91	CC Pad	MU50
XG	patch	0	67	92	SquarPd8	MU128
XG	patch	0	67	95	Monsoon	MU100
XG	patch	0	67	97	Hermit	MU100
XG	patch	0	67	98	ChrstBel	MU50
XG	patch	0	67	99	Planet	MU50
XG	patch	0	67	101	Ritual	MU50
XG	patch	0	67	102	Creation	MU50
XG	patch	0	67	117	Tim'sSet	MU1000
XG	patch	0	68	0	MIDIGrd2	MU100
XG	patch	0	68	1	OldPiano	MU100
XG	patch	0	68	4	Flops	MU100
XG	patch	0	68	5	Flicks	MU100
XG	patch	0	68	7	SynClavi	MU100
XG	patch	0	68	16	StdiumOr	MU90
XG	patch	0	68	17	CrnGrace	MU100
XG	patch	0	68	26	DX JzGtr	MU100
XG	patch	0	68	27	NaslGtSt	MU90
XG	patch	0	68	28	GrooveMt	MU1000
XG	patch	0	68	30	Burnout	MU100
XG	patch	0	68	33	BlueBass	MU100
XG	patch	0	68	36	FMSlpDtd	MU100
XG	patch	0	68	38	HardReso	MU90
XG	patch	0	68	39	FrcOscBa	MU100
XG	patch	0	68	40	Slw Vlns	MU128
XG	patch	0	68	48	Stacc H	MU128
XG	patch	0	68	50	Thulium	MU100
XG	patch	0	68	51	Taurus	MU100
XG	patch	0	68	52	Aah St	MU1000
XG	patch	0	68	55	Bass Hit	MU90
XG	patch	0	68	56	Blow Dbl	MU100
XG	patch	0	68	57	Hrd Tb	MU1000
XG	patch	0	68	61	PwrSfzBr	MU100
XG	patch	0	68	62	AnaHorn1	MU100
XG	patch	0	68	66	Tnr&Alto	MU100
XG	patch	0	68	80	SyncLead	MU90
XG	patch	0	68	81	BrPulsDb	MU100
XG	patch	0	68	85	Cypher 3	MU100
XG	patch	0	68	87	Distance	MU100
XG	patch	0	68	90	Snow Pad	MU90
XG	patch	0	68	91	CosmicPd	MU90
XG	patch	0	68	95	Io	MU100
XG	patch	0	68	98	VibeBell	MU50
XG	patch	0	68	99	Lyra	MU100
XG	patch	0	68	101	ToHeaven	MU50
XG	patch	0	68	102	StarDust	MU50
XG	patch	0	69	0	OldestAP	MU1000
XG	patch	0	69	4	Soho	MU100
XG	patch	0	69	5	FliksDtd	MU100
XG	patch	0	69	7	SprClavi	MU100
XG	patch	0	69	16	StdiumO2	MU90
XG	patch	0	69	17	DimClick	MU100
XG	patch	0	69	26	DXJzGt D	MU100
XG	patch	0	69	27	Hammer M	MU100
XG	patch	0	69	30	Bombay	MU100
XG	patch	0	69	33	JazzyBa2	MU128
XG	patch	0	69	38	Wah Saw	MU100
XG	patch	0	69	39	Cubit	MU100
XG	patch	0	69	48	Stacc L	MU128
XG	patch	0	69	50	Brook	MU100
XG	patch	0	69	51	Frost	MU100
XG	patch	0	69	52	Aah Mix	MU1000
XG	patch	0	69	55	BassHit+	MU90
XG	patch	0	69	56	4th TP	MU128
XG	patch	0	69	57	Brt BTb	MU1000
XG	patch	0	69	61	Alto&Trp	MU100
XG	patch	0	69	62	AnaHorn2	MU100
XG	patch	0	69	80	ForcdOsc	MU100
XG	patch	0	69	81	Saw Trp	MU100
XG	patch	0	69	85	SprCyphr	MU100
XG	patch	0	69	87	Sync B&L	MU100
XG	patch	0	69	90	Pixie	MU100
XG	patch	0	69	91	Aah Pad	MU1000
XG	patch	0	69	98	DigiBell	MU50
XG	patch	0	69	99	Akasaka	MU100
XG	patch	0	69	101	MilkyWay	MU80
XG	patch	0	69	102	Reso&Pan	MU50
XG	patch	0	70	4	FlopsDtd	MU100
XG	patch	0	70	5	BrightDX	MU100
XG	patch	0	70	7	GtrClavi	MU100
XG	patch	0	70	16	GospelOr	MU90
XG	patch	0	70	17	Dusk	MU100
XG	patch	0	70	26	PulsJazz	MU100
XG	patch	0	70	27	Hammer B	MU100
XG	patch	0	70	30	Bombay S	MU100
XG	patch	0	70	33	FngBass3	MU128
XG	patch	0	70	38	Pluto	MU100
XG	patch	0	70	39	Cubit +	MU100
XG	patch	0	70	48	Hall Str	MU128
XG	patch	0	70	50	Brook St	MU100
XG	patch	0	70	51	Leo	MU100
XG	patch	0	70	52	Aah Orch	MU1000
XG	patch	0	70	55	6th Hit	MU90
XG	patch	0	70	56	Synth Tp	MU128
XG	patch	0	70	57	Hrd Btb	MU1000
XG	patch	0	70	61	Tnr&Trp	MU100
XG	patch	0	70	62	AnHrnOct	MU100
XG	patch	0	70	80	Accent	MU100
XG	patch	0	70	81	Hue	MU100
XG	patch	0	70	87	Ba Lead	MU128
XG	patch	0	70	90	Pisces	MU100
XG	patch	0	70	91	Ooh Pad	MU1000
XG	patch	0	70	98	AirBells	MU50
XG	patch	0	70	99	DgBermda	MU100
XG	patch	0	70	101	Night	MU50
XG	patch	0	70	102	Ana Echo	MU128
XG	patch	0	71	4	Diploid2	MU100
XG	patch	0	71	5	BrtDXDtd	MU100
XG	patch	0	71	7	HardyPlk	MU100
XG	patch	0	71	16	ClkGsplO	MU90
XG	patch	0	71	17	FM Click	MU100
XG	patch	0	71	26	RghcastN	MU100
XG	patch	0	71	27	Hammer D	MU100
XG	patch	0	71	30	Jaipur	MU100
XG	patch	0	71	38	Pluto +	MU100
XG	patch	0	71	39	Keel	MU100
XG	patch	0	71	48	Str/FHrn	MU128
XG	patch	0	71	50	OldSynSt	MU128
XG	patch	0	71	51	SolPlexs	MU100
XG	patch	0	71	55	6thHit +	MU90
XG	patch	0	71	56	Sweet Tp	MU1000
XG	patch	0	71	61	BrssBros	MU100
XG	patch	0	71	62	SawBrPwr	MU100
XG	patch	0	71	80	Brick	MU100
XG	patch	0	71	81	StrghtSw	MU100
XG	patch	0	71	90	Spiral	MU100
XG	patch	0	71	91	Ooh Aah	MU1000
XG	patch	0	71	98	BellHarp	MU50
XG	patch	0	71	99	Cloud Pd	MU128
XG	patch	0	71	101	Glisten	MU50
XG	patch	0	72	4	Brooklyn	MU100
XG	patch	0	72	5	Kitayama	MU100
XG	patch	0	72	7	HrdyPlk+	MU100
XG	patch	0	72	16	ChapelOr	MU90
XG	patch	0	72	17	Spoony	MU100
XG	patch	0	72	26	RghcastM	MU100
XG	patch	0	72	27	HammerSt	MU100
XG	patch	0	72	38	Stimuli	MU100
XG	patch	0	72	39	KeelPwrd	MU100
XG	patch	0	72	48	SolidStr	MU1000
XG	patch	0	72	51	SunRise	MU128
XG	patch	0	72	55	Euro Hit	MU90
XG	patch	0	72	56	Mllw Swt	MU1000
XG	patch	0	72	61	VagueBro	MU100
XG	patch	0	72	80	Alum	MU100
XG	patch	0	72	81	StrtPuls	MU100
XG	patch	0	72	90	PolySPd2	MU128
XG	patch	0	72	98	Gamelmba	MU50
XG	patch	0	72	99	PulseKey	MU128
XG	patch	0	72	101	Puffy	MU80
XG	patch	0	73	4	Diploid3	MU100
XG	patch	0	73	5	Turnpik1	MU100
XG	patch	0	73	7	FMClavDb	MU100
XG	patch	0	73	16	DimChors	MU100
XG	patch	0	73	17	SprRotry	MU100
XG	patch	0	73	27	FMChoGtr	MU100
XG	patch	0	73	38	RunPulse	MU100
XG	patch	0	73	39	PlnPulse	MU100
XG	patch	0	73	48	SwellStr	MU1000
XG	patch	0	73	55	EuroHit+	MU90
XG	patch	0	73	56	NormTps	MU1000
XG	patch	0	73	61	BrssSec3	MU128
XG	patch	0	73	80	Query	MU100
XG	patch	0	73	81	PWMania	MU100
XG	patch	0	73	90	PolyPdKg	MU128
XG	patch	0	73	98	Bounce	MU100
XG	patch	0	73	99	NoisePno	MU128
XG	patch	0	73	101	Mimicry	MU100
XG	patch	0	74	4	PhunkyDX	MU50
XG	patch	0	74	5	Turnpik2	MU50
XG	patch	0	74	7	RobotClv	MU1000
XG	patch	0	74	16	Dawn	MU50
XG	patch	0	74	17	LoFiOrgn	MU50
XG	patch	0	74	27	FMChoGtS	MU50
XG	patch	0	74	38	TalkPuls	MU50
XG	patch	0	74	39	PwrdPuls	MU50
XG	patch	0	74	48	Str+Brss	MU1000
XG	patch	0	74	55	Blowout	MU50
XG	patch	0	74	56	BrlltTp	MU1000
XG	patch	0	74	61	SfrzdBr2	MU128
XG	patch	0	74	80	FMSlwSwp	MU100
XG	patch	0	74	81	Mod Saw	MU100
XG	patch	0	74	98	Ana Bell	MU128
XG	patch	0	74	101	Parasite	MU100
XG	patch	0	75	4	Nasal DX	MU100
XG	patch	0	75	5	Cerritos	MU100
XG	patch	0	75	16	Mellorgn	MU100
XG	patch	0	75	17	BeepOrgn	MU100
XG	patch	0	75	27	PeskyGtr	MU100
XG	patch	0	75	38	Node	MU100
XG	patch	0	75	39	PwrPulsB	MU100
XG	patch	0	75	48	3oct Str	MU1000
XG	patch	0	75	55	Trcrtps	MU1000
XG	patch	0	75	56	Fantare	MU1000
XG	patch	0	75	61	OctBrass	MU128
XG	patch	0	75	80	SyncLdDb	MU100
XG	patch	0	75	81	Toad	MU100
XG	patch	0	75	101	Cicada	MU100
XG	patch	0	76	4	NaslDXDt	MU100
XG	patch	0	76	5	Sunset	MU100
XG	patch	0	76	16	Fuzzorgn	MU100
XG	patch	0	76	17	Belief	MU100
XG	patch	0	76	27	ClaviGtr	MU100
XG	patch	0	76	38	Stainer	MU100
XG	patch	0	76	39	Pwrd Saw	MU100
XG	patch	0	76	48	5partStr	MU1000
XG	patch	0	76	61	Alps	MU1000
XG	patch	0	76	80	Curse	MU100
XG	patch	0	76	81	FatOctav	MU100
XG	patch	0	76	101	Beacon	MU100
XG	patch	0	77	4	Din	MU100
XG	patch	0	77	5	Soft DX	MU100
XG	patch	0	77	16	FMO	MU100
XG	patch	0	77	17	SnapOrgn	MU100
XG	patch	0	77	38	StainAtk	MU100
XG	patch	0	77	39	SmoothBs	MU1000
XG	patch	0	77	61	Symphnc	MU1000
XG	patch	0	77	80	OctvBeep	MU100
XG	patch	0	77	81	Overdose	MU100
XG	patch	0	77	101	GblnTalk	MU1000
XG	patch	0	78	4	4 Way EP	MU1000
XG	patch	0	78	5	Reso DX	MU100
XG	patch	0	78	16	70sDrOr3	MU128
XG	patch	0	78	38	SweepSqr	MU100
XG	patch	0	78	39	SynAttck	MU1000
XG	patch	0	78	61	Phoenix	MU1000
XG	patch	0	78	80	Sine Ld2	MU128
XG	patch	0	78	81	PWMDecay	MU100
XG	patch	0	78	101	Temple	MU1000
XG	patch	0	79	4	Easy EP	MU1000
XG	patch	0	79	5	PiercnDX	MU100
XG	patch	0	79	16	MoodOrgn	MU1000
XG	patch	0	79	38	SwpSqr +	MU100
XG	patch	0	79	80	SquarLd3	MU128
XG	patch	0	79	81	SawDecay	MU100
XG	patch	0	80	4	Sine EP	MU1000
XG	patch	0	80	5	ShvrngDX	MU100
XG	patch	0	80	38	Stinks	MU100
XG	patch	0	80	80	SquarLd4	MU128
XG	patch	0	80	81	FatSawLd	MU128
XG	patch	0	81	4	Cheap EP	MU1000
XG	patch	0	81	5	ShvrnDX+	MU100
XG	patch	0	81	38	StnksRes	MU100
XG	patch	0	81	81	DuckLead	MU128
XG	patch	0	82	5	RattlnDX	MU100
XG	patch	0	82	38	Reso Sqr	MU100
XG	patch	0	82	81	BoostSaw	MU128
XG	patch	0	83	5	RatlnDX+	MU100
XG	patch	0	83	38	Dagger	MU100
XG	patch	0	83	81	Mr.Saw	MU128
XG	patch	0	84	5	TinkerDX	MU100
XG	patch	0	84	38	Zinc	MU100
XG	patch	0	84	81	ThinSwLd	MU128
XG	patch	0	85	5	TinkrDX+	MU100
XG	patch	0	85	38	SweePWM	MU100
XG	patch	0	85	81	MouthSaw	MU128
XG	patch	0	86	38	SwPWM St	MU100
XG	patch	0	86	81	Dr.Lead2	MU128
XG	patch	0	87	38	Slow Wah	MU100
XG	patch	0	87	81	Saw Unis	MU128
XG	patch	0	88	38	Crook	MU100
XG	patch	0	88	81	OctSawLd	MU128
XG	patch	0	89	38	FstFltBa	MU128
XG	patch	0	89	81	Seq Saw1	MU128
XG	patch	0	90	38	Rubber30	MU128
XG	patch	0	90	81	Seq Saw2	MU128
XG	patch	0	91	38	FstResB2	MU128
XG	patch	0	91	81	SimplSaw	MU1000
XG	patch	0	92	38	MinneaBs	MU1000
XG	patch	0	93	38	Miami Bs	MU1000
XG	patch	0	94	38	ResoTalk	MU1000
XG	patch	0	96	12	Balafon	MU80
XG	patch	0	96	14	ChrchBel	MU50
XG	patch	0	96	15	Cimbalom	MU50
XG	patch	0	96	24	Ukulele	MU50
XG	patch	0	96	25	Mandolin	MU50
XG	patch	0	96	26	PdlSteel	MU80
XG	patch	0	96	28	Mu.DstGt	MU80
XG	patch	0	96	32	WalkSyBa	MU100
XG	patch	0	96	35	SynFretl	MU50
XG	patch	0	96	38	Hammer	MU50
XG	patch	0	96	46	Vln Harp	MU100
XG	patch	0	96	53	VoiceHmn	MU80
XG	patch	0	96	56	FluglHrn	MU80
XG	patch	0	96	71	BassClar	MU80
XG	patch	0	96	72	Bang Di	MU128
XG	patch	0	96	73	Qu Di	MU128
XG	patch	0	96	75	Kawala	MU80
XG	patch	0	96	81	Seq Ana.	MU50
XG	patch	0	96	100	Smokey	MU50
XG	patch	0	96	101	BelChoir	MU50
XG	patch	0	96	104	Tambra	MU50
XG	patch	0	96	105	Rabab	MU50
XG	patch	0	96	106	Tsugaru	MU80
XG	patch	0	96	107	Taisho-k	MU50
XG	patch	0	96	109	Sheng	MU128
XG	patch	0	96	110	Er Hu	MU128
XG	patch	0	96	111	Pungi	MU50
XG	patch	0	96	112	Bonang	MU50
XG	patch	0	96	113	Atrigane	MU80
XG	patch	0	96	114	Tablas	MU80
XG	patch	0	96	115	Castanet	MU50
XG	patch	0	96	116	Gr.Cassa	MU50
XG	patch	0	96	119	RevSnar1	MU80
XG	patch	0	97	12	Balimba	MU50
XG	patch	0	97	14	Carillon	MU50
XG	patch	0	97	15	Santur	MU50
XG	patch	0	97	25	MndlnEns	MU100
XG	patch	0	97	32	Dim&Cool	MU100
XG	patch	0	97	35	SmthFrtl	MU50
XG	patch	0	97	46	VlnHrpDt	MU100
XG	patch	0	97	56	Cornet	MU100
XG	patch	0	97	101	Dharma	MU90
XG	patch	0	97	104	Tamboura	MU50
XG	patch	0	97	105	Gopichnt	MU50
XG	patch	0	97	107	Kanoon	MU50
XG	patch	0	97	110	Ban Hu	MU128
XG	patch	0	97	111	Hichriki	MU50
XG	patch	0	97	112	Altair	MU50
XG	patch	0	97	114	GlasPerc	MU50
XG	patch	0	97	119	RevSnar2	MU80
XG	patch	0	98	12	Log Drum	MU50
XG	patch	0	98	15	Yang Qin	MU128
XG	patch	0	98	105	Oud	MU50
XG	patch	0	98	107	Zheng	MU128
XG	patch	0	98	110	Jing Hu	MU128
XG	patch	0	98	111	Suo Na	MU128
XG	patch	0	98	112	Gamelan	MU50
XG	patch	0	98	114	ThaiBell	MU50
XG	patch	0	98	119	RevKick1	MU80
XG	patch	0	99	105	Pi Pa	MU128
XG	patch	0	99	112	S.Gamlan	MU50
XG	patch	0	99	119	RevConBD	MU80
XG	patch	0	100	112	Rama Cym	MU50
XG	patch	0	100	119	Rev Tom1	MU80
XG	patch	0	101	112	AsianBel	MU50
XG	patch	0	101	119	Rev Tom2	MU80
XG	patch	0	126	0	GrandP #	MU100
XG	patch	0	126	1	BriteP #	MU100
XG	patch	0	126	4	EPiano1#	MU100
XG	patch	0	126	5	EPiano2#	MU100
XG	patch	0	126	7	Clavi #	MU100
XG	patch	0	126	16	DrawOrg#	MU100
XG	patch	0	126	17	PercOrg#	MU100
XG	patch	0	126	18	RockOrg#	MU100
XG	patch	0	126	23	TangoAc#	MU100
XG	patch	0	126	24	NylonGt#	MU100
XG	patch	0	126	25	SteelGt#	MU100
XG	patch	0	126	26	JazzGtr#	MU100
XG	patch	0	126	28	MuteGtr#	MU100
XG	patch	0	126	29	Ovrdriv#	MU100
XG	patch	0	126	30	DistGtr#	MU100
XG	patch	0	126	32	AcoBass#	MU100
XG	patch	0	126	33	FngrBa #	MU100
XG	patch	0	126	35	Frtless#	MU100
XG	patch	0	126	36	SlapBa1#	MU100
XG	patch	0	126	37	SlapBa2#	MU100
XG	patch	0	126	40	Violin #	MU100
XG	patch	0	126	44	TremStr#	MU100
XG	patch	0	126	48	Strngs1#	MU100
XG	patch	0	126	49	Strngs2#	MU100
XG	patch	0	126	56	Trumpet#	MU100
XG	patch	0	126	57	Trmbone#	MU100
XG	patch	0	126	59	MuteTrp#	MU100
XG	patch	0	126	61	BrssSec#	MU100
XG	patch	0	126	65	AltoSax#	MU100
XG	patch	0	126	68	Oboe #	MU100
XG	patch	0	126	73	Flute #	MU100
XG	patch	0	126	75	PanFlut#	MU100
XG	patch	48	0	0	MtdClavi	MU100
XG	patch	48	0	1	Orimba	MU100
XG	patch	48	8	0	Beeline	MU100
XG	patch	48	8	1	BlineHrd	MU100
XG	patch	48	8	2	Dwarf	MU100
XG	patch	48	8	3	Byte	MU100
XG	patch	48	8	4	Ping	MU100
XG	patch	48	8	5	NastyCut	MU100
XG	patch	48	8	6	NstyCtSt	MU100
XG	patch	48	8	7	Xe	MU100
XG	patch	48	8	8	OrganHit	MU100
XG	patch	48	8	9	OrgnHit+	MU100
XG	patch	48	8	10	Soft Hit	MU100
XG	patch	48	8	11	Vein	MU100
XG	patch	48	8	12	Packet	MU100
XG	patch	48	8	13	Jolly	MU100
XG	patch	48	8	14	Jolly +	MU100
XG	patch	48	8	15	Envy	MU100
XG	patch	48	8	16	EnvyShrt	MU100
XG	patch	48	8	17	Cough	MU100
XG	patch	48	8	18	Remark	MU100
XG	patch	48	8	19	Potala	MU100
XG	patch	48	8	20	Fury	MU100
XG	patch	48	8	21	Glocken+	MU100
XG	patch	48	16	0	Rage	MU100
XG	patch	48	16	1	TnglCaos	MU100
XG	patch	48	16	2	Incontnc	MU100
XG	patch	48	16	3	IncntClk	MU100
XG	patch	48	16	4	CheapOsc	MU100
XG	patch	48	16	5	CheapOc+	MU100
XG	patch	48	16	6	NstOrSpl	MU100
XG	patch	48	16	7	SprClick	MU100
XG	patch	48	16	8	Boomout	MU100
XG	patch	48	16	9	ChoirSpl	MU100
XG	patch	48	16	10	Veld	MU100
XG	patch	48	16	11	VaporVox	MU100
XG	patch	48	16	12	VoxShoot	MU100
XG	patch	48	16	13	SemiacOr	MU100
XG	patch	48	24	0	Fuss	MU100
XG	patch	48	24	1	VanAllen	MU100
XG	patch	48	24	2	Divinity	MU100
XG	patch	48	24	3	Paranoia	MU100
XG	patch	48	24	4	Vexation	MU100
XG	patch	48	24	5	CalcOrg1	MU100
XG	patch	48	24	6	CalcOrg2	MU100
XG	patch	48	24	7	CalcOrg3	MU100
XG	patch	48	24	8	ChoCalcO	MU100
XG	patch	48	24	9	Sodium	MU100
XG	patch	48	48	0	Reflex 1	MU100
XG	patch	48	48	1	Reflex 2	MU100
XG	patch	48	48	2	Prcesion	MU100
XG	patch	48	48	3	RndmWalk	MU100
XG	patch	48	48	4	RandmRun	MU100
XG	patch	48	56	0	Insanity	MU100
XG	patch	48	56	1	Habakkuk	MU100
XG	patch	48	64	0	DstnFire	MU100
XG	patch	48	64	1	BlowNoiz	MU100
XG	patch	48	64	2	Fall	MU100
XG	patch	48	64	3	Chaff	MU100
XG	patch	48	72	0	Litning	MU100
XG	patch	48	72	1	Oof	MU100
XG	patch	48	72	2	Lust	MU100
XG	patch	48	72	3	Lust St	MU100
XG	patch	48	72	4	SoftHit+	MU100
XG	patch	48	72	5	Cough +	MU100
XG	patch	48	72	6	Ruin	MU100
XG	patch	48	72	7	Ruin St	MU100
XG	patch	48	72	8	Vein +	MU100
XG	patch	48	72	9	Universe	MU100
XG	patch	48	72	10	UnvrsSwp	MU100
XG	patch	48	72	11	Xe +	MU100
XG	patch	48	72	12	Daze	MU100
XG	patch	48	72	13	Refusal	MU100
XG	patch	48	72	14	Refusal+	MU100
XG	patch	48	72	15	Lie	MU100
XG	patch	48	72	16	Malice	MU100
XG	patch	48	72	17	Doubt	MU100
XG	patch	48	72	18	DoubtDbl	MU100
XG	patch	48	80	0	Zipzap	MU100
XG	patch	48	88	0	Escape	MU100
XG	patch	48	88	1	Zigzag	MU100
XG	patch	48	88	2	Scud	MU100
XG	patch	48	88	3	Hinayana	MU100
XG	patch	48	88	4	Boot	MU100
XG	patch	48	88	5	Anathema	MU100
XG	patch	48	88	6	Germ 1	MU100
XG	patch	48	88	7	Germ 2	MU100
XG	patch	48	88	8	Malfnctn	MU100
XG	patch	48	96	0	TinKettl	MU100
XG	patch	48	96	1	K/S Anlg	MU100
XG	patch	48	96	2	K/S Humd	MU100
XG	patch	48	96	3	K/S Slap	MU100
XG	patch	48	96	4	Rvr/Crsh	MU100
XG	patch	48	104	0	Satya	MU100
XG	patch	48	104	1	Monastry	MU100
XG	patch	48	104	2	Vinaya	MU100
XG	patch	48	104	3	Prana	MU100
XG	patch	48	104	4	Delight	MU100
XG	patch	48	104	5	Puja	MU100
XG	patch	48	104	6	Bent Tom	MU100
XG	patch	48	120	0	Vodou	MU100
XG	patch	64	0	0	CuttngNz	MU50
XG	patch	64	0	1	CttngNz2	MU50
XG	patch	64	0	2	DstCutNz	MU80
XG	patch	64	0	3	Str Slap	MU50
XG	patch	64	0	4	B.Slide	MU80
XG	patch	64	0	5	P.Scrape	MU80
XG	patch	64	0	16	Fl.KClik	MU50
XG	patch	64	0	32	Shower	MU50
XG	patch	64	0	33	Thunder	MU50
XG	patch	64	0	34	Wind	MU50
XG	patch	64	0	35	Stream	MU50
XG	patch	64	0	36	Bubble	MU50
XG	patch	64	0	37	Feed	MU80
XG	patch	64	0	38	Cave	MU100
XG	patch	64	0	48	Dog	MU50
XG	patch	64	0	49	Horse	MU50
XG	patch	64	0	50	Tweet 2	MU50
XG	patch	64	0	51	Kitty	MU80
XG	patch	64	0	52	Growl	MU80
XG	patch	64	0	53	Haunted	MU80
XG	patch	64	0	54	Ghost	MU50
XG	patch	64	0	55	Maou	MU80
XG	patch	64	0	56	Insects	MU100
XG	patch	64	0	57	Bacteria	MU100
XG	patch	64	0	64	PhonCall	MU80
XG	patch	64	0	65	DoorSqek	MU50
XG	patch	64	0	66	DoorSlam	MU50
XG	patch	64	0	67	ScratchC	MU50
XG	patch	64	0	68	ScratchS	MU80
XG	patch	64	0	69	WindChim	MU50
XG	patch	64	0	70	Telphon2	MU50
XG	patch	64	0	71	AnthrScr	MU1000
XG	patch	64	0	72	TurnTabl	MU1000
XG	patch	64	0	80	CarEIgnt	MU50
XG	patch	64	0	81	CarTSqel	MU50
XG	patch	64	0	82	Car Pass	MU50
XG	patch	64	0	83	CarCrash	MU50
XG	patch	64	0	84	Siren	MU50
XG	patch	64	0	85	Train	MU50
XG	patch	64	0	86	JetPlane	MU50
XG	patch	64	0	87	Starship	MU50
XG	patch	64	0	88	Burst	MU50
XG	patch	64	0	89	Coaster	MU50
XG	patch	64	0	90	Submarin	MU50
XG	patch	64	0	91	Cnectvty	MU100
XG	patch	64	0	92	Mystery	MU100
XG	patch	64	0	93	Charging	MU1000
XG	patch	64	0	96	Laugh	MU50
XG	patch	64	0	97	Scream	MU50
XG	patch	64	0	98	Punch	MU50
XG	patch	64	0	99	Heart	MU50
XG	patch	64	0	100	Footstep	MU50
XG	patch	64	0	101	Applaus2	MU80
XG	patch	64	0	112	MchinGun	MU50
XG	patch	64	0	113	LaserGun	MU50
XG	patch	64	0	114	Xplosion	MU50
XG	patch	64	0	115	Firework	MU50
XG	patch	64	0	116	Fireball	MU100
XG	kit	126	0	0	SFX Kit 1	MU50
XG	kit	126	0	1	SFX Kit 2	MU50
XG	kit	126	0	16	Techno Kit K/S	MU100
XG	kit	126	0	17	Techno Kit Hi	MU100
XG	kit	126	0	18	Techno Kit Lo	MU100
XG	kit	126	0	32	Sakura Kit	MU100
XG	kit	126	0	33	Small Latin Kit	MU100
XG	kit	126	0	34	China Kit	MU128
XG	kit	127	0	0	Standard Kit	MU50
XG	kit	127	0	1	Standard Kit 2	MU90
XG	kit	127	0	2	Dry Kit	MU90
XG	kit	127	0	3	Bright Kit	MU90
XG	kit	127	0	4	Skim Kit	MU100
XG	kit	127	0	5	Slim Kit	MU100
XG	kit	127	0	6	Rogue Kit	MU100
XG	kit	127	0	7	Hob Kit	MU100
XG	kit	127	0	8	Room Kit	MU50
XG	kit	127	0	9	Dark Room Kit	MU90
XG	kit	127	0	16	Rock Kit	MU50
XG	kit	127	0	17	Rock Kit 2	MU90
XG	kit	127	0	24	Electro Kit	MU50
XG	kit	127	0	25	Analog Kit	MU50
XG	kit	127	0	26	Analog Kit 2	MU90
XG	kit	127	0	27	Dance Kit	MU90
XG	kit	127	0	28	Hip Hop Kit	MU90
XG	kit	127	0	29	Jungle Kit	MU90
XG	kit	127	0	30	Apogee Kit	MU100
XG	kit	127	0	31	Perigee Kit	MU100
XG	kit	127	0	32	Jazz Kit	MU50
XG	kit	127	0	33	Jazz Kit 2	MU90
XG	kit	127	0	40	Brush Kit	MU50
XG	kit	127	0	41	Brush Kit 2	MU100
XG	kit	127	0	48	Symphony Kit	MU50
XG	kit	127	0	56	Natural Kit	MU1000
XG	kit	127	0	57	Natural Funk Kit	MU1000
XG	kit	127	0	64	Tramp Kit	MU100
XG	kit	127	0	65	Amber Kit	MU100
XG	kit	127	0	66	Coffin Kit	MU100
XG	kit	127	0	126	Standard Kit (MU100 Native)	MU100
XG	kit	127	0	127	Standard Kit (MU Basic)	MU50
"""
}
