; This is a text-based demo of a dungeon crawler game
; All concepts and coding is done soley by Siam Khandaker
; It features a working character selection, namabale protagonist
; Four different classes of characters with different backstory, moves and starting inventory
; An inventory system where you can collect items and use them accordingly
; A menu to display items, stats, controls and quit game
; A combat systems where you can fight, kill or be killed by three types of enemies
; who use randomized movesets made possible by manipulating BIOS clock ticks
; More focus was put into building a working rpg engine, so the scenes are incomplete 



.model small
 
.stack 100h

.data

game_title   db 12 dup(10, 13), 27 dup(' '), 'Dungeon of the Forgotten$'
credit       db 'Written & Developed by Siam Khandaker$'

stgm         db 9 dup(10, 13), 33 dup(' '), '1. Start Game', 10, 13, 33 dup(' '), '2. Controls', 10, 13, 33 dup(' '), '3. Quit Game$'
strt_chce    db 10, 13, 30 dup(' '), 'Make a choice (1-3):', 10, 13, 39 dup(' '), '$'

; Game Basics ;

intro_played db 0
in_combat    db 0
chosen       db 0
match_item   dw ?
match_mov    dw ?
random       db 0
mchoice      db 'Make a choice (Press ESC for menu): $'

ctrl_msg     db 10 dup(10, 13), 20 dup(' '), 'Press 1-4 to make a choice when prompted', 10, 13, 28 dup(' '), 'Press ENTER to read next', 10, 13, 17 dup(' '),'Press ESC to access menu while making a choice$' 
ginv_msg     db 28 dup(' '), 'Invalid input! Try again $'
exit_msg     db 12 dup(10, 13), 32 dup(' '), 'Exiting Program...$'
com_int      db 'You are attacked by $'
com_won      db ' won the battle.$'
com_lost     db ' is dead.$'
gover_msg    db 12 dup(10, 13), 34 dup(' '), 'GAME OVER!!!', 10, 13, '$'
win          db 36 dup(' '),'You win', 10, 13, 28 dup(' '), '$'
dead         db 33 dup(' '),'You have died', 10, 13, 28 dup(' '), '$'
menu_msg     db '1. Inventory', 10, 13, '2. Stats', 10, 13, '3. Controls', 10, 13, '4. Quit$'
menu_prompt  db 'What would you like to do (ESC to go back): $' 
inv_msg      db "'s Inventory:", 10, 13, '$'
moves_msg    db "'s moveset:$"
one          db '1. $'
two          db '2. $'
quit_confirm db 12 dup(10, 13), 22 dup(' '), 'Are you sure? Press ENTER to confirm$'
end_demo     db 10 dup(10, 13), 15 dup(' '), "This is the end of the demo, thank you for playing", 10, 13, 10, 13,  "  Tip: play again as a different character to experience all the variations.$"

; Default player stats;

p_health     db 100
p_stamina    db 70
cap_health   db 100
cap_stamina  db 70
min_stamina  db 5
req1         db 5
req2         db 10
p_attack     db 30
p_defense    db 30
p_speed      db 15
mpmsg        dw j_mp
p_sptr       dw offset defst
p_stid       db 0
p_id         db 1
p_move1      dw offset jmov1
p_msg1       dw offset jmsg1
p_move2      dw offset jmov2
p_msg2       dw offset jmsg2
m_id1        db 1
m_id2        db 2
m_dmg1       db 25
m_dmg2       db 0
inventory    db 15 dup(?)
inv_count    db 0

run_flag     db 0
run_msg      db 'You run away amidst the chaos...$'
drop         db 'The creature dropped something.$'

; Four Playable characters' info

jester       db 'Manic Jester$'
jage         db '33$'
jstrnth      db "1. Faster than most. can flee from almost any battle.", 10, 13, "2. Shrugs off injuries others couldn't.$"
jweak        db "1. Madness breaks control - may ignore player's choices in combat.", 10, 13, "2. Deals damage inconsistently.$"
jname        db 'Guiliano the Fool$'
intro1       db "The bells still jingle on your tattered cap, though the fabric is moth-", 10, 13, "eaten and caked in mud. Your painted smile has long cracked, the red", 10, 13, "smeared like dried blood, and your gaunt frame twitches with every step.", 10, 13, "You fled the court where you were nothing but a punchline, your back", 10, 13, "striped with lash-marks and your ears full of laughter.", 10, 13, "The jeers followed you, nesting in your skull until you could not tell", 10, 13, "if they were theirs - or yours.", 10, 13, 10, 13, "By chance or cruel fate, you've stumbled to the dungeon's gate.", 10, 13, "Perhaps here, at last, the laughter will stop - or perhaps it will never end.$"
jmov1        db 'Wild Flurry$'
jmsg1        db 'You lunge forward, blades flashing in a chaotic storm.$'
jmov2        db "Fool's Escape$"
jmsg2        db 'You vanish in a puff of smoke, cackling as you slip away.$'
jwep1        db 'Jagged Dagger$'
jwep2        db 'Motley Rags$'
laughing_gas db 9
lgstr        db 'Laughing Gas$'
smoke_bomb   db 10
sbstr        db 'Smoke Bomb$'
j_mp         db "Sanity$"

black       db 'Black Swordsman$'
bage         db '27$'
bstrnth      db "1. Heavy blade strikes deal devastating damage.", 10, 13, "2. Endures punishment better than most.$"
bweak        db "1. Cursed armor sometimes lashes out, wounding her instead of the foe.", 10, 13, "2. Lacks ranged options$"
bname        db 'Sigrid the Damned$'
intro2       db "Your armor clings to you like a second skin - not forged of steel alone,", 10, 13, "but of the curse that has welded iron to bone.", 10, 13, "Every step grinds with rust, every breath rattles inside the helm.", 10, 13, "Once you were a sworn daughter of the realm, a knight who raised her banner", 10, 13, "with pride and protected the kingdom; now your name is no longer spoken in", 10, 13, "honor but whispered of as omen, as one of the very horrors you once fought.", 10, 13, 10, 13, "You heard murmurs of the dungeon below, where an ancient power slumbers,", 10, 13, "one that can break even divine shackles. You descend into the dark, not as", 10, 13, "a hero, but as a wretch clawing toward freedom.$"
bmov1        db "Cursed Strike$"
bmsg1        db 'Your rusted blade crashes down, dark energy trailing in its wake.$'
bmov2        db "Hexed Cleave$"
bmsg2        db 'You swing wide, the curse in your armor lashing out with every blow.$'
bwep1        db 'Rusted Greatsword$'
bwep2        db 'Bound Armor$'
heal_potion  db 11
hpstr        db 'Healing Potion$'
mega_potion  db 12
mpstr        db 'Mega Potion$'
b_mp         db "Stamina$"

