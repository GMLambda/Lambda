if SERVER then AddCSLuaFile() end
local Taunts = {}
local ModelCategories = {}
local Categories = {
    { Id = 1, Name = "Orders" },
    { Id = 2, Name = "Warnings" },
    { Id = 3, Name = "Responses" },
    { Id = 4, Name = "Reactions" },
}

local function AddModelTaunts(mdlCategory, data)
    Taunts[mdlCategory] = {}
    table.insert(ModelCategories, mdlCategory)
    for _, category in ipairs(Categories) do
        local list = {}
        for _, entry in ipairs(data[category.Name] or {}) do
            local sounds = entry[2]
            table.insert(list, {
                Name = entry[1],
                Sounds = type(sounds) == "table" and sounds or {sounds}
            })
        end
        Taunts[mdlCategory][category.Id] = list
    end
end

local ZOMBIE_MOANS = {
    "npc/zombie/zombie_voice_idle1.wav",
    "npc/zombie/zombie_voice_idle2.wav",
    "npc/zombie/zombie_voice_idle3.wav",
    "npc/zombie/zombie_voice_idle4.wav",
    "npc/zombie/zombie_voice_idle5.wav",
    "npc/zombie/zombie_voice_idle6.wav",
    "npc/zombie/zombie_voice_idle7.wav",
    "npc/zombie/zombie_voice_idle8.wav",
    "npc/zombie/zombie_voice_idle9.wav",
    "npc/zombie/zombie_voice_idle10.wav",
    "npc/zombie/zombie_voice_idle11.wav",
    "npc/zombie/zombie_voice_idle12.wav",
    "npc/zombie/zombie_voice_idle13.wav",
    "npc/zombie/zombie_voice_idle14.wav",
}

AddModelTaunts("male", {
    Orders = {
        { "Over there", {"vo/npc/male01/overthere01.wav", "vo/npc/male01/overthere02.wav"} },
        { "Over here", "vo/npc/male01/overhere01.wav" },
        { "Let's go", {"vo/npc/male01/letsgo01.wav", "vo/npc/male01/letsgo02.wav"} },
        { "Take cover", "vo/npc/male01/takecover02.wav" },
        { "Get down", "vo/npc/male01/getdown02.wav" },
        { "Run", "vo/npc/male01/strider_run.wav" },
        { "Up there", {"vo/npc/male01/upthere01.wav", "vo/npc/male01/upthere02.wav"} },
        { "Cover me", {"vo/npc/male01/coverwhilereload01.wav", "vo/npc/male01/coverwhilereload02.wav"} },
    },
    Warnings = {
        { "Watch out", "vo/npc/male01/watchout.wav" },
        { "Behind you", {"vo/npc/male01/behindyou01.wav", "vo/npc/male01/behindyou02.wav"} },
        { "Heads up", {"vo/npc/male01/headsup01.wav", "vo/npc/male01/headsup02.wav"} },
        { "Help", "vo/npc/male01/help01.wav" },
        { "Run for your life", {"vo/npc/male01/runforyourlife01.wav", "vo/npc/male01/runforyourlife02.wav", "vo/npc/male01/runforyourlife03.wav"} },
        { "Here they come", "vo/npc/male01/heretheycome01.wav" },
        { "Combine", {"vo/npc/male01/combine01.wav", "vo/npc/male01/combine02.wav"} },
        { "Zombies", {"vo/npc/male01/zombies01.wav", "vo/npc/male01/zombies02.wav"} },
    },
    Responses = {
        { "Yeah", "vo/npc/male01/yeah02.wav" },
        { "Okay", {"vo/npc/male01/ok01.wav", "vo/npc/male01/ok02.wav"} },
        { "No", "vo/npc/male01/no01.wav" },
        { "I'm Ready", {"vo/npc/male01/okimready01.wav", "vo/npc/male01/okimready02.wav", "vo/npc/male01/okimready03.wav"} },
        { "You got it", "vo/npc/male01/yougotit02.wav" },
        { "I'm with you", "vo/npc/male01/answer13.wav" },
        { "Sorry", {"vo/npc/male01/sorry01.wav", "vo/npc/male01/sorry02.wav", "vo/npc/male01/sorry03.wav"} },
        { "Excuse me", {"vo/npc/male01/excuseme01.wav", "vo/npc/male01/excuseme02.wav"} },
    },
    Reactions = {
        { "Hi", {"vo/npc/male01/hi01.wav", "vo/npc/male01/hi02.wav"} },
        { "Nice", "vo/npc/male01/nice.wav" },
        { "Fantastic", {"vo/npc/male01/fantastic01.wav", "vo/npc/male01/fantastic02.wav"} },
        { "Finally", "vo/npc/male01/finally.wav" },
        { "Good God", "vo/npc/male01/goodgod.wav" },
        { "Whoops", "vo/npc/male01/whoops01.wav" },
        { "Wanna bet", "vo/npc/male01/answer27.wav" },
        { "We trusted you", {"vo/npc/male01/wetrustedyou01.wav", "vo/npc/male01/wetrustedyou02.wav"} },
    },
})

