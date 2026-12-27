-- XI Coliseum original authored content. No retail data or music distributed.
local C={}
C.teams={'Iron Wolves','Ivory Lanterns','Crimson Dawn','Silver Vanguard','Unbound','Astral Order','Black Lotus','Ember Guard','Storm Ravens','Gilded Foxes','Quiet Blade','Dawnwardens','Azure Spears','Wandering Stars','Winter Roses','Copper Falcons','Moonlit Oath','Ashen Company','Sable Crown','Golden Stags','White Tempest','Onyx Tide','Glass Harpies','Sunfire Lodge','Last Horizon','Lone Compass','Rose Guard','Scarlet Gale','Frostbound','Blue Phoenix','Waking Lions','Hollow Bells'}
C.motives={
 {'redemption','I came back because the last defeat never stopped following me.','Perhaps there is more to a life than correcting its past.','I can finally face the person I used to be.'},
 {'family','My sister says the prize is not worth broken ribs. She has a point.','I will go home with something better than gold: a story she will laugh at.','Tonight my family will hear the bells.'},
 {'rivalry','Someone in this bracket owes me a rematch. I intend to collect.','So this is how it feels to have a rival worth chasing.','I suppose I will have to find another reason to train.'},
 {'duty','My teacher asked me to carry this banner, not to win at any cost.','A banner can be carried even after a defeat.','I hope my teacher is watching.'},
 {'wanderlust','I have crossed half the world and still have not found a good reason to stop.','The road does not end at a tournament gate.','There is a whole world beyond these banners.'},
 {'fear','Everyone calls me fearless. I would rather they did not.','I was afraid. I fought anyway. That counts for something.','I am still afraid, but it no longer decides for me.'},
 {'friendship','We are fighting as a team because alone we kept getting lost.','I am not leaving my friends behind just because the bracket says so.','We arrived together. We leave together.'},
 {'craft','A smith made this blade and told me to give it a worthy story.','The blade held. The hand behind it has more to learn.','I owe that smith a very long letter.'},
 {'pride','The crowds expect a champion. I would rather earn the name.','Do not mistake a bowed head for a broken spirit.','A crown is heavier than it looks.'},
 {'curiosity','I wondered how a battle between strangers becomes a friendship.','I think I have found my answer.','I will remember the people, not just the score.'},
 {'debt','A stranger once stood between me and ruin. I fight in their memory.','There are debts a victory cannot repay.','This one is for the person who believed in me.'},
 {'humor','I entered because someone said there would be free food.','Well. I hope the losers still get dinner.','I am officially the most expensive dinner guest in Vana\'diel.'},
}
C.temper={'Disciplined','Aggressive','Protective','Calculating','Reckless','Adaptable'}
C.open={
 'The banners rise. Somewhere beyond the crowd, a familiar rival tightens their grip.',
 'A hush falls over the registration hall. Even the loudest adventurers turn toward the gates.',
 'The herald reads the names. Some receive applause. Others receive only silence. Both will have their chance.',
 'The road to the crown begins with one stranger standing opposite another.',
 'There are no chosen heroes in this bracket. Only adventurers who came to fight.',
 'A sword is raised. A crowd answers. The next chapter is yours to write.'}