necro        db 'Necromancer$'
nage         db '76$'
nstrnth      db "1. Rot-born vitality: thrives in filth, giving her higher health.", 10, 13, "2. Potent dark sorcery that ignores most defenses.$"
nweak        db "1. Old and frail - moves very slowly in battle.", 10, 13, "2. Physically helpless in close combat.$"
nname        db 'Kaoru the Pale Widow$'
intro3       db "You are a withered woman, robes hanging loose around your skeletal frame.", 10, 13, "Your hair is white, brittle, and streaked with grave-dust.", 10, 13, "Fingers inked with old runes tremble as they trace invisible sigils in the air.", 10, 13, "To most, you look like a beggar - but the dead recognize their shepherd.", 10, 13, "In the silence of tombs, you've learned secrets of a forgotten master.", 10, 13, "It promises power, clarity, transcendence.", 10, 13, "All it asks is that you wake it from its slumber.", 10, 13, "The dungeon is its cradle of rot and bone - and you will midwife eternity.$"
nmov1        db 'Decay Touch$'
nmsg1        db 'Your skeletal hand sears flesh with a whisper of rot.$'
nmov2        db 'Bone Grasp$'
nmsg2        db 'Jagged bone erupts from the ground, clutching at your foe s limbs.$'
nwep1        db 'Ritual Staff$'
nwep2        db 'Gravecloth Robes$'
magic_elixir db 13
mestr        db 'Magic Elixir$'
curse_charm  db 14
chstr        db 'Curse Charm$'
n_mp         db 'Magic$'
n_spec       db "Luckily, you know the festering rot better than most, where others will", 10, 13, "see a dead end, you see a secret passage right behind a pillar, and you", 10, 13, "happen to be small enough to sneak through.$"

rever        db 'Pious Reverend$'
rage         db '29$'
rstrnth      db "1. High chance to instantly cleanse lesser foes at battle's start.", 10, 13, "2. Can heal wounds and resist curses.$"
rweak        db "1. Moderate attack strength compared to others.", 10, 13, "2. No combat experience.$"
rname        db 'Tesfaye the Rightous$'
intro4       db "You kneel, not in prayer but in defiance. Ash clings to your robes, your", 10, 13, "rosary rattles in unsteady hands. The high clergy forbade this path, yet", 10, 13, "you have seen the signs: your sister's voice bending into a stranger's", 10, 13, "tongue, her gaze fixed on unseen shadows, the unborn child within her", 10, 13, "thrashing as though it already serves another will.", 10, 13, 10, 13, "You are certain the haggard witch below has marked the babe - shaping it", 10, 13, "into a vessel for something truly unholy. If this is true, then you will", 10, 13, "descend to the dungeon, scripture in hand, to shatter her design or", 10, 13, "perish in the attempt.$"
rmov1        db  'Consecrated Strike$'
rmsg1        db 'You bring scripture to bear, striking with righteous fury.$'
rmov2        db  'Exorcism$'
rmsg2        db 'You raise your staff, chanting as holy fire sears the unclean.$'
rwep1        db 'Wooden Staff$'
rwep2        db 'Worn Vestments$'
holy_water   db 15
hwstr        db 'Holy Water$'
r_mp         db 'Faith$'
holyp        db 'Your holy presence instantly disintegrated the profane monstrosity.$'

; Enemy temps

e_name       dw ?
e_id         db ?
e_stid       db 0
e_sp         db 0
e_spec       dw ?
e_sptr       dw defst
e_health     db ?
e_stamina    db ?
e_attack     db ?
e_defense    db ?
e_speed      db ?
e_loot1      db ?
e_loot2      db ?
e_mov1       dw ?
e_mov2       dw ?
em_id1       db ?
em_id2       db ?
e_dmg1       db ?
e_dmg2       db ?
e_msg1       dw ?
e_msg2       dw ?
e_choice     db 0

; Three Enemy types' info

filth        db 'Filthkin$'
fmov1        db 'Swarm Burst$'
fmov2        db 'Gnawing Tide$'
f_dmg1       db 20   
f_dmg2       db 25
f_msg1       db 'A swarm of pests surrounds you.$'
f_msg2       db 'A dark tide rises, crashing forward and gnawing at you.$'
f_id         db 6
f_health     db 120
f_stamina    db 40
f_attack     db 20
f_defense    db 50
f_speed      db 8
f_loot1      db 9
f_loot2      db 10
f_spec       db ' is growing stronger from the tide.$'
f_intro1     db "The buzzing reaches you before the creature does, a sound like rot given", 10, 13, "voice. What stumbles from the dark was once a man, but now his body is", 10, 13, "little more than a rotted shell, skin peeled back, ribs jutting like broken", 10, 13, "timbers. From every hollow pours life of another kind: beetles crawl", 10, 13, "through his sockets, flies stitch his jaw into a grimacing sneer, worms knot", 10, 13, "and writhe beneath the parchment of his skin.$"
f_intro2     db "The corpse doesn't walk so much as twitch forward, jerked into motion by", 10, 13, "a thousand chittering legs. The insects within do not scatter when seen", 10, 13, "but tighten their grip, pulling the cadaver upright in grotesque mimicry of", 10, 13, "ife. It tilts its head, and the chorus of wings swells until it seems the very", 10, 13, "dungeon vibrates with hunger. This is no man, no swarm - but both,", 10, 13, "bound in a single abomination that marches straight for you.$"

hollow       db 'Hollow Wretch$'
hmov1        db "Flagellant's Lash$"
hmov2        db "Martyr's Wail$"
h_dmg1       db 25   
h_dmg2       db 10   
h_msg1       db 'The creature slashes at you.$'
h_msg2       db "You can't discern a mouth but it is howling loudly.$"
h_id         db 7
h_health     db 100
h_stamina    db 30
h_attack     db 25
h_defense    db 40
h_speed      db 9
h_loot1      db 11
h_loot2      db 11
h_spec       db ' seems more vulnerable after wailing.$'
h_intro1     db "The chapel is silent when you enter, its ruined altar sagging beneath dust", 10, 13, "and age, pews split and blackened with mildew. At the center kneels a", 10, 13, "figure, gaunt and trembling, robes in tatters that cling to a body punished", 10, 13, "beyond recognition. Its back is striped raw with lash-marks, strips of flesh", 10, 13, "puckered into scars, and each breath rattles like a sinner's last confession.$"
h_intro2     db "Where eyes should be, only threads stitch the lids shut; where a tongue", 10, 13, "once lay, there is only absence, a gaping mouth that opens and closes like ", 10, 13, "a wound.  The creature rises with agonizing slowness, whip of barbed sinew", 10, 13, "dangling from its hand. It does not speak, cannot speak, but its silence", 10, 13, "hums with intent - not prayer, but sacrifice, and you are the offering.$"  

choir        db 'Choir of Flies$'
cmov1        db 'Buzzing Chorus$'
cmov2        db 'False Benediction$'
c_dmg1       db 0   
c_dmg2       db 30   
c_msg1       db 'A swarm of flies slow you down.$'
c_msg2       db "Light cloaks you in divine warmth, but then it burns.$"
c_id         db 8
c_health     db 140
c_stamina    db 60
c_attack     db 25
c_defense    db 15
c_speed      db 13
c_loot1      db 13
c_loot2      db 14
c_spec       db ' is joined by more filthy vermins.$'
c_intro1     db "The stairwell opens into a chamber where sickly light bleeds through stone,", 10, 13, "soft and golden, almost inviting. A woman stands at its center, statuesque ", 10, 13, "in the glow, her smile faint beneath a shadowed hood. The air thrums around ", "low and sweet, like a hymn on the edge of hearing. You take a step closer ", 10, 13, "- and her outline trembles.$"
c_intro2     db "That smile fractures into a thousand wings, her hood collapsing into a ", 10, 13, "halo of flies. They spill from her mouth, her sleeves, her very shape, ", 10, 13, "reforming in fleeting hints of beauty before dissolving again into swarms. ", 10, 13, "The glow sours as the air thickens, black and choking. Then 'her' arms rise, ", 10, 13, "nothing but shifting masses of wings, and the tide surges forward � a grotesque benediction poised to engulf you whole.$"


; Miscellaneous