AddModelTaunts("female", {
    Orders = {
        { "Over there", {"vo/npc/female01/overthere01.wav", "vo/npc/female01/overthere02.wav"} },
        { "Over here", "vo/npc/female01/overhere01.wav" },
        { "Let's go", {"vo/npc/female01/letsgo01.wav", "vo/npc/female01/letsgo02.wav"} },
        { "Take cover", "vo/npc/female01/takecover02.wav" },
        { "Get down", "vo/npc/female01/getdown02.wav" },
        { "Run", "vo/npc/female01/strider_run.wav" },
        { "Up there", {"vo/npc/female01/upthere01.wav", "vo/npc/female01/upthere02.wav"} },
        { "Cover me", {"vo/npc/female01/coverwhilereload01.wav", "vo/npc/female01/coverwhilereload02.wav"} },
    },
    Warnings = {
        { "Watch out", "vo/npc/female01/watchout.wav" },
        { "Behind you", {"vo/npc/female01/behindyou01.wav", "vo/npc/female01/behindyou02.wav"} },
        { "Heads up", {"vo/npc/female01/headsup01.wav", "vo/npc/female01/headsup02.wav"} },
        { "Help", "vo/npc/female01/help01.wav" },
        { "Run for your life", {"vo/npc/female01/runforyourlife01.wav", "vo/npc/female01/runforyourlife02.wav", "vo/npc/female01/runforyourlife03.wav"} },
        { "Here they come", "vo/npc/female01/heretheycome01.wav" },
        { "Combine", {"vo/npc/female01/combine01.wav", "vo/npc/female01/combine02.wav"} },
        { "Zombies", {"vo/npc/female01/zombies01.wav", "vo/npc/female01/zombies02.wav"} },
    },
    Responses = {
        { "Yeah", "vo/npc/female01/yeah02.wav" },
        { "Okay", {"vo/npc/female01/ok01.wav", "vo/npc/female01/ok02.wav"} },
        { "No", "vo/npc/female01/no01.wav" },
        { "I'm Ready", {"vo/npc/female01/okimready01.wav", "vo/npc/female01/okimready02.wav", "vo/npc/female01/okimready03.wav"} },
        { "You got it", "vo/npc/female01/yougotit02.wav" },
        { "I'm with you", "vo/npc/female01/answer13.wav" },
        { "Sorry", {"vo/npc/female01/sorry01.wav", "vo/npc/female01/sorry02.wav", "vo/npc/female01/sorry03.wav"} },
        { "Excuse me", {"vo/npc/female01/excuseme01.wav", "vo/npc/female01/excuseme02.wav"} },
    },
    Reactions = {
        { "Hi", {"vo/npc/female01/hi01.wav", "vo/npc/female01/hi02.wav"} },
        { "Nice", {"vo/npc/female01/nice01.wav", "vo/npc/female01/nice02.wav"} },
        { "Fantastic", {"vo/npc/female01/fantastic01.wav", "vo/npc/female01/fantastic02.wav"} },
        { "Finally", "vo/npc/female01/finally.wav" },
        { "Good God", "vo/npc/female01/goodgod.wav" },
        { "Whoops", "vo/npc/female01/whoops01.wav" },
        { "Wanna bet", "vo/npc/female01/answer27.wav" },
        { "We trusted you", {"vo/npc/female01/wetrustedyou01.wav", "vo/npc/female01/wetrustedyou02.wav"} },
    },
})

