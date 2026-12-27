"""The full voiced script. SPOILERS throughout. Writes script.json (used by the voice forge and by the game's subtitles)."""
import json, os
S = """
in1 callum There's a frequency nobody uses. Sixteen point four. The coastguard let it die in the seventies.
in2 callum I keep a set tuned to it, on the boat. She liked the hiss. Said it sounded like the sea thinking.
in3 callum Three years after we buried an empty box, | it stopped hissing.
in4 nellradio Daddy? | It's dark. | I found the stairs.
in5 callum Skerrow Abbey. Forty-four years under the water. That's where I lost her. | So that's where I'm going.
in6 callum One line. One lamp. One hour of air.
in7 nellradio Daddy? | There's somebody knocking.
ab1 callum The nave's dry. | We're forty feet down. It shouldn't be dry.
ab2 nellradio You came the long way. | I can hear your boots.
ab3 callum Nell? | Nell, keep talking. I'm coming to you.
ab4 nellradio Shh. | He listens when you shout.
ab5 callum Christ. | Forty-four years dead, and he's still wet.
ab6 callum They're drowned. They're all drowned. | And they're walking.
ab7 callum Three knocks are grief. | Do not answer.
ab8 callum It all went quiet. | Like the moment before you hit the water.
ab9 callum What in God's name is that?
ab10 nellradio Don't let it touch you. | It wants to take you away from me.
ab11 callum A door. | At the bottom of a church.
ab12 devil You asked so loudly, Callum.
ab13 callum Somebody's still ringing the bell.
ab14 callum This water's warm. | Why is it warm?
an1 anselm Breathe. | If it helps.
an2 anselm You came in by the Low Door. No one does that twice. | I am Anselm. I keep the lamp.
an3 callum I'm looking for my daughter.
an4 anselm Of course you are. | Nobody ever came down here looking for nothing.
an5 anselm This place is fed by weeping. We call it the Dread. What the living cannot carry runs down to us, and it rises. | It has been rising for nine hundred years.
an6 anselm At the bottom there is one who answers. He will not lie to you. Remember that. | It is the worst thing about him.
an7 anselm The Abbot. | He taught me to read. | Thank you.
an8 anselm It built you a house? | Then it has been listening to you for a very long time.
an9 anselm The Raft had my brothers in it. | They only wanted somebody to hold.
an10 anselm Every prayer in that church was answered. | That is why it burns.
an11 anselm Sit with me. | I have let you believe a thing, because I was tired.
an12 anselm I needed someone who would not leave. A man who has lost everything does not leave. | God forgive me. I was glad when I saw you.
an13 anselm When the door knocks, Callum, you will want to open it. | You will have the best reason in the world.
an14 anselm The tall one? With the rope? | It is not one of his. | I have never known whose it is.
an15 anselm Go gently. The stairs remember feet.
an16 anselm Seventy-one years I have trimmed this wick. | You learn to be afraid of draughts.
an17 anselm If you hear someone you love, stop your ears. | If you cannot, count the words. He never wastes one.
md1 maud Maud. I fix things. | You look like a thing.
md2 maud Bring me iron, bone, and whatever leaks out of them. | I'll make you something ugly.
md3 maud Your gun's fine for rats. | These aren't rats.
md4 maud Cut them open, or stare at them long enough. Same thing. Write it down, and that's research.
md5 maud You smell of bell.
md6 maud Nobody down here is ever short of breath. Have you noticed? | Think about that when you're not being shot at.
md7 maud Found your line down there, did you? Cut clean through. | Funny. | No. Not funny.
md8 maud The lamp's guttering. He won't say so. | Up seventy-one years, the old fool.
md9 maud Take this. It's the last thing I'll ever make. | Don't bring it back.
md10 maud That'll hurt somebody. Good.
md11 maud Don't say thank you. | It wasn't a kindness, it was a Tuesday.
md12 maud I was a gunsmith's daughter. Then I was a nun. Then I was a gunsmith again. God's got a sense of thrift.
os1 callum Thousands of them. | Stacked like firewood.
os2 monk Brother Cuthwin heard his wife at the door, and he answered. We walled him in on the Tuesday. | On the Wednesday, he knocked from the inside.
os3 nellradio There's bones that know songs down here. | Do you want to hear?
os4 abbot Who knocks? | Who knocks at my door?
os5 abbot I only wanted to hear him once!
os6 abbot Ring for the dead! | Ring for the dead! | Ring!
os7 abbot Brother? | Is that you?
os8 callum He opened the door for his brother. | I'd have done it too.
os9 devil You see? | They all had reasons.
os10 callum Those are soldiers. | What were soldiers doing down here?
os11 monk We carved the rule above every arch, so that no man could say he had not read it. | They read it. They wept. They opened it anyway.
ho1 callum This is my house.
ho2 callum The stairs are on the wrong side. | Somebody's built it from memory. | Not my memory.
ho3 nell Are you coming to get me? | You said you'd come to get me.
ho4 callum The clock's stopped. | Fourteen minutes past four. It's always fourteen minutes past four.
ho5 callum I was on the telephone. Ten minutes. | I was on the telephone, and she took the boat.
ho6 devil You kept her room. | So did I.
ho7 callum It's in the house. | It knows where the doors are.
ho8 nell Don't look at it, Daddy. | If you look at it, you'll stop loving me.
ho9 callum Father, thirty-eight. | The rest's burnt.
ho10 callum She used to count the stairs. Fourteen. | There were always fourteen.
ho11 callum This isn't the kitchen. | This was the kitchen.
ho12 nell Low, low, the water low, | down where all the lanterns go. | Count to three and close the door. | I won't knock here any more.
ho13 callum Not my house. Not my daughter's room. | Get out of my head.
ci1 callum Smell that? | That isn't hell. That's the harbour.
ci2 nellradio Everybody the sea took is here. | They're very kind. | They hold on to you.
ci3 callum The Margaret Rose. Lost with all hands in sixty-eight. | I dived her. I brought them up.
ci4 callum That's my line. Those are my knots. | I never came this way.
ci5 callum Something's moving under there. | Stay out of the black water.
ci6 raft Hold on. | Hold on to us!
ci7 raft Don't let go! | Don't you let go of her!
ci8 raft So cold. | You can let go now.
ci9 callum Her hand was so small. | I had it. I had hold of it.
ci10 devil And then you didn't. | Would you like to know whose hand opened?
ca1 callum God almighty.
ca2 devil He was never here. I only kept His letters. | Every prayer that was ever answered, Callum, came through me.
ca3 nellradio It's warm here. You'd like it. | You were always so cold.
ca4 callum You're not her.
ca5 devil Have I ever said I was?
ca6 monk We prayed for rain, and it rained for forty days. We prayed for it to stop. | Nothing has moved since.
ca7 cantor Holy. | Holy. | Holy. | Sing, little breath!
ca8 cantor Your daughter prayed for you! | Did you know?
ca9 cantor Every night! Every night! Every night!
ca10 cantor At last. | Silence.
ca11 callum Prayed for me? | Why would she pray for me?
wo1 callum It's breathing. | The whole place is breathing.
wo2 devil Grief is heavy. It must be rendered. Strained. Drawn into pipes. | I think you'll find the tone is lovely.
wo3 callum There are people in the pipes.
wo4 nellradio That's my song. | He's playing my song.
wo5 organist Do you hear how well she is tuned?
wo6 organist Twenty-seven years of weeping! | Listen to the sustain!
wo7 callum Twenty-seven? | It's been three.
wo8 organist The last note | is always a knock.
wo9 devil You have been a long time drowning, Callum. | Come and sit down.
do1 callum My kitchen. My table. | The sea's where the garden was.
do2 devil Sit down, Callum. | You must be tired.
do3 devil I have never lied to you. I said she was calling. She is. I said she was waiting. | She is.
do4 callum Where is she?
do5 devil On the other side of that door. | Where you left her.
do6 callum Then open it.
do7 devil I can't. I have never been able to. | It wants a hand that loves something. I do not have one. | You do.
do8 callum And if I say no?
do9 devil Then I shall have to be you.
do10 devil You held her up, and you went down. | Why would you want to forget a thing like that?
do11 devil Three knocks, Callum. | Who do you think is knocking?
do12 devil There. | It was never locked against me.
en1 nellgrown Dad? | Dad, it's me.
en2 nellgrown Take the rope. | Please come up.
en3 callum Nell? | You're... you're grown.
en4 nellgrown It's all right. It's been twenty-seven years. I come every year. | I've nearly had you so many times.
en5 callum The tall one. With the rope. | That was you.
en6 callum I let you go.
en7 nellgrown You pushed me up, Dad. You pushed me up. | I'm the one who let go.
en8 callum Nell. It's coming up behind me. | It's coming through.
en9 callum Get away from the door.
en10 nellgrown What? No. No, I've got you. I've got you!
en11 callum I love you. | Swim.
hd1 nellgrown Dad? | Dad, open the door.
hd2 nellgrown Please. | I came all this way.
hd3 nellgrown It's so cold out here. | Let me in.
hd4 nell Daddy? | It's dark.
hd5 nellgrown Low, low, the water low, | down where all the lanterns go.
hd6 nellgrown Count to three and close the door. | I won't knock here any more.
hd7 devil You will never know, of course. Whether that was her. | That is what a door is for.
hd8 callum Go up, Nell. | Go up.
fa1 fathom Dad, it's me.
fa2 fathom Take the rope.
fa3 fathom Please come up.
fa4 fathom Dad?
sh_spot1 shriven There! By the lamp!
sh_spot2 shriven He's breathing! Kill it!
sh_spot3 shriven Contact! Contact!
sh_lost1 shriven Where did he go?
sh_lost2 shriven Spread out. He bleeds like we did.
sh_flank1 shriven Flanking!
sh_flank2 shriven Go round! Go round!
sh_cover1 shriven Get down!
sh_cover2 shriven Taking cover!
sh_reload1 shriven Loading!
sh_reload2 shriven Cover me!
sh_gren1 shriven Censer out!
sh_gren2 shriven Smoke him out!
sh_down1 shriven Brother down!
sh_down2 shriven He killed Tobias!
sh_panic1 shriven What are you?
sh_panic2 shriven Fall back! Fall back to the door!
sh_hush1 shriven He's too fast!
sh_hush2 shriven I can't see him move!
sh_idle1 shriven Do you remember daylight?
sh_idle2 shriven I remember that it ended.
sh_idle3 shriven Keep your mask on. You'll smell yourself.
sh_idle4 shriven How long have we been down here?
sh_idle5 shriven Don't count. The last man who counted never stopped.
wh1 whisper Behind you.
wh2 whisper Callum.
wh3 whisper You let go.
wh4 whisper Let it in.
wh5 whisper She's so cold.
wh6 whisper Count to three.
wh7 whisper Open the door.
wh8 whisper Daddy.
wh9 whisper That isn't her.
wh10 whisper Look up.
tp1 tape Captain Hale, Royal Engineers. Fourth of March, nineteen seventy-one. The bishop says it's a door. The brigadier says it's a door. | Nobody will tell me why it needs forty men.
tp2 tape We have counted eleven hundred steps. My corporal says he heard his mother on the wire. | His mother is alive. She's in Hull.
tp3 tape The men have started calling themselves the Shriven. They've taken the masks from stores. There is no gas. I've checked. | They say it isn't for the gas.
tp4 tape I've worked out the water. It isn't seawater. It's salt, but it's warm. | We are drowning in what people cried.
tp5 tape We shot Private Lowe on Sunday. | He came back on Monday, and apologised.
tp6 tape If anyone finds this. Something tall walks the lower stair, with a rope. The men fire on it. It has never once hurt them. | I have begun to think we're wrong about it.
cb1 callum Empty.
cb2 callum That's one less.
cb3 callum Stay down.
cb4 callum Come on, then.
cb5 callum I need powder.
cb6 callum Not today.
cb7 callum Something's watching.
cb8 callum There's a draught behind this wall.
"""
L = [l.split(' ', 2) for l in S.strip().split('\n')]; assert len({l[0] for l in L}) == len(L)
H = os.path.dirname(os.path.abspath(__file__)); json.dump(L, open(H + '/script.json', 'w'), indent=0, ensure_ascii=False)
G = os.path.join(H, '../../game/data'); os.makedirs(G, exist_ok=True); N = {'nellradio': 'Nell (radio)', 'nellgrown': 'Voice at the door', 'devil': 'The Answerer', 'fathom': '', 'whisper': '', 'monk': "Monk's echo", 'tape': 'Capt. Hale (tape)', 'shriven': 'Shriven', 'raft': 'The Raft', 'abbot': 'The Abbot', 'cantor': 'The Cantor', 'organist': 'The Organist'}
json.dump({i: [N.get(w, w.capitalize()), '' if w == 'fathom' else t.replace(' | ', ' ').replace('| ', '')] for i, w, t in L}, open(G + '/voice.json', 'w'), ensure_ascii=False); print(len(L), 'lines')