char_prompt  db 10, 13, 'Choose your player:', 10, 13, '1. Manic Jester    : Join the crazed clown who can only run from his past', 10, 13, '2. Black Swordsman: Help the warrior lift the curse on her armour', 10, 13, '3. Necromancer    : Aid the dark mage as she awakens a forgotten deity', 10, 13, '4. Pious Reverend : Team up with the priest and cleanse the godless dungeon', 13, 10 , 'Choice: $'
invalid      db 10, 13, 'Invalid input! Try again', 10, 13, '$' 
ph           db '_', 9 dup(' _'), ' $'
name_prompt  db 'What would you like to be called?', 10, 13, 'Enter name: $'
player       db 11 dup('$')
enter_prompt db "Press ENTER to continue$"
any_prompt   db "Press ANY KEY", 10, 13, 33 dup(' '), "to continue$"
any_prompt2  db 10, 13, 27 dup(' '), "Press ANY KEY to continue$"
cls          db 'Class: $'
age          db 'Age: $'
strnth       db 'Stenghts:', 10, 13, '$'
weaknss      db 'Weaknesses:', 10, 13, '$'
hpmsg        db "HP: $"
ph2          db 13 dup(' '), '$'
ph3          db 17 dup(' '), '$'
nph          db 'Name: $'
aph          db 'Attack: $'
dph          db 'Defense: $'
sph          db 'Speed: $'
rqmsg        db 'Req: $'
err1         db 'Not enough $'
err2         db 10, 13, 'Try again!$'
stamsg       db 'Status: $'
defst        db 'N/A    $'
burn         db 'BRN$'
bleed        db 'BLD$'
poison       db 'PSN$'
infect       db 'INFN$'
empty_msg    db 'Inventory is empty.$'
select_item  db 'Select an item to use (ESC to go back): $'
learned      db 10, 13, 'You learned: $'
oops         db "You can't use that here!$"
temp         db ' and $'
temp2        db ' used $'
temp3        db ' missed$'
temp4        db ' failed$'
temp5        db ' has $'
temp6        db 0
temp7        db ', taking a small damage.$'
temp8        db ' no longer$' 
temp9        db 10, 13, "You shouldn't have done that!", 10, 13, "$"
invent       db ' added to inventory$'
nothing      db 'It does nothing!$'
inv_full     db 'Cannot add item. Inventory Full!$'
no_attack    db "You don't have enough power", 10, 13, "Use item or press 3 to skip turn.$"                 
cheat        db 0


; Scenes info

scene1a      db "The door groans shut behind you, sealing the outside world away with a final", 10, 13, "thud. The air is immediately heavier - damp, stagnant, and thick with the ", 10, 13, "scent of rot that clings to the stone. Your footsteps echo too loudly in the ", 10, 13, "silence, each one swallowed quickly by the dark. The torch sconces are long ", 10, 13, "dead, leaving only the faintest glow from cracks above, enough to paint the ", 10, 13, "corridor ahead in uneven shadows.$"
scene1b      db "Directly in front of you stretches a narrow passage, its flagstones slick", 10, 13, "with moisture, you have a feeling there is something just up ahead. And to ", 10, 13, "your left lies a staircase, its steps cracked and jagged, descending into a ", 10, 13, "deeper level of dark. Dust sifts down as if the stone itself resents your ", 10, 13, "presence. It would be faster - but perilous.", 10, 13, 10, 13, "You steady yourself. Ahead, the unknown. Below, a gamble.$" 
scene1_ch    db 10, 13, 10, 13,  "1. Keep going forword", 10, 13, "2. Risk going down the stairs$"
n_choice     db 10, 13, "3. Take the secret passage$"
stairs1      db "You test the first step, and it holds - though it groans under your weight.", 10, 13, "Slowly, carefully, you descend. The air grows colder with every step down,", 10, 13, "carrying the faint musk of wet earth. At last, your boots strike the damp", 10, 13, "floor below. For a moment you almost believe you have slipped", 10, 13, "deeper unnoticed.$"
stairs2      db "The first steps creak, but you press forward. Halfway down, the stone", 10, 13, "gives way with a sharp crack. The staircase shudders beneath you,", 10, 13, "crumbling in chunks, and you stumble hard to the floor below. The fall", 10, 13, "jars your body, stone scraping skin, ribs aching with the impact. You rise,", 10, 13, "dust clinging to your cloths, a sharp throb reminding you of the price of", 10, 13, "your gamble. At least you are still in one piece for now.$"  
haha         db "Then you hear it - a low, buzzing drone from above, followed by the", 10, 13, "sound of something dragging across the stone. Whatever haunts the", 10, 13, "corridor behind has chosen to follow.$"

scene2a      db "Placeholder scene. Press 1 to fight Hollow Wretch and Press 2 to fight", 10, 13, "Choir of Flies:$"
idea         db "Basically the idea was to allow the necromancer a special option", 10, 13, "to skip the first combat since she's physically weak.$"


.code

prnt_str macro str
    push_all
    lea dx, str
    mov ah, 09h
    int 21h
    pop_all    
endm

prnt_ptr macro ptr
    push_all
    mov dx, ptr
    mov ah, 09h
    int 21h
    pop_all    
endm

newline macro
    push_all
    mov ah, 02h
    mov dl, 13     
    int 21h
    mov dl, 10     
    int 21h
    pop_all
endm

push_all macro
    push ax
    push bx
    push cx
    push dx
endm

pop_all macro
    pop dx
    pop cx
    pop bx
    pop ax
endm
    
randomize macro r     ;store a pseudo random number in r
    push_all             
    mov ah, 00h
    int 1ah           ;count clock ticks since midnight  

    mov ax, dx
    mov dx, 0
    mov bx, 100
    div bx              
                        
    mov r, dl       
    pop_all    
endm    
    
char_select macro           ;select 1 of 4 presets
    prnt_str cls
    prnt_str jester
    newline
    prnt_str age
    prnt_str jage
    newline
    newline
    prnt_str strnth
    prnt_str jstrnth
    newline
    prnt_str weaknss
    prnt_str jweak
    newline    
    newline
    
    call press_enter    
    
    prnt_str cls
    prnt_str black
    newline
    prnt_str age
    prnt_str bage
    newline
    newline
    prnt_str strnth
    prnt_str bstrnth
    newline
    prnt_str weaknss
    prnt_str bweak
    newline
    newline
    
    call press_enter
    
    prnt_str cls
    prnt_str necro
    newline
    prnt_str age
    prnt_str nage
    newline
    newline
    prnt_str strnth
    prnt_str nstrnth
    newline
    prnt_str weaknss
    prnt_str nweak
    newline
    newline

    call press_enter
    
    prnt_str cls
    prnt_str rever
    newline
    prnt_str age
    prnt_str rage
    newline
    newline
    prnt_str strnth
    prnt_str rstrnth
    newline
    prnt_str weaknss
    prnt_str rweak
    newline
    newline
    
    start_select:
    prnt_str char_prompt
    mov ah, 01h
    int 21h
    cmp al, '1'
    je selected
    cmp al, '2'
    je kchoice
    cmp al, '3'
    je nchoice
    cmp al, '4'
    je rchoice
    newline
    prnt_str invalid
    jmp start_select
    
    kchoice:
    mov p_id, 2
    jmp selected
    
    nchoice:
    mov p_id, 3
    jmp selected
    
    rchoice:
    mov p_id, 4
    jmp selected
    
    selected:
    newline
    call enter_name
    call clear_screen
    char_intro p_id
endm