AddModelTaunts("alyx", {
    Orders = {
        { "Over there", {"vo/k_lab/al_there.wav", "vo/novaprospekt/al_there.wav"} },
        { "Over here", "vo/trainyard/al_overhere.wav" },
        { "Follow me", "vo/novaprospekt/al_followme01.wav" },
        { "Let's go", {"vo/streetwar/alyx_gate/al_letsgo.wav", "vo/streetwar/alyx_gate/al_letsgo01.wav"} },
        { "Let's get going", "vo/novaprospekt/al_letsgetgoing.wav" },
        { "Cover me", {"vo/npc/alyx/coverme01.wav", "vo/npc/alyx/coverme02.wav", "vo/npc/alyx/coverme03.wav"} },
        { "Take cover", "vo/npc/female01/takecover02.wav" },
        { "Hurry", "vo/citadel/al_hurrymossman02.wav" },
    },
    Warnings = {
        { "Watch out", {"vo/npc/alyx/watchout01.wav", "vo/npc/alyx/watchout02.wav"} },
        { "Look out", "vo/npc/alyx/lookout01.wav" },
        { "Get back", "vo/npc/alyx/getback01.wav" },
        { "Here they come", "vo/novaprospekt/al_room5_incoming.wav" },
        { "They saw us", "vo/streetwar/alyx_gate/al_theysawus.wav" },
        { "More soldiers", "vo/novaprospekt/al_moresoldiers01.wav" },
        { "Scanners", "vo/eli_lab/al_scanners03.wav" },
    },
    Responses = {
        { "Excuse me", "vo/npc/alyx/al_excuse03.wav" },
        { "Yes", "vo/citadel/al_success_yes.wav" },
        { "No", "vo/citadel/al_fail_no.wav" },
        { "All right", "vo/eli_lab/al_allright01.wav" },
        { "Okay, got it", "vo/novaprospekt/al_room2_gate2.wav" },
        { "Not exactly", "vo/novaprospekt/al_notexactly.wav" },
        { "What's wrong?", "vo/k_lab2/al_whatswrong.wav" },
        { "Hmm", "vo/k_lab/al_hmm.wav" },
    },
    Reactions = {
        { "Hey", "vo/streetwar/alyx_gate/al_hey.wav" },
        { "Sweet", "vo/eli_lab/al_sweet.wav" },
        { "Awesome", "vo/eli_lab/al_awesome.wav" },
        { "Nice shot", "vo/eli_lab/al_niceshot.wav" },
        { "Excellent", "vo/eli_lab/al_excellent01.wav" },
        { "Laugh", "vo/eli_lab/al_laugh01.wav" },
        { "Oh no", "vo/npc/alyx/ohno_startle01.wav" },
        { "Damn it", "vo/eli_lab/al_dogairlock01.wav" },
    },
})

AddModelTaunts("barney", {
    Orders = {
        { "Over there", "vo/streetwar/sniper/ba_letsgetgoing.wav" },
        { "Over here", "vo/streetwar/sniper/ba_overhere.wav" },
        { "Follow me", {"vo/npc/barney/ba_followme02.wav", "vo/npc/barney/ba_followme05.wav"} },
        { "Let's go", "vo/npc/barney/ba_letsgo.wav" },
        { "Get down", "vo/npc/barney/ba_getdown.wav" },
        { "Hurry up", "vo/npc/barney/ba_hurryup.wav" },
        { "This way", "vo/k_lab/ba_thisway.wav" },
        { "Back up", "vo/trainyard/ba_backup.wav" },
    },
    Warnings = {
        { "Watch out", "vo/npc/barney/ba_lookout.wav" },
        { "Help", "vo/streetwar/rubble/ba_helpmeout.wav" },
        { "Grenade", "vo/npc/barney/ba_grenade01.wav" },
        { "Soldiers", "vo/npc/barney/ba_soldiers.wav" },
        { "Headhumpers", "vo/npc/barney/ba_headhumpers.wav" },
        { "Here they come", "vo/npc/barney/ba_heretheycome01.wav" },
        { "Turret", "vo/npc/barney/ba_turret.wav" },
        { "Duck", "vo/npc/barney/ba_duck.wav" },
    },
    Responses = {
        { "Done", "vo/streetwar/nexus/ba_done.wav" },
        { "Yeah", "vo/npc/barney/ba_yell.wav" },
        { "No", "vo/npc/barney/ba_no01.wav" },
        { "Let's do it", "vo/npc/barney/ba_letsdoit.wav" },
        { "No, I'm good", "vo/trainyard/ba_noimgood.wav" },
        { "Gee, thanks", "vo/k_lab/ba_geethanks.wav" },
    },
    Reactions = {
        { "Hey, Gordon", "vo/trainyard/ba_heygordon.wav" },
        { "Laugh", "vo/npc/barney/ba_laugh01.wav" },
        { "Oh yeah", "vo/npc/barney/ba_ohyeah.wav" },
        { "Got one", "vo/npc/barney/ba_gotone.wav" },
        { "Bring it on", "vo/npc/barney/ba_bringiton.wav" },
        { "Damn it", "vo/npc/barney/ba_damnit.wav" },
        { "Oh shit", "vo/npc/barney/ba_ohshit03.wav" },
        { "Whoops", "vo/k_lab/ba_whoops.wav" },
    },
})