C.win={'You won fairly. I will not pretend that makes it easy to swallow.','Next time, do not expect me to make the same mistake.','You made me remember why I started fighting. Thank you.','I thought I knew the answer. Your blade taught me a better question.','The crown is still ahead of you. Carry it well.','Well fought. I would rather call you a rival than an enemy.'}
C.loss={'Stand up. You have not reached the end of your story.','The bracket is not a measure of your worth. Come back when you are ready.','You made me fight harder than anyone else here. Remember that.','I will carry this victory, but I will remember your name.','One defeat cannot take everything you have learned.','I want a rematch. Not because you lost, but because you made me better.'}
C.epilogue={'The banners come down. For a moment the arena is still. The road home is waiting.','The crowd disperses. At the gate, an old rival waits with two cups of tea.','You have earned a story that will be told around a hundred campfires.'}
-- Field league: stable names and job identity, with locations rotating after every result.
C.regions={{100,'West Ronfaure','Forest Watch'},{101,'East Ronfaure','Royal Road'},{102,'La Theine Plateau','Highland Oath'},{103,'Valkurm Dunes','Clash of Sands'},{104,'Jugner Forest','Emerald Challenge'},{105,'Batallia Downs','Jeuno Gate'},{106,'North Gustaberg','Bastok Crossing'},{107,'South Gustaberg','Iron Road'},{108,'Konschtat Highlands','Windmill Cup'},{109,'Pashhow Marshlands','Trial of Mist'},{110,'Rolanberry Fields','Jeuno Open'},{111,'Beaucedine Glacier','Frost Trial'},{112,'Xarcabard','Snowbound Crown'},{113,'Cape Teriggan','Coastal Challenge'},{114,'Eastern Altepa Desert','Sunfire Cup'},{115,'West Sarutabaruta','Windurst Gate'},{116,'East Sarutabaruta','Starfall Trial'},{117,'Tahrongi Canyon','Canyon Crown'},{118,'Buburimu Peninsula','Sea Road'},{119,'Meriphataud Mountains','Stone Trial'},{120,'Sauromugue Champaign','Jeuno Circuit'},{121,'The Sanctuary of ZiTah','Verdant Crown'},{123,'Yuhtunga Jungle','Jungle Trial'},{124,'Yhoator Jungle','Hidden Blade'},{125,'Western Altepa Desert','Dusk Crown'},{126,'Qufim Island','Storm Trial'}}
C.names={'Rellan','Ilyse','Maeron','Veyra','Torrin','Edris','Kestrel','Soryn','Halven','Neris','Eldran','Mirael','Davin','Liora','Kaelen','Vessa','Orvek','Seline','Arven','Kaira','Tavren','Lethia','Rovan','Alyne','Beric','Nymra','Cairn','Rhea','Varen','Isolde','Joren','Thessa'}
C.jobs={'WAR','MNK','THF','PLD','DRK','SAM','NIN','RDM','BLM','WHM','BRD'}
function C.name(id) return C.names[id] or 'Unknown rival' end
function C.member(id,i) if i==1 then return C.name(id) end;return C.name(id)..'-'..i end
function C.job(id,i,size)
 if i==1 then return C.jobs[1+((id-1)%9)] end
 if i==2 then return size>=3 and 'PLD' or 'RDM' end
 if i==3 then return 'WHM' end
 if i==4 then return 'BLM' end
 if i==5 then return 'SAM' end
 return 'BRD'