char_intro macro id            ;play chosen character's origin
    cmp id, 1
    je jester_intro
    cmp id, 2
    je black_intro
    cmp id, 3
    je necro_intro
    jmp rever_intro
    
    jester_intro:
    prnt_str intro1
    newline
    jmp moves_inven
    
    black_intro:
    mov p_health, 80
    mov p_stamina, 80
    mov cap_health, 80
    mov cap_stamina, 80
    mov min_stamina, 10
    mov p_speed, 12
    mov p_attack, 40
    mov p_defense, 40
    mov mpmsg, offset b_mp
    mov p_move1, offset bmov1 
    mov p_move2, offset bmov2
    mov p_msg1, offset bmsg1
    mov p_msg2, offset bmsg2 
    mov m_id1, 3
    mov m_id2, 4
    mov req1, 10
    mov req2, 25
    mov m_dmg1, 35
    mov m_dmg2, 40
    prnt_str intro2
    newline
    jmp moves_inven
    
    necro_intro:
    mov p_health, 120 
    mov p_stamina, 50
    mov cap_health, 120 
    mov cap_stamina, 50 
    mov p_speed, 5  
    mov p_defense, 25
    mov mpmsg, offset n_mp 
    mov p_move1, offset nmov1 
    mov p_move2, offset nmov2
    mov p_msg1, offset nmsg1
    mov p_msg2, offset nmsg2 
    mov m_id1, 5
    mov m_id2, 6
    mov req2, 15   
    mov m_dmg1, 30
    prnt_str intro3
    newline
    jmp moves_inven
     
    rever_intro:
    mov p_stamina, 65
    mov cap_stamina, 65
    mov min_stamina, 10 
    mov p_speed, 10 
    mov p_defense, 35
    mov mpmsg, offset r_mp 
    mov p_move1, offset rmov1 
    mov p_move2, offset rmov2
    mov p_msg1, offset rmsg1
    mov p_msg2, offset rmsg2 
    mov m_id1, 7
    mov m_id2, 8
    mov req1, 10
    mov req2, 25
    mov m_dmg1, 30
    mov m_dmg2, 45 
    prnt_str intro4  
    newline 
     
    moves_inven:
    prnt_str learned
    prnt_ptr p_move1
    prnt_str temp
    prnt_ptr p_move2
    newline
    mov intro_played, 1
    start_inventory p_id
    newline
    newline
    call press_enter
    call display_status

        
endm

start_inventory macro id      ;initialize inventory array based
    mov si, 0                 ;on chosen character
    cmp id, 1              
    je inv_jester
    cmp id, 2              
    je inv_black
    cmp id, 3              
    je inv_necro
    jmp inv_rever
    
    inv_jester:
    mov bl, laughing_gas
    mov inventory[si], bl
    mov bl, smoke_bomb
    mov inventory[si + 1], bl
    mov bl, 1
    mov inventory[si + 2], bl
    mov bl, 2
    mov inventory[si + 3], bl
    add inv_count, 4
    prnt_str jwep1
    prnt_str temp
    prnt_str jwep2
    prnt_str invent
    jmp inv_done

    inv_black:
    mov bl, heal_potion
    mov inventory[si], bl
    mov bl, mega_potion
    mov inventory[si + 1], bl
    mov bl, 3
    mov inventory[si + 2], bl
    mov bl, 4
    mov inventory[si + 3], bl
    add inv_count, 4
    prnt_str bwep1
    prnt_str temp
    prnt_str bwep2
    prnt_str invent
    jmp inv_done

    inv_necro:
    mov bl, magic_elixir
    mov inventory[si], bl
    mov bl, curse_charm
    mov inventory[si + 1], bl
    mov bl, 5
    mov inventory[si + 2], bl
    mov bl, 6
    mov inventory[si + 3], bl
    add inv_count, 4
    prnt_str nwep1 
    prnt_str temp 
    prnt_str nwep2 
    prnt_str invent
    jmp inv_done

    inv_rever:
    mov bl, holy_water
    mov inventory[si], bl
    mov bl, 7
    mov inventory[si + 1], bl
    mov bl, 8
    mov inventory[si + 2], bl
    add inv_count, 3
    prnt_str rwep1 
    prnt_str temp 
    prnt_str rwep2 
    prnt_str invent
    jmp inv_done
    
    inv_done:
endm

add_item macro item             ;add new item to inventory array
    local full, wrk_dne
    newline
    mov al, item
    mov bl, inv_count
    mov bh, 00h
    cmp bl, 15
    jge full
    mov inventory[bx], al
    inc inv_count
    mov al, item
    call match_id_str_item
    prnt_ptr match_item
    prnt_str invent
    jmp wrk_dne
    full:
    prnt_str inv_full
    wrk_dne:
endm
    
use_item macro idx               ;take chosen item's index
    push_all                     ;remove it from inv
    newline                      ;left shift remaining items
    mov bh, 0                    ;unless item is holy water
    mov bl, idx                  ;add item's effect from a proc
    cmp bl, inv_count
    jg ui_done                
    mov bh, 0
    mov si, bx
    mov al, inventory[si - 1]
    call add_item_effect    
    cmp al, holy_water
    je ui_done                 

    
    mov cl, inv_count
    mov ch, 0                                     

    ui_shift_loop:
    cmp si, cx
    jge ui_shift_end          
    mov dl, inventory[si]
    mov inventory[si - 1], dl
    inc si
    jmp ui_shift_loop

    ui_shift_end:
    mov inventory[si - 1], '$'
    dec inv_count              

    ui_done:    
    call display_status
    pop_all
endm
    
add_status_effect macro stid, id1, s_ptr
    local brn, bld, psn, ifct, done_status, enemy, exit_asmacro
    push bx
    newline                ;update the status pointer and id
    mov bl, id1
    mov bh, stid
    cmp stid, 1
    je brn
    cmp stid, 2
    je bld
    cmp stid, 3
    je psn
    cmp stid, 5
    je ifct
    jmp exit_asmacro 
    
    brn:
    mov s_ptr, offset burn
    jmp done_status
    
    bld:
    mov s_ptr, offset bleed
    jmp done_status
    
    psn:
    mov s_ptr, offset poison
    jmp done_status
    
    ifct:
    mov s_ptr, offset infect
    
    done_status:
    cmp bl, p_id
    jne enemy
    cmp p_stid, bh
    je exit_asmacro
    mov p_stid, bh
    prnt_str player
    prnt_str temp5
    prnt_ptr s_ptr
    newline
    jmp exit_asmacro
    
    enemy:
    cmp e_stid, bh
    je exit_asmacro
    mov e_stid, bh
    prnt_ptr e_name
    prnt_str temp5
    prnt_ptr s_ptr
    newline 
    
    exit_asmacro:
    pop bx
    newline 
    
endm