AddModelTaunts("monk", {
    Orders = {
        { "Over there", "vo/ravenholm/exit_goquickly.wav" },
        { "Over here", {"vo/ravenholm/shotgun_overhere.wav", "vo/ravenholm/monk_overhere.wav"} },
        { "Follow me", {"vo/ravenholm/monk_followme.wav", "vo/ravenholm/grave_stayclose.wav"} },
        { "Let's go", "vo/ravenholm/exit_goquickly.wav" },
        { "Cover me", {"vo/ravenholm/monk_coverme01.wav", "vo/ravenholm/monk_coverme02.wav", "vo/ravenholm/monk_coverme03.wav", "vo/ravenholm/monk_coverme04.wav", "vo/ravenholm/monk_coverme05.wav", "vo/ravenholm/monk_coverme07.wav"} },
        { "Take cover", "vo/ravenholm/bucket_guardwell.wav" },
        { "Stay close", "vo/ravenholm/monk_stayclosebro.wav" },
        { "Aim for the head", "vo/ravenholm/aimforhead.wav" },
    },
    Warnings = {
        { "Watch out", {"vo/ravenholm/monk_danger03.wav", "vo/ravenholm/monk_danger02.wav", "vo/ravenholm/monk_danger01.wav"} },
        { "Behind you", "vo/ravenholm/firetrap_lookout.wav" },
        { "Help", {"vo/ravenholm/monk_helpme01.wav", "vo/ravenholm/monk_helpme02.wav", "vo/ravenholm/monk_helpme04.wav", "vo/ravenholm/monk_helpme05.wav"} },
        { "They come", "vo/ravenholm/shotgun_theycome.wav" },
        { "Look out", "vo/ravenholm/monk_blocked02.wav" },
    },
    Responses = {
        { "Patience", "vo/ravenholm/bucket_patience.wav" },
        { "Almost there", "vo/ravenholm/bucket_almost.wav" },
        { "Hush", "vo/ravenholm/shotgun_hush.wav" },
    },
    Reactions = {
        { "Laugh", "vo/ravenholm/madlaugh01.wav" },
        { "Well done", "vo/ravenholm/firetrap_welldone.wav" },
        { "Better and better", "vo/ravenholm/cartrap_better.wav" },
        { "Woe to thee", "vo/ravenholm/monk_kill01.wav" },
        { "Rest, my child", "vo/ravenholm/monk_kill03.wav" },
        { "Come to the light", "vo/ravenholm/engage09.wav" },
        { "Come to me", "vo/ravenholm/engage01.wav" },
    },
})

AddModelTaunts("kleiner", {
    Orders = {
        { "Over there", {"vo/k_lab/kl_gordongo.wav", "vo/outland_11a/silo/kl_silo_somethingelse02.wav"} },
        { "Over here", "vo/outland_11a/silo/kl_silo_somethingelse01.wav" },
        { "Your turn", "vo/k_lab/kl_yourturn.wav" },
        { "Just a minute", "vo/k_lab2/kl_cantleavelamarr.wav" },
    },
    Warnings = {
        { "Great Scott", "vo/k_lab2/kl_greatscott.wav" },
        { "Not up there", "vo/k_lab/kl_heremypet02.wav" },
    },
    Responses = {
        { "Yes", {"vo/outland_12a/launch/kl_launch_awe05.wav", "vo/outland_11a/silo/kl_silo_yesyes.wav"} },
        { "Right", "vo/k_lab/kl_fewmoments01.wav" },
        { "Wish I Knew", "vo/k_lab/kl_wishiknew.wav" },
        { "Excellent", "vo/k_lab/kl_excellent.wav" },
        { "What is it?", "vo/k_lab/kl_whatisit.wav" },
        { "Of course", "vo/outland_12a/launch/kl_launch_check10.wav" },
        { "Did it work?", "vo/k_lab/kl_diditwork.wav" },
    },
    Reactions = {
        { "Oh dear", "vo/k_lab/kl_ohdear.wav" },
        { "Incredible", "vo/outland_11a/silo/kl_silo_incredible.wav" },
        { "Fiddlesticks", "vo/k_lab/kl_fiddlesticks.wav" },
        { "Lamarr", "vo/k_lab/kl_hedyno01.wav" },
        { "Fascinating", "vo/k_lab2/kl_slowteleport01.wav" },
        { "Dear me", "vo/k_lab/kl_dearme.wav" },
        { "We did it", "vo/outland_12a/launch/kl_launch_wedidit.wav" },
    },
})