end
function C.rivalRegion(id,rank) return C.regions[1+((id*7+(rank or 0)*5)%#C.regions)] end
C.chapters={
 {'The Weight of a Name','A herald reads out a name nobody recognizes. The silence ends when the challenger steps forward.','Someone in the crowd begins to applaud. Others follow.'},
 {'The Price of the Road','The company has traveled for days. Their equipment is worn, but their banner has never touched the ground.','The road cost more than the purse could ever repay.'},
 {'A Promise in Steel','The rival checks a letter tucked inside their armor before drawing their weapon.','The letter is folded again. There is still a promise to keep.'},
 {'The Empty Chair','A place beside the rival has been left empty. No one asks why.','The rival looks toward the empty place and raises a hand.'},
 {'Beyond the Applause','The herald announces a favorite. The other company stands quietly, waiting for the noise to fade.','For once, nobody needs the herald to explain what they witnessed.'},
 {'A Debt of Kindness','A traveler brings water to both companies. The rival accepts it with a small bow.','At the edge of the field, the traveler is smiling.'},
 {'The Last Bell','The official hesitates before raising the banner. Both companies know the sound that comes next.','The bell rings again. This time, it means the fight is over.'},
 {'A Road Without End','The rival admits that winning the Crown was never supposed to change who they were.','A crown is not the end of a life. It is only another beginning.'},
}
function C.chapter(id) return C.chapters[1+((id-1)%#C.chapters)] end
function C.before(id,rank,face)
 local motive=C.profile(0,id)
 if rank>0 then
  if face then return ({'I have trained for the moment you turn this into another lesson.','I remember where my guard failed. I will not give you that opening again.','I spent the last ten nights thinking about our fight. Shall we see if it was time well spent?'})[1+((id+rank)%3)] end
  return 'I heard you had returned. I wondered whether I would be ready. '..motive[2]
 end
 return face and motive[2] or C.chapter(id)[2]
end
function C.after(id,won,field,rank)
 local motive=C.profile(0,id)
 if won then return C.name(id)..': '..(field and 'I am not finished. Next time, you will see what I learned.' or motive[3])..' '..C.chapter(id)[3] end
 return C.name(id)..': '..motive[4]..' Find me again when you are ready.'
end
C.cities={{230,"Southern San d'Oria",100},{234,'Bastok Mines',107},{238,'Windurst Waters',115},{243,"Ru'Lude Gardens",105}}
function C.city(zone) for _,r in ipairs(C.cities) do if r[1]==zone then return r end end end
C.divisions={'Bronze','Iron','Silver','Gold','Platinum','Mythril','Adamant','Legendary'}
function C.div(level) return level>=75 and 8 or math.min(7,math.floor(level/10)) end
function C.pick(seed,n) return 1+((seed*48271+17)%2147483647)%n end
function C.team(i) return i==0 and 'Your company' or C.teams[i] or 'Unknown' end
function C.profile(seed,i)
 local k=C.pick(17239+i*59,#C.motives); return C.motives[k],C.temper[C.pick(9827+i*137,#C.temper)]
end
function C.region(seed,round) return C.regions[1+((C.pick(seed,#C.regions)-1+(round-1)*7)%#C.regions)] end
function C.venue(round) return 'Regional field circuit' end
-- Authentic existing item records; Coliseum-exclusive augment combinations, not new models.
-- IDs and levels verified against supplied server SQL. Value in exdata is zero-based.
C.rewards={
 {13456,14,225,'Crown Signet / Bronze','Silver Ring','STR +4 / Accuracy +6 / Attack +6',{{512,3},{23,5},{25,5}}},
 {13501,21,350,'Iron Vanguard / Guard','Beetle Ring +1','HP +24 / Enmity +4 / Physical damage taken -2%',{{1,23},{39,3},{54,1}}},
 {16608,27,525,'Gladiator / Silver','Gladiator','DMG +7 / Accuracy +10 / Store TP +4',{{45,6},{23,9},{44,3}}},
 {13538,54,725,'Victor / Assault','Victory Ring','Attack +14 / Accuracy +12 / Critical rate +4%',{{25,13},{23,11},{41,3}}},
 {14630,74,1125,'Unbroken / Legendary','Flame Ring','Attack +19 / Accuracy +19 / Store TP +8',{{25,18},{23,18},{44,7}}},
 {14640,74,1125,'Astral Sovereign / Legendary','Snow Ring','Magic Accuracy +20 / MP +32 / INT +7',{{35,19},{9,31},{516,6}}},
 {14632,74,1125,'Dawnkeeper / Legendary','Aqua Ring','MP +32 / Enmity -6 / MND +7',{{9,31},{40,5},{517,6}}},
 {11487,75,1450,'Crownwarden / Championship','Champion\'s Galea','HP +32 / Enmity +12 / Physical damage taken -5%',{{1,31},{39,11},{54,4}}},
 {18114,75,1450,'Crimson Victor / Championship','Tournament Lance','DMG +15 / Accuracy +20 / Store TP +10',{{45,14},{23,19},{44,9}}},
 {307,1,600,'Crown Trophy','Mythril Trophy','Mog House furnishing',{}},
 {13014,7,400,"Wayfarer / Swift","Leaping Boots","DEX +4 / Accuracy +6",{{513,3},{23,5}}},
 {12799,14,600,"Silent Crown","Battle Gloves","DEX +6 / Accuracy +8",{{513,5},{23,7}}},
 {14655,34,775,"Ironheart","Venerer Ring","STR +6 / Attack +10",{{512,5},{25,9}}},
 {13406,63,1025,"Astral Echo","Merman's Earring","Magic Accuracy +10 / MP +16",{{35,9},{9,15}}},
 {13805,67,1200,"Crimson Aegis","Assault Jerkin","Accuracy +12 / HP +24",{{23,11},{1,23}}},
 {12701,72,1575,"Oathkeeper","Dusk Gloves","Accuracy +15 / Attack +15",{{23,14},{25,14}}},
 {12296,74,2050,"Last Bastion","Genbu's Shield","HP +32 / Enmity +8",{{1,31},{39,7}}},
}
function C.beat(id,rank,round,beat)
 local name=C.name(id);local chapter=C.chapter(id);local motive,temper=C.profile(0,id)
 if beat==1 then return chapter[2] end
 if beat==2 then return name..': '..C.before(id,rank,true) end
 if beat==3 then
  local lines={
   'The herald lowers the banner. Neither company moves. For a moment, the road behind them matters more than the prize ahead.',
   'The rival glances at the worn insignia on their sleeve. A quiet promise passes between the members of the company.',
   'The wind carries the sound of distant footsteps. The herald waits until both companies have found their footing.',
   'The official reads the names of those already eliminated. The rival listens to every one before turning back.'}
  return lines[1+((id+round+rank)%#lines)]
 end
 return name..': '..(rank>0 and 'No excuses this time. Let the road remember us both.' or 'Whatever happens when that bell rings, let this be a fight worth remembering.')
end
return C