set_enemy macro id            ;make a copy of enemy stats for combat
    push_all
    cmp id, 6
    je set_filth
    cmp id, 7
    je set_hollow
    cmp id, 8
    je set_choir
    jmp set_done

    set_filth:
    mov e_name, offset filth
    mov e_spec, offset f_spec
    mov e_id, 6
    mov al, f_health
    mov e_health, al
    mov al, f_stamina 
    mov e_stamina, al
    mov al, f_attack
    mov e_attack, al
    mov al, f_defense
    mov e_defense, al
    mov al, f_speed
    mov e_speed, al
    mov al, f_loot1
    mov e_loot1, al
    mov al, f_loot2
    mov e_loot2, al
    mov e_mov1, offset fmov1
    mov e_mov2, offset fmov2
    mov em_id1, 9
    mov em_id2, 10
    mov al, f_dmg1
    mov e_dmg1, al
    mov al, f_dmg2
    mov e_dmg2, al
    mov e_msg1, offset f_msg1
    mov e_msg2, offset f_msg2
    mov e_choice, 55
    jmp set_done

    set_hollow:
    mov e_name, offset hollow
    mov e_spec, offset h_spec
    mov e_id, 7
    mov al, h_health
    mov e_health, al
    mov al, h_stamina 
    mov e_stamina, al
    mov al, h_attack
    mov e_attack, al
    mov al, h_defense
    mov e_defense, al
    mov al, h_speed
    mov e_speed, al
    mov al, h_loot1
    mov e_loot1, al
    mov al, h_loot2
    mov e_mov1, offset hmov1
    mov e_mov2, offset hmov2
    mov em_id1, 11
    mov em_id2, 12
    mov al, h_dmg1
    mov e_dmg1, al
    mov al, h_dmg2
    mov e_dmg2, al
    mov e_msg1, offset h_msg1
    mov e_msg2, offset h_msg2
    mov e_choice, 60
    jmp set_done

    set_choir:
    mov e_name, offset choir
    mov e_spec, offset c_spec
    mov e_id, 8
    mov al, c_health
    mov e_health, al
    mov al, c_stamina 
    mov e_stamina, al
    mov al, c_attack
    mov e_attack, al
    mov al, c_defense
    mov e_defense, al
    mov al, c_speed
    mov e_speed, al
    mov al, c_loot1
    mov e_loot1, al
    mov al, c_loot2
    mov e_mov1, offset cmov1
    mov e_mov2, offset cmov2
    mov em_id1, 13
    mov em_id2, 14
    mov al, c_dmg1
    mov e_dmg1, al
    mov al, c_dmg2
    mov e_dmg2, al
    mov e_msg1, offset c_msg1
    mov e_msg2, offset c_msg2
    mov e_choice, 50
    jmp set_done

    set_done:
    mov e_stid, 0
    mov e_sp, 0
    pop_all
endm

choose_mov macro               ;give user a choice to select move
    push_all                   ;skip turn or cheat
    mov bl, p_stamina     
    cmp bl, min_stamina
    jge can_attack
    prnt_str no_attack   
    can_attack:
    newline
    mov cl, m_id1
    mov dl, m_id2
    prnt_str mchoice
    cm_prompt:
    newline
    mov ah, 01h
    int 21h
    cmp al, 'l'
    je cheat_on              
    cmp al, '1'
    je valid1
    cmp al, '2'
    je valid2
    cmp al, '3'
    je valid3
    cmp al, 1bh
    je valid_menu
    newline
    prnt_str invalid
    jmp cm_prompt
    
    cheat_on:
    mov cheat, 1
    jmp cm_done
    
    valid1:
    cmp req1, bl
    jg not_enough
    jmp id_calc
     
    valid2:
    cmp req2, bl
    jg not_enough
    jmp id_calc
    
    valid3:
    mov chosen, 0
    jmp cm_done
    
    valid_menu:
    call display_menu
    call press_enter
    mov bl, p_stamina
    prnt_str mchoice
    jmp cm_prompt
        
    id_calc:
    sub al, 30h             
    mov ch, al              
    mov al, p_id              
    dec al                 
    mov bl, 2
    mul bl                 
    add ch, al              

    cmp ch, m_id1
    je cm_use1
    mov chosen, dl
    jmp cm_done

    cm_use1:
    mov chosen, cl
    jmp cm_done
    
    not_enough:
    prnt_str err1
    prnt_ptr mpmsg
    prnt_str err2
    newline
    jmp cm_prompt
    
    cm_done:
    pop_all
endm
                              
clear_screen proc           ;free up the display screen conditionally
    push_all
    
    mov ah, 06h        
    mov al, 00h          
    mov bh, 07h        
    mov cx, 0000h          
    mov dx, 174fh
    cmp intro_played, 0
    jz no
    dec dh
    cmp in_combat, 0
    jz no
    mov dh, 12h
    no:
    int 10h
    mov ah, 02h       
    mov bh, 00h         
    mov dx, 0000h       
    int 10h
    
    pop_all
    ret    
clear_screen endp
                             
press_enter proc             ;a buffer to combat limited display space
    newline
    prnt_str enter_prompt
    enterkey_loop:
    mov ah, 01h
    int 21h
    cmp al, 0Dh
    jne enterkey_loop
    call clear_screen
    ret
press_enter endp

attack proc                  ;apply effect of chosen move
    push_all                 ;al has move id
    newline
    mov bl, al
    call match_id_str_mov
    mov ah, 0h
    mov cl, 2                ;check if id is even or odd
    div cl                   ;odd = attacker's 1st move
    cmp bl, 9                ;even = attacker's 2nd move
    jl player_attacks
       
    prnt_ptr e_name
    prnt_str temp2
    prnt_ptr match_mov
    newline
    randomize random
    cmp random, 30
    jle attack_missed
    cmp ah, 0
    je emov2_used
    mov dl, e_dmg1    
    prnt_ptr e_msg1
    jmp e_dmgcal
    
    emov2_used:
    prnt_ptr e_msg2
    mov dl, e_dmg2
    
    e_dmgcal:             ;dmg_out = (attack*base dmg)/defense
    mov al, e_attack      ;attack and dmg belong to attacker
    mul dl                ;defense belongs to the one being attacked
    mov cl, p_defense
    div cl
    cmp bl, 9
    je swarm_burst 
    cmp bl, 10
    je gnawing_tide 
    cmp bl, 11
    je flagellant
    cmp bl, 12
    je martyr_wail
    cmp bl, 13
    je buzzing_chorus
    jmp false_benedict
    
    swarm_burst:
    cmp p_health, al
    jbe set_to_zero_p
    sub p_health, al
    randomize random
    cmp random, 40
    jge attack_done
    mov temp6, 3
    add_status_effect temp6, p_id, p_sptr
    jmp attack_done
    
    gnawing_tide:
    mov e_sp, 1
    cmp p_health, al
    jbe set_to_zero_p
    sub p_health, al
    jmp attack_done
    
    flagellant:
    cmp p_health, al
    jbe set_to_zero_p
    sub p_health, al
    randomize random
    cmp random, 50
    jge attack_done    
    mov temp6, 2
    add_status_effect temp6, p_id, p_sptr
    jmp attack_done
    
    martyr_wail:
    mov e_sp, 2
    cmp p_stamina, al
    jbe reset_stam
    sub p_stamina, dl
    jmp attack_done
    
    reset_stam:
    mov p_stamina, 0
    jmp attack_done
    
    buzzing_chorus:
    mov e_sp, 3
    sub p_speed, 2
    cmp p_speed, 3
    jge attack_done
    mov p_speed, 3 
    jmp attack_done
    
    false_benedict:
    cmp p_health, al
    jbe set_to_zero_p
    sub p_health, al
    randomize random
    cmp random, 60
    jge attack_done
    mov temp6, 1
    add_status_effect temp6, p_id, p_sptr    
    jmp attack_done        
    
    player_attacks:
    cmp bl, 0
    je attack_done
    prnt_str player
    prnt_str temp2
    prnt_ptr match_mov
    newline
    randomize random
    cmp random, 30
    jle attack_missed
    cmp ah, 0
    je pmov2_used
    mov dl, m_dmg1
    mov dh, req1
    prnt_ptr p_msg1
    jmp p_dmgcal
    
    pmov2_used:
    prnt_ptr p_msg2
    mov dl, m_dmg2
    mov dh, req2
    
    p_dmgcal:  
    cmp bl, 2
    je run_away
    cmp bl, 6
    je run_away
    mov al, p_attack
    mul dl
    mov cl, e_defense
    div cl
    cmp e_health, al
    jbe set_to_zero_e
    sub e_health, al
    cmp p_stamina, dh
    jbe reset_stam
    sub p_stamina, dh
    cmp bl, 1
    je wflurry
    cmp bl, 4
    je hcleave
    cmp bl, 6
    je dtouch
    cmp bl, 8
    je exor          
    jmp attack_done
    
    wflurry:
    mov temp6, 5
    add_status_effect temp6, e_id, e_sptr
    jmp attack_done
    
    hcleave:
    mov temp6, 2
    add_status_effect temp6, e_id, e_sptr
    jmp attack_done
    
    dtouch:
    mov temp6, 3
    add_status_effect temp6, e_id, e_sptr
    jmp attack_done    
                   
    exor:
    mov temp6, 1
    add_status_effect temp6, e_id, e_sptr
    jmp attack_done 
        
    run_away:
    mov run_flag, 1
    cmp p_stamina, dh
    jbe reset_stam
    sub p_stamina, dh
    jmp attack_done
       
    set_to_zero_p:
    mov p_health, 0
    jmp attack_done
    
    set_to_zero_e:
    mov e_health, 0
    cmp p_stamina, dh
    jbe reset_stam
    sub p_stamina, dh
    jmp attack_done
    
    attack_missed:
    prnt_ptr match_mov
    prnt_str temp3
    
    attack_done:
    pop_all
    call display_status
    ret