AddModelTaunts("eli", {
    Orders = {
        { "Over there", {"vo/outland_11a/silo/eli_silo_hurry.wav", "vo/outland_11a/silo/eli_silo_rightaway.wav", "vo/outland_11a/silo/eli_silo_thiswayg01.wav"} },
        { "Over here", "vo/outland_11a/silo/eli_silo_heardclose01.wav" },
        { "See for yourself", "vo/k_lab/eli_seeforyourself.wav" },
        { "Shut it down", "vo/k_lab/eli_shutdown.wav" },
        { "Listen to me", "vo/outland_12a/launch/eli_launch_listentome02.wav" },
        { "Destroy it", "vo/outland_12a/launch/eli_launch_promiseme.wav" },
        { "Don't look", "vo/outland_12a/launch/eli_launch_dontlook.wav" },
    },
    Warnings = {
        { "Behind you", "vo/k_lab/eli_behindyou.wav" },
    },
    Responses = {
        { "I know", "vo/outland_11a/silo/eli_silo_iknowiknow.wav" },
        { "Okay", "vo/outland_11a/silo/eli_silo_catchingup01.wav" },
        { "All set", "vo/k_lab/eli_allset.wav" },
        { "No", "vo/citadel/eli_notobreen.wav" },
        { "Never", "vo/citadel/eli_nonever.wav" },
        { "Are you sure?", "vo/outland_11a/silo/eli_silo_yousure01.wav" },
        { "Good idea", "vo/outland_12a/launch/eli_launch_anotherattempt01.wav" },
        { "It has to", "vo/outland_12a/launch/eli_launch_ithasto.wav" },
    },
    Reactions = {
        { "Good", "vo/outland_11a/silo/eli_silo_cuedup01.wav" },
        { "Laugh", {"vo/outland_11a/silo/eli_silo_chuckles02.wav", "vo/outland_11a/silo/eli_silo_chuckles04.wav"} },
        { "Fantastic work", "vo/k_lab/eli_phenom02.wav" },
        { "Good God", "vo/citadel/eli_goodgod.wav" },
        { "Thank God", "vo/outland_01/intro/eli_transmit_believe02.wav" },
        { "We sure did", "vo/outland_12a/launch/eli_launch_wesuredid.wav" },
        { "Ah, Gordon", "vo/outland_12a/launch/eli_launch_ahgordon.wav" },
        { "That's my girl", "vo/citadel/eli_mygirl.wav" },
    },
})

AddModelTaunts("breen", {
    Orders = {
        { "Over there", "vo/citadel/br_guards.wav" },
        { "Over here", "vo/citadel/br_guards.wav" },
    },
    Warnings = {
        { "He's right behind me", "vo/citadel/br_justhurry.wav" },
        { "I warned you", "vo/citadel/br_mock06.wav" },
    },
    Responses = {
        { "No", {"vo/citadel/br_no.wav", "vo/citadel/br_failing11.wav"} },
        { "Yes, Judith", "vo/citadel/br_yesjudith.wav" },
        { "Who are you?", "vo/k_lab/br_tele_03.wav" },
    },
    Reactions = {
        { "Eli", "vo/citadel/br_playgame_a.wav" },
        { "Shit", "vo/citadel/br_ohshit.wav" },
        { "You fool", "vo/citadel/br_youfool.wav" },
        { "You need me", "vo/citadel/br_youneedme.wav" },
        { "Laugh", "vo/citadel/br_laugh01.wav" },
        { "Gordon Freeman", "vo/k_lab/br_thereheis.wav" },
        { "Welcome to City 17", "vo/breencast/br_welcome06.wav" },
        { "How about it?", "vo/citadel/br_bidder_a.wav" },
    },
})

