package aseer
{
    import flash.display.DisplayObjectContainer;
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.events.TimerEvent;
    import flash.utils.Dictionary;
    import flash.utils.Timer;
    import flash.utils.describeType;
    import flash.utils.getTimer;

    /**
     * 战斗动画兼容看门狗。
     *
     * 旧版 PetFightDLL_201308 的 UseSkillController.petPlay() 用两种方式判断
     * 普攻动画是否到达命中帧：
     *   1. PetLabelXMLInfo 中有该精灵的帧数据；
     *   2. 否则等待子影片上的 hit == 1。
     *
     * 新精灵的动画常把真正的动画类嵌在普通 MovieClip 下，旧模块读到的第一层
     * 子影片没有 hit，或者永远不把 hit 置 1，于是整个回合永久停在普攻动画，
     * 技能特效和下一回合都不会出现。角色已被服务器判定死亡时也一样。
     *
     * 这里只在战斗中、且战斗模块正在播放动作（isPlaySkillMovie）时检查双方
     * 正在播放的攻击/追击动画，缺失标记时补上，让战斗继续推进。
     *
     * 除通常的 attack/sa/cp/moves_* 外，旧模块还会把 attack1、sa5、hidemove、
     * add1-add5、transform 等皮肤或追击动作交给同一个 petPlay()。追击动作的
     * 动画对象是 petContainer 中 petMC 的临时兄弟节点，并不在 petMC 下面，
     * 因此这里遍历 petContainer 的直接子影片，而不是只检查 petMC。
     *
     */
    public class BattleAnimationGuard
    {
        private static const TICK_MS:int = 180;
        private static const MISSING_HIT_GRACE_MS:int = 700;
        private static const DECLARED_HIT_GRACE_MS:int = 2400;
        private static const FORCE_AFTER_HIT_MS:int = 8000;
        private static const FORCE_AFTER_CHECKFRAME_MS:int = 8000;
        private static const FRAME_STUCK_MS:int = 2500;
        private static const NO_ANIMATION_MS:int = 4000;
        private static const MAX_ATTACK_MS:int = 20000;
        private static const FORCE_AFTER_STALL_MS:int = 15000;

        private var resolve:Function;
        private var timer:Timer;
        private var states:Dictionary = new Dictionary(true);
        private var logged:Dictionary = new Dictionary(true);
        private var loggedCount:int;
        private var errorCount:int;
        private var levelManagerClass:Object;
        private var fightControllerClass:Object;
        private var fighterFactoryClass:Object;
        private var petLabelClass:Object;
        private var wasInFight:Boolean;
        private var ticking:Boolean;
        private var skillMovieActive:Boolean;
        private var skillMovieSince:int;
        private var forceDoneForAttack:Boolean;
        private var fallbackLogCount:int;
        private var currentSide:*;
        private var hitSideAt:Dictionary = new Dictionary(true);
        private var activeAttack:*;
        private var activeSide:*;
        private var activeAttackSince:int;
        private var progressFrame:int = -1;
        private var progressAt:int = 0;
        private var progressLabel:String = "";
        private var progressSide:*;
        private var afterHitAt:int = 0;

        public function BattleAnimationGuard(resolver:Function)
        {
            this.resolve = resolver;
        }

        public function start():void
        {
            if (this.timer != null)
            {
                return;
            }
            this.timer = new Timer(TICK_MS);
            this.timer.addEventListener(TimerEvent.TIMER, onTimer);
            this.timer.start();
        }

        public function stop():void
        {
            if (this.timer != null)
            {
                this.timer.stop();
                this.timer.removeEventListener(TimerEvent.TIMER, onTimer);
                this.timer = null;
            }
            this.states = new Dictionary(true);
        }

        private function onTimer(event:TimerEvent):void
        {
            this.tick();
        }

        private function tick():void
        {
            if (this.ticking)
            {
                return;
            }
            this.ticking = true;
            try
            {
                this.tickInner();
            }
            catch (e:Error)
            {
                if (this.errorCount < 3)
                {
                    this.errorCount++;
                    AppLog.log("battle anim guard error: " + e.message);
                }
            }
            finally
            {
                this.ticking = false;
            }
        }

        private function tickInner():void
        {
            if (this.levelManagerClass == null)
            {
                this.levelManagerClass = this.resolve("com.robot.core.manager.LevelManager");
            }
            if (this.levelManagerClass == null)
            {
                return;
            }
            var fightLevel:DisplayObjectContainer = this.levelManagerClass["fightLevel"] as DisplayObjectContainer;
            var inFight:Boolean = fightLevel != null && fightLevel.numChildren > 0;
            if (!inFight)
            {
                if (this.wasInFight)
                {
                    this.wasInFight = false;
                    this.states = new Dictionary(true);
                    this.skillMovieActive = false;
                    this.skillMovieSince = 0;
                    this.forceDoneForAttack = false;
                    this.hitSideAt = new Dictionary(true);
                    this.resetAttackTracking();
                }
                return;
            }
            this.wasInFight = true;

            var now:int = getTimer();
            if (this.fightControllerClass == null)
            {
                this.fightControllerClass = this.resolve("com.robot.petFightModule_201308.controller.PetFightController");
            }
            var playing:Boolean = this.fightControllerClass != null &&
                                  Boolean(this.fightControllerClass["isPlaySkillMovie"]);
            if (!playing)
            {
                if (this.skillMovieActive)
                {
                    this.skillMovieActive = false;
                    this.skillMovieSince = 0;
                    this.forceDoneForAttack = false;
                    this.hitSideAt = new Dictionary(true);
                    this.resetAttackTracking();
                }
                return;
            }
            if (!this.skillMovieActive)
            {
                this.skillMovieActive = true;
                this.skillMovieSince = now;
                this.forceDoneForAttack = false;
                this.hitSideAt = new Dictionary(true);
                this.resetAttackTracking();
            }
            if (this.fighterFactoryClass == null)
            {
                this.fighterFactoryClass = this.resolve("com.robot.petFightModule_201308.data.FighterModelFactory");
            }
            if (this.fighterFactoryClass == null)
            {
                return;
            }
            if (this.petLabelClass == null)
            {
                this.petLabelClass = this.resolve("com.robot.petFightModule_201308.data.PetLabelXMLInfo");
            }

            this.updateActiveAttack(now);
            this.processSide(this.fighterFactoryClass["playerMode"], now);
            this.processSide(this.fighterFactoryClass["enemyMode"], now);
            this.checkStalledSkill(now);
        }

        private function resetAttackTracking():void
        {
            this.activeAttack = null;
            this.activeSide = null;
            this.activeAttackSince = 0;
            this.progressFrame = -1;
            this.progressAt = 0;
            this.progressLabel = "";
            this.progressSide = null;
            this.afterHitAt = 0;
        }

        /**
         * 旧控制器的 queue 是“尚未播放”的攻击队列，attackInfoList 是本回合全部
         * 攻击。每次 execute() 会 shift 一个攻击，因此二者长度差可以定位当前
         * 正在播放的那一条 AttackValue，比根据两侧标签猜攻击方可靠。
         */
        private function updateActiveAttack(now:int):void
        {
            var attack:* = null;
            try
            {
                var queue:Array = this.fightControllerClass["queue"] as Array;
                var infos:Array = this.fightControllerClass["attackInfoList"] as Array;
                if (queue != null && infos != null)
                {
                    var index:int = infos.length - queue.length - 1;
                    if (index >= 0 && index < infos.length)
                    {
                        attack = infos[index];
                    }
                }
            }
            catch (e:Error)
            {
                attack = null;
            }
            if (attack == this.activeAttack && this.activeAttackSince != 0)
            {
                return;
            }
            this.activeAttack = attack;
            this.activeSide = this.sideForAttack(attack);
            this.activeAttackSince = now;
            this.forceDoneForAttack = false;
            this.hitSideAt = new Dictionary(true);
            this.progressFrame = -1;
            this.progressAt = now;
            this.progressLabel = "";
            this.progressSide = null;
            this.afterHitAt = 0;
        }

        private function sideForAttack(attack:*):*
        {
            if (attack == null || this.fighterFactoryClass == null)
            {
                return null;
            }
            try
            {
                var player:* = this.fighterFactoryClass["playerMode"];
                var enemy:* = this.fighterFactoryClass["enemyMode"];
                var uid:int = int(attack["userID"]);
                if (player != null && player["info"] != null && int(player["info"]["userID"]) == uid)
                {
                    return player;
                }
                if (enemy != null && enemy["info"] != null && int(enemy["info"]["userID"]) == uid)
                {
                    return enemy;
                }
            }
            catch (e:Error)
            {
            }
            return null;
        }

        private function processSide(side:*, now:int):void
        {
            this.currentSide = side;
            if (side == null)
            {
                return;
            }
            var info:* = side["info"];
            var petWin:* = side["petWin"];
            if (info == null || petWin == null)
            {
                return;
            }
            var petMC:* = petWin["petMC"];
            var primary:MovieClip = petMC as MovieClip;
            var container:DisplayObjectContainer = petWin["petContainer"] as DisplayObjectContainer;
            if (container == null && (primary == null || primary.numChildren <= 0))
            {
                return;
            }
            if (container == null)
            {
                this.processAnimation(primary, true, info, now);
                return;
            }
            var primarySeen:Boolean = false;
            var count:int = container.numChildren;
            for (var i:int = 0; i < count; i++)
            {
                var child:MovieClip = container.getChildAt(i) as MovieClip;
                if (child == null)
                {
                    continue;
                }
                var isPrimary:Boolean = child == primary;
                if (isPrimary)
                {
                    primarySeen = true;
                }
                this.processAnimation(child, isPrimary, info, now);
            }
            if (!primarySeen && primary != null)
            {
                this.processAnimation(primary, true, info, now);
            }
        }

        private function processAnimation(anim:MovieClip, isPrimary:Boolean, info:*, now:int):void
        {
            if (anim == null || anim.numChildren <= 0)
            {
                return;
            }
            // 追击动作的临时节点必须可见；主精灵即使被追击动画暂时隐藏，
            // 只要它仍是旧模块的 attackMC，也仍可能需要完成标记。
            if (!isPrimary && !anim.visible)
            {
                return;
            }
            var label:String = String(anim.currentLabel);
            if (!this.isAttackLabel(label))
            {
                return;
            }
            var sub:MovieClip = anim.getChildAt(0) as MovieClip;
            if (sub == null)
            {
                return;
            }
            var state:Object = this.states[sub];
            if (state == null)
            {
                state = {seenAt: 0, checkKey: "", checkFrame: 0, declaredHit: -1};
                this.states[sub] = state;
            }
            if (sub["hit"] == 1)
            {
                state.seenAt = 0;
                return;
            }

            var petID:int = int(info["petID"]);
            var checkKey:String = (isPrimary ? "p:" : "x:") + petID + ":" + label;
            if (isPrimary)
            {
                checkKey += ":" + int(info["catchTime"]) + ":" + int(info["skinId"]);
            }
            if (state.checkKey != checkKey)
            {
                state.checkKey = checkKey;
                var checkFrame:int = 0;
                if (isPrimary && this.petLabelClass != null)
                {
                    try
                    {
                        checkFrame = int(this.petLabelClass["getCategotyFrame"](
                            petID, label, int(info["catchTime"]), int(info["skinId"])));
                    }
                    catch (labelErr:Error)
                    {
                        checkFrame = 0;
                    }
                }
                state.checkFrame = checkFrame;
                state.declaredHit = -1;
                state.seenAt = 0;
            }
            if (int(state.checkFrame) != 0)
            {
                return;
            }

            // describeType 开销较高，每个动画子影片只检查一次。
            if (int(state.declaredHit) < 0)
            {
                state.declaredHit = this.hasDeclaredHit(sub) ? 1 : 0;
            }
            var grace:int = int(state.declaredHit) == 1 ? DECLARED_HIT_GRACE_MS : MISSING_HIT_GRACE_MS;
            if (state.seenAt == 0)
            {
                state.seenAt = now;
                return;
            }
            if (now - state.seenAt >= grace)
            {
                this.applyHit(sub, state, petID, label, isPrimary ? "compat" : "compat-zhuiji");
            }
        }

        private function applyHit(sub:MovieClip, state:Object, petID:int, label:String, kind:String):void
        {
            sub["hit"] = 1;
            state.seenAt = 0;
            if (this.currentSide != null && this.hitSideAt[this.currentSide] == undefined)
            {
                this.hitSideAt[this.currentSide] = getTimer();
            }
            var key:String = kind + ":" + petID + ":" + label;
            if (!this.logged[key] && this.loggedCount < 16)
            {
                this.logged[key] = true;
                this.loggedCount++;
                AppLog.log("battle anim fix " + kind + " pet=" + petID + " label=" + label);
            }
        }

        private function hasDeclaredHit(sub:MovieClip):Boolean
        {
            try
            {
                var type:XML = describeType(sub);
                for each (var v:XML in type.variable)
                {
                    if (String(v.@name) == "hit")
                    {
                        return true;
                    }
                }
                for each (var a:XML in type.accessor)
                {
                    if (String(a.@name) == "hit")
                    {
                        return true;
                    }
                }
            }
            catch (e:Error)
            {
            }
            return false;
        }

        /**
         * 最后一道兜底：部分旧模块的 checkFrame 与实际动画总帧数不一致、或
         * 精灵动画没有可用的子影片时，petPlay/attackMCEnterFrame 会无限等待。
         * 长时间仍处于 isPlaySkillMovie 且动画影片没有推进时，向当前一侧的
         * UseSkillController 派发它原本在动画结束时派发的 movieOver 事件，
         * 让 BaseFighterModel/PetFightController 走正常的收尾流程。
         */
        private function checkStalledSkill(now:int):void
        {
            if (this.forceDoneForAttack || this.fighterFactoryClass == null)
            {
                return;
            }
            var sides:Array = [this.fighterFactoryClass["playerMode"], this.fighterFactoryClass["enemyMode"]];
            var chosen:* = null;
            var reason:String = "";
            var chosenInfo:Object = null;
            if (this.activeSide != null)
            {
                chosen = this.activeSide;
                var progress:Object = this.sideProgressInfo(chosen);
                if (progress == null)
                {
                    if (now - this.activeAttackSince >= NO_ANIMATION_MS)
                    {
                        reason = "no-animation";
                    }
                }
                else
                {
                    chosenInfo = {petID: progress["petID"], label: progress["label"]};
                    if (this.progressSide != chosen || this.progressLabel != String(progress["label"]))
                    {
                        this.progressSide = chosen;
                        this.progressLabel = String(progress["label"]);
                        this.progressFrame = int(progress["frame"]);
                        this.progressAt = now;
                    }
                    else if (this.progressFrame != int(progress["frame"]))
                    {
                        this.progressFrame = int(progress["frame"]);
                        this.progressAt = now;
                    }
                    var checkFrame:int = int(progress["checkFrame"]);
                    if (checkFrame != 0)
                    {
                        if (int(progress["frame"]) >= checkFrame)
                        {
                            if (this.afterHitAt == 0)
                            {
                                this.afterHitAt = now;
                            }
                            if (now - this.afterHitAt >= FORCE_AFTER_CHECKFRAME_MS)
                            {
                                reason = "effect-timeout";
                            }
                        }
                        else
                        {
                            this.afterHitAt = 0;
                            if (int(progress["totalFrames"]) > 0 &&
                                checkFrame > int(progress["totalFrames"]))
                            {
                                if (now - this.activeAttackSince >= FRAME_STUCK_MS)
                                {
                                    reason = "checkframe-out-of-range";
                                }
                            }
                            else if (now - this.progressAt >= FRAME_STUCK_MS)
                            {
                                reason = "frame-stalled";
                            }
                        }
                    }
                    else
                    {
                        var hitAt:* = this.hitSideAt[chosen];
                        if (hitAt != undefined)
                        {
                            if (this.afterHitAt == 0)
                            {
                                this.afterHitAt = now;
                            }
                            if (now - this.afterHitAt >= FORCE_AFTER_HIT_MS)
                            {
                                reason = "hit-timeout";
                            }
                        }
                        else if (now - this.activeAttackSince >= NO_ANIMATION_MS)
                        {
                            reason = "hit-missing";
                        }
                    }
                    if (reason == "" && now - this.activeAttackSince >= MAX_ATTACK_MS)
                    {
                        reason = "attack-timeout";
                    }
                }
            }
            if (chosen == null && now - this.skillMovieSince >= FORCE_AFTER_STALL_MS)
            {
                for each (var side:* in sides)
                {
                    var info:Object = this.sideAttackInfo(side);
                    if (info != null)
                    {
                        chosen = side;
                        chosenInfo = info;
                        reason = "stall";
                        break;
                    }
                }
                if (chosen == null)
                {
                    for each (side in sides)
                    {
                        if (side != null && side["skillCon"] != null)
                        {
                            chosen = side;
                            reason = "stall-no-label";
                            break;
                        }
                    }
                }
            }
            if (chosen == null || reason == "")
            {
                return;
            }
            var skillCon:* = null;
            try
            {
                skillCon = chosen["skillCon"];
            }
            catch (ce:Error)
            {
                skillCon = null;
            }
            if (skillCon == null || skillCon.dispatchEvent == null)
            {
                return;
            }
            this.forceDoneForAttack = true;
            var elapsed:int = this.activeAttackSince > 0 ? now - this.activeAttackSince : now - this.skillMovieSince;
            if (this.fallbackLogCount < 12)
            {
                this.fallbackLogCount++;
                AppLog.log("battle anim fallback movieOver; side=" +
                           (chosen == this.fighterFactoryClass["playerMode"] ? "player" : "enemy") +
                           " pet=" + (chosenInfo != null ? String(chosenInfo["petID"]) : "?") +
                           " label=" + (chosenInfo != null ? String(chosenInfo["label"]) : "?") +
                           " reason=" + reason + " elapsed=" + elapsed);
            }
            try
            {
                skillCon.dispatchEvent(new Event("movieOver"));
            }
            catch (fe:Error)
            {
                this.forceDoneForAttack = false;
                AppLog.log("battle anim fallback dispatch failed: " + fe.message);
            }
        }

        private function sideProgressInfo(side:*):Object
        {
            if (side == null)
            {
                return null;
            }
            var petID:int = 0;
            var catchTime:int = 0;
            var skinId:int = 0;
            try
            {
                var info:* = side["info"];
                if (info != null)
                {
                    petID = int(info["petID"]);
                    catchTime = int(info["catchTime"]);
                    skinId = int(info["skinId"]);
                }
            }
            catch (ie:Error)
            {
            }
            var petWin:* = null;
            try
            {
                petWin = side["petWin"];
            }
            catch (pe:Error)
            {
                petWin = null;
            }
            if (petWin == null)
            {
                return null;
            }
            var primary:MovieClip = petWin["petMC"] as MovieClip;
            var container:DisplayObjectContainer = petWin["petContainer"] as DisplayObjectContainer;
            var selected:MovieClip = null;
            if (container != null)
            {
                for (var i:int = 0; i < container.numChildren; i++)
                {
                    var child:MovieClip = container.getChildAt(i) as MovieClip;
                    if (child == null || child == primary || !child.visible ||
                        child.numChildren <= 0 || !this.isAttackLabel(String(child.currentLabel)))
                    {
                        continue;
                    }
                    selected = child;
                    break;
                }
            }
            if (selected == null && primary != null && primary.numChildren > 0 &&
                this.isAttackLabel(String(primary.currentLabel)))
            {
                selected = primary;
            }
            if (selected == null)
            {
                return null;
            }
            var label:String = String(selected.currentLabel);
            var sub:MovieClip = selected.getChildAt(0) as MovieClip;
            if (sub == null)
            {
                return {petID: petID, label: label, frame: 0, totalFrames: 0, checkFrame: 0};
            }
            var checkFrame:int = 0;
            if (selected == primary && this.petLabelClass != null)
            {
                try
                {
                    checkFrame = int(this.petLabelClass["getCategotyFrame"](
                        petID, label, catchTime, skinId));
                }
                catch (le:Error)
                {
                    checkFrame = 0;
                }
            }
            return {
                petID: petID,
                label: label,
                frame: int(sub.currentFrame),
                totalFrames: int(sub.totalFrames),
                checkFrame: checkFrame
            };
        }

        private function sideAttackInfo(side:*):Object
        {
            if (side == null)
            {
                return null;
            }
            var petID:int = 0;
            try
            {
                var info:* = side["info"];
                if (info != null)
                {
                    petID = int(info["petID"]);
                }
            }
            catch (ie:Error)
            {
                petID = 0;
            }
            var petWin:* = null;
            try
            {
                petWin = side["petWin"];
            }
            catch (pe:Error)
            {
                petWin = null;
            }
            if (petWin == null)
            {
                return null;
            }
            var primary:MovieClip = petWin["petMC"] as MovieClip;
            var container:DisplayObjectContainer = petWin["petContainer"] as DisplayObjectContainer;
            if (container != null)
            {
                for (var i:int = 0; i < container.numChildren; i++)
                {
                    var child:MovieClip = container.getChildAt(i) as MovieClip;
                    if (child != null && child.visible && this.isAttackLabel(String(child.currentLabel)))
                    {
                        return {petID: petID, label: String(child.currentLabel)};
                    }
                }
            }
            if (primary != null && this.isAttackLabel(String(primary.currentLabel)))
            {
                return {petID: petID, label: String(primary.currentLabel)};
            }
            return null;
        }

        private function isAttackLabel(label:String):Boolean
        {
            if (label == null || label == "")
            {
                return false;
            }
            if (label == "cp" || label.indexOf("transform") == 0 || label.indexOf("hidemove") == 0)
            {
                return true;
            }
            if (label.indexOf("attack") == 0 || label.indexOf("moves_") == 0)
            {
                return true;
            }
            if (label == "sa")
            {
                return true;
            }
            if (label.indexOf("sa") == 0)
            {
                return isDigits(label.substr(2));
            }
            if (label.indexOf("add") == 0)
            {
                return isDigits(label.substr(3));
            }
            return false;
        }

        private function isDigits(text:String):Boolean
        {
            if (text == null || text.length == 0)
            {
                return false;
            }
            for (var i:int = 0; i < text.length; i++)
            {
                var code:int = text.charCodeAt(i);
                if (code < 48 || code > 57)
                {
                    return false;
                }
            }
            return true;
        }
    }
}