attack endp

combat proc              ;handle combat between player and enemy
    push_all             ;reverend has a chance to instakill
    mov in_combat, 1     ;can cheat to skip combat
    set_enemy ah         ;al = p_id, ah = enemy id
    call display_status
    prnt_str com_int
    prnt_ptr e_name
    call display_moves
    newline
    
    cmp al, 4
    jne combat_loop
    randomize random
    cmp random, 20
    jle revspec
    
    combat_loop:
    cmp p_stid, 0
    je check_enemy
    prnt_str player
    prnt_str temp5
    prnt_ptr p_sptr
    prnt_str temp7
    sub p_health, 3
    call display_status
    
    check_enemy:
    newline
    cmp e_stid, 0
    je check_spec
    prnt_ptr e_name
    prnt_str temp5
    prnt_ptr e_sptr
    prnt_str temp7
    sub e_health, 3
    
    check_spec:
    cmp e_sp, 0
    je no_status
    newline
    prnt_ptr e_name
    prnt_ptr e_spec    
    cmp e_sp, 1
    je e_heal
    jmp no_status
    e_heal:
    add e_health, 3       
    

    no_status:
    newline
    cmp e_health, 0
    je battle_won
    cmp p_health, 0
    je battle_lost
    choose_mov
    cmp cheat, 1
    je battle_won
    mov cl, e_speed
    cmp p_speed, cl
    jge player_first

    enemy_first:
    randomize random
    mov ch, e_choice
    cmp random, ch
    jle use_mov1
    mov al, em_id2
    call attack
    cmp p_health, 0
    je battle_lost
    jmp player_2nd

    use_mov1:
    mov al, em_id1
    call attack
    cmp p_health, 0
    je battle_lost
    
    player_2nd:
    cmp p_health, 0
    je battle_lost
    mov al, chosen
    call attack
    cmp run_flag, 1
    je flee
    call press_enter
    jmp combat_loop

    player_first:    
    mov al, chosen
    call attack
    cmp run_flag, 1
    je flee
    cmp e_health, 0
    je battle_won
    
    randomize random
    mov ch, e_choice
    cmp random, ch
    jle use_mov1_2nd
    mov al, em_id2
    call attack
    cmp p_health, 0
    je battle_lost
    call press_enter
    jmp combat_loop
    
    use_mov1_2nd:
    mov al, em_id1
    call attack
    cmp p_health, 0
    je battle_lost
    call press_enter
    jmp combat_loop
    
    battle_won:
    mov cheat, 0
    newline
    prnt_ptr e_name
    prnt_str com_lost
    mov dl, ' '
    mov ah, 02h
    int 21h
    prnt_str player
    prnt_str com_won
    newline
    prnt_str drop
    newline    
    add_item e_loot1
    add_item e_loot2
    call press_enter
    jmp end_combat

    battle_lost:
    prnt_str player
    prnt_str com_lost
    mov in_combat, 0
    mov intro_played, 0
    prnt_str any_prompt2
    mov ah, 01h
    int 21h
    call clear_screen
    prnt_str gover_msg
    newline
    prnt_str dead
    call clear_screen    
    call start_screen
    jmp end_combat
    
    revspec:
    newline
    prnt_str holyp
    jmp battle_won
    
    flee:
    newline
    prnt_str run_msg
    mov run_flag, 0
    call press_enter

    end_combat:
    newline
    mov in_combat, 0
    mov ch, cap_stamina
    mov p_stamina, ch
    call display_status
    pop_all
    ret
combat endp

display_menu proc      ;a menu screen showing inventory, stats, ctrls and a quit option
    push_all
    menu_loop:
    call clear_screen
    prnt_str menu_msg
    newline
    prnt_str menu_prompt
    mov ah, 01h
    int 21h
    call clear_screen
    cmp al, 1bh
    je return
    cmp al, '4'
    jg inv_menu
    je quit_game
    cmp al, '1'
    jl inv_menu
    je view_inv
    cmp al, '2'
    je view_stats
    jmp view_ctrls
    
    return:
    pop_all
    ret
    
    inv_menu:
    prnt_str invalid
    jmp menu_loop
    
    quit_game:
    prnt_str quit_confirm
    mov ah, 01h
    int 21h
    cmp al, 0Dh
    jne menu_loop
    mov intro_played, 0
    call clear_screen
    prnt_str exit_msg
    call clear_screen
    call start_screen
    
    view_inv:
    call display_inventory
    jmp menu_loop
    
    view_stats:
    call display_stats
    call press_enter
    jmp menu_loop    
    
    view_ctrls:
    prnt_str ctrl_msg
    newline    
    prnt_str any_prompt2
    mov ah, 01h
    int 21h
    jmp menu_loop   
display_menu endp

display_stats proc       ;display the stats other than health, stamina and status
    push_all
    
    newline
    prnt_str nph
    prnt_str player
    
    newline
    prnt_str aph
    mov cl, p_attack
    mov bl, 2
    call prnt_num
    
    newline
    prnt_str dph
    mov cl, p_defense
    mov bl, 2
    call prnt_num
    
    newline
    prnt_str sph
    mov cl, p_speed
    mov bl, 2
    call prnt_num
    newline
    call display_moves
    pop_all
    ret
display_stats endp

display_inventory proc   ;print the items in the array who hold item it 
    push_all             ;so we first match the ids to corresponding item
    start_inv:           ;then print it sequentially
    newline
    prnt_str player
    prnt_str inv_msg
    cmp inv_count, 0
    je di_empty
    mov si, 0             

    di_loop:
    mov cx, si
    inc cl
    mov bl, 2               
    call prnt_num     

    mov dl, '.'
    mov ah, 02h
    int 21h
    mov dl, ' '
    mov ah, 02h
    int 21h

    mov al, inventory[si]
    call match_id_str_item
    prnt_ptr match_item
    newline
    inc si
    mov bx, 0
    mov bx, si
    cmp bl, inv_count
    jl di_loop
    jmp di_done

    di_empty:
    prnt_str empty_msg
    call press_enter
    jmp exit_dproc

    di_done:
    prnt_str select_item
    mov ah, 01h
    int 21h
    cmp al, 1bh
    je exit_dproc
    sub al, 30h
    cmp al, inv_count
    jg invalid_item
    cmp al, 0
    je invalid_item 
    newline
    use_item al
    call clear_screen
    jmp start_inv
    
    invalid_item:
    prnt_str invalid
    jmp di_done
    
    exit_dproc:
    pop_all
    ret