AddModelTaunts("gman", {
    Orders = {
        { "Over there", "vo/outland_02/junction/gman_mono30.wav" },
        { "Over here", {"vo/outland_02/junction/gman_mono04.wav", "vo/outland_02/junction/gman_mono28.wav"} },
    },
    Warnings = {
        { "Unforeseen consequences", "vo/outland_02/junction/gman_mono34.wav" },
    },
    Responses = {
        { "Not at liberty to say", "vo/citadel/gman_exit08.wav" },
        { "Time, Dr. Freeman?", "vo/citadel/gman_exit01.wav" },
    },
    Reactions = {
        { "Well", "vo/outland_02/junction/gman_mono29.wav" },
        { "Doctor Freeman", "vo/outland_02/junction/gman_mono01.wav" },
        { "Where I get off", "vo/citadel/gman_exit10.wav" },
        { "That time again?", "vo/citadel/gman_exit02.wav" },
    },
})

AddModelTaunts("vortigaunt", {
    Orders = {
        { "Over there", "vo/npc/vortigaunt/forward.wav" },
        { "Over here", "vo/npc/vortigaunt/here.wav" },
        { "Accompany", "vo/npc/vortigaunt/accompany.wav" },
        { "Stand Clear", "vo/npc/vortigaunt/standclear.wav" },
        { "Hold Still", "vo/npc/vortigaunt/holdstill.wav" },
        { "Onward", "vo/npc/vortigaunt/onward.wav" },
        { "Halt", "vo/npc/vortigaunt/halt.wav" },
        { "Lead On", "vo/npc/vortigaunt/leadon.wav" },
    },
    Warnings = {
        { "Caution", "vo/npc/vortigaunt/caution.wav" },
        { "To The Void", "vo/npc/vortigaunt/tothevoid.wav" },
        { "Ware", "vo/npc/vortigaunt/ware.wav" },
        { "Antlions", "vo/outland_03_04/tunnels/vort_antlions_arrive_01.wav" },
        { "We Need Help", "vo/outland_02/junction/vort_turret_helpcall01.wav" },
        { "Defend Us", "vo/outland_02/junction/vort_turret_defendus.wav" },
    },
    Responses = {
        { "Yes", "vo/npc/vortigaunt/yes.wav" },
        { "As You Wish", "vo/npc/vortigaunt/asyouwish.wav" },
        { "Certainly", "vo/npc/vortigaunt/certainly.wav" },
        { "Gladly", "vo/npc/vortigaunt/gladly.wav" },
        { "With Pleasure", "vo/npc/vortigaunt/pleasure.wav" },
        { "We Are Yours", "vo/npc/vortigaunt/weareyours.wav" },
        { "Affirmed", "vo/npc/vortigaunt/affirmed.wav" },
        { "Done", "vo/npc/vortigaunt/done.wav" },
    },
    Reactions = {
        { "Greetings", "vo/npc/vortigaunt/greetingsfm.wav" },
        { "The Freeman", "vo/npc/vortigaunt/freeman.wav" },
        { "All For Freedom", "vo/npc/vortigaunt/forfreedom.wav" },
        { "We Serve The Same Mystery", "vo/npc/vortigaunt/mystery.wav" },
        { "Our Finest Poet", "vo/npc/vortigaunt/poet.wav" },
        { "Satisfaction", "vo/npc/vortigaunt/satisfaction.wav" },
        { "Vortigese", "vo/npc/vortigaunt/vortigese02.wav" },
        { "We Are You, Freeman", "vo/npc/vortigaunt/vmono_30.wav" },
    },
})

AddModelTaunts("odessa", {
    Orders = {
        { "Teach them a lesson", "vo/coast/odessa/nlo_cub_teachgunship.wav" },
    },
    Warnings = {
        { "Damn", "vo/coast/odessa/nlo_cub_warning.wav" },
    },
    Responses = {
        { "At your service", "vo/coast/odessa/nlo_cub_service.wav" },
        { "That's that", "vo/coast/odessa/nlo_cub_thatsthat.wav" },
        { "Where was I?", "vo/coast/odessa/nlo_cub_wherewasi.wav" },
    },
    Reactions = {
        { "Hello", "vo/coast/odessa/nlo_cub_hello.wav" },
        { "Gordon Freeman", "vo/coast/odessa/nlo_cub_freeman.wav" },
        { "Finer volunteer", "vo/coast/odessa/nlo_cub_volunteer.wav" },
        { "You'll make it", "vo/coast/odessa/nlo_cub_youllmakeit.wav" },
        { "Farewell", "vo/coast/odessa/nlo_cub_farewell.wav" },
        { "Carry it into combat", "vo/coast/odessa/nlo_cub_carry.wav" },
    },
})

AddModelTaunts("combine", {
    Orders = {
        { "Over there", "npc/combine_soldier/vo/movein.wav" },
        { "Over here", "npc/combine_soldier/vo/coverme.wav" },
        { "Take cover", "npc/combine_soldier/vo/cover.wav" },
        { "Go sharp", {"npc/combine_soldier/vo/gosharp.wav", "npc/combine_soldier/vo/gosharpgosharp.wav"} },
        { "Sweeping in", "npc/combine_soldier/vo/sweepingin.wav" },
        { "Flush", "npc/combine_soldier/vo/flush.wav" },
        { "Displace", {"npc/combine_soldier/vo/displace.wav", "npc/combine_soldier/vo/displace2.wav"} },
    },
    Warnings = {
        { "Contact", {"npc/combine_soldier/vo/contact.wav", "npc/combine_soldier/vo/contactconfim.wav"} },
        { "Heavy resistance", "npc/combine_soldier/vo/heavyresistance.wav" },
        { "Lost contact", "npc/combine_soldier/vo/lostcontact.wav" },
        { "Stay alert", "npc/combine_soldier/vo/stayalert.wav" },
        { "Inbound", "npc/combine_soldier/vo/inbound.wav" },
        { "Request medical", "npc/combine_soldier/vo/requestmedical.wav" },
        { "Sector not secure", "npc/combine_soldier/vo/sectorisnotsecure.wav" },
    },
    Responses = {
        { "Affirmative", {"npc/combine_soldier/vo/affirmative.wav", "npc/combine_soldier/vo/affirmative2.wav"} },
        { "Copy that", "npc/combine_soldier/vo/copythat.wav" },
        { "Copy", "npc/combine_soldier/vo/copy.wav" },
        { "Ready weapons", "npc/combine_soldier/vo/readyweapons.wav" },
        { "Secure", "npc/combine_soldier/vo/secure.wav" },
        { "Reporting clear", "npc/combine_soldier/vo/reportingclear.wav" },
        { "Engaging", "npc/combine_soldier/vo/engaging.wav" },
    },
    Reactions = {
        { "We got him now", "npc/combine_soldier/vo/affirmativewegothimnow.wav" },
        { "Contained", {"npc/combine_soldier/vo/contained.wav", "npc/combine_soldier/vo/onecontained.wav"} },
        { "One down", "npc/combine_soldier/vo/onedown.wav" },
        { "Delivered", "npc/combine_soldier/vo/delivered.wav" },
        { "That's it, wrap it up", "npc/combine_soldier/vo/thatsitwrapitup.wav" },
        { "Prosecuting", "npc/combine_soldier/vo/prosecuting.wav" },
    },
})