display_inventory endp

display_status proc   ;show health, stamina and status at the bottom
    mov ah, 03h       ;take cursor back to its prev place
    mov bh, 0
    int 10h
    push_all
    
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h
    mov dx, 1700h
    int 10h
    
    prnt_str ph2
    prnt_str hpmsg
    mov cl, p_health
    mov bl, 3
    call prnt_num
    prnt_str ph2
    prnt_ptr mpmsg
    mov dl, ':'
    mov ah, 02h
    int 21h
    mov dl, ' '
    mov ah, 02h
    int 21h
    mov cl, p_stamina
    mov bl, 2
    call prnt_num
    prnt_str ph2
    prnt_str stamsg
    prnt_ptr p_sptr
        
    pop_all
    mov ah, 02h
    mov bh, 0
    int 10h
    ret    
display_status endp

display_moves proc  ;match move's id to corresponding string and
    mov ah, 03h     ;display it near the bottom
    mov bh, 0
    int 10h
    push_all
    
    mov ah, 03
    int 10h
    mov ah, 02h
    mov bh, 00h
    mov dx, 1300h
    int 10h

    prnt_str player
    prnt_str moves_msg
    newline
    prnt_str one
    prnt_ptr p_move1

    mov ah, 03h
    mov bh, 0
    int 10h
    mov ah, 02h
    mov bh, 0
    mov dl, 40          
    int 10h
    prnt_str two
    prnt_ptr p_move2
    newline

    prnt_str rqmsg
    mov cl, req1
    mov bl, 2
    call prnt_num

    
    mov ah, 03h
    mov bh, 0
    int 10h
    mov ah, 02h
    mov bh, 0
    mov dl, 40
    int 10h
    prnt_str rqmsg
    mov cl, req2
    mov bl, 2
    call prnt_num
    newline

    pop_all
    mov ah, 02h
    mov bh, 0
    int 10h
    ret
display_moves endp

match_id_str_item proc   ;helper to match item ids
    cmp al, 1            ;al has id
    je mid_jwep1
    cmp al, 2
    je mid_jwep2
    cmp al, 3
    je mid_bwep1
    cmp al, 4
    je mid_bwep2
    cmp al, 5
    je mid_nwep1
    cmp al, 6
    je mid_nwep2
    cmp al, 7
    je mid_rwep1
    cmp al, 8
    je mid_rwep2
    cmp al, laughing_gas
    je mid_lgas
    cmp al, smoke_bomb
    je mid_sbomb
    cmp al, heal_potion
    je mid_hp
    cmp al, mega_potion
    je mid_mp
    cmp al, magic_elixir
    je mid_melixir
    cmp al, curse_charm
    je mid_ccharm
    cmp al, holy_water
    je mid_hwater
    jmp mid_done

    mid_jwep1:
    mov match_item, offset jwep1
    jmp mid_done
    
    mid_jwep2:
    mov match_item, offset jwep2
    jmp mid_done
    
    mid_bwep1:
    mov match_item, offset bwep1
    jmp mid_done
    
    mid_bwep2:
    mov match_item, offset bwep2
    jmp mid_done
    
    mid_nwep1:
    mov match_item, offset nwep1
    jmp mid_done
    
    mid_nwep2:
    mov match_item, offset nwep2
    jmp mid_done
    
    mid_rwep1:
    mov match_item, offset rwep1
    jmp mid_done
    
    mid_rwep2:
    mov match_item, offset rwep2
    jmp mid_done
    
    mid_lgas:
    mov match_item, offset lgstr
    jmp mid_done
    
    mid_sbomb:
    mov match_item, offset sbstr
    jmp mid_done
    
    mid_hp:
    mov match_item, offset hpstr
    jmp mid_done
    
    mid_mp:
    mov match_item, offset mpstr
    jmp mid_done
    
    mid_melixir:
    mov match_item, offset mestr
    jmp mid_done
    
    mid_ccharm:
    mov match_item, offset chstr
    jmp mid_done
    
    mid_hwater:
    mov match_item, offset hwstr

    mid_done:
    ret
match_id_str_item endp

match_id_str_mov proc   ;helper to match move ids
    cmp al, 1           ;al has id
    je mm_jmov1
    cmp al, 2
    je mm_jmov2
    cmp al, 3
    je mm_bmov1
    cmp al, 4
    je mm_bmov2
    cmp al, 5
    je mm_nmov1
    cmp al, 6
    je mm_nmov2
    cmp al, 7
    je mm_rmov1
    cmp al, 8
    je mm_rmov2
    cmp al, 9
    je mm_fmov1
    cmp al, 10
    je mm_fmov2
    cmp al, 11
    je mm_hmov1
    cmp al, 12
    je mm_hmov2
    cmp al, 13
    je mm_cmov1
    cmp al, 14
    je mm_cmov2
    jmp mm_done

    mm_jmov1:
    mov match_mov, offset jmov1
    jmp mm_done
    mm_jmov2:
    mov match_mov, offset jmov2
    jmp mm_done

    mm_bmov1:
    mov match_mov, offset bmov1
    jmp mm_done
    mm_bmov2:
    mov match_mov, offset bmov2
    jmp mm_done

    mm_nmov1:
    mov match_mov, offset nmov1
    jmp mm_done
    mm_nmov2:
    mov match_mov, offset nmov2
    jmp mm_done

    mm_rmov1:
    mov match_mov, offset rmov1
    jmp mm_done
    mm_rmov2:
    mov match_mov, offset rmov2
    jmp mm_done

    mm_fmov1:
    mov match_mov, offset fmov1
    jmp mm_done
    mm_fmov2:
    mov match_mov, offset fmov2
    jmp mm_done

    mm_hmov1:
    mov match_mov, offset hmov1
    jmp mm_done
    mm_hmov2:
    mov match_mov, offset hmov2
    jmp mm_done

    mm_cmov1:
    mov match_mov, offset cmov1
    jmp mm_done
    mm_cmov2:
    mov match_mov, offset cmov2
    jmp mm_done

    mm_done:
    ret
match_id_str_mov endp

prnt_num proc      ;print upto 3 digits, cl has num, bl has digit
    push_all
    mov ch, 00h
    mov ax, cx
    mov dx, 0
    cmp bl, 03h
    je dig3
    
    dig2:
    mov bl, 10
    div bl                 
    add al, 30h
    mov ch, ah           
    mov dl, al
    mov ah, 02h
    int 21h
    add ch, 30h            
    mov dl, ch
    mov ah, 02h
    int 21h
    jmp num_printed
    
    dig3:
    mov bl, 100
    div bl
    mov cx, ax            
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h
    
    mov al, ch        
    mov ah, 0
    mov bl, 10
    div bl            
    add al, 30h
    mov ch, ah
    mov dl, al
    mov ah, 02h
    int 21h

    add ch, 30h       
    mov dl, ch
    mov ah, 02h
    int 21h
    
    num_printed:
    pop_all
    ret            
prnt_num endp