AddModelTaunts("metropolice", {
    Orders = {
        { "Over there", {"npc/metropolice/vo/move.wav", "npc/metropolice/vo/moveit.wav", "npc/metropolice/vo/moveit2.wav", "npc/metropolice/vo/examine.wav"} },
        { "Over here", {"npc/metropolice/vo/holdthisposition.wav", "npc/metropolice/vo/holditrightthere.wav"} },
        { "Take cover", "npc/metropolice/vo/takecover.wav" },
        { "Move along", {"npc/metropolice/vo/movealong.wav", "npc/metropolice/vo/movealong3.wav"} },
        { "Hold it", "npc/metropolice/vo/holdit.wav" },
        { "Get down", "npc/metropolice/vo/getdown.wav" },
        { "Keep moving", "npc/metropolice/vo/keepmoving.wav" },
        { "Cover me going in", "npc/metropolice/vo/covermegoingin.wav" },
    },
    Warnings = {
        { "Help", "npc/metropolice/vo/help.wav" },
        { "Lookout", "npc/metropolice/vo/lookout.wav" },
        { "Grenade", {"npc/metropolice/vo/grenade.wav", "npc/metropolice/vo/thatsagrenade.wav"} },
        { "Officer needs assistance", {"npc/metropolice/vo/officerneedsassistance.wav", "npc/metropolice/vo/officerneedshelp.wav"} },
        { "Backup", "npc/metropolice/vo/backup.wav" },
        { "Watch it", "npc/metropolice/vo/watchit.wav" },
        { "Shots fired", "npc/metropolice/vo/shotsfiredhostilemalignants.wav" },
    },
    Responses = {
        { "Affirmative", {"npc/metropolice/vo/affirmative.wav", "npc/metropolice/vo/affirmative2.wav"} },
        { "I'm Ready", {"npc/metropolice/vo/readytojudge.wav", "npc/metropolice/vo/readytoprosecute.wav", "npc/metropolice/vo/readytoamputate.wav"} },
        { "Copy", "npc/metropolice/vo/copy.wav" },
        { "Roger that", "npc/metropolice/vo/rodgerthat.wav" },
        { "10-4", "npc/metropolice/vo/ten4.wav" },
        { "In position", "npc/metropolice/vo/inposition.wav" },
        { "Responding", "npc/metropolice/vo/responding2.wav" },
        { "Going to take a look", "npc/metropolice/vo/goingtotakealook.wav" },
    },
    Reactions = {
        { "Nice", "npc/metropolice/vo/chuckle.wav" },
        { "Shit", "npc/metropolice/vo/shit.wav" },
        { "Get out of here", {"npc/metropolice/vo/getoutofhere.wav", "npc/metropolice/vo/nowgetoutofhere.wav"} },
        { "Looking for trouble", "npc/metropolice/vo/lookingfortrouble.wav" },
        { "I said move along", "npc/metropolice/vo/isaidmovealong.wav" },
        { "Final warning", "npc/metropolice/vo/finalwarning.wav" },
        { "Sentence delivered", "npc/metropolice/vo/sentencedelivered.wav" },
        { "Prepare for judgement", "npc/metropolice/vo/prepareforjudgement.wav" },
    },
})

AddModelTaunts("zombie", {
    Orders = {
        { "Over there", "npc/zombie/zombie_alert1.wav" },
        { "Over here", "npc/zombie/zombie_alert2.wav" },
        { "Let's go", ZOMBIE_MOANS },
        { "Take cover", ZOMBIE_MOANS },
        { "Get down", ZOMBIE_MOANS },
        { "Run", ZOMBIE_MOANS },
    },
    Warnings = {
        { "Watch out", ZOMBIE_MOANS },
        { "Behind you", ZOMBIE_MOANS },
        { "Heads up", ZOMBIE_MOANS },
        { "Help", ZOMBIE_MOANS },
        { "Run for your life", ZOMBIE_MOANS },
    },
    Responses = {
        { "Yeah", ZOMBIE_MOANS },
        { "Okay", ZOMBIE_MOANS },
        { "No", ZOMBIE_MOANS },
        { "I'm Ready", ZOMBIE_MOANS },
        { "You got it", ZOMBIE_MOANS },
        { "I'm with you", ZOMBIE_MOANS },
        { "Sorry", ZOMBIE_MOANS },
        { "Excuse me", ZOMBIE_MOANS },
    },
    Reactions = {
        { "Hi", ZOMBIE_MOANS },
        { "Nice", ZOMBIE_MOANS },
        { "Fantastic", ZOMBIE_MOANS },
        { "Finally", ZOMBIE_MOANS },
        { "Good God", ZOMBIE_MOANS },
        { "Whoops", ZOMBIE_MOANS },
        { "Wanna bet", ZOMBIE_MOANS },
        { "We trusted you", ZOMBIE_MOANS },
    },
})

function GM:GetTauntCategories()
    return Categories
end

function GM:GetTauntCategoryId(category)
    for _, v in ipairs(Categories) do
        if v.Name == category then return v.Id end
    end
    return nil
end

function GM:GetTaunts(categoryId, mdlCategory)
    local mdlTaunts = Taunts[mdlCategory]
    if mdlTaunts == nil then return nil end
    return mdlTaunts[categoryId]
end

function GM:GetPlayerTaunts(ply, categoryId)
    local mdlCategory = ply:GetModelCategory()
    return self:GetTaunts(categoryId, mdlCategory)
end

function GM:GetAvailableTauntCategories()
    local categories = {"auto"}
    for _, mdlCategory in ipairs(ModelCategories) do
        table.insert(categories, mdlCategory)
    end
    return categories
end