add_item_effect proc   ;al has item id
    push_all
    mov cl, cap_health
    mov ch, cap_stamina
    prnt_str player
    prnt_str temp2
    
    cmp al, 9
    jl not_here
    cmp al, heal_potion
    je ae_heal
    cmp al, mega_potion
    je ae_mega
    cmp al, magic_elixir
    je ae_melixir
    cmp al, curse_charm
    je ae_ccharm
    cmp al, laughing_gas
    je ae_lgas
    cmp al, smoke_bomb
    je ae_sbomb
    cmp al, holy_water
    je ae_hwater
    jmp ae_done       
            
    not_here:
    call match_id_str_item
    prnt_ptr match_item
    newline
    prnt_str oops
    
    jmp ae_done
    ae_heal:
    prnt_str hpstr
    add p_health, 30
    cmp p_health, cl
    jle ae_done
    mov p_health, cl
    jmp ae_done

    ae_mega:
    prnt_str mpstr
    mov p_health, cl         
    mov p_stamina, ch
    mov p_stid, 0
    newline
    prnt_str player
    prnt_str temp8
    prnt_str temp5
    prnt_ptr p_sptr
    mov p_sptr, offset defst        
    jmp ae_done

    ae_melixir:
    prnt_str mestr
    cmp p_id, 3
    je nworks1
    newline
    prnt_str nothing
    newline
    jmp ae_done
    nworks1:
    add p_attack, 10          
    add p_stamina, 20
    jmp ae_done

    ae_ccharm:
    prnt_str chstr
    cmp p_id, 3
    je nworks2
    mov p_defense, 1
    sub p_health, 25
    jmp ae_done
    nworks2:
    add p_defense, 15         
    jmp ae_done

    ae_lgas:
    prnt_str lgstr
    cmp p_id, 1
    je jworks1
    prnt_str temp9
    sub p_attack, 5
    cmp p_speed, 5
    jbe speed_cap           
    sub p_speed, 5           
    jmp ae_done
    speed_cap:
    mov p_speed, 3
    jmp ae_done
    jworks1:
    add p_attack, 15       
    add p_speed, 5         
    sub p_defense, 5       
    jmp ae_done

    ae_sbomb:
    prnt_str sbstr
    add p_speed, 15           
    jmp ae_done

    ae_hwater:
    prnt_str hwstr
    add p_health, 10
    cmp p_health, cl
    jg holy_cap1
    add p_stamina, 20
    cmp p_stamina, ch
    jg holy_cap2
    add p_defense, 5          
    jmp ae_done
    
    holy_cap1:
    mov p_health, cl
    add p_stamina, 20
    cmp p_stamina, ch
    jg holy_cap2
    add p_defense, 5
    jmp ae_done
    
    holy_cap2:
    mov p_stamina, ch
    add p_defense, 5
    
    ae_done:
    newline
    pop_all
    ret     
add_item_effect endp
    
enter_name proc     ;stores name to player array with max size 10 
    push_all
    prnt_str name_prompt  ;support backpeddling when ESC is pressed         
    prnt_str ph
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h         
    mov dl, 0ch       
    int 10h
    mov ch, 0
    mov si, 0
    name_loop:
    mov ah, 01h
    int 21h
    cmp al, 0dh
    je early_exit
    cmp al, 1bh
    jne no_btrack

    cmp si, 0
    je stay_here    
    dec si
    dec ch
    push cx
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h
    sub dl, 03h
    int 10h
    pop cx
    jmp name_loop
     
    no_btrack:
    mov player[si], al
    inc ch
    inc si
    mov dl, ' '
    mov ah, 02h
    int 21h
    cmp ch, 10
    jl name_loop
    
    early_exit:
    add ch, ch
    mov bl, ch
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h
    mov dl, bl                 
    add dl, 0ch      
    int 10h
    clean:
    mov dl, ' '
    mov ah, 02h
    int 21h
    inc bl
    mov player[si], '$'
    cmp bl, 21
    jl clean
    
    end_name:
    newline
    pop_all
    ret

    stay_here:
    push cx
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h
    sub dl, 01h
    int 10h
    pop cx
    jmp name_loop    
enter_name endp   

start_screen proc    ;show the options to start game, check ctrls or quit
    push_all         ;which terminates program
    game_loop:
    prnt_str stgm
    newline
    prnt_str strt_chce
    invalid_chloop:
    mov ah, 01h
    int 21h
    cmp al, '3'
    jg ginvalid
    je qgame
    cmp al, '1'
    jl ginvalid
    je lessgo
    jmp view_ctrl
    
    lessgo:
    call clear_screen
    char_select
    call clear_screen
    jmp return_main
    
    ginvalid:
    newline
    prnt_str ginv_msg
    jmp invalid_chloop
    
    view_ctrl:
    call clear_screen
    prnt_str ctrl_msg
    newline    
    prnt_str any_prompt2
    mov ah, 01h
    int 21h
    call clear_screen
    jmp game_loop
    
    qgame:
    call clear_screen
    prnt_str exit_msg
    mov ax, 4c00h               
    int 21h
    
    return_main:
    pop_all
    ret    
start_screen endp       

main proc
    mov ax, @data
    mov ds, ax
        
    prnt_str game_title
   
    mov ah, 03h
    mov bh, 00h
    int 10h
    mov ah, 02h       
    mov dx, 1715h
    int 10h    
    prnt_str credit
    
    mov ah, 03h
    int 10h
    mov ah, 02h       
    mov bh, 00h
    mov dx, 1220h
    int 10h        
    prnt_str any_prompt
    
    mov ah, 01h
    int 21h
    call clear_screen
    call start_screen
    
    scene1:
    prnt_str scene1a    
    call press_enter
    scene1enter:
    prnt_str scene1b
    newline
    cmp p_id, 3
    je special
    prnt_str scene1_ch
    newline
    jmp no_special
    
    special:
    prnt_str n_spec
    prnt_str scene1_ch
    prnt_str n_choice
    newline
    
    no_special:
    prnt_str mchoice
    mov ah, 01h
    int 21h
    cmp al, '1'
    je scene_filth
    cmp al, '2'
    je scene_stairs
    cmp al, 1bh
    je menu1
    cmp p_id, 3
    je extra_choice
    newline
    prnt_str invalid
    call clear_screen
    jmp scene1enter

    extra_choice:
    cmp al, '3'
    je n_special
        
    menu1:
    call display_menu
    call display_status
    jmp scene1enter
    
    menu2:
    call display_menu
    call display_status
    jmp scene2
    
    scene_stairs:
    call clear_screen
    randomize random
    cmp random, 50
    jl bad_luck
    prnt_str stairs1
    jmp stairs_end
    
    bad_luck:
    prnt_str stairs2
    sub p_health, 10
    call display_status    
    
    stairs_end:
    newline
    newline
    prnt_str haha
    call press_enter
    jmp scene_filth

    n_special:
    call clear_screen
    prnt_str idea
    call press_enter
    jmp scene2
    
    scene_filth:
    call clear_screen
    prnt_str f_intro1
    call press_enter
    prnt_str f_intro2
    call press_enter
    mov al, p_id
    mov ah, f_id
    call combat
    
    scene2:
    call clear_screen
    prnt_str scene2a
    newline
    prnt_str mchoice
    mov ah, 01h
    int 21h
    cmp al, '1'
    je scene_hollow
    cmp al, '2'
    je scene_choir
    cmp al, 1bh
    je menu2
    newline
    prnt_str invalid
    jmp scene2
    
    scene_hollow:
    call clear_screen
    prnt_str h_intro1
    call press_enter
    prnt_str h_intro2
    call press_enter
    mov al, p_id
    mov ah, h_id
    call combat
    jmp end_game
    
    scene_choir:
    call clear_screen
    prnt_str c_intro1
    call press_enter
    prnt_str c_intro2
    call press_enter
    mov al, p_id
    mov ah, c_id
    call combat
    
    end_game:
    call clear_screen
    prnt_str end_demo
    mov intro_played, 0
    prnt_str any_prompt2
    mov ah, 01h
    int 21h
    call clear_screen   
    
    mov ax, 4c00h               
    int 21h

main endp
    end main